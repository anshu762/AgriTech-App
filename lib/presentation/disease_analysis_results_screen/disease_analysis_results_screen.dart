import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/app_export.dart';
import '../../services/firestore_service.dart';
import './widgets/diagnosis_card_widget.dart';
import './widgets/image_viewer_widget.dart';
import './widgets/multimodal_enhancement_widget.dart';
import './widgets/treatment_plan_widget.dart';
import '../../services/image_service.dart';  // CHANGED

class DiseaseAnalysisResultsScreen extends StatefulWidget {
  const DiseaseAnalysisResultsScreen({Key? key}) : super(key: key);

  @override
  State<DiseaseAnalysisResultsScreen> createState() =>
      _DiseaseAnalysisResultsScreenState();
}

class _DiseaseAnalysisResultsScreenState
    extends State<DiseaseAnalysisResultsScreen> {
  bool _isLoading = false;
  bool _isOnline = true;
  Map<String, dynamic>? _recordData;
  Map<String, dynamic>? _analysisData;
   bool _isAlreadySaved = false;  // ✅ ADD THIS variable

  final Map<String, Map<String, dynamic>> _diseaseDatabase = {
    "Tomato_Late Blight": {
      "explanation":
          "Late Blight is caused by the fungus-like organism Phytophthora infestans. The AI detected characteristic dark brown to black lesions on leaves with white fuzzy growth on undersides.",
      "treatmentSteps": [
        {
          "stepNumber": 1,
          "title": "Immediate Action",
          "description":
              "Remove and destroy all infected plant parts immediately. Apply copper-based fungicide spray within 24 hours.",
          "iconName": "warning",
          "color": Colors.red,
          "isWarning": true,
        },
        {
          "stepNumber": 2,
          "title": "Preventive Measures",
          "description":
              "Apply Bordeaux mixture or copper hydroxide every 5-7 days. Water plants early in the morning.",
          "iconName": "shield",
          "color": Colors.orange,
          "isWarning": false,
        },
        {
          "stepNumber": 3,
          "title": "Long-term Management",
          "description":
              "Plant resistant varieties next season. Practice 3-year crop rotation.",
          "iconName": "eco",
          "color": Colors.green,
          "isWarning": false,
        },
      ],
    },
    "Default": {
      "explanation":
          "The AI has detected disease symptoms. Follow the recommended treatment steps to manage the condition effectively.",
      "treatmentSteps": [
        {
          "stepNumber": 1,
          "title": "Immediate Action",
          "description": "Remove affected plant parts and isolate the plant.",
          "iconName": "warning",
          "color": Colors.red,
          "isWarning": true,
        },
        {
          "stepNumber": 2,
          "title": "Treatment",
          "description": "Apply appropriate fungicide or pesticide as recommended.",
          "iconName": "shield",
          "color": Colors.orange,
          "isWarning": false,
        },
        {
          "stepNumber": 3,
          "title": "Prevention",
          "description": "Maintain proper spacing and ventilation for plants.",
          "iconName": "eco",
          "color": Colors.green,
          "isWarning": false,
        },
      ],
    },
  };

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args != null && args is Map<String, dynamic>) {
      _recordData = args;
      _isAlreadySaved = args['isAlreadySaved'] ?? false;  // ✅ READ FLAG
      _buildAnalysisData();
    }
  }

  void _buildAnalysisData() {
    if (_recordData == null) return;
    
    // Parse crop type and disease name from AI response
    final fullDiseaseName = _recordData!['diseaseName'] ?? 'Unknown';
    final plantName = _recordData!['plantName'] ?? 'Unknown';
    final scientificName = _recordData!['scientificName'] ?? fullDiseaseName;
    final confidence = (_recordData!['confidence'] ?? 0).toDouble();
    final severity = _recordData!['severity'] ?? 'Unknown';
    String cropType = plantName;
    String diseaseName = fullDiseaseName;
    
    // Parse "Apple___Cedar_apple_rust" format
    if (fullDiseaseName.contains('___')) {
      final parts = fullDiseaseName.split('___');
      cropType = parts[0].replaceAll('_', ' ');
      diseaseName = parts.length > 1 ? parts[1].replaceAll('_', ' ') : fullDiseaseName;
    } else if (fullDiseaseName.contains('_')) {
      final parts = fullDiseaseName.split('_');
      cropType = parts[0];
      diseaseName = parts.sublist(1).join(' ');
    }
    
    // Determine severity based on confidence and disease name
    // final confidence = (_recordData!['confidence'] ?? 0).toDouble();
    // String severity = 'Medium';
    
    // if (diseaseName.toLowerCase().contains('healthy')) {
    //   severity = 'Low';
    // } else if (confidence >= 85) {
    //   if (diseaseName.toLowerCase().contains('blight') ||
    //       diseaseName.toLowerCase().contains('rot') ||
    //       diseaseName.toLowerCase().contains('wilt')) {
    //     severity = 'High';
    //   } else {
    //     severity = 'Medium';
    //   }
    // } else if (confidence >= 70) {
    //   severity = 'Medium';
    // } else {
    //   severity = 'High';
    // }
    
    final key = "${cropType}_$diseaseName";
    final diseaseData = _diseaseDatabase[key] ?? _diseaseDatabase['Default']!;

    setState(() {
      _analysisData = {
        "originalImage": _recordData!['imageUrl'] ??
            "https://images.unsplash.com/photo-1675406265301-35ca608ad2be",
        "originalSemanticLabel": _recordData!['semanticLabel'] ??
            "Crop plant showing disease symptoms",
        "heatmapImage": _recordData!['imageUrl'] ??
            "https://images.unsplash.com/photo-1675406265301-35ca608ad2be",
        "heatmapSemanticLabel":
            "AI analysis heatmap showing disease detection zones",
        "diseaseName": diseaseName,
        "cropType": cropType,
        "plantName": plantName,  // ✅ Add plant name
      "scientificName": scientificName,  // ✅ Add scientific name
        "confidence": confidence,
        "severity": severity,  
        "explanation": diseaseData['explanation'],
        "treatmentSteps": diseaseData['treatmentSteps'],
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_analysisData == null) {
      return Scaffold(
        appBar: AppBar(
          title: Text('Analysis Results'),
          backgroundColor: AppTheme.lightTheme.primaryColor,
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: Colors.grey),
              SizedBox(height: 16),
              Text('No analysis data available'),
              SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: Text('Go Back'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Color(0xFFF5F5F5),
      appBar: _buildAppBar(),
      body: _buildBody(),
      bottomNavigationBar: _buildBottomActions(),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      title: Text(
        'Analysis Results',
        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
      ),
      backgroundColor: AppTheme.lightTheme.primaryColor,
      foregroundColor: Colors.white,
      elevation: 2,
      leading: IconButton(
        onPressed: () => Navigator.pop(context),
        icon: Icon(Icons.arrow_back, color: Colors.white),
      ),
      actions: [
        IconButton(
          onPressed: _shareResults,
          icon: Icon(Icons.share, color: Colors.white),
        ),
        SizedBox(width: 8),
      ],
    );
  }

  Widget _buildBody() {
    return SingleChildScrollView(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!_isOnline) _buildOfflineBanner(),

          // Smart image loading - handles BOTH camera and saved record scenarios
          ImageViewerWidget(
            originalImageUrl: _recordData?['imageUrl'], 
            heatmapImageUrl: null,
            onRetake: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, AppRoutes.cameraInterface); 
            },
          ),
          
          SizedBox(height: 24),
          
          DiagnosisCardWidget(
            diseaseName: _analysisData!["diseaseName"] as String,
            confidence: _analysisData!["confidence"] as double,
            severity: _analysisData!["severity"] as String,
            explanation: _analysisData!["explanation"] as String,
            plantName: _analysisData!["plantName"] as String?,   // ✅ Add this
            scientificName: _analysisData!["scientificName"] as String?,  // ✅ Add this
          ),
          
          SizedBox(height: 24),
          
          TreatmentPlanWidget(
            treatmentSteps: (_analysisData!["treatmentSteps"] as List)
                .cast<Map<String, dynamic>>(),
          ),
          
          SizedBox(height: 24),
          
          MultimodalEnhancementWidget(
            onRecalculate: _handleRecalculate,
          ),
          
          SizedBox(height: 100),
        ],
      ),
    );
  }

  Widget _buildOfflineBanner() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12),
      margin: EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.orange.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Icon(Icons.wifi_off, size: 20, color: Colors.orange),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              'Offline Mode - Analysis based on cached models',
              style: TextStyle(
                color: Colors.orange,
                fontWeight: FontWeight.w500,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActions() {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // SizedBox(
            //   width: double.infinity,
            //   child: ElevatedButton(
            //     onPressed: _isLoading ? null : _saveToFieldRecords,
            //     style: ElevatedButton.styleFrom(
            //       backgroundColor: AppTheme.lightTheme.primaryColor,
            //       padding: EdgeInsets.symmetric(vertical: 16),
            //       shape: RoundedRectangleBorder(
            //         borderRadius: BorderRadius.circular(12),
            //       ),
            //     ),
            //     child: _isLoading
            //         ? SizedBox(
            //             height: 20,
            //             width: 20,
            //             child: CircularProgressIndicator(
            //               strokeWidth: 2,
            //               valueColor: AlwaysStoppedAnimation(Colors.white),
            //             ),
            //           )
            //         : Row(
            //             mainAxisAlignment: MainAxisAlignment.center,
            //             children: [
            //               Icon(Icons.save, size: 20, color: Colors.white),
            //               SizedBox(width: 8),
            //               Text(
            //                 'Save to Field Records',
            //                 style: TextStyle(
            //                   color: Colors.white,
            //                   fontWeight: FontWeight.w600,
            //                   fontSize: 16,
            //                 ),
            //               ),
            //             ],
            //           ),
            //   ),
            // ),

            // ✅ Only show save button if NOT already saved
if (!_isAlreadySaved) ...[
  const SizedBox(height: 16),
  SizedBox(
    width: double.infinity,
    child: ElevatedButton(
      onPressed: _isLoading ? null : _saveToFieldRecords,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.green.shade700,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        elevation: 2,
      ),
      child: _isLoading
          ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            )
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.save, size: 20),
                SizedBox(width: 8),
                Text(
                  'Save to Field Records',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
    ),
  ),
],
// ✅ Show "Already Saved" message if already saved
if (_isAlreadySaved) ...[
  const SizedBox(height: 16),
  Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
    decoration: BoxDecoration(
      color: Colors.green.shade50,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: Colors.green.shade200),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.check_circle, color: Colors.green.shade700, size: 20),
        SizedBox(width: 8),
        Text(
          'Already Saved to Field Records',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.green.shade700,
          ),
        ),
      ],
    ),
  ),
],


            SizedBox(height: 12),
            SizedBox(
  width: double.infinity,
  child: OutlinedButton(
    onPressed: _shareResults,
    style: OutlinedButton.styleFrom(
      padding: EdgeInsets.symmetric(vertical: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      side: BorderSide(
        color: AppTheme.lightTheme.primaryColor,
      ),
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.share,
          size: 18,
          color: AppTheme.lightTheme.primaryColor,
        ),
        SizedBox(width: 6),
        Text(
          'Share Results',
          style: TextStyle(
            color: AppTheme.lightTheme.primaryColor,
            fontWeight: FontWeight.w500,
            fontSize: 13,
          ),
        ),
      ],
    ),
  ),
),
          ],
        ),
      ),
    );
  }

  void _handleRecalculate(Map<String, dynamic> environmentalData) {
    setState(() => _isLoading = true);
    
    Future.delayed(Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _isLoading = false);
        HapticFeedback.lightImpact();
        Fluttertoast.showToast(
          msg: "Analysis updated with environmental data",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: AppTheme.lightTheme.primaryColor,
          textColor: Colors.white,
        );
      }
    });
  }

  Future<void> _saveToFieldRecords() async {
  setState(() => _isLoading = true);
  
  try {
    final firestoreService = FirestoreService();
    final imageService = ImageService();
    
    // ✅ Convert blob/temporary URL to base64 for permanent storage
    String? persistentImageUrl;
    final originalImageUrl = _recordData!['imageUrl'] as String;
    
    print('📷 Original image URL type: ${originalImageUrl.substring(0, 20)}...');
    
    if (originalImageUrl.startsWith('blob:')) {
      // Blob URL - convert to base64
      print('🔄 Converting blob image to base64...');
      persistentImageUrl = await imageService.blobToBase64(originalImageUrl);
      
      if (persistentImageUrl == null) {
        throw Exception('Failed to convert image to base64');
      }
      print('✅ Image converted to base64');
    } else if (originalImageUrl.startsWith('data:image')) {
      // Already base64
      persistentImageUrl = originalImageUrl;
      print('✅ Image already in base64 format');
    } else if (originalImageUrl.startsWith('http')) {
      // Network URL - convert to base64 for offline access
      print('🔄 Downloading network image...');
      persistentImageUrl = await imageService.networkToBase64(originalImageUrl);
      
      if (persistentImageUrl == null) {
        throw Exception('Failed to download image');
      }
      print('✅ Network image converted to base64');
    } else {
      // Unknown format - use as is
      persistentImageUrl = originalImageUrl;
      print('⚠️ Unknown image format, using as-is');
    }
    
    // Prepare treatment steps
    final treatmentSteps = (_analysisData!['treatmentSteps'] as List)
        .map((step) => {
              'stepNumber': step['stepNumber'],
              'title': step['title'],
              'description': step['description'],
              'iconName': step['iconName'],
              'colorValue': _colorToHex(step['color'] as Color),
              'isWarning': step['isWarning'],
            })
        .toList();
    
    // ✅ Save to Firestore with base64 image
    final docId = await firestoreService.saveFieldRecord(
      cropType: _analysisData!['cropType'] as String,
      diseaseName: _analysisData!['diseaseName'] as String,
      confidence: (_analysisData!['confidence'] as double),
      severity: _analysisData!['severity'] as String,
      imageUrl: persistentImageUrl!, // ✅ Base64 or permanent URL
      location: _recordData!['location'] ?? 'Unknown location',
      notes: _recordData!['notes'] ?? 'Analysis result',
      plantName: _analysisData!['plantName'] as String?,
      scientificName: _analysisData!['scientificName'] as String?,
      diseaseInfo: {
        'explanation': _analysisData!['explanation'],
        'treatmentSteps': treatmentSteps,
      },
    );
    
    if (docId != null) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isAlreadySaved = true; // Mark as saved
        });
        
        HapticFeedback.mediumImpact();
        Fluttertoast.showToast(
          msg: "✅ Analysis saved successfully!",
          toastLength: Toast.LENGTH_SHORT,
          gravity: ToastGravity.BOTTOM,
          backgroundColor: Colors.green,
          textColor: Colors.white,
          fontSize: 16.0,
        );
        
        print('✅ Record saved to Firestore with ID: $docId');
        await Future.delayed(const Duration(milliseconds: 500));
      }
    } else {
      throw Exception('Failed to save record - no document ID returned');
    }
  } catch (e) {
    print('❌ Save error: $e');
    if (mounted) {
      setState(() => _isLoading = false);
      Fluttertoast.showToast(
        msg: "Error: ${e.toString()}",
        toastLength: Toast.LENGTH_LONG,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
    }
  }
}


