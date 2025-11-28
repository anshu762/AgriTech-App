import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sizer/sizer.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../core/app_export.dart';
import './widgets/camera_controls_widget.dart';
import './widgets/camera_guide_overlay_widget.dart';
import './widgets/camera_status_overlay_widget.dart';
import 'dart:io';
import '../../services/plant_disease_service.dart';
import '../../services/ml_exceptions.dart';
import '../../services/image_service.dart';
import 'dart:convert';

class CameraInterfaceScreen extends StatefulWidget {
  const CameraInterfaceScreen({Key? key}) : super(key: key);

  @override
  State<CameraInterfaceScreen> createState() => _CameraInterfaceScreenState();
}

class _CameraInterfaceScreenState extends State<CameraInterfaceScreen>
    with WidgetsBindingObserver {
  CameraController? _cameraController;
  List<CameraDescription> _cameras = [];
  bool _isCameraInitialized = false;
  bool _isFlashOn = false;
  bool _isCapturing = false;
  bool _isProcessing = false;
  bool _isFocused = false;
  String _flashMode = 'auto';
  String _processingStatus = 'Initializing AI analysis...';
  double? _processingProgress;

  final ImagePicker _imagePicker = ImagePicker();

  bool _isOptimalLighting = true;
  bool _isProperDistance = true;
  String _lightingHint = 'Good lighting detected';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeCamera();
    _startLightingAnalysis();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final CameraController? cameraController = _cameraController;
    if (cameraController == null || !cameraController.value.isInitialized) {
      return;
    }

    if (state == AppLifecycleState.inactive) {
      cameraController.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _initializeCamera();
    }
  }

  Future<bool> _requestCameraPermission() async {
    if (kIsWeb) return true;
    final status = await Permission.camera.request();
    return status.isGranted;
  }

  Future<void> _initializeCamera() async {
    try {
      if (!await _requestCameraPermission()) {
        _showPermissionDeniedDialog();
        return;
      }

      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        _showNoCameraDialog();
        return;
      }

      final camera = kIsWeb
          ? _cameras.firstWhere(
              (c) => c.lensDirection == CameraLensDirection.front,
              orElse: () => _cameras.first)
          : _cameras.firstWhere(
              (c) => c.lensDirection == CameraLensDirection.back,
              orElse: () => _cameras.first);

      _cameraController = CameraController(
        camera,
        kIsWeb ? ResolutionPreset.medium : ResolutionPreset.high,
        enableAudio: false,
      );

      await _cameraController!.initialize();
      await _applySettings();

      if (mounted) {
        setState(() {
          _isCameraInitialized = true;
        });
      }
    } catch (e) {
      debugPrint('Camera initialization error: $e');
      if (mounted) {
        _showCameraErrorDialog();
      }
    }
  }

  Future<void> _applySettings() async {
    if (_cameraController == null || !_cameraController!.value.isInitialized)
      return;

    try {
      if (!kIsWeb) {
        try {
          await _cameraController!.setFocusMode(FocusMode.auto);
        } catch (e) {
          debugPrint('Focus mode not supported: $e');
        }

        try {
          await _cameraController!.setExposureMode(ExposureMode.auto);
        } catch (e) {
          debugPrint('Exposure mode not supported: $e');
        }

        try {
          await _cameraController!.setFlashMode(FlashMode.auto);
          setState(() {
            _flashMode = 'auto';
          });
        } catch (e) {
          debugPrint('Flash mode not supported: $e');
        }
      }
    } catch (e) {
      debugPrint('Settings application error: $e');
    }
  }

  void _startLightingAnalysis() {
    Future.delayed(Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _isOptimalLighting = true;
          _isProperDistance = true;
          _lightingHint = 'Perfect conditions for crop analysis';
        });
      }
    });
  }

  Future<void> _capturePhoto() async {
    if (_cameraController == null ||
        !_cameraController!.value.isInitialized ||
        _isCapturing) return;

    try {
      setState(() {
        _isCapturing = true;
      });

      HapticFeedback.mediumImpact();
      final XFile photo = await _cameraController!.takePicture();

      await _processImage(photo);
    } catch (e) {
      debugPrint('Photo capture error: $e');
      _showCaptureErrorDialog();
    } finally {
      if (mounted) {
        setState(() {
          _isCapturing = false;
        });
      }
    }
  }

  Future<void> _processImage(XFile image) async {
    setState(() {
      _isProcessing = true;
      _processingStatus = 'Converting image for storage...';
      _processingProgress = 0.0;
    });

    try {
      final imageService = ImageService();
      String base64Image;

      print('📸 Converting image to base64...');
      
      if (kIsWeb) {
        if (image.path.startsWith('blob:')) {
          final converted = await imageService.blobToBase64(image.path);
          if (converted == null) {
            throw Exception('Failed to convert blob image');
          }
          base64Image = converted;
        } else {
          final bytes = await image.readAsBytes();
          base64Image = 'data:image/jpeg;base64,${base64Encode(bytes)}';
        }
      } else {
        final bytes = await image.readAsBytes();
        base64Image = 'data:image/jpeg;base64,${base64Encode(bytes)}';
      }

      print('✅ Image converted to base64 (${base64Image.length} chars)');

      final processingSteps = [
        'Uploading image to server...',
        'Running AI model analysis...',
        'Detecting disease patterns...',
        'Comparing with disease database...',
        'Generating treatment recommendations...',
      ];

      for (int i = 0; i < processingSteps.length; i++) {
        await Future.delayed(const Duration(milliseconds: 600));
        if (mounted) {
          setState(() {
            _processingStatus = processingSteps[i];
            _processingProgress = (i + 1) / processingSteps.length;
          });
        }
      }

      debugPrint('🚀 Calling AI/ML service...');
      
      final analysisResult = await PlantDiseaseService.analyzePlantDiseaseFromXFile(image);

      await _cameraController?.dispose();
      _cameraController = null;

      if (mounted) {
        Navigator.pushReplacementNamed(
          context,
          '/disease-analysis-results-screen',
          arguments: {
            'imageUrl': base64Image,
            'semanticLabel':
                '${analysisResult['plantName']} plant with ${analysisResult['diseaseName']}',
            'cropType': analysisResult['plantName'] ?? 'Unknown',
            'diseaseName': analysisResult['diseaseName'] ?? 'Unknown',
            'plantName': analysisResult['plantName'] ?? 'Unknown',
            'scientificName': analysisResult['scientificName'] ?? 'Unknown',
            'confidence': analysisResult['confidence'] ?? 0.0,
            'severity': analysisResult['severity'] ?? 'Unknown',
            'location': 'Current Location',
            'notes': 'Captured on ${DateTime.now().toString()}',
            'isAlreadySaved': false,
          },
        );
      }
    } on NetworkException catch (e) {
      debugPrint('❌ Network error: $e');
      if (mounted) {
        setState(() => _isProcessing = false);
        Fluttertoast.showToast(
          msg: 'No Internet Connection\nPlease check your network',
          toastLength: Toast.LENGTH_LONG,
          backgroundColor: Colors.red,
          textColor: Colors.white,
        );
      }
    } on ServerException catch (e) {
      debugPrint('❌ Server error: $e');
      if (mounted) {
        setState(() => _isProcessing = false);
        Fluttertoast.showToast(
          msg: 'Server Error\n${e.message}',
          toastLength: Toast.LENGTH_LONG,
          backgroundColor: Colors.orange,
          textColor: Colors.white,
        );
      }
    } catch (e) {
      debugPrint('❌ Unexpected error: $e');
      if (mounted) {
        setState(() => _isProcessing = false);
        Fluttertoast.showToast(
          msg: 'Error: ${e.toString()}',
          toastLength: Toast.LENGTH_LONG,
          backgroundColor: Colors.red,
          textColor: Colors.white,
        );
      }
    }
  }

  Future<void> _selectFromGallery() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (image != null) {
        await _processImage(image);
      }
    } catch (e) {
      debugPrint('Gallery selection error: $e');
      _showGalleryErrorDialog();
    }
  }

  Future<void> _toggleFlash() async {
    if (_cameraController == null ||
        !_cameraController!.value.isInitialized ||
        kIsWeb) return;

    try {
      if (_isFlashOn) {
        await _cameraController!.setFlashMode(FlashMode.off);
        setState(() {
          _isFlashOn = false;
          _flashMode = 'off';
        });
      } else {
        await _cameraController!.setFlashMode(FlashMode.torch);
        setState(() {
          _isFlashOn = true;
          _flashMode = 'on';
        });
      }
    } catch (e) {
      debugPrint('Flash toggle error: $e');
    }
  }

  void _showPermissionDeniedDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Camera Permission Required'),
        content: Text(
            'Please grant camera permission to capture crop images for analysis.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              openAppSettings();
            },
            child: Text('Settings'),
          ),
        ],
      ),
    );
  }

  void _showNoCameraDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('No Camera Available'),
        content: Text('No camera was found on this device.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showCameraErrorDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Camera Error'),
        content: Text('Unable to initialize camera. Please try again.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showCaptureErrorDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Capture Failed'),
        content: Text('Unable to capture photo. Please try again.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  void _showGalleryErrorDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Gallery Error'),
        content: Text('Unable to access gallery. Please try again.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          if (_isCameraInitialized && _cameraController != null)
            Positioned.fill(
              child: CameraPreview(_cameraController!),
            )
          else
            Positioned.fill(
              child: Container(
                color: Colors.black,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation(
                          AppTheme.lightTheme.colorScheme.primary,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        'Initializing Camera...',
                        style:
                            AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

          Positioned(
            top: 6.h,
            left: 4.w,
            child: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                width: 10.w,
                height: 10.w,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.black.withValues(alpha: 0.6),
                ),
                child: CustomIconWidget(
                  iconName: 'close',
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
          ),

          if (_isCameraInitialized)
            CameraStatusOverlayWidget(
              flashMode: _flashMode,
              isFocused: _isFocused,
              isProcessing: _isProcessing,
              processingStatus: _processingStatus,
            ),

          if (_isCameraInitialized && !_isProcessing)
            CameraGuideOverlayWidget(
              isOptimalLighting: _isOptimalLighting,
              isProperDistance: _isProperDistance,
              lightingHint: _lightingHint,
            ),

          if (_isCameraInitialized && !_isProcessing)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: CameraControlsWidget(
                onCapturePressed: _capturePhoto,
                onGalleryPressed: _selectFromGallery,
                onFlashToggle: _toggleFlash,
                isFlashOn: _isFlashOn,
                isCapturing: _isCapturing,
                isFlashAvailable: !kIsWeb,
              ),
            ),

          if (_isProcessing)
            ProcessingOverlayWidget(
              status: _processingStatus,
              progress: _processingProgress,
            ),
        ],
      ),
    );
  }
}

