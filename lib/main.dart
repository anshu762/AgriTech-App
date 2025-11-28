import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';  // ← ADD THIS IMPORT
import '../core/app_export.dart';
import '../widgets/custom_error_widget.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Firebase with platform-specific options
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,  // ← ADD THIS
  );
  
  bool hasShownError = false;

  // Error handling
  ErrorWidget.builder = (FlutterErrorDetails details) {
    if (!hasShownError) {
      hasShownError = true;
      Future.delayed(Duration(seconds: 5), () {
        hasShownError = false;
      });
      return CustomErrorWidget(errorDetails: details);
    }

    return SizedBox.shrink();
  };

  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    debugPrint('Flutter Error: ${details.exceptionAsString()}');
  };

  // System UI customization
  SystemChrome.setSystemUIOverlayStyle(
    SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
      systemNavigationBarDividerColor: Colors.transparent,
    ),
  );

  // Device orientation lock
  await Future.wait([
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
    ]),
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.edgeToEdge,
    ),
  ]);

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Sizer(
      builder: (context, orientation, screenType) {
        return MaterialApp(
          title: 'AgriTech',
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.light,
          builder: (context, child) {
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(1.0),
              ),
              child: child!,
            );
          },
          debugShowCheckedModeBanner: false,
          debugShowMaterialGrid: false,
          routes: AppRoutes.routes,
          initialRoute: AppRoutes.splashScreen,
          scrollBehavior: AppScrollBehavior(),
          onUnknownRoute: (settings) {
            return MaterialPageRoute(
              builder: (context) => Scaffold(
                body: Center(
                  child: CustomErrorWidget(
                    errorMessage: 'Page not found: ${settings.name}',
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class AppScrollBehavior extends MaterialScrollBehavior {
  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return Scrollbar(
      controller: details.controller,
      child: child,
    );
  }

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    return const BouncingScrollPhysics(
      parent: AlwaysScrollableScrollPhysics(),
    );
  }
}




// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:sizer/sizer.dart';

// import '../core/app_export.dart';
// import '../widgets/custom_error_widget.dart';

// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();

//   bool hasShownError = false;

//   // Error handling
//   ErrorWidget.builder = (FlutterErrorDetails details) {
//     if (!hasShownError) {
//       hasShownError = true;
//       Future.delayed(Duration(seconds: 5), () {
//         hasShownError = false;
//       });
//       return CustomErrorWidget(errorDetails: details);
//     }
//     return SizedBox.shrink();
//   };

//   FlutterError.onError = (FlutterErrorDetails details) {
//     FlutterError.presentError(details);
//     debugPrint('Flutter Error: ${details.exceptionAsString()}');
//   };

//   // System UI customization
//   SystemChrome.setSystemUIOverlayStyle(
//     SystemUiOverlayStyle(
//       statusBarColor: Colors.transparent,
//       statusBarIconBrightness: Brightness.dark,
//       statusBarBrightness: Brightness.light,
//       systemNavigationBarColor: Colors.white,
//       systemNavigationBarIconBrightness: Brightness.dark,
//       systemNavigationBarDividerColor: Colors.transparent,
//     ),
//   );

//   // Device orientation lock
//   await Future.wait([
//     SystemChrome.setPreferredOrientations([
//       DeviceOrientation.portraitUp,
//     ]),
//     SystemChrome.setEnabledSystemUIMode(
//       SystemUiMode.edgeToEdge,
//     ),
//   ]);

//   runApp(MyApp());
// }

// class MyApp extends StatelessWidget {
//   const MyApp({Key? key}) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return Sizer(
//       builder: (context, orientation, screenType) {
//         return MaterialApp(
//           title: 'AgriTech',
          
//           theme: AppTheme.lightTheme,
//           darkTheme: AppTheme.darkTheme,
//           themeMode: ThemeMode.light,

//           builder: (context, child) {
//             return MediaQuery(
//               data: MediaQuery.of(context).copyWith(
//                 textScaler: TextScaler.linear(1.0),
//               ),
//               child: child!,
//             );
//           },

//           debugShowCheckedModeBanner: false,
//           debugShowMaterialGrid: false,

//           routes: AppRoutes.routes,
//           initialRoute: AppRoutes.splashScreen,  // Start with splash
//           // routes: AppRoutes.routes,

//           scrollBehavior: AppScrollBehavior(),

//           onUnknownRoute: (settings) {
//             return MaterialPageRoute(
//               builder: (context) => Scaffold(
//                 body: Center(
//                   child: CustomErrorWidget(
//                     errorMessage: 'Page not found: ${settings.name}',
//                   ),
//                 ),
//               ),
//             );
//           },
//         );
//       },
//     );
//   }
// }

// class AppScrollBehavior extends MaterialScrollBehavior {
//   @override
//   Widget buildScrollbar(
//     BuildContext context,
//     Widget child,
//     ScrollableDetails details,
//   ) {
//     return Scrollbar(
//       controller: details.controller,
//       child: child,
//     );
//   }

//   @override
//   ScrollPhysics getScrollPhysics(BuildContext context) {
//     return const BouncingScrollPhysics(
//       parent: AlwaysScrollableScrollPhysics(),
//     );
//   }
// }