//   void _saveToFieldRecords() async {
//   setState(() => _isLoading = true);
  
//   try {
//     final firestoreService = FirestoreService();
//     final imageService = ImageService();  
    
//     // Convert blob URL to base64 for permanent storage
//     String? persistentImageUrl;
//     final originalImageUrl = _analysisData!['originalImage'] as String;

//     if (originalImageUrl.startsWith('blob:')) {
//       print('📤 Converting blob image to base64...');
//       persistentImageUrl = await imageService.blobToBase64(originalImageUrl);
//       if (persistentImageUrl == null) {
//         throw Exception('Failed to convert image to base64');
//       }
//       print('✅ Image converted to base64');
//     } else if (originalImageUrl.startsWith('data:image')) {
//       persistentImageUrl = originalImageUrl;
//     } else {
//       persistentImageUrl = originalImageUrl;
//     }
    
//     final treatmentSteps = (_analysisData!['treatmentSteps'] as List)
//         .map((step) => {
//               'stepNumber': step['stepNumber'],
//               'title': step['title'],
//               'description': step['description'],
//               'iconName': step['iconName'],
//               'colorValue': _colorToHex(step['color'] as Color),
//               'isWarning': step['isWarning'],
//             })
//         .toList();
    
//     final docId = await firestoreService.saveFieldRecord(
//       cropType: _analysisData!['cropType'] as String,
//       diseaseName: _analysisData!['diseaseName'] as String,
//       confidence: _analysisData!['confidence'] as double,
//       severity: _analysisData!['severity'] as String,
//       imageUrl: persistentImageUrl,  // Base64 string
//       location: _recordData!['location'] ?? 'Unknown location',
//       notes: _recordData!['notes'] ?? 'Analysis result',
//       plantName: _analysisData!['plantName'] as String?,          // ✅ ADD THIS
//       scientificName: _analysisData!['scientificName'] as String?, // ✅ ADD THIS
//       diseaseInfo: {
//         'explanation': _analysisData!['explanation'],
//         'treatmentSteps': treatmentSteps,
//       },
//     );