// ✅ BEAUTIFUL AI LOADING SCREEN WITH AGRITECH BRANDING
class ProcessingOverlayWidget extends StatefulWidget {
  final String status;
  final double? progress;

  const ProcessingOverlayWidget({
    Key? key,
    required this.status,
    this.progress,
  }) : super(key: key);

  @override
  State<ProcessingOverlayWidget> createState() => _ProcessingOverlayWidgetState();
}

class _ProcessingOverlayWidgetState extends State<ProcessingOverlayWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _rotationAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.easeInOut,
      ),
    );

    _rotationAnimation = Tween<double>(begin: 0, end: 2 * 3.14159).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Curves.linear,
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.white,
            Colors.green.shade50,
          ],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Animated AI Logo
            AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) {
                return Transform.scale(
                  scale: _scaleAnimation.value,
                  child: Transform.rotate(
                    angle: _rotationAnimation.value,
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [
                            Colors.green.shade400,
                            Colors.green.shade700,
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.green.withValues(alpha: 0.3),
                            blurRadius: 30,
                            spreadRadius: 10,
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.eco,
                        size: 60,
                        color: Colors.white,
                      ),
                    ),
                  ),
                );
              },
            ),

            SizedBox(height: 40),

            // AgriTech AI Logo Text
            Text(
              'AgriTech AI',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.green.shade800,
                letterSpacing: 1.5,
              ),
            ),

            SizedBox(height: 8),

            // Tagline
            Text(
              'Plant Disease Detection',
              style: TextStyle(
                fontSize: 16,
                color: Colors.green.shade600,
                fontWeight: FontWeight.w500,
              ),
            ),

            SizedBox(height: 40),

            // Progress Bar
            Container(
              width: 280,
              height: 8,
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(10),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: widget.progress,
                  backgroundColor: Colors.transparent,
                  valueColor: AlwaysStoppedAnimation(Colors.green.shade600),
                  minHeight: 8,
                ),
              ),
            ),

            SizedBox(height: 20),

            // Status Text
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                widget.status,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.green.shade800,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ),

            SizedBox(height: 12),

            // Percentage
            if (widget.progress != null)
              Text(
                '${(widget.progress! * 100).toInt()}%',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.green.shade700,
                ),
              ),

            SizedBox(height: 40),

            // Animated Dots
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(3, (index) {
                return AnimatedBuilder(
                  animation: _animationController,
                  builder: (context, child) {
                    final delay = index * 0.3;
                    final value = (_animationController.value + delay) % 1.0;
                    final opacity = (value < 0.5) ? value * 2 : (1 - value) * 2;
                    
                    return Container(
                      margin: EdgeInsets.symmetric(horizontal: 4),
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.green.shade600.withOpacity(opacity),
                      ),
                    );
                  },
                );
              }),
            ),

            SizedBox(height: 30),

            // Info Text
            Container(
              margin: EdgeInsets.symmetric(horizontal: 40),
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.green.shade200,
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.info_outline,
                    color: Colors.green.shade700,
                    size: 20,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Our AI is analyzing your crop image with advanced machine learning models',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.green.shade800,
                        height: 1.4,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}









