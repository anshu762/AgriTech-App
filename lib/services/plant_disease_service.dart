// import 'dart:convert';
// import 'package:http/http.dart' as http;
// import 'package:connectivity_plus/connectivity_plus.dart';
// import 'package:flutter/foundation.dart';
// import 'package:image_picker/image_picker.dart';
// import 'ml_exceptions.dart';

// class PlantDiseaseService {
//   // 🚀 PRODUCTION URL
//   static const String PRODUCTION_API_URL = 'https://agritech-ml-backend.onrender.com';

//   static String get API_BASE_URL {
//     return PRODUCTION_API_URL;
//   }

//   static const Duration TIMEOUT_DURATION = Duration(seconds: 90);

//   /// Main method: Analyze plant disease from XFile
//   static Future<Map<String, dynamic>> analyzePlantDiseaseFromXFile(
//     XFile imageFile,
//   ) async {
//     try {
//       // 1. Check internet connectivity
//       final isConnected = await _checkInternetConnection();
//       if (!isConnected) {
//         throw NetworkException('No internet connection. Please connect to WiFi or mobile data.');
//       }

//       // 2. Check server health
//       final isServerHealthy = await checkServerHealth();
//       if (!isServerHealthy) {
//         throw ServerException(
//           'AI Server is waking up from sleep. This may take 30-60 seconds. Please try again.',
//         );
//       }

//       // 3. Read and encode image
//       debugPrint('📤 Reading image: ${imageFile.path}');
//       debugPrint('🌍 Platform: ${kIsWeb ? "Web" : defaultTargetPlatform.toString()}');
//       debugPrint('🔗 API URL: $API_BASE_URL');
      
//       final imageBytes = await imageFile.readAsBytes();
      
//       debugPrint('🏗️ Build Mode: ${kReleaseMode ? "RELEASE (APK)" : "DEBUG (Testing)"}');
//       debugPrint('📸 Image size: ${(imageBytes.length / 1024).toStringAsFixed(2)} KB');
//       debugPrint('🔄 Sending to AI model for analysis...');

//       // 4. Send to backend API
//       var request = http.MultipartRequest(
//         'POST',
//         Uri.parse('$API_BASE_URL/predict'),
//       );
      
//       request.files.add(http.MultipartFile.fromBytes(
//         'image',  
//         imageBytes,
//         filename: 'plant_image.jpg',
//       ));

//       final streamedResponse = await request.send().timeout(
//         TIMEOUT_DURATION,
//         onTimeout: () {
//           throw ServerException(
//             'Request timed out after ${TIMEOUT_DURATION.inSeconds}s. Server may be waking up.',
//           );
//         },
//       );

//       final response = await http.Response.fromStream(streamedResponse);
//       debugPrint('📥 Server response: ${response.statusCode}');

//       // 5. Parse response
//       if (response.statusCode == 200) {
//         final jsonResponse = jsonDecode(response.body);
        
//         if (jsonResponse['success'] == true) {
//           debugPrint('✅ Analysis successful!');
//           debugPrint('   Disease: ${jsonResponse['prediction']}');
//           debugPrint('   Confidence: ${jsonResponse['confidence_percentage']}%');

//           // Convert to expected format
//           return {
//             'diseaseName': jsonResponse['prediction'],
//             'confidence': jsonResponse['confidence_percentage'],
//             'description': jsonResponse['disease_info']['description'] ?? 'No description available',
//             'treatment': jsonResponse['disease_info']['treatment'] ?? 'No treatment information available',
//             'prevention': jsonResponse['disease_info']['prevention'] ?? 'No prevention information available',
//           };
//         } else {
//           throw AnalysisException(
//             jsonResponse['error'] ?? 'Analysis failed - Unknown error',
//           );
//         }
//       } else {
//         debugPrint('❌ Server error: ${response.body}');
//         throw ServerException(
//           'Server returned error ${response.statusCode}. Please try again.',
//         );
//       }
//     } on http.ClientException catch (e) {
//       debugPrint('❌ Network error: ${e.message}');
//       throw NetworkException('Network error: ${e.message}');
//     } on FormatException catch (e) {
//       debugPrint('❌ JSON parse error: ${e.message}');
//       throw ServerException('Invalid server response. Please try again.');
//     } catch (e) {
//       if (e is NetworkException ||
//           e is ServerException ||
//           e is AnalysisException) {
//         rethrow;
//       }
//       debugPrint('❌ Unexpected error: $e');
//       throw AnalysisException('Unexpected error: ${e.toString()}');
//     }
//   }

//   /// Check if server is running and healthy
//   static Future<bool> checkServerHealth() async {
//     try {
//       debugPrint('🔍 Checking server health at: $API_BASE_URL/health');
      
//       final response = await http
//           .get(Uri.parse('$API_BASE_URL/health'))
//           .timeout(const Duration(seconds: 15));
      
//       final isHealthy = response.statusCode == 200;
      