//     if (docId != null) {
//       if (mounted) {
//         setState(() => _isLoading = false);
        
//         HapticFeedback.mediumImpact();
        
//         Fluttertoast.showToast(
//           msg: "✅ Analysis saved successfully!",
//           toastLength: Toast.LENGTH_SHORT,
//           gravity: ToastGravity.BOTTOM,
//           backgroundColor: Colors.green,
//           textColor: Colors.white,
//           fontSize: 16.0,
//         );

//         await Future.delayed(Duration(milliseconds: 500));
//         Navigator.pushReplacementNamed(context, '/field-records-list-screen');
//       }
//     } else {
//       throw Exception('Failed to save record');
//     }
//   } catch (e) {
//     if (mounted) {
//       setState(() => _isLoading = false);
      
//       Fluttertoast.showToast(
//         msg: "❌ Error: ${e.toString()}",
//         toastLength: Toast.LENGTH_LONG,
//         gravity: ToastGravity.BOTTOM,
//         backgroundColor: Colors.red,
//         textColor: Colors.white,
//       );
//     }
//   }
// }

  // void _saveToFieldRecords() async {
  //   setState(() => _isLoading = true);
    
  //   try {
  //     final firestoreService = FirestoreService();
      
  //     final treatmentSteps = (_analysisData!['treatmentSteps'] as List)
  //         .map((step) => {
  //               'stepNumber': step['stepNumber'],
  //               'title': step['title'],
  //               'description': step['description'],
  //               'iconName': step['iconName'],
  //               'colorValue': _colorToHex(step['color'] as Color),
  //               'isWarning': step['isWarning'],
  //             })
  //         .toList();
      
  //     final docId = await firestoreService.saveFieldRecord(
  //       cropType: _analysisData!['cropType'] as String,
  //       diseaseName: _analysisData!['diseaseName'] as String,
  //       confidence: _analysisData!['confidence'] as double,
  //       severity: _analysisData!['severity'] as String,
  //       imageUrl: _analysisData!['originalImage'] as String,
  //       location: _recordData!['location'] ?? 'Unknown location',
  //       notes: _recordData!['notes'] ?? 'Analysis result',
  //       diseaseInfo: {
  //         'explanation': _analysisData!['explanation'],
  //         'treatmentSteps': treatmentSteps,
  //       },
  //     );

  //     if (docId != null) {
  //       if (mounted) {
  //         setState(() => _isLoading = false);
          
  //         HapticFeedback.mediumImpact();
          
  //         Fluttertoast.showToast(
  //           msg: "✅ Analysis saved successfully!",
  //           toastLength: Toast.LENGTH_SHORT,
  //           gravity: ToastGravity.BOTTOM,
  //           backgroundColor: Colors.green,
  //           textColor: Colors.white,
  //           fontSize: 16.0,
  //         );

  //         await Future.delayed(Duration(milliseconds: 500));
  //         Navigator.pushReplacementNamed(context, '/field-records-list-screen');
  //       }
  //     } else {
  //       throw Exception('Failed to save record');
  //     }
  //   } catch (e) {
  //     if (mounted) {
  //       setState(() => _isLoading = false);
        
  //       Fluttertoast.showToast(
  //         msg: "❌ Error: ${e.toString()}",
  //         toastLength: Toast.LENGTH_LONG,
  //         gravity: ToastGravity.BOTTOM,
  //         backgroundColor: Colors.red,
  //         textColor: Colors.white,
  //       );
  //     }
  //   }
  // }

  // String _colorToHex(Color color) {
  //   return '#${color.toARGB32().toRadixString(16).padLeft(8, '0').substring(2)}';
  // }

String _colorToHex(Color color) {
  return '#${color.toARGB32().toRadixString(16).padLeft(8, '0').substring(2)}';
}

  void _getSecondOpinion() {
    if (!_isOnline) {
      Fluttertoast.showToast(
        msg: "Second opinion requires internet connection",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.orange,
        textColor: Colors.white,
      );
      return;
    }

    Fluttertoast.showToast(
      msg: "Requesting second opinion from cloud AI...",
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: AppTheme.lightTheme.primaryColor,
      textColor: Colors.white,
    );
  }

  void _shareResults() async {
    HapticFeedback.selectionClick();
    
    try {
      final shareText = '''
🌱 Disease Analysis Report

Crop: ${_analysisData!['cropType']}
Disease: ${_analysisData!['diseaseName']}
Confidence: ${(_analysisData!['confidence']).toStringAsFixed(1)}%
Severity: ${_analysisData!['severity']}

${_analysisData!['explanation']}

Generated by AgriTech AI
''';

      await Share.share(
        shareText,
        subject: 'Disease Analysis - ${_analysisData!['cropType']}',
      );
    } catch (e) {
      Fluttertoast.showToast(
        msg: "Opening share options...",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: AppTheme.lightTheme.primaryColor,
        textColor: Colors.white,
      );
    }
  }
}

















// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:share_plus/share_plus.dart';
// import '../../core/app_export.dart';
// import './widgets/diagnosis_card_widget.dart';
// import './widgets/image_viewer_widget.dart';
// import './widgets/multimodal_enhancement_widget.dart';
// import './widgets/treatment_plan_widget.dart';

// class DiseaseAnalysisResultsScreen extends StatefulWidget {
//   const DiseaseAnalysisResultsScreen({Key? key}) : super(key: key);

//   @override
//   State<DiseaseAnalysisResultsScreen> createState() =>
//       _DiseaseAnalysisResultsScreenState();
// }

// class _DiseaseAnalysisResultsScreenState
//     extends State<DiseaseAnalysisResultsScreen> {
//   bool _isLoading = false;
//   bool _isOnline = true;
//   Map<String, dynamic>? _recordData;
//   Map<String, dynamic>? _analysisData;

//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();
//     // Get the record data passed from the previous screen
//     final args = ModalRoute.of(context)?.settings.arguments;
//     if (args != null && args is Map<String, dynamic>) {
//       _recordData = args;
//       _buildAnalysisData();
//     }
//   }

//   void _buildAnalysisData() {
//     if (_recordData == null) return;

//     setState(() {
//       _analysisData = {
//         "originalImage": _recordData!['imageUrl'] ??
//             "https://images.unsplash.com/photo-1675406265301-35ca608ad2be",
//         "originalSemanticLabel": _recordData!['semanticLabel'] ??
//             "Crop plant showing disease symptoms",
//         "heatmapImage": _recordData!['imageUrl'] ??
//             "https://images.unsplash.com/photo-1675406265301-35ca608ad2be",
//         "heatmapSemanticLabel":
//             "AI analysis heatmap showing disease detection zones on ${_recordData!['cropType']} leaves",
//         "diseaseName": _recordData!['diseaseName'] ?? "Unknown Disease",
//         "confidence": (_recordData!['confidence'] ?? 0).toDouble(),
//         "severity": _recordData!['severity'] ?? "Unknown",
//         // USE REAL AI DATA FROM BACKEND - diseaseInfo contains the real information
//         "diseaseInfo": _recordData!['diseaseInfo'] ?? {
//           'name': _recordData!['diseaseName'] ?? "Unknown Disease",
//           'description': 'No description available.',
//           'treatment': 'No treatment information available.',
//           'prevention': 'No prevention information available.',
//         },
//       };
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     // Handle case when no data is passed
//     if (_analysisData == null) {
//       return Scaffold(
//         appBar: AppBar(
//           title: Text('Analysis Results'),
//           backgroundColor: AppTheme.lightTheme.primaryColor,
//         ),
//         body: Center(
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Icon(Icons.error_outline, size: 64, color: Colors.grey),
//               SizedBox(height: 16),
//               Text(
//                 'No analysis data available',
//                 style: TextStyle(fontSize: 16, color: Colors.grey[600]),
//               ),
//               SizedBox(height: 24),
//               ElevatedButton(
//                 onPressed: () => Navigator.pop(context),
//                 child: Text('Go Back'),
//               ),
//             ],
//           ),
//         ),
//       );
//     }

//     return Scaffold(
//       backgroundColor: Color(0xFFF5F5F5),
//       appBar: _buildAppBar(),
//       body: _buildBody(),
//       bottomNavigationBar: _buildBottomActions(),
//     );
//   }

//   PreferredSizeWidget _buildAppBar() {
//     return AppBar(
//       title: Text(
//         'Analysis Results',
//         style: TextStyle(
//           fontWeight: FontWeight.bold,
//           color: Colors.white,
//         ),
//       ),
//       backgroundColor: AppTheme.lightTheme.primaryColor,
//       foregroundColor: Colors.white,
//       elevation: 2,
//       leading: IconButton(
//         onPressed: () => Navigator.pop(context),
//         icon: Icon(Icons.arrow_back, color: Colors.white),
//       ),
//       actions: [
//         IconButton(
//           onPressed: _shareResults,
//           icon: Icon(Icons.share, color: Colors.white),
//         ),
//         SizedBox(width: 8),
//       ],
//     );
//   }

//   Widget _buildBody() {
//     return SingleChildScrollView(
//       padding: const EdgeInsets.all(16),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // Connectivity status banner
//           if (!_isOnline) _buildOfflineBanner(),

//           // Image viewer with original and heatmap
//           ImageViewerWidget(
//             originalImageUrl: _analysisData!["originalImage"] as String,
//             heatmapImageUrl: _analysisData!["heatmapImage"] as String,
//             originalSemanticLabel:
//                 _analysisData!["originalSemanticLabel"] as String,
//             heatmapSemanticLabel:
//                 _analysisData!["heatmapSemanticLabel"] as String,
//           ),
//           const SizedBox(height: 24),

//           // Diagnosis card - SHOWS REAL AI DATA
//           DiagnosisCardWidget(
//             diseaseInfo: _analysisData!["diseaseInfo"] as Map<String, dynamic>,
//             diseaseName: _analysisData!["diseaseName"] as String,
//           ),
//           const SizedBox(height: 24),

//           // Treatment plan - SHOWS REAL AI DATA
//           TreatmentPlanWidget(
//             diseaseInfo: _analysisData!["diseaseInfo"] as Map<String, dynamic>,
//             diseaseName: _analysisData!["diseaseName"] as String,
//           ),
//           const SizedBox(height: 24),

//           // Multimodal enhancement
//           MultimodalEnhancementWidget(
//             onRecalculate: _handleRecalculate,
//           ),
//           const SizedBox(height: 100), // Space for bottom actions
//         ],
//       ),
//     );
//   }

//   Widget _buildOfflineBanner() {
//     return Container(
//       width: double.infinity,
//       padding: EdgeInsets.all(12),
//       margin: EdgeInsets.only(bottom: 16),
//       decoration: BoxDecoration(
//         color: Colors.orange.withValues(alpha: 0.1),
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
//       ),
//       child: Row(
//         children: [
//           Icon(Icons.wifi_off, size: 20, color: Colors.orange),
//           SizedBox(width: 8),
//           Expanded(
//             child: Text(
//               'Offline Mode - Analysis based on cached models',
//               style: TextStyle(
//                 color: Colors.orange.shade700,
//                 fontWeight: FontWeight.w500,
//                 fontSize: 13,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildBottomActions() {
//     return Container(
//       padding: EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withValues(alpha: 0.1),
//             blurRadius: 8,
//             offset: Offset(0, -2),
//           ),
//         ],
//       ),
//       child: SafeArea(
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             // Primary action - Save to Field Records
//             SizedBox(
//               width: double.infinity,
//               child: ElevatedButton(
//                 onPressed: _isLoading ? null : _saveToFieldRecords,
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: AppTheme.lightTheme.primaryColor,
//                   padding: EdgeInsets.symmetric(vertical: 16),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                 ),
//                 child: _isLoading
//                     ? SizedBox(
//                         height: 20,
//                         width: 20,
//                         child: CircularProgressIndicator(
//                           strokeWidth: 2,
//                           valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
//                         ),
//                       )
//                     : Row(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Icon(Icons.save, size: 20, color: Colors.white),
//                           SizedBox(width: 8),
//                           Text(
//                             'Save to Field Records',
//                             style: TextStyle(
//                               color: Colors.white,
//                               fontWeight: FontWeight.w600,
//                               fontSize: 16,
//                             ),
//                           ),
//                         ],
//                       ),
//               ),
//             ),
//             SizedBox(height: 12),