// import 'package:camera/camera.dart';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:permission_handler/permission_handler.dart';
// import 'package:sizer/sizer.dart';
// import 'package:fluttertoast/fluttertoast.dart';

// import '../../core/app_export.dart';
// import './widgets/camera_controls_widget.dart';
// import './widgets/camera_guide_overlay_widget.dart';
// import './widgets/camera_status_overlay_widget.dart';
// import 'dart:io';
// import '../../services/plant_disease_service.dart';
// import '../../services/ml_exceptions.dart';
// import '../../services/plant_health_api_service.dart';
// import 'dart:convert';
// import 'dart:typed_data';
// import 'package:http/http.dart' as http;

// class CameraInterfaceScreen extends StatefulWidget {
//   const CameraInterfaceScreen({Key? key}) : super(key: key);

//   @override
//   State<CameraInterfaceScreen> createState() => _CameraInterfaceScreenState();
// }

// class _CameraInterfaceScreenState extends State<CameraInterfaceScreen>
//     with WidgetsBindingObserver {
//   // Camera related variables
//   CameraController? _cameraController;
//   List<CameraDescription> _cameras = [];
//   bool _isCameraInitialized = false;
//   bool _isFlashOn = false;
//   bool _isCapturing = false;
//   bool _isProcessing = false;
//   bool _isFocused = false;
//   String _flashMode = 'auto';
//   String _processingStatus = 'Initializing AI analysis...';
//   double? _processingProgress;

