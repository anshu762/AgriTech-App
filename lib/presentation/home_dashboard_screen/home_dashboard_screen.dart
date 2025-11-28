import 'package:flutter/material.dart';

import '../../core/app_export.dart';
import './widgets/dashboard_card_widget.dart';
import './widgets/status_banner_widget.dart';
import './widgets/weather_info_widget.dart';
import '../field_records_list_screen/field_records_list_screen.dart';
import '../irrigation_advisor_screen/irrigation_advisor_screen.dart';
import '../user_profile_screen/user_profile_screen.dart';
import '../notifications_screen/notifications_screen.dart';


class HomeDashboardScreen extends StatefulWidget {
  const HomeDashboardScreen({Key? key}) : super(key: key);

  @override
  State<HomeDashboardScreen> createState() => _HomeDashboardScreenState();
}

class _HomeDashboardScreenState extends State<HomeDashboardScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;

  final Map<String, dynamic> _dashboardData = {
    "connectivity": {
      "isOnline": false,
      "lastSyncTime": "2 hours ago",
      "selectedLanguage": "EN"
    },
    "weather": {
      "temperature": "28°C",
      "condition": "Partly Cloudy",
      "humidity": "65%",
      "windSpeed": "12 km/h"
    },
    "fieldStats": {
      "totalScans": 5,
      "pendingIrrigation": 3,
      "fieldRecords": 5,
      "mapSyncStatus": "Updated"
    }
  };

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _refreshDashboard() async {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ),
            SizedBox(width: 12),
            Text('Syncing...'),
          ],
        ),
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );

    await Future.delayed(Duration(seconds: 2));

    final connectivity = _dashboardData["connectivity"] as Map<String, dynamic>;
    connectivity["lastSyncTime"] = "Just now";
    connectivity["isOnline"] = !(connectivity["isOnline"] as bool);

    setState(() {});

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.white, size: 20),
              SizedBox(width: 12),
              Text('Refreshed!'),
            ],
          ),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _navigateToScreen(String route) {
    Navigator.pushNamed(context, route);
  }

  @override
  Widget build(BuildContext context) {
    final connectivity = _dashboardData["connectivity"] as Map<String, dynamic>;
    final weather = _dashboardData["weather"] as Map<String, dynamic>;
    final fieldStats = _dashboardData["fieldStats"] as Map<String, dynamic>;

    return Scaffold(
      backgroundColor: Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: AppTheme.lightTheme.primaryColor,
        elevation: 2,
        title: Row(
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: Colors.white,
              ),
              padding: EdgeInsets.all(4),
              child: Icon(
                Icons.eco,
                color: AppTheme.lightTheme.primaryColor,
                size: 24,
              ),
            ),
            SizedBox(width: 12),
            Text(
              'Agritech',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ],
        ),
       actions: [
            Stack(
              children: [
                
              ],
            ),
            SizedBox(width: 8),
          ],
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(56),
          child: Container(
            color: Colors.white,
            child: TabBar(
              controller: _tabController,
              labelColor: AppTheme.lightTheme.primaryColor,
              unselectedLabelColor: Colors.grey[600],
              indicatorColor: AppTheme.lightTheme.primaryColor,
              indicatorWeight: 3,
              labelStyle: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
              unselectedLabelStyle: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
              tabs: [
                Tab(
                  icon: Icon(Icons.home, size: 22),
                  text: 'Home',
                ),
                Tab(
                  icon: Icon(Icons.folder_outlined, size: 22),
                  text: 'Records',
                ),
                Tab(
                  icon: Icon(Icons.water_drop, size: 22),
                  text: 'Irrigation',
                ),
                Tab(
                  icon: Icon(Icons.person_outline, size: 22),
                  text: 'Profile',
                ),
              ],
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildHomeTab(connectivity, weather, fieldStats),
          FieldRecordsListScreen(),
          IrrigationAdvisorScreen(),
          _buildProfileTab(),
        ],
      ),
      // Fixed FAB visibility
    floatingActionButton: AnimatedBuilder(
      animation: _tabController,
      builder: (context, child) {
        // Only show FAB on Home tab (index 0)
        if (_tabController.index == 0) {
          return FloatingActionButton.extended(
            onPressed: () => _navigateToScreen('/camera-interface-screen'),
            backgroundColor: AppTheme.lightTheme.primaryColor,
            icon: Icon(
              Icons.camera_alt,
              color: Colors.white,
              size: 24,
            ),
            label: Text(
              'Scan Crop',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: Colors.white,
              ),
            ),
            elevation: 4,
          );
        }
        return SizedBox.shrink(); // Hide FAB on other tabs
      },
    ),
  );
  }

  Widget _buildHomeTab(Map<String, dynamic> connectivity,
      Map<String, dynamic> weather, Map<String, dynamic> fieldStats) {
    return RefreshIndicator(
      onRefresh: _refreshDashboard,
      color: AppTheme.lightTheme.colorScheme.primary,
      child: ListView(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        children: [
          StatusBannerWidget(),
          SizedBox(height: 16),

          WeatherInfoWidget(
            temperature: weather["temperature"] as String,
            condition: weather["condition"] as String,
            humidity: weather["humidity"] as String,
            windSpeed: weather["windSpeed"] as String,
          ),
          SizedBox(height: 24),

          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.lightTheme.colorScheme.primary
                      .withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.bolt,
                  color: AppTheme.lightTheme.colorScheme.primary,
                  size: 20,
                ),
              ),
              SizedBox(width: 12),
              Text(
                'Quick Actions',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          SizedBox(height: 16),

          DashboardCardWidget(
            title: 'Scan Crop',
            iconName: 'camera_alt',
            subtitle: 'AI-powered detection',
            statusText: '${fieldStats["totalScans"]} scans',
            statusColor: AppTheme.lightTheme.colorScheme.primary,
            onTap: () => _navigateToScreen('/camera-interface-screen'),
            isPrimary: true,
          ),
          SizedBox(height: 16),

          Row(
            children: [
              Expanded(
                child: DashboardCardWidget(
                  title: 'Records',
                  iconName: 'folder',
                  statusText: '${fieldStats["fieldRecords"]}',
                  onTap: () => _navigateToScreen('/field-records-list-screen'),
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: DashboardCardWidget(
                  title: 'Irrigation',
                  iconName: 'water_drop',
                  statusText: '${fieldStats["pendingIrrigation"]} pending',
                  statusColor: AppTheme.lightTheme.colorScheme.tertiary,
                  onTap: () => _navigateToScreen('/irrigation-advisor-screen'),
                ),
              ),
            ],
          ),
          SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildProfileTab() {
    return UserProfileScreen();
  }
}
