import 'dart:convert';
import 'package:flutter/material.dart';

class ImageViewerWidget extends StatelessWidget {
  final String? originalImageUrl;
  final String? heatmapImageUrl;
  final VoidCallback? onRetake;

  const ImageViewerWidget({
    Key? key,
    this.originalImageUrl,
    this.heatmapImageUrl,
    this.onRetake,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 300,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.grey[200],
        borderRadius: BorderRadius.circular(16),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          fit: StackFit.expand,
          children: [
            _buildImage(originalImageUrl ?? heatmapImageUrl),
            if (onRetake != null)
              Positioned(
                top: 16,
                right: 16,
                child: FloatingActionButton(
                  mini: true,
                  backgroundColor: Colors.white,
                  onPressed: onRetake,
                  child: Icon(Icons.camera_alt, color: Colors.black87),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildImage(String? imageUrl) {
    if (imageUrl == null || imageUrl.isEmpty) {
      print('⚠️ No image URL provided');
      return _buildPlaceholder('No image available');
    }

    print('🖼️ Loading image: ${imageUrl.substring(0, imageUrl.length > 50 ? 50 : imageUrl.length)}...');

    // ✅ Priority 1: Base64 images (stored in Firestore)
    if (imageUrl.startsWith('data:image')) {
      try {
        final base64String = imageUrl.split(',').last;
        final bytes = base64Decode(base64String);
        
        print('✅ Decoded base64 image: ${bytes.length} bytes');
        
        return Image.memory(
          bytes,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            print('❌ Base64 image decode error: $error');
            return _buildPlaceholder('Image decode failed');
          },
        );
      } catch (e) {
        print('❌ Base64 decode exception: $e');
        return _buildPlaceholder('Invalid image format');
      }
    }

    // ✅ Priority 2: Blob URLs (only work during camera session)
    if (imageUrl.startsWith('blob:')) {
      print('📷 Blob URL detected (temporary)');
      
      return Image.network(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          print('❌ Blob URL expired or invalid');
          return _buildPlaceholder('Image expired\nPlease retake photo');
        },
      );
    }

    // ✅ Priority 3: HTTP/HTTPS URLs
    if (imageUrl.startsWith('http://') || imageUrl.startsWith('https://')) {
      print('🌐 Loading network image');
      
      return Image.network(
        imageUrl,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) {
            print('✅ Network image loaded successfully');
            return child;
          }
          
          final progress = loadingProgress.expectedTotalBytes != null
              ? loadingProgress.cumulativeBytesLoaded /
                  loadingProgress.expectedTotalBytes!
              : null;
          
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(value: progress),
                SizedBox(height: 8),
                Text(
                  'Loading image...',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          print('❌ Network image error: $error');
          
          // Check if it's the HTML error
          if (error.toString().contains('Failed to detect image file format')) {
            return _buildPlaceholder('Invalid image URL\nImage was not saved properly');
          }
          
          return _buildPlaceholder('Failed to load image\nCheck internet connection');
        },
      );
    }

    // ❌ Unknown format
    print('❌ Unknown image format: $imageUrl');
    return _buildPlaceholder('Unsupported image format');
  }

  Widget _buildPlaceholder(String message) {
    return Container(
      color: Colors.grey[300],
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.image_not_supported,
              size: 48,
              color: Colors.grey[600],
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                message,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey[700],
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}









// import 'dart:convert';
// import 'package:flutter/foundation.dart';
// import 'package:flutter/material.dart';

// class ImageViewerWidget extends StatelessWidget {
//   final String? originalImageUrl;
//   final String? heatmapImageUrl;
//   final VoidCallback? onRetake;

//   const ImageViewerWidget({
//     Key? key,
//     this.originalImageUrl,
//     this.heatmapImageUrl,
//     this.onRetake,
//   }) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       height: 300,
//       width: double.infinity,
//       decoration: BoxDecoration(
//         color: Colors.grey[200],
//         borderRadius: BorderRadius.circular(16),
//       ),
//       child: ClipRRect(
//         borderRadius: BorderRadius.circular(16),
//         child: Stack(
//           fit: StackFit.expand,
//           children: [
//             // ✅ FIXED: Pass only 1 argument
//             _buildImage(originalImageUrl ?? heatmapImageUrl),
//             if (onRetake != null)
//               Positioned(
//                 top: 16,
//                 right: 16,
//                 child: FloatingActionButton(
//                   mini: true,
//                   backgroundColor: Colors.white,
//                   onPressed: onRetake,
//                   child: Icon(Icons.camera_alt, color: Colors.black87),
//                 ),
//               ),
//           ],
//         ),
//       ),
//     );
//   }

//   // ✅ FIXED: Only 1 parameter
//   Widget _buildImage(String? imageUrl) {
//     if (imageUrl == null || imageUrl.isEmpty) {
//       return _buildPlaceholder();
//     }

//     // ✅ Handle base64 images
//     if (imageUrl.startsWith('data:image')) {
//       try {
//         final base64String = imageUrl.split(',').last;
//         final bytes = base64Decode(base64String);
        
//         return Image.memory(
//           bytes,
//           fit: BoxFit.cover,
//           errorBuilder: (context, error, stackTrace) {
//             print('❌ Base64 image error: $error');
//             return _buildPlaceholder();
//           },
//         );
//       } catch (e) {
//         print('❌ Base64 decode error: $e');
//         return _buildPlaceholder();
//       }
//     }

//     // ✅ Handle network images
//     if (imageUrl.startsWith('http')) {
//       return Image.network(
//         imageUrl,
//         fit: BoxFit.cover,
//         loadingBuilder: (context, child, loadingProgress) {
//           if (loadingProgress == null) return child;
//           return Center(
//             child: CircularProgressIndicator(
//               value: loadingProgress.expectedTotalBytes != null
//                   ? loadingProgress.cumulativeBytesLoaded /
//                       loadingProgress.expectedTotalBytes!
//                   : null,
//             ),
//           );
//         },
//         errorBuilder: (context, error, stackTrace) {
//           print('❌ Network image error: $error');
//           return _buildPlaceholder();
//         },
//       );
//     }

//     // ✅ Handle blob URLs (fallback)
//     if (imageUrl.startsWith('blob:')) {
//       return Image.network(
//         imageUrl,
//         fit: BoxFit.cover,
//         errorBuilder: (context, error, stackTrace) {
//           print('❌ Blob image error: $error');
//           return _buildPlaceholder();
//         },
//       );
//     }

//     return _buildPlaceholder();
//   }

//   Widget _buildPlaceholder() {
//     return Container(
//       color: Colors.grey[300],
//       child: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(
//               Icons.image_not_supported,
//               size: 48,
//               color: Colors.grey[600],
//             ),
//             const SizedBox(height: 8),
//             Text(
//               'Failed to load image',
//               style: TextStyle(
//                 color: Colors.grey[600],
//                 fontSize: 12,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildErrorWidget() {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Icon(Icons.broken_image, size: 80, color: Colors.grey[400]),
//           SizedBox(height: 16),
//           Text(
//             'Failed to load image',
//             style: TextStyle(color: Colors.grey[600]),
//           ),
//         ],
//       ),
//     );
//   }
// }