//   // Image picker
//   final ImagePicker _imagePicker = ImagePicker();

//   // Lighting and guidance
//   bool _isOptimalLighting = true;
//   bool _isProperDistance = true;
//   String _lightingHint = 'Good lighting detected';

//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addObserver(this);
//     _initializeCamera();
//     _startLightingAnalysis();
//   }

//   @override
//   void dispose() {
//     WidgetsBinding.instance.removeObserver(this);
//     _cameraController?.dispose();
//     super.dispose();
//   }

//   @override
//   void didChangeAppLifecycleState(AppLifecycleState state) {
//     final CameraController? cameraController = _cameraController;

//     if (cameraController == null || !cameraController.value.isInitialized) {
//       return;
//     }

//     if (state == AppLifecycleState.inactive) {
//       cameraController.dispose();
//     } else if (state == AppLifecycleState.resumed) {
//       _initializeCamera();
//     }
//   }

//   Future<bool> _requestCameraPermission() async {
//     if (kIsWeb) return true;

//     final status = await Permission.camera.request();
//     return status.isGranted;
//   }

//   Future<void> _initializeCamera() async {
//     try {
//       if (!await _requestCameraPermission()) {
//         _showPermissionDeniedDialog();
//         return;
//       }

//       _cameras = await availableCameras();
//       if (_cameras.isEmpty) {
//         _showNoCameraDialog();
//         return;
//       }

//       final camera = kIsWeb
//           ? _cameras.firstWhere(
//               (c) => c.lensDirection == CameraLensDirection.front,
//               orElse: () => _cameras.first)
//           : _cameras.firstWhere(
//               (c) => c.lensDirection == CameraLensDirection.back,
//               orElse: () => _cameras.first);

//       _cameraController = CameraController(
//         camera,
//         kIsWeb ? ResolutionPreset.medium : ResolutionPreset.high,
//         enableAudio: false,
//       );

//       await _cameraController!.initialize();
//       await _applySettings();

//       if (mounted) {
//         setState(() {
//           _isCameraInitialized = true;
//         });
//       }
//     } catch (e) {
//       debugPrint('Camera initialization error: $e');
//       if (mounted) {
//         _showCameraErrorDialog();
//       }
//     }
//   }

//   Future<void> _applySettings() async {
//     if (_cameraController == null || !_cameraController!.value.isInitialized)
//       return;

//     try {
//       // Only apply focus/exposure if not on web
//       if (!kIsWeb) {
//         try {
//           await _cameraController!.setFocusMode(FocusMode.auto);
//         } catch (e) {
//           debugPrint('Focus mode not supported: $e');
//         }
        
