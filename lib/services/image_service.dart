import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;

class ImageService {
  /// Convert blob URL to base64 string (for web platform)
  Future<String?> blobToBase64(String blobUrl) async {
    try {
      print('🔄 Converting blob URL to base64...');
      final response = await http.get(Uri.parse(blobUrl));
      
      if (response.statusCode == 200) {
        final bytes = response.bodyBytes;
        final base64String = base64Encode(bytes);
        print('✅ Blob converted successfully: ${base64String.length} chars');
        return 'data:image/jpeg;base64,$base64String';
      }
      
      print('❌ Blob fetch failed: ${response.statusCode}');
      return null;
    } catch (e) {
      print('❌ Blob conversion error: $e');
      return null;
    }
  }
  
  /// Convert network image URL to base64 string
  Future<String?> networkToBase64(String imageUrl) async {
    try {
      print('🔄 Downloading network image...');
      final response = await http.get(Uri.parse(imageUrl));
      
      if (response.statusCode == 200) {
        final bytes = response.bodyBytes;
        final base64String = base64Encode(bytes);
        print('✅ Network image converted: ${base64String.length} chars');
        return 'data:image/jpeg;base64,$base64String';
      }
      
      print('❌ Network fetch failed: ${response.statusCode}');
      return null;
    } catch (e) {
      print('❌ Network conversion error: $e');
      return null;
    }
  }
  
  /// Get image bytes from base64 or network URL
  Future<Uint8List?> getImageBytes(String imageUrl) async {
    try {
      if (imageUrl.startsWith('data:image')) {
        // Base64 string
        final base64String = imageUrl.split(',').last;
        return base64Decode(base64String);
      } else if (imageUrl.startsWith('http')) {
        // Network URL
        final response = await http.get(Uri.parse(imageUrl));
        if (response.statusCode == 200) {
          return response.bodyBytes;
        }
      }
      return null;
    } catch (e) {
      print('❌ Error getting image bytes: $e');
      return null;
    }
  }
}














// import 'dart:convert';
// import 'dart:typed_data';
// import 'package:http/http.dart' as http;
// import 'package:flutter/foundation.dart' show kIsWeb;

// class ImageService {
//   /// Convert blob URL to base64 string (for storage in Firestore)
//   Future<String?> blobToBase64(String blobUrl) async {
//     try {
//       print('🔄 Converting blob to base64...');
      
//       // Fetch the blob URL
//       final response = await http.get(Uri.parse(blobUrl));
//       if (response.statusCode == 200) {
//         // Convert to base64
//         final base64String = base64Encode(response.bodyBytes);
//         final dataUrl = 'data:image/jpeg;base64,$base64String';
        
//         print('✅ Image converted to base64 (${base64String.length} chars)');
//         return dataUrl;
//       } else {
//         print('❌ Failed to fetch blob: ${response.statusCode}');
//         return null;
//       }
//     } catch (e) {
//       print('❌ Error converting blob to base64: $e');
//       return null;
//     }
//   }

//   /// Get image bytes from base64 string (for display)
//   Uint8List? base64ToBytes(String base64String) {
//     try {
//       // Remove data URL prefix if present
//       final base64Data = base64String.contains(',')
//           ? base64String.split(',')[1]
//           : base64String;
      
//       return base64Decode(base64Data);
//     } catch (e) {
//       print('❌ Error decoding base64: $e');
//       return null;
//     }
//   }

//   /// Check if string is a base64 data URL
//   bool isBase64DataUrl(String url) {
//     return url.startsWith('data:image');
//   }

//   /// Check if string is a blob URL
//   bool isBlobUrl(String url) {
//     return url.startsWith('blob:');
//   }
// }