//             // Secondary actions
//             Row(
//               children: [
//                 Expanded(
//                   child: OutlinedButton(
//                     onPressed: _isOnline ? _getSecondOpinion : null,
//                     style: OutlinedButton.styleFrom(
//                       padding: EdgeInsets.symmetric(vertical: 12),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       side: BorderSide(
//                         color: _isOnline
//                             ? AppTheme.lightTheme.primaryColor
//                             : Colors.grey,
//                       ),
//                     ),
//                     child: Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Icon(
//                           Icons.psychology,
//                           size: 18,
//                           color: _isOnline
//                               ? AppTheme.lightTheme.primaryColor
//                               : Colors.grey,
//                         ),
//                         SizedBox(width: 6),
//                         Text(
//                           'Second Opinion',
//                           style: TextStyle(
//                             color: _isOnline
//                                 ? AppTheme.lightTheme.primaryColor
//                                 : Colors.grey,
//                             fontWeight: FontWeight.w500,
//                             fontSize: 13,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//                 SizedBox(width: 12),
//                 Expanded(
//                   child: OutlinedButton(
//                     onPressed: _shareResults,
//                     style: OutlinedButton.styleFrom(
//                       padding: EdgeInsets.symmetric(vertical: 12),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       side: BorderSide(
//                         color: AppTheme.lightTheme.primaryColor,
//                       ),
//                     ),
//                     child: Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Icon(
//                           Icons.share,
//                           size: 18,
//                           color: AppTheme.lightTheme.primaryColor,
//                         ),
//                         SizedBox(width: 6),
//                         Text(
//                           'Share Results',
//                           style: TextStyle(
//                             color: AppTheme.lightTheme.primaryColor,
//                             fontWeight: FontWeight.w500,
//                             fontSize: 13,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   void _handleRecalculate(Map<String, dynamic> environmentalData) {
//     setState(() {
//       _isLoading = true;
//     });

//     Future.delayed(Duration(seconds: 2), () {
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//         });
//         HapticFeedback.lightImpact();
//         Fluttertoast.showToast(
//           msg: "Analysis updated with environmental data",
//           toastLength: Toast.LENGTH_SHORT,
//           gravity: ToastGravity.BOTTOM,
//           backgroundColor: AppTheme.lightTheme.primaryColor,
//           textColor: Colors.white,
//         );
//       }
//     });
//   }

//   void _saveToFieldRecords() {
//     setState(() {
//       _isLoading = true;
//     });

//     Future.delayed(Duration(seconds: 1), () {
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//         });
//         HapticFeedback.mediumImpact();
//         Fluttertoast.showToast(
//           msg: "Analysis saved to field records",
//           toastLength: Toast.LENGTH_SHORT,
//           gravity: ToastGravity.BOTTOM,
//           backgroundColor: AppTheme.lightTheme.primaryColor,
//           textColor: Colors.white,
//         );
//         Navigator.pushReplacementNamed(context, '/field-records-list-screen');
//       }
//     });
//   }

//   void _getSecondOpinion() {
//     if (!_isOnline) {
//       Fluttertoast.showToast(
//         msg: "Second opinion requires internet connection",
//         toastLength: Toast.LENGTH_SHORT,
//         gravity: ToastGravity.BOTTOM,
//         backgroundColor: Colors.orange,
//         textColor: Colors.white,
//       );
//       return;
//     }

//     Fluttertoast.showToast(
//       msg: "Requesting second opinion from cloud AI...",
//       toastLength: Toast.LENGTH_SHORT,
//       gravity: ToastGravity.BOTTOM,
//       backgroundColor: AppTheme.lightTheme.primaryColor,
//       textColor: Colors.white,
//     );
//   }

//   void _shareResults() async {
//     HapticFeedback.selectionClick();
//     try {
//       final diseaseInfo = _analysisData!['diseaseInfo'] as Map<String, dynamic>;
//       final shareText = '''
// 🌱 Disease Analysis Report

// Crop: ${_recordData!['cropType']}
// Disease: ${diseaseInfo['name']}
// Confidence: ${(_analysisData!['confidence'] * 100).toStringAsFixed(1)}%

// 📋 Description:
// ${diseaseInfo['description']}

// 💊 Treatment:
// ${diseaseInfo['treatment']}

// 🛡️ Prevention:
// ${diseaseInfo['prevention']}

// Generated by AgriTech AI
// ''';

//       await Share.share(
//         shareText,
//         subject: 'Disease Analysis - ${_recordData!['cropType']}',
//       );
//     } catch (e) {
//       Fluttertoast.showToast(
//         msg: "Opening share options...",
//         toastLength: Toast.LENGTH_SHORT,
//         gravity: ToastGravity.BOTTOM,
//         backgroundColor: AppTheme.lightTheme.primaryColor,
//         textColor: Colors.white,
//       );
//     }
//   }
// }























// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:share_plus/share_plus.dart';

// import '../../core/app_export.dart';
// import './widgets/diagnosis_card_widget.dart';
// import './widgets/image_viewer_widget.dart';
// import './widgets/multimodal_enhancement_widget.dart';
// import './widgets/treatment_plan_widget.dart';
// import '../../services/firestore_service.dart'; // ADD THIS IMPORT

// class DiseaseAnalysisResultsScreen extends StatefulWidget {
//   const DiseaseAnalysisResultsScreen({Key? key}) : super(key: key);

//   @override
//   State<DiseaseAnalysisResultsScreen> createState() =>
//       _DiseaseAnalysisResultsScreenState();
// }

// class _DiseaseAnalysisResultsScreenState
//     extends State<DiseaseAnalysisResultsScreen> {
//   bool _isLoading = false;
//   bool _isOnline = true;
//   Map<String, dynamic>? _recordData;
//   Map<String, dynamic>? _analysisData;

