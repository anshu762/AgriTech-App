import 'package:flutter/material.dart';
import '../presentation/field_records_list_screen/field_records_list_screen.dart';
import '../presentation/irrigation_advisor_screen/irrigation_advisor_screen.dart';
import '../presentation/camera_interface_screen/camera_interface_screen.dart';
import '../presentation/disease_analysis_results_screen/disease_analysis_results_screen.dart';
import '../presentation/home_dashboard_screen/home_dashboard_screen.dart';
import '../presentation/data_consent_screen/data_consent_screen.dart';
import '../presentation/splash_screen/splash_screen.dart';
import '../presentation/authentication_screen/authentication_screen.dart'; // ADD THIS


class AppRoutes {
  // TODO: Add your routes here
  static const String initial = '/';
  static const String fieldRecordsList = '/field-records-list-screen';
  static const String irrigationAdvisor = '/irrigation-advisor-screen';
  static const String cameraInterface = '/camera-interface-screen';
  static const String diseaseAnalysisResults =
      '/disease-analysis-results-screen';
  static const String splashScreen = '/splash_screen';
  static const String homeDashboard = '/home-dashboard-screen';
  static const String dataConsent = '/data-consent-screen';
  static const String authentication = '/authentication-screen'; // ADD THIS

  static Map<String, WidgetBuilder> routes = {
   splashScreen: (context) => SplashScreen(),
    fieldRecordsList: (context) => const FieldRecordsListScreen(),
    irrigationAdvisor: (context) => const IrrigationAdvisorScreen(),
    cameraInterface: (context) => const CameraInterfaceScreen(),
    diseaseAnalysisResults: (context) => const DiseaseAnalysisResultsScreen(),
    homeDashboard: (context) => const HomeDashboardScreen(),
    dataConsent: (context) => const DataConsentScreen(),
    authentication: (context) => const AuthenticationScreen(), // ADD THIS
    // TODO: Add your other routes here
  };
}