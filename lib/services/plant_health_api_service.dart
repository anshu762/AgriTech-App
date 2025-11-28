import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:mime/mime.dart';
import 'package:path/path.dart';

class PlantHealthApiService {
  // Replace with your actual API key
  static const String _apiKey = 'PHX0hE9VskaWUIIetL9xcQtXfHRhosGH0TYCKPtH3pwy6tBsa6';
  static const String _baseUrl = 'https://crop.kindwise.com/api/v1';
  // static const String _baseUrl = 'http://localhost:5000';
  
  /// Analyzes plant disease from image file
  static Future<Map<String, dynamic>> analyzePlantDisease(File imageFile) async {
    try {
      // Step 1: Create identification request
      final identificationResponse = await _createIdentification(imageFile);
      
      if (identificationResponse == null) {
        throw Exception('Failed to create identification');
      }
      
      // Step 2: Parse the response
      return _parseApiResponse(identificationResponse);
      
    } catch (e) {
      print('API Error: $e');
      rethrow;
    }
  }
  
  /// Creates identification request to the API
  static Future<Map<String, dynamic>?> _createIdentification(File imageFile) async {
    try {
      // Convert image to base64
      final bytes = await imageFile.readAsBytes();
      final base64Image = base64Encode(bytes);
      final mimeType = lookupMimeType(imageFile.path) ?? 'image/jpeg';
      
      // Prepare request body
      final requestBody = {
        'images': ['data:$mimeType;base64,$base64Image'],
        'similar_images': true,
        'health': 'all', // Get disease information
      };
      
      // Make API request
      final response = await http.post(
        Uri.parse('$_baseUrl/identification'),
        headers: {
          'Content-Type': 'application/json',
          'Api-Key': _apiKey,
        },
        body: jsonEncode(requestBody),
      ).timeout(const Duration(seconds: 30));
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        print('API Error: ${response.statusCode} - ${response.body}');
        return null;
      }
    } catch (e) {
      print('Network Error: $e');
      rethrow;
    }
  }
  
  /// Parses API response into app-compatible format
  static Map<String, dynamic> _parseApiResponse(Map<String, dynamic> apiResponse) {
    try {
      // Extract health assessment
      final healthAssessment = apiResponse['health_assessment'];
      
      if (healthAssessment == null) {
        throw Exception('No health assessment found in response');
      }
      
      // Check if plant is healthy
      final isHealthy = healthAssessment['is_healthy'] ?? false;
      final isHealthyProbability = healthAssessment['is_healthy_probability'] ?? 0.0;
      
      // Get disease information
      final diseases = healthAssessment['diseases'] as List<dynamic>? ?? [];
      
      String cropType = 'Unknown';
      String diseaseName = 'Healthy Plant';
      double confidence = isHealthyProbability * 100;
      String severity = 'None';
      String explanation = '';
      List<String> treatmentSteps = [];
      
      if (!isHealthy && diseases.isNotEmpty) {
        final primaryDisease = diseases[0];
        
        // Extract disease details
        diseaseName = primaryDisease['name'] ?? 'Unknown Disease';
        confidence = (primaryDisease['probability'] ?? 0.0) * 100;
        
        // Get crop type from suggestions
        final suggestions = apiResponse['result']?['classification']?['suggestions'] as List<dynamic>? ?? [];
        if (suggestions.isNotEmpty) {
          cropType = suggestions[0]?['name'] ?? 'Unknown';
        }
        
        // Extract disease details
        final diseaseDetails = primaryDisease['disease_details'];
        if (diseaseDetails != null) {
          explanation = diseaseDetails['description'] ?? '';
          
          // Determine severity based on probability
          if (confidence > 80) {
            severity = 'High';
          } else if (confidence > 50) {
            severity = 'Moderate';
          } else {
            severity = 'Low';
          }
          
          // Extract treatment information
          final treatment = diseaseDetails['treatment'];
          if (treatment != null) {
            // Chemical treatment
            if (treatment['chemical'] != null && treatment['chemical'].isNotEmpty) {
              treatmentSteps.add('Chemical Treatment: ${treatment['chemical'].join(', ')}');
            }
            
            // Biological treatment
            if (treatment['biological'] != null && treatment['biological'].isNotEmpty) {
              treatmentSteps.add('Biological Treatment: ${treatment['biological'].join(', ')}');
            }
            
            // Prevention methods
            if (treatment['prevention'] != null && treatment['prevention'].isNotEmpty) {
              treatmentSteps.add('Prevention: ${treatment['prevention'].join(', ')}');
            }
          }
        }
      } else {
        // Healthy plant
        cropType = 'Healthy';
        diseaseName = 'No Disease Detected';
        explanation = 'Your plant appears to be healthy with no visible diseases or issues detected.';
        treatmentSteps = ['Continue regular care and monitoring', 'Maintain optimal growing conditions'];
      }
      
      // Return formatted data matching your dummy data structure
      return {
        'cropType': cropType,
        'diseaseName': diseaseName,
        'confidence': confidence,
        'severity': severity,
        'explanation': explanation,
        'treatmentSteps': treatmentSteps.isNotEmpty 
            ? treatmentSteps 
            : ['Consult with agricultural expert for specific treatment'],
        'isHealthy': isHealthy,
        'timestamp': DateTime.now().toIso8601String(),
        'analysisComplete': true,
      };
      
    } catch (e) {
      print('Parse Error: $e');
      throw Exception('Failed to parse API response: $e');
    }
  }
}