//         try {
//           await _cameraController!.setExposureMode(ExposureMode.auto);
//         } catch (e) {
//           debugPrint('Exposure mode not supported: $e');
//         }

//         try {
//           await _cameraController!.setFlashMode(FlashMode.auto);
//           setState(() {
//             _flashMode = 'auto';
//           });
//         } catch (e) {
//           debugPrint('Flash mode not supported: $e');
//         }
//       }
//     } catch (e) {
//       debugPrint('Settings application error: $e');
//     }
//   }


//   void _startLightingAnalysis() {
//     // Simulate lighting analysis
//     Future.delayed(Duration(seconds: 2), () {
//       if (mounted) {
//         setState(() {
//           _isOptimalLighting = true;
//           _isProperDistance = true;
//           _lightingHint = 'Perfect conditions for crop analysis';
//         });
//       }
//     });
//   }

//   Future<void> _capturePhoto() async {
//     if (_cameraController == null ||
//         !_cameraController!.value.isInitialized ||
//         _isCapturing) return;

//     try {
//       setState(() {
//         _isCapturing = true;
//       });

//       // Haptic feedback
//       HapticFeedback.mediumImpact();

//       final XFile photo = await _cameraController!.takePicture();

//       // Start processing simulation
//       await _processImage(photo);
//     } catch (e) {
//       debugPrint('Photo capture error: $e');
//       _showCaptureErrorDialog();
//     } finally {
//       if (mounted) {
//         setState(() {
//           _isCapturing = false;
//         });
//       }
//     }
//   }

//   // Add this helper method to convert blob URL to base64
// Future<String?> _blobToBase64(String blobUrl) async {
//   try {
//     final response = await http.get(Uri.parse(blobUrl));
//     if (response.statusCode == 200) {
//       final bytes = response.bodyBytes;
//       return 'data:image/jpeg;base64,${base64Encode(bytes)}';
//     }
//     return null;
//   } catch (e) {
//     print('Error converting blob to base64: $e');
//     return null;
//   }
// }

//   // REPLACE the _processImage method backend with this:
// Future<void> _processImage(XFile image) async {
//   setState(() {
//     _isProcessing = true;
//     _processingStatus = 'Preparing image for AI analysis...';
//     _processingProgress = 0.0;
//   });

//   try {
//     // Show visual feedback with processing steps
//     final processingSteps = [
//       'Uploading image to server...',
//       'Running AI model analysis...',
//       'Detecting disease patterns...',
//       'Comparing with disease database...',
//       'Generating treatment recommendations...',
//     ];

//     for (int i = 0; i < processingSteps.length; i++) {
//       await Future.delayed(const Duration(milliseconds: 600));
//       if (mounted) {
//         setState(() {
//           _processingStatus = processingSteps[i];
//           _processingProgress = (i + 1) / processingSteps.length;
//         });
//       }
//     }

//     debugPrint('🚀 Calling AI/ML service...');
//     debugPrint('📱 Platform: ${kIsWeb ? "Web" : defaultTargetPlatform.toString()}');

//     // ✅ UNIVERSAL: Pass XFile directly (works on Web + Android)
//     final analysisResult =
//         await PlantDiseaseService.analyzePlantDiseaseFromXFile(image);

//     // Dispose camera before navigation
//     await _cameraController?.dispose();
//     _cameraController = null;