//       if (isHealthy) {
//         final data = jsonDecode(response.body);
//         debugPrint('✅ Server healthy | Model loaded: ${data['model_loaded']}');
//       } else {
//         debugPrint('❌ Server unhealthy: ${response.statusCode}');
//       }
      
//       return isHealthy;
//     } catch (e) {
//       debugPrint('❌ Server health check failed: $e');
//       debugPrint('   This is normal if server is sleeping.');
//       return false;
//     }
//   }

//   /// Check internet connectivity
//   static Future<bool> _checkInternetConnection() async {
//     try {
//       final connectivityResult = await Connectivity().checkConnectivity();
//       final isConnected = connectivityResult != ConnectivityResult.none;
      
//       debugPrint(isConnected
//           ? '📶 Internet connected: ${connectivityResult.toString()}'
//           : '📵 No internet connection');
      
//       return isConnected;
//     } catch (e) {
//       debugPrint('⚠️ Connectivity check error: $e');
//       return true;
//     }
//   }

//   /// Get detailed server status for debugging
//   static Future<Map<String, dynamic>> getServerStatus() async {
//     try {
//       final isHealthy = await checkServerHealth();
//       final isConnected = await _checkInternetConnection();
      
//       return {
//         'server_healthy': isHealthy,
//         'internet_connected': isConnected,
//         'api_url': API_BASE_URL,
//         'platform': kIsWeb ? 'Web' : defaultTargetPlatform.toString(),
//         'build_mode': kReleaseMode ? 'RELEASE (APK)' : 'DEBUG (Testing)',
//         'status_message': isHealthy
//             ? 'Server is running and ready'
//             : 'Server may be sleeping. First request takes 30-60 seconds.',
//       };
//     } catch (e) {
//       return {
//         'server_healthy': false,
//         'internet_connected': false,
//         'api_url': API_BASE_URL,
//         'platform': kIsWeb ? 'Web' : defaultTargetPlatform.toString(),
//         'build_mode': kReleaseMode ? 'RELEASE (APK)' : 'DEBUG (Testing)',
//         'status_message': 'Error: ${e.toString()}',
//       };
//     }
//   }
// }


// ===== SMART API URL CONFIGURATION =====
  // static String get API_BASE_URL {
  //   if (kIsWeb) {
  //     return 'http://localhost:5000';
  //   } else if (defaultTargetPlatform == TargetPlatform.android) {
  //     return 'http://192.168.1.72:5000';
  //   } else if (defaultTargetPlatform == TargetPlatform.iOS) {
  //     return 'http://localhost:5000';
  //   } else { 
  //     return 'http://localhost:5000';
  //   }
  // }




import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'ml_exceptions.dart';

class PlantDiseaseService {

  // static String get API_BASE_URL {
  //   if (kIsWeb) {
  //     return 'http://localhost:7860';
  //   } else if (defaultTargetPlatform == TargetPlatform.android) {
  //     return 'http://192.168.1.11:7860';
  //   } else if (defaultTargetPlatform == TargetPlatform.iOS) {
  //     return 'http://localhost:7860';
  //   } else { 
  //     return 'http://localhost:7860';
  //   }
  // }

  // 🚀 PRODUCTION URL
  static const String PRODUCTION_API_URL = 'https://anshu2004-agritech-disease-detection.hf.space';
  
  static String get API_BASE_URL {
    return PRODUCTION_API_URL;  // Always use live API
  }
    

  static const Duration TIMEOUT_DURATION = Duration(seconds: 180);

