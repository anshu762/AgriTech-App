import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import '../../../core/app_export.dart';
import '../../../services/firestore_service.dart';
import 'dart:math';

class FieldRecordCardWidget extends StatelessWidget {
  final Map<String, dynamic> record;
  final VoidCallback? onTap;
  final VoidCallback? onViewDetails;
  final VoidCallback? onShare;
  final VoidCallback? onDelete;
  final VoidCallback? onAddNotes;
  final VoidCallback? onMarkTreated;
  final VoidCallback? onDuplicate;
  final bool isSelected;
  final VoidCallback? onSelectionChanged;

  const FieldRecordCardWidget({
    Key? key,
    required this.record,
    this.onTap,
    this.onViewDetails,
    this.onShare,
    this.onDelete,
    this.onAddNotes,
    this.onMarkTreated,
    this.onDuplicate,
    this.isSelected = false,
    this.onSelectionChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final dynamic confidenceValue = record['confidence'] ?? 0;
    final int confidence = (confidenceValue is double) 
        ? confidenceValue.round() 
        : (confidenceValue as int? ?? 0);
    
    final String severity = record['severity']?.toString() ?? 'Medium';
    final bool isTreated = record['isTreated'] == true;

    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Slidable(
        key: ValueKey(record['id']),
        endActionPane: ActionPane(
          motion: ScrollMotion(),
          children: [
            SlidableAction(
              onPressed: (context) => onShare?.call(),
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              icon: Icons.share,
              label: 'Share',
            ),
            SlidableAction(
              onPressed: (context) => onDelete?.call(),
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              icon: Icons.delete,
              label: 'Delete',
            ),
          ],
        ),
        child: InkWell(
          onTap: onTap,
          onLongPress: onSelectionChanged,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            constraints: BoxConstraints(
              minHeight: 120,
              maxHeight: 200,
            ),
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppTheme.lightTheme.primaryColor.withValues(alpha: 0.1)
                  : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected
                    ? AppTheme.lightTheme.primaryColor
                    : Colors.grey.withValues(alpha: 0.2),
                width: isSelected ? 2 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.grey.withValues(alpha: 0.1),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: _buildImage(),
                  ),
                ),
                
                SizedBox(width: 16),
                
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              record['cropType'] ?? 'Unknown',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (isTreated)
                            Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.green.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'Treated',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Color(0xFF2E7D32),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      ),
                      
                      SizedBox(height: 4),
                      
                      Text(
                        record['diseaseName'] ?? 'Unknown Disease',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[700],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      
                      SizedBox(height: 8),
                      
                      Row(
                        children: [
                          Icon(Icons.calendar_today,
                              size: 14, color: Colors.grey[600]),
                          SizedBox(width: 4),
                          Text(
                            record['date'] ?? 'Unknown date',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                          SizedBox(width: 16),
                          _buildSeverityBadge(severity),
                        ],
                      ),
                      
                      SizedBox(height: 8),
                      
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              height: 6,
                              decoration: BoxDecoration(
                                color: Colors.grey.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(3),
                              ),
                              child: FractionallySizedBox(
                                alignment: Alignment.centerLeft,
                                widthFactor: confidence / 100,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: _getConfidenceColor(confidence),
                                    borderRadius: BorderRadius.circular(3),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 8),
                          Text(
                            '$confidence%',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: _getConfidenceColor(confidence),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                
                if (isSelected)
                  Icon(
                    Icons.check_circle,
                    color: AppTheme.lightTheme.primaryColor,
                    size: 24,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }


Widget _buildImage() {
  final imageUrl = record['imageUrl'];
  
  print('🖼️ Building image for record: ${record['id']}');
  print('📷 Image URL type: ${imageUrl?.toString().substring(0, 50)}...');
  
  // Handle null or empty
  if (imageUrl == null || imageUrl.toString().isEmpty) {
    print('❌ No image URL found');
    return Icon(Icons.image, size: 40, color: Colors.grey);
  }

  // Handle base64 data URLs
  if (imageUrl.toString().startsWith('data:image')) {
    print('✅ Detected base64 image');
    try {
      final base64String = imageUrl.toString().split(',')[1];
      final bytes = base64Decode(base64String);
      print('✅ Successfully decoded ${bytes.length} bytes');
      return Image.memory(
        bytes,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          print('❌ Error loading base64 image: $error');
          return Icon(Icons.broken_image, size: 40, color: Colors.grey);
        },
      );
    } catch (e) {
      print('❌ Error decoding base64: $e');
      return Icon(Icons.broken_image, size: 40, color: Colors.grey);
    }
  }

  // Handle network URLs
  print('🌐 Loading network image');
  return Image.network(
    imageUrl,
    fit: BoxFit.cover,
    errorBuilder: (context, error, stackTrace) {
      print('❌ Error loading network image: $error');
      return Icon(Icons.broken_image, size: 40, color: Colors.grey);
    },
    loadingBuilder: (context, child, loadingProgress) {
      if (loadingProgress == null) return child;
      return Center(
        child: CircularProgressIndicator(
          value: loadingProgress.expectedTotalBytes != null
              ? loadingProgress.cumulativeBytesLoaded /
                  loadingProgress.expectedTotalBytes!
              : null,
          strokeWidth: 2,
        ),
      );
    },
  );
}


  Widget _buildSeverityBadge(String severity) {
    Color bgColor;
    Color textColor;
    
    switch (severity.toLowerCase()) {
      case 'high':
      case 'critical':
        bgColor = Colors.red.withValues(alpha: 0.1);
        textColor = Color(0xFFC62828);
        break;
      case 'medium':
        bgColor = Colors.orange.withValues(alpha: 0.1);
        textColor = Color(0xFFE65100);
        break;
      case 'low':
        bgColor = Colors.green.withValues(alpha: 0.1);
        textColor = Color(0xFF2E7D32);
        break;
      default:
        bgColor = Colors.grey.withValues(alpha: 0.1);
        textColor = Color(0xFF616161);
    }

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        severity,
        style: TextStyle(
          fontSize: 11,
          color: textColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Color _getConfidenceColor(int confidence) {
    if (confidence >= 80) return Color(0xFF2E7D32);
    if (confidence >= 60) return Color(0xFFE65100);
    return Color(0xFFC62828);
  }
}










// import 'package:flutter/material.dart';
// import 'package:flutter_slidable/flutter_slidable.dart';

// import '../../../core/app_export.dart';

// class FieldRecordCardWidget extends StatelessWidget {
//   final Map<String, dynamic> record;
//   final VoidCallback? onTap;
//   final VoidCallback? onViewDetails;
//   final VoidCallback? onShare;
//   final VoidCallback? onDelete;
//   final VoidCallback? onAddNotes;
//   final VoidCallback? onMarkTreated;
//   final VoidCallback? onDuplicate;
//   final bool isSelected;
//   final VoidCallback? onSelectionChanged;

//   const FieldRecordCardWidget({
//     Key? key,
//     required this.record,
//     this.onTap,
//     this.onViewDetails,
//     this.onShare,
//     this.onDelete,
//     this.onAddNotes,
//     this.onMarkTreated,
//     this.onDuplicate,
//     this.isSelected = false,
//     this.onSelectionChanged,
//   }) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     final confidence = record['confidence'] ?? 0;
//     final severity = record['severity'] ?? 'Medium';

//     return Container(
//       margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//       child: Slidable(
//         key: ValueKey(record['id']),
//         startActionPane: ActionPane(
//           motion: const StretchMotion(),
//           extentRatio: 0.6,
//           children: [
//             SlidableAction(
//               onPressed: (_) => onViewDetails?.call(),
//               backgroundColor: AppTheme.lightTheme.primaryColor,
//               foregroundColor: Colors.white,
//               icon: Icons.visibility,
//               label: 'View',
//               borderRadius: BorderRadius.only(
//                 topLeft: Radius.circular(16),
//                 bottomLeft: Radius.circular(16),
//               ),
//             ),
//             SlidableAction(
//               onPressed: (_) => onShare?.call(),
//               backgroundColor: Colors.blue,
//               foregroundColor: Colors.white,
//               icon: Icons.share,
//               label: 'Share',
//             ),
//             SlidableAction(
//               onPressed: (_) => onDelete?.call(),
//               backgroundColor: Colors.red,
//               foregroundColor: Colors.white,
//               icon: Icons.delete,
//               label: 'Delete',
//             ),
//           ],
//         ),
//         endActionPane: ActionPane(
//           motion: const StretchMotion(),
//           extentRatio: 0.6,
//           children: [
//             SlidableAction(
//               onPressed: (_) => onAddNotes?.call(),
//               backgroundColor: Colors.orange,
//               foregroundColor: Colors.white,
//               icon: Icons.note_add,
//               label: 'Notes',
//             ),
//             SlidableAction(
//               onPressed: (_) => onMarkTreated?.call(),
//               backgroundColor: Colors.green,
//               foregroundColor: Colors.white,
//               icon: Icons.check_circle,
//               label: 'Treated',
//             ),
//             SlidableAction(
//               onPressed: (_) => onDuplicate?.call(),
//               backgroundColor: Colors.purple,
//               foregroundColor: Colors.white,
//               icon: Icons.content_copy,
//               label: 'Copy',
//               borderRadius: BorderRadius.only(
//                 topRight: Radius.circular(16),
//                 bottomRight: Radius.circular(16),
//               ),
//             ),
//           ],
//         ),
//         child: Material(
//           color: Colors.transparent,
//           child: InkWell(
//             onTap: onTap,
//             onLongPress: onSelectionChanged,
//             borderRadius: BorderRadius.circular(16),
//             child: Container(
//               decoration: BoxDecoration(
//                 color: isSelected
//                     ? AppTheme.lightTheme.primaryColor.withValues(alpha: 0.08)
//                     : Colors.white,
//                 borderRadius: BorderRadius.circular(16),
//                 border: isSelected
//                     ? Border.all(
//                         color: AppTheme.lightTheme.primaryColor,
//                         width: 2,
//                       )
//                     : null,
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withValues(alpha: 0.08),
//                     blurRadius: 8,
//                     offset: Offset(0, 2),
//                   ),
//                 ],
//               ),
//               child: Column(
//                 children: [
//                   // Main Content
//                   Padding(
//                     padding: EdgeInsets.all(12),
//                     child: Row(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         // Image with severity indicator
//                         Stack(
//                           children: [
//                             // Crop Image
//                             Container(
//                               width: 90,
//                               height: 90,
//                               decoration: BoxDecoration(
//                                 borderRadius: BorderRadius.circular(12),
//                                 color: Colors.grey[200],
//                               ),
//                               child: ClipRRect(
//                                 borderRadius: BorderRadius.circular(12),
//                                 child: CustomImageWidget(
//                                   imageUrl: record['imageUrl'] ?? '',
//                                   width: 90,
//                                   height: 90,
//                                   fit: BoxFit.cover,
//                                   semanticLabel: record['semanticLabel'] ??
//                                       'Crop image showing disease symptoms',
//                                 ),
//                               ),
//                             ),
//                             // Severity Badge
//                             Positioned(
//                               top: 6,
//                               right: 6,
//                               child: Container(
//                                 padding: EdgeInsets.symmetric(
//                                     horizontal: 8, vertical: 4),
//                                 decoration: BoxDecoration(
//                                   color: _getSeverityColor(severity),
//                                   borderRadius: BorderRadius.circular(8),
//                                   boxShadow: [
//                                     BoxShadow(
//                                       color: Colors.black.withValues(alpha: 0.2),
//                                       blurRadius: 4,
//                                     ),
//                                   ],
//                                 ),
//                                 child: Text(
//                                   severity,
//                                   style: TextStyle(
//                                     color: Colors.white,
//                                     fontSize: 10,
//                                     fontWeight: FontWeight.bold,
//                                   ),
//                                 ),
//                               ),
//                             ),
//                           ],
//                         ),
//                         SizedBox(width: 12),

//                         // Record Details
//                         Expanded(
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               // Header Row with Crop Type and Status
//                               Row(
//                                 children: [
//                                   Expanded(
//                                     child: Text(
//                                       record['cropType'] ?? 'Unknown Crop',
//                                       style: TextStyle(
//                                         fontSize: 17,
//                                         fontWeight: FontWeight.bold,
//                                         color: Colors.black87,
//                                       ),
//                                       overflow: TextOverflow.ellipsis,
//                                     ),
//                                   ),
//                                   if (record['isTreated'] == true)
//                                     Container(
//                                       padding: EdgeInsets.symmetric(
//                                           horizontal: 8, vertical: 4),
//                                       decoration: BoxDecoration(
//                                         color: Colors.green
//                                             .withValues(alpha: 0.15),
//                                         borderRadius: BorderRadius.circular(6),
//                                         border: Border.all(
//                                             color: Colors.green, width: 1.5),
//                                       ),
//                                       child: Row(
//                                         mainAxisSize: MainAxisSize.min,
//                                         children: [
//                                           Icon(Icons.check_circle,
//                                               size: 12, color: Colors.green),
//                                           SizedBox(width: 4),
//                                           Text(
//                                             'Treated',
//                                             style: TextStyle(
//                                               color: Colors.green,
//                                               fontSize: 11,
//                                               fontWeight: FontWeight.w600,
//                                             ),
//                                           ),
//                                         ],
//                                       ),
//                                     ),
//                                 ],
//                               ),
//                               SizedBox(height: 6),

//                               // Disease Name with Icon
//                               Row(
//                                 children: [
//                                   Icon(
//                                     Icons.warning_amber_rounded,
//                                     size: 16,
//                                     color: _getSeverityColor(severity),
//                                   ),
//                                   SizedBox(width: 4),
//                                   Expanded(
//                                     child: Text(
//                                       record['diseaseName'] ??
//                                           'Disease Detection',
//                                       style: TextStyle(
//                                         fontSize: 14,
//                                         color: Colors.grey[700],
//                                         fontWeight: FontWeight.w500,
//                                       ),
//                                       overflow: TextOverflow.ellipsis,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                               SizedBox(height: 8),

//                               // Confidence Level with Progress Bar
//                               Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Row(
//                                     mainAxisAlignment:
//                                         MainAxisAlignment.spaceBetween,
//                                     children: [
//                                       Text(
//                                         'Confidence',
//                                         style: TextStyle(
//                                           fontSize: 12,
//                                           color: Colors.grey[600],
//                                         ),
//                                       ),
//                                       Container(
//                                         padding: EdgeInsets.symmetric(
//                                             horizontal: 8, vertical: 2),
//                                         decoration: BoxDecoration(
//                                           color: _getConfidenceColor(confidence)
//                                               .withValues(alpha: 0.15),
//                                           borderRadius:
//                                               BorderRadius.circular(6),
//                                         ),
//                                         child: Text(
//                                           '$confidence%',
//                                           style: TextStyle(
//                                             color:
//                                                 _getConfidenceColor(confidence),
//                                             fontSize: 12,
//                                             fontWeight: FontWeight.bold,
//                                           ),
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                   SizedBox(height: 4),
//                                   ClipRRect(
//                                     borderRadius: BorderRadius.circular(4),
//                                     child: LinearProgressIndicator(
//                                       value: confidence / 100,
//                                       backgroundColor:
//                                           Colors.grey.withValues(alpha: 0.2),
//                                       valueColor: AlwaysStoppedAnimation(
//                                         _getConfidenceColor(confidence),
//                                       ),
//                                       minHeight: 6,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ],
//                           ),
//                         ),

//                         // Selection Indicator
//                         if (isSelected)
//                           Container(
//                             width: 28,
//                             height: 28,
//                             decoration: BoxDecoration(
//                               color: AppTheme.lightTheme.primaryColor,
//                               shape: BoxShape.circle,
//                               boxShadow: [
//                                 BoxShadow(
//                                   color: AppTheme.lightTheme.primaryColor
//                                       .withValues(alpha: 0.3),
//                                   blurRadius: 8,
//                                   spreadRadius: 2,
//                                 ),
//                               ],
//                             ),
//                             child: Icon(
//                               Icons.check,
//                               size: 18,
//                               color: Colors.white,
//                             ),
//                           ),
//                       ],
//                     ),
//                   ),

//                   // Footer with Date and Location
//                   Container(
//                     padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//                     decoration: BoxDecoration(
//                       color: Colors.grey[50],
//                       borderRadius: BorderRadius.only(
//                         bottomLeft: Radius.circular(16),
//                         bottomRight: Radius.circular(16),
//                       ),
//                     ),
//                     child: Row(
//                       children: [
//                         Icon(Icons.calendar_today,
//                             size: 14, color: Colors.grey[600]),
//                         SizedBox(width: 6),
//                         Text(
//                           record['date'] ?? '',
//                           style: TextStyle(
//                             fontSize: 12,
//                             color: Colors.grey[700],
//                             fontWeight: FontWeight.w500,
//                           ),
//                         ),
//                         if (record['location'] != null) ...[
//                           SizedBox(width: 12),
//                           Icon(Icons.location_on,
//                               size: 14, color: Colors.grey[600]),
//                           SizedBox(width: 6),
//                           Expanded(
//                             child: Text(
//                               record['location'] ?? '',
//                               style: TextStyle(
//                                 fontSize: 12,
//                                 color: Colors.grey[700],
//                                 fontWeight: FontWeight.w500,
//                               ),
//                               overflow: TextOverflow.ellipsis,
//                             ),
//                           ),
//                         ],
//                         // Quick action icon
//                         Icon(Icons.chevron_right,
//                             size: 20, color: Colors.grey[400]),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Color _getConfidenceColor(int confidence) {
//     if (confidence >= 80) {
//       return Colors.green;
//     } else if (confidence >= 60) {
//       return Colors.orange;
//     } else {
//       return Colors.red;
//     }
//   }

//   Color _getSeverityColor(String severity) {
//     switch (severity.toLowerCase()) {
//       case 'high':
//         return Colors.red;
//       case 'medium':
//         return Colors.orange;
//       case 'low':
//         return Colors.green;
//       default:
//         return Colors.grey;
//     }
//   }
// }
