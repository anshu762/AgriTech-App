import 'package:flutter/material.dart';
import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/app_export.dart';
import '../home_dashboard_screen/home_dashboard_screen.dart';
import '../authentication_screen/authentication_screen.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({Key? key}) : super(key: key);

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;
  
  final List<OnboardingData> _pages = [
    OnboardingData(
      icon: Icons.camera_alt,
      title: 'AI-Powered Detection',
      description:
          'Scan your crops with advanced AI technology to instantly identify diseases and get accurate diagnoses.',
      color: Colors.blue,
    ),
    OnboardingData(
      icon: Icons.water_drop,
      title: 'Smart Irrigation',
      description:
          'Get personalized irrigation recommendations based on weather, soil conditions, and crop requirements.',
      color: Colors.cyan,
    ),
    OnboardingData(
      icon: Icons.analytics,
      title: 'Track & Manage',
      description:
          'Monitor your field records, analyze crop health trends, and make data-driven farming decisions.',
      color: Colors.green,
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_completed', true);
    _navigateToNextScreen();
  }

  // FIXED: Check authentication before navigating
  void _navigateToNextScreen() async {
    // Check if user is already authenticated
    final currentUser = FirebaseAuth.instance.currentUser;
    
    Widget nextScreen;
    if (currentUser == null) {
      // User not authenticated, go to authentication screen
      nextScreen = AuthenticationScreen();
    } else {
      // User is authenticated, go directly to home
      nextScreen = HomeDashboardScreen();
    }
    
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => nextScreen,
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(
            opacity: animation,
            child: child,
          );
        },
        transitionDuration: Duration(milliseconds: 500),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Skip Button
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: _completeOnboarding,
                    child: Text(
                      'Skip',
                      style: TextStyle(
                        color: AppTheme.lightTheme.primaryColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // PageView
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() {
                    _currentPage = index;
                  });
                },
                itemCount: _pages.length,
                itemBuilder: (context, index) {
                  return _buildPage(_pages[index]);
                },
              ),
            ),

            // Page Indicators
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _pages.length,
                (index) => _buildIndicator(index == _currentPage),
              ),
            ),

            SizedBox(height: 32),

            // Bottom Button
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 32),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: () {
                    if (_currentPage == _pages.length - 1) {
                      _completeOnboarding();
                    } else {
                      _pageController.nextPage(
                        duration: Duration(milliseconds: 400),
                        curve: Curves.easeInOut,
                      );
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.lightTheme.primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 4,
                  ),
                  child: Text(
                    _currentPage == _pages.length - 1
                        ? 'Get Started'
                        : 'Next',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),

            SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildPage(OnboardingData data) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Icon Container with Animation
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: 1),
            duration: Duration(milliseconds: 600),
            builder: (context, double value, child) {
              return Transform.scale(
                scale: value,
                child: Container(
                  padding: EdgeInsets.all(40),
                  decoration: BoxDecoration(
                    color: data.color.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: data.color.withValues(alpha: 0.3),
                        blurRadius: 30,
                        offset: Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Icon(
                    data.icon,
                    size: 100,
                    color: data.color,
                  ),
                ),
              );
            },
          ),

          SizedBox(height: 60),

          // Title
          Text(
            data.title,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
            textAlign: TextAlign.center,
          ),

          SizedBox(height: 20),

          // Description
          Text(
            data.description,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[600],
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildIndicator(bool isActive) {
    return AnimatedContainer(
      duration: Duration(milliseconds: 300),
      margin: EdgeInsets.symmetric(horizontal: 4),
      height: 8,
      width: isActive ? 24 : 8,
      decoration: BoxDecoration(
        color: isActive
            ? AppTheme.lightTheme.primaryColor
            : Colors.grey.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}

class OnboardingData {
  final IconData icon;
  final String title;
  final String description;
  final Color color;

  OnboardingData({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
  });
}








// import 'package:flutter/material.dart';
// import 'dart:async';
// import '../../core/app_export.dart';
// import '../home_dashboard_screen/home_dashboard_screen.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import '../authentication_screen/authentication_screen.dart'; 

// class OnboardingScreen extends StatefulWidget {
//   const OnboardingScreen({Key? key}) : super(key: key);

//   @override
//   State<OnboardingScreen> createState() => _OnboardingScreenState();
// }

// class _OnboardingScreenState extends State<OnboardingScreen> {
//   final PageController _pageController = PageController();
//   int _currentPage = 0;

//   final List<OnboardingData> _pages = [
//     OnboardingData(
//       icon: Icons.camera_alt,
//       title: 'AI-Powered Detection',
//       description:
//           'Scan your crops with advanced AI technology to instantly identify diseases and get accurate diagnoses.',
//       color: Colors.blue,
//     ),
//     OnboardingData(
//       icon: Icons.water_drop,
//       title: 'Smart Irrigation',
//       description:
//           'Get personalized irrigation recommendations based on weather, soil conditions, and crop requirements.',
//       color: Colors.cyan,
//     ),
//     OnboardingData(
//       icon: Icons.analytics,
//       title: 'Track & Manage',
//       description:
//           'Monitor your field records, analyze crop health trends, and make data-driven farming decisions.',
//       color: Colors.green,
//     ),
//   ];

//   @override
//   void dispose() {
//     _pageController.dispose();
//     super.dispose();
//   }

//   Future<void> _completeOnboarding() async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setBool('onboarding_completed', true);
//     _navigateToHome();
//   }

//   // REPLACE the _navigateToHome method with this:
//   void _navigateToHome() async {
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setBool('onboarding_completed', true);
    
//     Navigator.pushReplacement(
//       context,
//       PageRouteBuilder(
//         pageBuilder: (context, animation, secondaryAnimation) =>
//             AuthenticationScreen(), // Changed from HomeDashboardScreen
//         transitionsBuilder: (context, animation, secondaryAnimation, child) {
//           return FadeTransition(
//             opacity: animation,
//             child: child,
//           );
//         },
//         transitionDuration: Duration(milliseconds: 500),
//       ),
//     );
//   }

//   // void _navigateToHome() {
//   //   Navigator.pushReplacement(
//   //     context,
//   //     PageRouteBuilder(
//   //       pageBuilder: (context, animation, secondaryAnimation) =>
//   //           HomeDashboardScreen(),
//   //       transitionsBuilder: (context, animation, secondaryAnimation, child) {
//   //         return FadeTransition(
//   //           opacity: animation,
//   //           child: child,
//   //         );
//   //       },
//   //       transitionDuration: Duration(milliseconds: 500),
//   //     ),
//   //   );
//   // }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       body: SafeArea(
//         child: Column(
//           children: [
//             // Skip Button
//             Padding(
//               padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.end,
//                 children: [
//                   TextButton(
//                     onPressed: _completeOnboarding,
//                     child: Text(
//                       'Skip',
//                       style: TextStyle(
//                         color: AppTheme.lightTheme.primaryColor,
//                         fontSize: 16,
//                         fontWeight: FontWeight.w600,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),

//             // PageView
//             Expanded(
//               child: PageView.builder(
//                 controller: _pageController,
//                 onPageChanged: (index) {
//                   setState(() {
//                     _currentPage = index;
//                   });
//                 },
//                 itemCount: _pages.length,
//                 itemBuilder: (context, index) {
//                   return _buildPage(_pages[index]);
//                 },
//               ),
//             ),

//             // Page Indicators
//             Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: List.generate(
//                 _pages.length,
//                 (index) => _buildIndicator(index == _currentPage),
//               ),
//             ),

//             SizedBox(height: 32),

//             // Bottom Button
//             Padding(
//               padding: EdgeInsets.symmetric(horizontal: 32),
//               child: SizedBox(
//                 width: double.infinity,
//                 height: 56,
//                 child: ElevatedButton(
//                   onPressed: () {
//                     if (_currentPage == _pages.length - 1) {
//                       _completeOnboarding();
//                     } else {
//                       _pageController.nextPage(
//                         duration: Duration(milliseconds: 400),
//                         curve: Curves.easeInOut,
//                       );
//                     }
//                   },
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: AppTheme.lightTheme.primaryColor,
//                     foregroundColor: Colors.white,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(16),
//                     ),
//                     elevation: 4,
//                   ),
//                   child: Text(
//                     _currentPage == _pages.length - 1
//                         ? 'Get Started'
//                         : 'Next',
//                     style: TextStyle(
//                       fontSize: 18,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                 ),
//               ),
//             ),

//             SizedBox(height: 40),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildPage(OnboardingData data) {
//     return Padding(
//       padding: EdgeInsets.symmetric(horizontal: 32),
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           // Icon Container with Animation
//           TweenAnimationBuilder(
//             tween: Tween<double>(begin: 0, end: 1),
//             duration: Duration(milliseconds: 600),
//             builder: (context, double value, child) {
//               return Transform.scale(
//                 scale: value,
//                 child: Container(
//                   padding: EdgeInsets.all(40),
//                   decoration: BoxDecoration(
//                     color: data.color.withValues(alpha: 0.1),
//                     shape: BoxShape.circle,
//                     boxShadow: [
//                       BoxShadow(
//                         color: data.color.withValues(alpha: 0.3),
//                         blurRadius: 30,
//                         offset: Offset(0, 10),
//                       ),
//                     ],
//                   ),
//                   child: Icon(
//                     data.icon,
//                     size: 100,
//                     color: data.color,
//                   ),
//                 ),
//               );
//             },
//           ),

//           SizedBox(height: 60),

//           // Title
//           Text(
//             data.title,
//             style: TextStyle(
//               fontSize: 28,
//               fontWeight: FontWeight.bold,
//               color: Colors.black87,
//             ),
//             textAlign: TextAlign.center,
//           ),

//           SizedBox(height: 20),

//           // Description
//           Text(
//             data.description,
//             style: TextStyle(
//               fontSize: 16,
//               color: Colors.grey[600],
//               height: 1.5,
//             ),
//             textAlign: TextAlign.center,
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildIndicator(bool isActive) {
//     return AnimatedContainer(
//       duration: Duration(milliseconds: 300),
//       margin: EdgeInsets.symmetric(horizontal: 4),
//       height: 8,
//       width: isActive ? 24 : 8,
//       decoration: BoxDecoration(
//         color: isActive
//             ? AppTheme.lightTheme.primaryColor
//             : Colors.grey.withValues(alpha: 0.3),
//         borderRadius: BorderRadius.circular(4),
//       ),
//     );
//   }
// }

// class OnboardingData {
//   final IconData icon;
//   final String title;
//   final String description;
//   final Color color;

//   OnboardingData({
//     required this.icon,
//     required this.title,
//     required this.description,
//     required this.color,
//   });
// }