  /// Main method: Analyze plant disease from XFile
  static Future<Map<String, dynamic>> analyzePlantDiseaseFromXFile(
    XFile imageFile,
  ) async {
    try {
      // 1. Check internet connectivity
      final isConnected = await _checkInternetConnection();
      if (!isConnected) {
        throw NetworkException('No internet connection');
      }

      // 2. Check server health
      final isServerHealthy = await checkServerHealth();
      if (!isServerHealthy) {
        throw ServerException(
          'Disease analysis server is unavailable. Please ensure Python backend is running.',
        );
      }

      // 3. Read and encode image
      debugPrint('📤 Reading image: ${imageFile.path}');
      debugPrint('🌍 Platform: ${kIsWeb ? "Web" : defaultTargetPlatform.toString()}');
      debugPrint('🔗 API URL: $API_BASE_URL');

      final imageBytes = await imageFile.readAsBytes();
      debugPrint('🔄 Sending to AI model for analysis...');

      // 4. Send to backend API (FIXED - no /api/ prefix, use multipart)
      var request = http.MultipartRequest('POST', Uri.parse('$API_BASE_URL/predict'));
      request.files.add(http.MultipartFile.fromBytes(
        'image',
        imageBytes,
        filename: 'image.jpg',
      ));

      final streamedResponse = await request.send().timeout(
        TIMEOUT_DURATION,
        onTimeout: () {
          throw ServerException(
            'Request timed out after ${TIMEOUT_DURATION.inSeconds}s',
          );
        },
      );

      final response = await http.Response.fromStream(streamedResponse);
      debugPrint('📥 Server response: ${response.statusCode}');

      // 5. Parse response
      // 5. Parse response
if (response.statusCode == 200) {
  final jsonResponse = jsonDecode(response.body);
  
  if (jsonResponse['success'] == true) {
    debugPrint('✅ Analysis successful!');
    debugPrint('   Disease: ${jsonResponse['prediction']}');
    debugPrint('   Confidence: ${jsonResponse['prediction']['confidence']}%');
    
    // ✅ FIX: Correctly parse the API response structure
    return {
      'diseaseName': jsonResponse['prediction']['disease'],  // ✅ Correct path
      'confidence': jsonResponse['prediction']['confidence'],  // ✅ Direct confidence value
      'scientificName': jsonResponse['prediction']['scientific_name'],
      'severity': jsonResponse['prediction']['severity'],
      'description': jsonResponse['recommendations']['description'],  // ✅ Correct path
      'treatment': jsonResponse['recommendations']['treatment'],  // ✅ Array
      'prevention': jsonResponse['recommendations']['prevention'],  // ✅ Array
      'plantName': jsonResponse['prediction']['plant'],
    };
  } else {
    throw AnalysisException(jsonResponse['error'] ?? 'Unknown analysis error');
  }
} else {
  throw ServerException('Server returned error ${response.statusCode}: ${response.body}');
}

      // if (response.statusCode == 200) {
      //   final jsonResponse = jsonDecode(response.body);
      //   if (jsonResponse['success'] == true) {
      //     debugPrint('✅ Analysis successful!');
      //     debugPrint('   Disease: ${jsonResponse['prediction']}');
      //     debugPrint('   Confidence: ${jsonResponse['confidence_percentage']}%');
          
      //     // Convert to expected format
      //     return {
      //       'diseaseName': jsonResponse['prediction'],
      //       'confidence': jsonResponse['confidence_percentage'],
      //       'description': jsonResponse['disease_info']['description'],
      //       'treatment': jsonResponse['disease_info']['treatment'],
      //       'prevention': jsonResponse['disease_info']['prevention'],
      //     };
      //   } else {
      //     throw AnalysisException(
      //       jsonResponse['error'] ?? 'Unknown analysis error',
      //     );
      //   }
      // } else {
      //   throw ServerException(
      //     'Server returned error ${response.statusCode}: ${response.body}',
      //   );
      // }
    } on http.ClientException catch (e) {
      throw NetworkException('Network request failed: ${e.message}');
    } on FormatException catch (e) {
      throw ServerException('Invalid server response: ${e.message}');
    } catch (e) {
      if (e is NetworkException ||
          e is ServerException ||
          e is AnalysisException) {
        rethrow;
      }
      throw AnalysisException('Unexpected error: ${e.toString()}');
    }
  }

  /// Check if server is running and healthy (FIXED URL)
  static Future<bool> checkServerHealth() async {
    try {
      debugPrint('🔍 Checking server health at: $API_BASE_URL/health');
      final response = await http
          .get(Uri.parse('$API_BASE_URL/health'))
          .timeout(const Duration(seconds: 5));

      final isHealthy = response.statusCode == 200;
      if (isHealthy) {
        final data = jsonDecode(response.body);
        debugPrint('✅ Server healthy | Model loaded: ${data['model_loaded']}');
      } else {
        debugPrint('❌ Server unhealthy: ${response.statusCode}');
      }

      return isHealthy;
    } catch (e) {
      debugPrint('❌ Server health check failed: $e');
      return false;
    }
  }

  /// Check internet connectivity
  static Future<bool> _checkInternetConnection() async {
    try {
      final connectivityResult = await Connectivity().checkConnectivity();
      final isConnected = connectivityResult != ConnectivityResult.none;
      debugPrint(isConnected
          ? '📶 Internet connected'
          : '📵 No internet connection');
      return isConnected;
    } catch (e) {
      debugPrint('⚠️ Connectivity check error: $e');
      return true; // Assume connected if check fails
    }
  }

  /// Get detailed server status for debugging
  static Future<Map<String, dynamic>> getServerStatus() async {
    try {
      final isHealthy = await checkServerHealth();
      final isConnected = await _checkInternetConnection();

      return {
        'server_healthy': isHealthy,
        'internet_connected': isConnected,
        'api_url': API_BASE_URL,
        'platform': kIsWeb ? 'Web' : defaultTargetPlatform.toString(),
        'status_message': isHealthy
            ? 'Server is running and ready'
            : 'Server is not responding. Start Python backend.',
      };
    } catch (e) {
      return {
        'server_healthy': false,
        'internet_connected': false,
        'api_url': API_BASE_URL,
        'platform': kIsWeb ? 'Web' : defaultTargetPlatform.toString(),
        'status_message': 'Error: ${e.toString()}',
      };
    }
  }
}