//   // Disease-specific analysis data mapped to each crop/disease combination
//   final Map<String, Map<String, dynamic>> _diseaseDatabase = {
//     "Tomato_Late Blight": {
//       "explanation":
//           "Late Blight is caused by the fungus-like organism Phytophthora infestans. The AI detected characteristic dark brown to black lesions on leaves with white fuzzy growth on undersides. This disease spreads rapidly in cool, wet conditions and can devastate entire crops within days.",
//       "treatmentSteps": [
//         {
//           "stepNumber": 1,
//           "title": "Immediate Action",
//           "description":
//               "Remove and destroy all infected plant parts immediately. Do not compost them. Apply copper-based fungicide spray within 24 hours. Increase spacing between plants for better air circulation.",
//           "iconName": "warning",
//           "color": Colors.red,
//           "isWarning": true,
//         },
//         {
//           "stepNumber": 2,
//           "title": "Preventive Measures",
//           "description":
//               "Apply Bordeaux mixture or copper hydroxide every 5-7 days. Water plants early in the morning to allow foliage to dry. Mulch around plants to prevent soil splash. Remove volunteer tomato plants.",
//           "iconName": "shield",
//           "color": Colors.orange,
//           "isWarning": false,
//         },
//         {
//           "stepNumber": 3,
//           "title": "Long-term Management",
//           "description":
//               "Plant resistant varieties next season. Practice 3-year crop rotation. Ensure proper drainage and avoid overhead irrigation. Monitor weather forecasts and apply preventive sprays before humid periods.",
//           "iconName": "eco",
//           "color": Colors.green,
//           "isWarning": false,
//         },
//       ],
//     },
//     "Wheat_Rust Disease": {
//       "explanation":
//           "Wheat Rust is caused by Puccinia fungi. The AI identified orange-brown pustules on leaf surfaces, which release rust-colored spores. This airborne disease thrives in moderate temperatures with morning dew and can significantly reduce grain yield and quality.",
//       "treatmentSteps": [
//         {
//           "stepNumber": 1,
//           "title": "Fungicide Application",
//           "description":
//               "Apply systemic fungicides containing propiconazole or tebuconazole. Spray when 5-10% of leaf area shows infection. Repeat application after 14-21 days if conditions remain favorable for disease.",
//           "iconName": "science",
//           "color": Colors.blue,
//           "isWarning": false,
//         },
//         {
//           "stepNumber": 2,
//           "title": "Cultural Practices",
//           "description":
//               "Remove volunteer wheat plants that serve as disease hosts. Avoid excessive nitrogen fertilization. Ensure adequate spacing for air circulation. Scout fields regularly for early detection.",
//           "iconName": "agriculture",
//           "color": Colors.green,
//           "isWarning": false,
//         },
//         {
//           "stepNumber": 3,
//           "title": "Future Prevention",
//           "description":
//               "Plant resistant wheat varieties. Time planting to avoid peak rust season. Implement crop rotation with non-host crops. Monitor regional rust reports and apply preventive treatments when necessary.",
//           "iconName": "calendar_today",
//           "color": Colors.purple,
//           "isWarning": false,
//         },
//       ],
//     },
//     "Rice_Bacterial Leaf Blight": {
//       "explanation":
//           "Bacterial Leaf Blight is caused by Xanthomonas oryzae. The AI detected yellowing leaf edges progressing to entire leaves with characteristic water-soaked lesions. This bacterial disease spreads through water, wind, and contaminated tools, especially during monsoon seasons.",
//       "treatmentSteps": [
//         {
//           "stepNumber": 1,
//           "title": "Immediate Control",
//           "description":
//               "Apply copper-based bactericides like copper oxychloride. Remove infected leaves and burn them. Drain excess water from fields. Avoid flooding during disease outbreak.",
//           "iconName": "water_drop",
//           "color": Colors.blue,
//           "isWarning": false,
//         },
//         {
//           "stepNumber": 2,
//           "title": "Field Management",
//           "description":
//               "Maintain balanced fertilization - avoid excessive nitrogen. Apply potassium and zinc to strengthen plant immunity. Use disease-free seeds. Practice shallow water management.",
//           "iconName": "grass",
//           "color": Colors.green,
//           "isWarning": false,
//         },
//         {
//           "stepNumber": 3,
//           "title": "Preventive Strategies",
//           "description":
//               "Plant resistant varieties like CR1009, Improved Pusa Basmati. Space plants adequately for air circulation. Clean and disinfect tools between fields. Rotate with non-host crops like legumes.",
//           "iconName": "settings",
//           "color": Colors.orange,
//           "isWarning": false,
//         },
//       ],
//     },
//     "Corn_Northern Corn Leaf Blight": {
//       "explanation":
//           "Northern Corn Leaf Blight is caused by the fungus Exserohilum turcicum. The AI identified elongated gray-green lesions on leaves that can merge to blight entire leaves. The disease reduces photosynthetic area and can cause significant yield losses in susceptible hybrids.",
//       "treatmentSteps": [
//         {
//           "stepNumber": 1,
//           "title": "Fungicide Treatment",
//           "description":
//               "Apply foliar fungicides when disease first appears on lower leaves. Use azoxystrobin or pyraclostrobin-based products. Spray before tasseling for maximum protection. Repeat if disease progresses.",
//           "iconName": "spray",
//           "color": Colors.blue,
//           "isWarning": false,
//         },
//         {
//           "stepNumber": 2,
//           "title": "Cultural Control",
//           "description":
//               "Till under crop debris after harvest to reduce inoculum. Practice 2-3 year crop rotation with non-host crops. Plant at recommended densities to promote air flow. Remove volunteer corn plants.",
//           "iconName": "eco",
//           "color": Colors.green,
//           "isWarning": false,
//         },
//         {
//           "stepNumber": 3,
//           "title": "Resistance Management",
//           "description":
//               "Select corn hybrids with resistance genes (Ht1, Ht2, Ht3). Consider planting time to avoid peak disease periods. Monitor fields regularly during humid weather. Apply balanced nutrition to maintain plant vigor.",
//           "iconName": "shield",
//           "color": Colors.purple,
//           "isWarning": false,
//         },
//       ],
//     },
//     "Potato_Early Blight": {
//       "explanation":
//           "Early Blight is caused by Alternaria solani fungus. The AI detected circular brown spots with distinctive concentric rings on leaves - the classic 'target spot' pattern. This disease affects older leaves first and thrives in warm, humid conditions with alternating wet and dry periods.",
//       "treatmentSteps": [
//         {
//           "stepNumber": 1,
//           "title": "Immediate Treatment",
//           "description":
//               "Remove and destroy infected leaves promptly. Apply chlorothalonil or mancozeb fungicide every 7-10 days. Begin treatment when first symptoms appear. Ensure thorough coverage of all foliage.",
//           "iconName": "healing",
//           "color": Colors.red,
//           "isWarning": true,
//         },
//         {
//           "stepNumber": 2,
//           "title": "Cultural Management",
//           "description":
//               "Mulch around plants with straw to prevent soil splash. Water at soil level using drip irrigation. Maintain adequate plant spacing. Apply balanced fertilizer to promote healthy growth and disease resistance.",
//           "iconName": "nature",
//           "color": Colors.green,
//           "isWarning": false,
//         },
//         {
//           "stepNumber": 3,
//           "title": "Prevention Strategy",
//           "description":
//               "Plant certified disease-free seed potatoes. Practice 3-4 year crop rotation. Choose resistant varieties. Remove volunteer potato plants and nightshade weeds. Monitor weather and apply preventive fungicides before disease periods.",
//           "iconName": "verified",
//           "color": Colors.blue,
//           "isWarning": false,
//         },
//       ],
//     },
//   };

//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();
//     // Get the record data passed from the previous screen
//     final args = ModalRoute.of(context)?.settings.arguments;
//     if (args != null && args is Map<String, dynamic>) {
//       _recordData = args;
//       _buildAnalysisData();
//     }
//   }

//   void _buildAnalysisData() {
//     if (_recordData == null) return;

//     final cropType = _recordData!['cropType'] ?? 'Unknown';
//     final diseaseName = _recordData!['diseaseName'] ?? 'Unknown';
//     final key = "${cropType}_$diseaseName";

//     // Get disease-specific data or use defaults
//     final diseaseData = _diseaseDatabase[key] ?? _diseaseDatabase.values.first;