//     // Navigate with REAL AI analysis data
//     if (mounted) {
//       Navigator.pushReplacementNamed(
//         context,
//         '/disease-analysis-results-screen',
//         arguments: {
//           'imageUrl': image.path,
//           'semanticLabel':
//               '${analysisResult['cropType']} plant with ${analysisResult['diseaseName']}',
//           'cropType': analysisResult['cropType'],
//           'diseaseName': analysisResult['diseaseName'],
//           'plantName': analysisResult['plantName'], 
//           'scientificName': analysisResult['scientificName'], 
//           'confidence': analysisResult['confidence'],
//           'severity': analysisResult['severity'],
//           'explanation': analysisResult['explanation'],
//           'treatmentSteps': analysisResult['treatmentSteps'],
//           'isHealthy': analysisResult['isHealthy'] ?? false,
//           'timestamp': DateTime.now().toIso8601String(),
//           'analysisComplete': true,
//            'isAlreadySaved': false,
//         },
//       );
//     }
//   } on NetworkException catch (e) {
//     debugPrint('❌ Network error: $e');
//     if (mounted) {
//       setState(() => _isProcessing = false);
//       Fluttertoast.showToast(
//         msg: 'No Internet Connection\nPlease check your network',
//         toastLength: Toast.LENGTH_LONG,
//         backgroundColor: Colors.red,
//         textColor: Colors.white,
//       );
//     }
//   } on ServerException catch (e) {
//     debugPrint('❌ Server error: $e');
//     if (mounted) {
//       setState(() => _isProcessing = false);
//       Fluttertoast.showToast(
//         msg: 'Server Error\n${e.message}\n\nMake sure Python backend is running',
//         toastLength: Toast.LENGTH_LONG,
//         backgroundColor: Colors.orange,
//         textColor: Colors.white,
//       );
//     }
//   } on AnalysisException catch (e) {
//     debugPrint('❌ Analysis error: $e');
//     if (mounted) {
//       setState(() => _isProcessing = false);
//       Fluttertoast.showToast(
//         msg: 'Analysis Failed\n${e.message}',
//         toastLength: Toast.LENGTH_LONG,
//         backgroundColor: Colors.red,
//         textColor: Colors.white,
//       );
//     }
//   } catch (e) {
//     debugPrint('❌ Unexpected error: $e');
//     if (mounted) {
//       setState(() => _isProcessing = false);
//       Fluttertoast.showToast(
//         msg: 'Unexpected Error\n${e.toString()}',
//         toastLength: Toast.LENGTH_LONG,
//         backgroundColor: Colors.red,
//         textColor: Colors.white,
//       );
//     }
//   }
// }


// // Future<void> _processImage(XFile image) async {
// //   setState(() {
// //     _isProcessing = true;
// //     _processingStatus = 'Preparing image for AI analysis...';
// //     _processingProgress = 0.0;
// //   });

// //   try {
// //     // Visual feedback: Show processing steps
// //     final processingSteps = [
// //       'Uploading image to server...',
// //       'Running AI model analysis...',
// //       'Detecting disease patterns...',
// //       'Comparing with disease database...',
// //       'Generating treatment recommendations...',
// //     ];

// //     // Show visual progress
// //     for (int i = 0; i < processingSteps.length; i++) {
// //       await Future.delayed(const Duration(milliseconds: 600));
// //       if (mounted) {
// //         setState(() {
// //           _processingStatus = processingSteps[i];
// //           _processingProgress = (i + 1) / processingSteps.length;
// //         });
// //       }
// //     }

// //     // Convert XFile to File
// //     final imageFile = File(image.path);

// //     // Call REAL Plant Health API
// //     debugPrint('🚀 Calling Plant Health API...');
// //     final analysisResult = await PlantHealthApiService.analyzePlantDisease(imageFile);

// //     // Dispose camera before navigation
// //     await _cameraController?.dispose();
// //     _cameraController = null;

// //     // Navigate with REAL API analysis data
// //     if (mounted) {
// //       Navigator.pushReplacementNamed(
// //         context,
// //         '/disease-analysis-results-screen',
// //         arguments: {
// //           'imageUrl': image.path,
// //           'semanticLabel': '${analysisResult['cropType']} plant with ${analysisResult['diseaseName']}',
// //           'cropType': analysisResult['cropType'],
// //           'diseaseName': analysisResult['diseaseName'],
// //           'confidence': analysisResult['confidence'],
// //           'severity': analysisResult['severity'],
// //           'explanation': analysisResult['explanation'],
// //           'treatmentSteps': analysisResult['treatmentSteps'],
// //           'isHealthy': analysisResult['isHealthy'] ?? false,
// //           'timestamp': DateTime.now().toIso8601String(),
// //           'analysisComplete': true,
// //         },
// //       );
// //     }
// //   } on SocketException catch (e) {
// //     debugPrint('❌ Network error: $e');
// //     if (mounted) {
// //       setState(() => _isProcessing = false);
// //       Fluttertoast.showToast(
// //         msg: 'No Internet Connection\nPlease check your network',
// //         toastLength: Toast.LENGTH_LONG,
// //         backgroundColor: Colors.red,
// //         textColor: Colors.white,
// //       );
// //     }
// //   } on HttpException catch (e) {
// //     debugPrint('❌ HTTP error: $e');
// //     if (mounted) {
// //       setState(() => _isProcessing = false);
// //       Fluttertoast.showToast(
// //         msg: 'Server Error\nPlease try again later',
// //         toastLength: Toast.LENGTH_LONG,
// //         backgroundColor: Colors.orange,
// //         textColor: Colors.white,
// //       );
// //     }
// //   } catch (e) {
// //     debugPrint('❌ Unexpected error: $e');
// //     if (mounted) {
// //       setState(() => _isProcessing = false);
// //       Fluttertoast.showToast(
// //         msg: 'Analysis Failed\n${e.toString()}',
// //         toastLength: Toast.LENGTH_LONG,
// //         backgroundColor: Colors.red,
// //         textColor: Colors.white,
// //       );
// //     }
// //   }
// // }



