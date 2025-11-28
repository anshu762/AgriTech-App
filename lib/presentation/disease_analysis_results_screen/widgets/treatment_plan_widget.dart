// import 'package:flutter/material.dart';

// class TreatmentPlanWidget extends StatelessWidget {
//   final Map<String, dynamic> diseaseInfo;
//   final String diseaseName;

//   const TreatmentPlanWidget({
//     Key? key,
//     required this.diseaseInfo,
//     required this.diseaseName,
//   }) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     final treatment = diseaseInfo['treatment'] ?? 'No treatment information available.';
//     final prevention = diseaseInfo['prevention'] ?? 'No prevention information available.';
//     final isHealthy = diseaseName.toLowerCase().contains('healthy');
    
//     return Card(
//       margin: const EdgeInsets.all(16),
//       elevation: 4,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Padding(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               children: [
//                 Container(
//                   padding: const EdgeInsets.all(10),
//                   decoration: BoxDecoration(
//                     color: Colors.green.shade100,
//                     shape: BoxShape.circle,
//                   ),
//                   child: Icon(
//                     Icons.medical_services,
//                     color: Colors.green.shade700,
//                     size: 28,
//                   ),
//                 ),
//                 const SizedBox(width: 12),
//                 const Text(
//                   'Treatment Plan',
//                   style: TextStyle(
//                     fontSize: 20,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.black87,
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 20),
            
//             if (!isHealthy) ...[
//               _buildTreatmentStep(
//                 number: 1,
//                 title: 'Immediate Action',
//                 content: treatment,
//                 color: Colors.red.shade50,
//                 borderColor: Colors.red.shade200,
//                 iconColor: Colors.red.shade700,
//                 icon: Icons.warning_amber_rounded,
//               ),
//               const SizedBox(height: 16),
//             ],
            
//             _buildTreatmentStep(
//               number: isHealthy ? 1 : 2,
//               title: isHealthy ? 'Continued Care' : 'Prevention',
//               content: prevention,
//               color: Colors.green.shade50,
//               borderColor: Colors.green.shade200,
//               iconColor: Colors.green.shade700,
//               icon: Icons.shield,
//             ),
            