//     setState(() {
//       _analysisData = {
//         "originalImage": _recordData!['imageUrl'] ??
//             "https://images.unsplash.com/photo-1675406265301-35ca608ad2be",
//         "originalSemanticLabel": _recordData!['semanticLabel'] ??
//             "Crop plant showing disease symptoms",
//         "heatmapImage": _recordData!['imageUrl'] ??
//             "https://images.unsplash.com/photo-1675406265301-35ca608ad2be",
//         "heatmapSemanticLabel":
//             "AI analysis heatmap showing disease detection zones on ${_recordData!['cropType']} leaves",
//         "diseaseName": _recordData!['diseaseName'] ?? "Unknown Disease",
//         "confidence": (_recordData!['confidence'] ?? 0).toDouble(),
//         "severity": _recordData!['severity'] ?? "Unknown",
//         "explanation": diseaseData['explanation'],
//         "treatmentSteps": diseaseData['treatmentSteps'],
//       };
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     // Handle case when no data is passed
//     if (_analysisData == null) {
//       return Scaffold(
//         appBar: AppBar(
//           title: Text('Analysis Results'),
//           backgroundColor: AppTheme.lightTheme.primaryColor,
//         ),
//         body: Center(
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               Icon(Icons.error_outline, size: 64, color: Colors.grey),
//               SizedBox(height: 16),
//               Text(
//                 'No analysis data available',
//                 style: TextStyle(fontSize: 16, color: Colors.grey[600]),
//               ),
//               SizedBox(height: 24),
//               ElevatedButton(
//                 onPressed: () => Navigator.pop(context),
//                 child: Text('Go Back'),
//               ),
//             ],
//           ),
//         ),
//       );
//     }

//     return Scaffold(
//       backgroundColor: Color(0xFFF5F5F5),
//       appBar: _buildAppBar(),
//       body: _buildBody(),
//       bottomNavigationBar: _buildBottomActions(),
//     );
//   }

//   PreferredSizeWidget _buildAppBar() {
//     return AppBar(
//       title: Text(
//         'Analysis Results',
//         style: TextStyle(
//           fontWeight: FontWeight.bold,
//           color: Colors.white,
//         ),
//       ),
//       backgroundColor: AppTheme.lightTheme.primaryColor,
//       foregroundColor: Colors.white,
//       elevation: 2,
//       leading: IconButton(
//         onPressed: () => Navigator.pop(context),
//         icon: Icon(Icons.arrow_back, color: Colors.white),
//       ),
//       actions: [
//         IconButton(
//           onPressed: _shareResults,
//           icon: Icon(Icons.share, color: Colors.white),
//         ),
//         SizedBox(width: 8),
//       ],
//     );
//   }

//   // Widget _buildBody() {
//   //     return SingleChildScrollView(
//   //       padding: const EdgeInsets.all(16),
//   //       child: Column(
//   //         crossAxisAlignment: CrossAxisAlignment.start,
//   //         children: [
//   //           // Connectivity status banner
//   //           if (!_isOnline) _buildOfflineBanner(),

//   //           // Image viewer with original and heatmap
//   //           ImageViewerWidget(
//   //             originalImageUrl: _analysisData!["originalImage"] as String,
//   //             heatmapImageUrl: _analysisData!["heatmapImage"] as String,
//   //             originalSemanticLabel:
//   //                 _analysisData!["originalSemanticLabel"] as String,
//   //             heatmapSemanticLabel:
//   //                 _analysisData!["heatmapSemanticLabel"] as String,
//   //           ), // ImageViewerWidget
//   //           const SizedBox(height: 24),

//   //           // Diagnosis card - FIXED
//   //           DiagnosisCardWidget(
//   //             diseaseInfo: {
//   //               'name': _analysisData!["diseaseName"] as String,
//   //               'description': _analysisData!["explanation"] as String,
//   //             },
//   //             diseaseName: _analysisData!["diseaseName"] as String,
//   //           ), // DiagnosisCardWidget
//   //           const SizedBox(height: 24),

//   //           // Treatment plan - FIXED
//   //           TreatmentPlanWidget(
//   //             diseaseInfo: {
//   //               'treatment': _analysisData!["treatmentSteps"] != null 
//   //                   ? (_analysisData!["treatmentSteps"] as List).map((step) => 
//   //                       '${step['title']}: ${step['description']}').join('\n\n')
//   //                   : 'No treatment information available.',
//   //               'prevention': 'Monitor regularly and maintain good plant hygiene. Remove infected plant parts. Ensure proper spacing and air circulation.',
//   //             },
//   //             diseaseName: _analysisData!["diseaseName"] as String,
//   //           ), // TreatmentPlanWidget
//   //           const SizedBox(height: 24),

//   //           // Multimodal enhancement
//   //           MultimodalEnhancementWidget(
//   //             onRecalculate: _handleRecalculate,
//   //           ), // MultimodalEnhancementWidget
//   //           const SizedBox(height: 100), // Space for bottom actions
//   //         ],
//   //       ),
//   //     );
//   //   }


//   Widget _buildBody() {
//     return SingleChildScrollView(
//       padding: EdgeInsets.all(16),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // Connectivity status banner
//           if (!_isOnline) _buildOfflineBanner(),

//           // Image viewer with original and heatmap
//           ImageViewerWidget(
//             originalImageUrl: _analysisData!["originalImage"] as String,
//             heatmapImageUrl: _analysisData!["heatmapImage"] as String,
//             originalSemanticLabel:
//                 _analysisData!["originalSemanticLabel"] as String,
//             heatmapSemanticLabel:
//                 _analysisData!["heatmapSemanticLabel"] as String,
//           ),
//           SizedBox(height: 24),

//           // Diagnosis card
//           DiagnosisCardWidget(
//             diseaseName: _analysisData!["diseaseName"] as String,
//             confidence: _analysisData!["confidence"] as double,
//             severity: _analysisData!["severity"] as String,
//             explanation: _analysisData!["explanation"] as String,
//           ),
//           SizedBox(height: 24),

//           // Treatment plan
//           TreatmentPlanWidget(
//             treatmentSteps: (_analysisData!["treatmentSteps"] as List)
//                 .cast<Map<String, dynamic>>(),
//           ),
//           SizedBox(height: 24),

//           // Multimodal enhancement
//           MultimodalEnhancementWidget(
//             onRecalculate: _handleRecalculate,
//           ),
//           SizedBox(height: 100), // Space for bottom actions
//         ],
//       ),
//     );
//   }

//   Widget _buildOfflineBanner() {
//     return Container(
//       width: double.infinity,
//       padding: EdgeInsets.all(12),
//       margin: EdgeInsets.only(bottom: 16),
//       decoration: BoxDecoration(
//         color: Colors.orange.withValues(alpha: 0.1),
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
//       ),
//       child: Row(
//         children: [
//           Icon(Icons.wifi_off, size: 20, color: Colors.orange),
//           SizedBox(width: 8),
//           Expanded(
//             child: Text(
//               'Offline Mode - Analysis based on cached models',
//               style: TextStyle(
//                 color: Colors.orange.shade700,
//                 fontWeight: FontWeight.w500,
//                 fontSize: 13,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildBottomActions() {
//     return Container(
//       padding: EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withValues(alpha: 0.1),
//             blurRadius: 8,
//             offset: Offset(0, -2),
//           ),
//         ],
//       ),
//       child: SafeArea(
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             // Primary action - Save to Field Records
//             SizedBox(
//               width: double.infinity,
//               child: ElevatedButton(
//                 onPressed: _isLoading ? null : _saveToFieldRecords,
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: AppTheme.lightTheme.primaryColor,
//                   padding: EdgeInsets.symmetric(vertical: 16),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                 ),
//                 child: _isLoading
//                     ? SizedBox(
//                         height: 20,
//                         width: 20,
//                         child: CircularProgressIndicator(
//                           strokeWidth: 2,
//                           valueColor:
//                               AlwaysStoppedAnimation<Color>(Colors.white),
//                         ),
//                       )
//                     : Row(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Icon(Icons.save, size: 20, color: Colors.white),
//                           SizedBox(width: 8),
//                           Text(
//                             'Save to Field Records',
//                             style: TextStyle(
//                               color: Colors.white,
//                               fontWeight: FontWeight.w600,
//                               fontSize: 16,
//                             ),
//                           ),
//                         ],
//                       ),
//               ),
//             ),
//             SizedBox(height: 12),