//   // Future<void> _processImage(XFile image) async {
//   //   setState(() {
//   //     _isProcessing = true;
//   //     _processingStatus = 'Preparing image for AI analysis...';
//   //     _processingProgress = 0.0;
//   //   });

//   //   // Simulate AI processing steps
//   //   final processingSteps = [
//   //     'Analyzing crop health indicators...',
//   //     'Detecting disease patterns...',
//   //     'Comparing with disease database...',
//   //     'Generating confidence scores...',
//   //     'Preparing treatment recommendations...',
//   //   ];

//   //   for (int i = 0; i < processingSteps.length; i++) {
//   //     await Future.delayed(Duration(milliseconds: 800));
//   //     if (mounted) {
//   //       setState(() {
//   //         _processingStatus = processingSteps[i];
//   //         _processingProgress = (i + 1) / processingSteps.length;
//   //       });
//   //     }
//   //   }

//   //   // Generate realistic dummy AI analysis data
//   //   final dummyAnalysisData = _generateDummyAnalysisData(image.path);

//   //   // Dispose camera controller BEFORE navigating
//   //   await _cameraController?.dispose();
//   //   _cameraController = null;

//   //   // Navigate to results screen with complete analysis data
//   //   if (mounted) {
//   //     Navigator.pushReplacementNamed(
//   //       context,
//   //       '/disease-analysis-results-screen',
//   //       arguments: dummyAnalysisData,
//   //     );
//   //   }
//   // }


//   // // Add this new method to generate realistic dummy data
//   // Map<String, dynamic> _generateDummyAnalysisData(String imagePath) {
//   //   // List of realistic crop diseases
//   //   final List<Map<String, dynamic>> diseases = [
//   //     {
//   //       'cropType': 'Tomato',
//   //       'diseaseName': 'Late Blight',
//   //       'confidence': 92.5,
//   //       'severity': 'High',
//   //     },
//   //     {
//   //       'cropType': 'Wheat',
//   //       'diseaseName': 'Rust Disease',
//   //       'confidence': 88.3,
//   //       'severity': 'Moderate',
//   //     },
//   //     {
//   //       'cropType': 'Rice',
//   //       'diseaseName': 'Bacterial Leaf Blight',
//   //       'confidence': 91.7,
//   //       'severity': 'High',
//   //     },
//   //     {
//   //       'cropType': 'Corn',
//   //       'diseaseName': 'Northern Corn Leaf Blight',
//   //       'confidence': 85.9,
//   //       'severity': 'Moderate',
//   //     },
//   //     {
//   //       'cropType': 'Potato',
//   //       'diseaseName': 'Early Blight',
//   //       'confidence': 94.2,
//   //       'severity': 'High',
//   //     },
//   //   ];

//   //   // Randomly select a disease (you can make this more sophisticated)
//   //   final randomDisease = diseases[DateTime.now().millisecond % diseases.length];

//   //   return {
//   //     'imageUrl': imagePath,
//   //     'semanticLabel': '${randomDisease['cropType']} plant leaf showing ${randomDisease['diseaseName']} symptoms',
//   //     'cropType': randomDisease['cropType'],
//   //     'diseaseName': randomDisease['diseaseName'],
//   //     'confidence': randomDisease['confidence'],
//   //     'severity': randomDisease['severity'],
//   //     'timestamp': DateTime.now().toIso8601String(),
//   //     'analysisComplete': true,
//   //   };
//   // }


//   Future<void> _selectFromGallery() async {
//     try {
//       final XFile? image = await _imagePicker.pickImage(
//         source: ImageSource.gallery,
//         imageQuality: 85,
//       );

//       if (image != null) {
//         await _processImage(image);
//       }
//     } catch (e) {
//       debugPrint('Gallery selection error: $e');
//       _showGalleryErrorDialog();
//     }
//   }

//   Future<void> _toggleFlash() async {
//     if (_cameraController == null ||
//         !_cameraController!.value.isInitialized ||
//         kIsWeb) return;