//             if (!isHealthy) ...[
//               const SizedBox(height: 16),
//               Container(
//                 padding: const EdgeInsets.all(12),
//                 decoration: BoxDecoration(
//                   color: Colors.orange.shade50,
//                   borderRadius: BorderRadius.circular(8),
//                   border: Border.all(color: Colors.orange.shade300),
//                 ),
//                 child: Row(
//                   children: [
//                     Icon(Icons.warning, color: Colors.orange.shade700, size: 20),
//                     const SizedBox(width: 8),
//                     Expanded(
//                       child: Text(
//                         'Always wear protective equipment and follow label instructions when using fungicides or pesticides.',
//                         style: TextStyle(
//                           fontSize: 12,
//                           color: Colors.orange.shade900,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildTreatmentStep({
//     required int number,
//     required String title,
//     required String content,
//     required Color color,
//     required Color borderColor,
//     required Color iconColor,
//     required IconData icon,
//   }) {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: color,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: borderColor, width: 1.5),
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Container(
//                 width: 32,
//                 height: 32,
//                 decoration: BoxDecoration(
//                   color: iconColor,
//                   shape: BoxShape.circle,
//                 ),
//                 child: Center(
//                   child: Text(
//                     '$number',
//                     style: const TextStyle(
//                       color: Colors.white,
//                       fontWeight: FontWeight.bold,
//                       fontSize: 16,
//                     ),
//                   ),
//                 ),
//               ),
//               const SizedBox(width: 12),
//               Row(
//                 children: [
//                   Icon(icon, color: iconColor, size: 20),
//                   const SizedBox(width: 8),
//                   Text(
//                     title,
//                     style: TextStyle(
//                       fontSize: 16,
//                       fontWeight: FontWeight.bold,
//                       color: iconColor,
//                     ),
//                   ),
//                 ],
//               ),
//             ],
//           ),
//           const SizedBox(height: 12),
//           Text(
//             content,
//             style: TextStyle(
//               fontSize: 14,
//               color: Colors.grey.shade800,
//               height: 1.6,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }











import 'package:flutter/material.dart';

import '../../../core/app_export.dart';

class TreatmentPlanWidget extends StatefulWidget {
  final List<Map<String, dynamic>> treatmentSteps;

  const TreatmentPlanWidget({
    Key? key,
    required this.treatmentSteps,
  }) : super(key: key);

  @override
  State<TreatmentPlanWidget> createState() => _TreatmentPlanWidgetState();
}

class _TreatmentPlanWidgetState extends State<TreatmentPlanWidget> {
  int? _expandedIndex;

  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'eco':
        return Icons.eco;
      case 'nature':
        return Icons.nature;
      case 'science':
        return Icons.science;
      case 'warning':
        return Icons.warning_amber;
      case 'shield':
        return Icons.shield;
      case 'agriculture':
        return Icons.agriculture;
      case 'calendar_today':
        return Icons.calendar_today;
      case 'water_drop':
        return Icons.water_drop;
      case 'grass':
        return Icons.grass;
      case 'settings':
        return Icons.settings;
      case 'spray':
        return Icons.shower;
      case 'healing':
        return Icons.healing;
      case 'verified':
        return Icons.verified;
      default:
        return Icons.check_circle;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shadowColor: Colors.black.withValues(alpha: 0.1),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.white,
              Colors.green.shade50.withValues(alpha: 0.3),
            ],
          ),
        ),
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.medical_services,
                    size: 24,
                    color: AppTheme.lightTheme.primaryColor,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Treatment Plan',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        '${widget.treatmentSteps.length} recommended steps',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),

            // Treatment steps
            ListView.separated(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: widget.treatmentSteps.length,
              separatorBuilder: (context, index) => SizedBox(height: 12),
              itemBuilder: (context, index) {
                final step = widget.treatmentSteps[index];
                final isExpanded = _expandedIndex == index;
                
                return _buildTreatmentStep(
                  index,
                  step['stepNumber'] as int,
                  step['title'] as String,
                  step['description'] as String,
                  step['iconName'] as String,
                  step['color'] as Color,
                  step['isWarning'] as bool? ?? false,
                  isExpanded,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTreatmentStep(
    int index,
    int stepNumber,
    String title,
    String description,
    String iconName,
    Color color,
    bool isWarning,
    bool isExpanded,
  ) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          setState(() {
            _expandedIndex = isExpanded ? null : index;
          });
        },
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isExpanded
                  ? color
                  : color.withValues(alpha: 0.3),
              width: isExpanded ? 2 : 1,
            ),
          ),
          child: Column(
            children: [
              // Step header
              Padding(
                padding: EdgeInsets.all(16),
                child: Row(
                  children: [
                    // Step number badge
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: color,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: color.withValues(alpha: 0.3),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          stepNumber.toString(),
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 12),
                    
                    // Title
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                _getIconData(iconName),
                                size: 18,
                                color: color,
                              ),
                              SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  title,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15,
                                    color: color,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (!isExpanded) ...[
                            SizedBox(height: 4),
                            Text(
                              'Tap to view details',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    
                    // Expand icon
                    AnimatedRotation(
                      turns: isExpanded ? 0.5 : 0,
                      duration: Duration(milliseconds: 300),
                      child: Icon(
                        Icons.expand_more,
                        color: color,
                        size: 24,
                      ),
                    ),
                  ],
                ),
              ),

              // Expanded content
              AnimatedCrossFade(
                firstChild: SizedBox.shrink(),
                secondChild: Container(
                  width: double.infinity,
                  padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Divider(height: 1, color: color.withValues(alpha: 0.3)),
                      SizedBox(height: 12),
                      
                      Container(
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.info_outline,
                                  size: 16,
                                  color: color,
                                ),
                                SizedBox(width: 6),
                                Text(
                                  'Instructions',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: color,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 8),
                            Text(
                              description,
                              style: TextStyle(
                                fontSize: 14,
                                height: 1.5,
                                color: Colors.grey[800],
                              ),
                            ),
                          ],
                        ),
                      ),
                      
                      if (isWarning) ...[
                        SizedBox(height: 12),
                        Container(
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.orange.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: Colors.orange,
                              width: 1.5,
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.warning_amber_rounded,
                                size: 20,
                                color: Colors.orange,
                              ),
                              SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Safety Warning',
                                      style: TextStyle(
                                        color: Colors.orange.shade800,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Text(
                                      'Always wear protective equipment and follow label instructions when using chemical treatments.',
                                      style: TextStyle(
                                        color: Colors.orange.shade700,
                                        fontSize: 12,
                                        height: 1.4,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                crossFadeState: isExpanded
                    ? CrossFadeState.showSecond
                    : CrossFadeState.showFirst,
                duration: Duration(milliseconds: 300),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