//             // Secondary actions
//             Row(
//               children: [
//                 Expanded(
//                   child: OutlinedButton(
//                     onPressed: _isOnline ? _getSecondOpinion : null,
//                     style: OutlinedButton.styleFrom(
//                       padding: EdgeInsets.symmetric(vertical: 12),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       side: BorderSide(
//                         color: _isOnline
//                             ? AppTheme.lightTheme.primaryColor
//                             : Colors.grey,
//                       ),
//                     ),
//                     child: Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Icon(
//                           Icons.psychology,
//                           size: 18,
//                           color: _isOnline
//                               ? AppTheme.lightTheme.primaryColor
//                               : Colors.grey,
//                         ),
//                         SizedBox(width: 6),
//                         Text(
//                           'Second Opinion',
//                           style: TextStyle(
//                             color: _isOnline
//                                 ? AppTheme.lightTheme.primaryColor
//                                 : Colors.grey,
//                             fontWeight: FontWeight.w500,
//                             fontSize: 13,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//                 SizedBox(width: 12),
//                 Expanded(
//                   child: OutlinedButton(
//                     onPressed: _shareResults,
//                     style: OutlinedButton.styleFrom(
//                       padding: EdgeInsets.symmetric(vertical: 12),
//                       shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       side: BorderSide(
//                         color: AppTheme.lightTheme.primaryColor,
//                       ),
//                     ),
//                     child: Row(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         Icon(
//                           Icons.share,
//                           size: 18,
//                           color: AppTheme.lightTheme.primaryColor,
//                         ),
//                         SizedBox(width: 6),
//                         Text(
//                           'Share Results',
//                           style: TextStyle(
//                             color: AppTheme.lightTheme.primaryColor,
//                             fontWeight: FontWeight.w500,
//                             fontSize: 13,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   void _handleRecalculate(Map<String, dynamic> environmentalData) {
//     setState(() {
//       _isLoading = true;
//     });

//     Future.delayed(Duration(seconds: 2), () {
//       if (mounted) {
//         setState(() {
//           _isLoading = false;
//         });

//         HapticFeedback.lightImpact();

//         Fluttertoast.showToast(
//           msg: "Analysis updated with environmental data",
//           toastLength: Toast.LENGTH_SHORT,
//           gravity: ToastGravity.BOTTOM,
//           backgroundColor: AppTheme.lightTheme.primaryColor,
//           textColor: Colors.white,
//         );
//       }
//     });
//   }

//   // REPLACE the _saveToFieldRecords method with this:
// void _saveToFieldRecords() async {
//   setState(() => _isLoading = true);

//   try {
//     final firestoreService = FirestoreService();
    
//     // Save to Firestore
//     final docId = await firestoreService.saveFieldRecord(
//       cropType: _recordData!['cropType'] ?? 'Unknown',
//       diseaseName: _analysisData!['diseaseName'] as String,
//       confidence: (_analysisData!['confidence'] as double) * 100, // Convert to percentage
//       severity: _analysisData!['severity'] as String,
//       imageUrl: _analysisData!['originalImage'] as String,
//       location: _recordData!['location'] ?? 'Unknown location',
//       notes: _recordData!['notes'] ?? 'Analysis result',
//       diseaseInfo: {
//         'explanation': _analysisData!['explanation'],
//         'treatmentSteps': _analysisData!['treatmentSteps'],
//       },
//     );

//     if (docId != null) {
//       if (mounted) {
//         setState(() => _isLoading = false);
        
//         HapticFeedback.mediumImpact();
        
//         // Show success message
//         Fluttertoast.showToast(
//           msg: "✅ Analysis saved successfully!",
//           toastLength: Toast.LENGTH_SHORT,
//           gravity: ToastGravity.BOTTOM,
//           backgroundColor: Colors.green,
//           textColor: Colors.white,
//           fontSize: 16.0,
//         );

//         // Navigate to field records screen
//         await Future.delayed(Duration(milliseconds: 500));
//         Navigator.pushReplacementNamed(context, '/field-records-list-screen');
//       }
//     } else {
//       throw Exception('Failed to save record');
//     }
//   } catch (e) {
//     if (mounted) {
//       setState(() => _isLoading = false);
      
//       Fluttertoast.showToast(
//         msg: "❌ Error saving record: ${e.toString()}",
//         toastLength: Toast.LENGTH_LONG,
//         gravity: ToastGravity.BOTTOM,
//         backgroundColor: Colors.red,
//         textColor: Colors.white,
//       );
//     }
//   }
// }

//   // void _saveToFieldRecords() {
//   //   setState(() {
//   //     _isLoading = true;
//   //   });

//   //   Future.delayed(Duration(seconds: 1), () {
//   //     if (mounted) {
//   //       setState(() {
//   //         _isLoading = false;
//   //       });

//   //       HapticFeedback.mediumImpact();

//   //       Fluttertoast.showToast(
//   //         msg: "Analysis saved to field records",
//   //         toastLength: Toast.LENGTH_SHORT,
//   //         gravity: ToastGravity.BOTTOM,
//   //         backgroundColor: AppTheme.lightTheme.primaryColor,
//   //         textColor: Colors.white,
//   //       );

//   //       Navigator.pushReplacementNamed(context, '/field-records-list-screen');
//   //     }
//   //   });
//   // }

//   void _getSecondOpinion() {
//     if (!_isOnline) {
//       Fluttertoast.showToast(
//         msg: "Second opinion requires internet connection",
//         toastLength: Toast.LENGTH_SHORT,
//         gravity: ToastGravity.BOTTOM,
//         backgroundColor: Colors.orange,
//         textColor: Colors.white,
//       );
//       return;
//     }

//     Fluttertoast.showToast(
//       msg: "Requesting second opinion from cloud AI...",
//       toastLength: Toast.LENGTH_SHORT,
//       gravity: ToastGravity.BOTTOM,
//       backgroundColor: AppTheme.lightTheme.primaryColor,
//       textColor: Colors.white,
//     );
//   }

//   void _shareResults() async {
//     HapticFeedback.selectionClick();

//     try {
//       final shareText = '''
// Disease Analysis Report
// Crop: ${_recordData!['cropType']}
// Disease: ${_analysisData!['diseaseName']}
// Confidence: ${_analysisData!['confidence']}%
// Severity: ${_analysisData!['severity']}

// ${_analysisData!['explanation']}
//       ''';

//       await Share.share(
//         shareText,
//         subject: 'Disease Analysis - ${_recordData!['cropType']}',
//       );
//     } catch (e) {
//       Fluttertoast.showToast(
//         msg: "Opening share options...",
//         toastLength: Toast.LENGTH_SHORT,
//         gravity: ToastGravity.BOTTOM,
//         backgroundColor: AppTheme.lightTheme.primaryColor,
//         textColor: Colors.white,
//       );
//     }
//   }
// }