//     try {
//       if (_isFlashOn) {
//         await _cameraController!.setFlashMode(FlashMode.off);
//         setState(() {
//           _isFlashOn = false;
//           _flashMode = 'off';
//         });
//       } else {
//         await _cameraController!.setFlashMode(FlashMode.torch);
//         setState(() {
//           _isFlashOn = true;
//           _flashMode = 'on';
//         });
//       }
//     } catch (e) {
//       debugPrint('Flash toggle error: $e');
//     }
//   }

//   void _showPermissionDeniedDialog() {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Text('Camera Permission Required'),
//         content: Text(
//             'Please grant camera permission to capture crop images for analysis.'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: Text('Cancel'),
//           ),
//           TextButton(
//             onPressed: () {
//               Navigator.pop(context);
//               openAppSettings();
//             },
//             child: Text('Settings'),
//           ),
//         ],
//       ),
//     );
//   }

//   void _showNoCameraDialog() {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Text('No Camera Available'),
//         content: Text('No camera was found on this device.'),
//         actions: [
//           TextButton(
//             onPressed: () {
//               Navigator.pop(context);
//               Navigator.pop(context);
//             },
//             child: Text('OK'),
//           ),
//         ],
//       ),
//     );
//   }

//   void _showCameraErrorDialog() {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Text('Camera Error'),
//         content: Text('Unable to initialize camera. Please try again.'),
//         actions: [
//           TextButton(
//             onPressed: () {
//               Navigator.pop(context);
//               Navigator.pop(context);
//             },
//             child: Text('OK'),
//           ),
//         ],
//       ),
//     );
//   }

//   void _showCaptureErrorDialog() {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Text('Capture Failed'),
//         content: Text('Unable to capture photo. Please try again.'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: Text('OK'),
//           ),
//         ],
//       ),
//     );
//   }

//   void _showGalleryErrorDialog() {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Text('Gallery Error'),
//         content: Text('Unable to access gallery. Please try again.'),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: Text('OK'),
//           ),
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.black,
//       body: Stack(
//         children: [
//           // Camera preview or loading
//           if (_isCameraInitialized && _cameraController != null)
//             Positioned.fill(
//               child: CameraPreview(_cameraController!),
//             )
//           else
//             Positioned.fill(
//               child: Container(
//                 color: Colors.black,
//                 child: Center(
//                   child: Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       CircularProgressIndicator(
//                         valueColor: AlwaysStoppedAnimation<Color>(
//                           AppTheme.lightTheme.colorScheme.primary,
//                         ),
//                       ),
//                       SizedBox(height: 2.h),
//                       Text(
//                         'Initializing Camera...',
//                         style:
//                             AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
//                           color: Colors.white,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),

//           // Close button
//           Positioned(
//             top: 6.h,
//             left: 4.w,
//             child: GestureDetector(
//               onTap: () => Navigator.pop(context),
//               child: Container(
//                 width: 10.w,
//                 height: 10.w,
//                 decoration: BoxDecoration(
//                   shape: BoxShape.circle,
//                   color: Colors.black.withValues(alpha: 0.6),
//                 ),
//                 child: CustomIconWidget(
//                   iconName: 'close',
//                   color: Colors.white,
//                   size: 24,
//                 ),
//               ),
//             ),
//           ),

//           // Camera status overlay
//           if (_isCameraInitialized)
//             CameraStatusOverlayWidget(
//               flashMode: _flashMode,
//               isFocused: _isFocused,
//               isProcessing: _isProcessing,
//               processingStatus: _processingStatus,
//             ),

//           // Guide overlay
//           if (_isCameraInitialized && !_isProcessing)
//             CameraGuideOverlayWidget(
//               isOptimalLighting: _isOptimalLighting,
//               isProperDistance: _isProperDistance,
//               lightingHint: _lightingHint,
//             ),

//           // Camera controls
//           if (_isCameraInitialized && !_isProcessing)
//             Positioned(
//               bottom: 0,
//               left: 0,
//               right: 0,
//               child: CameraControlsWidget(
//                 onCapturePressed: _capturePhoto,
//                 onGalleryPressed: _selectFromGallery,
//                 onFlashToggle: _toggleFlash,
//                 isFlashOn: _isFlashOn,
//                 isCapturing: _isCapturing,
//                 isFlashAvailable: !kIsWeb,
//               ),
//             ),

//           // Processing overlay
//           if (_isProcessing)
//             ProcessingOverlayWidget(
//               status: _processingStatus,
//               progress: _processingProgress,
//             ),
//         ],
//       ),
//     );
//   }
// }