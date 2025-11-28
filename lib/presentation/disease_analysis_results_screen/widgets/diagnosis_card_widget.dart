// import 'package:flutter/material.dart';

// class DiagnosisCardWidget extends StatelessWidget {
//   final Map<String, dynamic> diseaseInfo;
//   final String diseaseName;

//   const DiagnosisCardWidget({
//     Key? key,
//     required this.diseaseInfo,
//     required this.diseaseName,
//   }) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     // Get REAL AI data
//     final name = diseaseInfo['name'] ?? diseaseName;
//     final description = diseaseInfo['description'] ?? 'No description available';
    
//     return Card(
//       margin: const EdgeInsets.all(16),
//       elevation: 4,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Padding(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Header
//             Row(
//               children: [
//                 Container(
//                   padding: const EdgeInsets.all(10),
//                   decoration: BoxDecoration(
//                     color: Colors.green.shade100,
//                     shape: BoxShape.circle,
//                   ),
//                   child: Icon(
//                     Icons.biotech,
//                     color: Colors.green.shade700,
//                     size: 28,
//                   ),
//                 ),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         'Diagnosis',
//                         style: TextStyle(
//                           fontSize: 16,
//                           color: Colors.grey.shade600,
//                           fontWeight: FontWeight.w500,
//                         ),
//                       ),
//                       const SizedBox(height: 4),
//                       Text(
//                         name,
//                         style: const TextStyle(
//                           fontSize: 20,
//                           fontWeight: FontWeight.bold,
//                           color: Colors.black87,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 20),
            
//             Container(
//               padding: const EdgeInsets.all(16),
//               decoration: BoxDecoration(
//                 color: Colors.blue.shade50,
//                 borderRadius: BorderRadius.circular(8),
//                 border: Border.all(color: Colors.blue.shade200),
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Row(
//                     children: [
//                       Icon(Icons.help_outline, color: Colors.blue.shade700, size: 20),
//                       const SizedBox(width: 8),
//                       Text(
//                         'Why this diagnosis?',
//                         style: TextStyle(
//                           fontSize: 16,
//                           fontWeight: FontWeight.bold,
//                           color: Colors.blue.shade900,
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 12),
//                   Text(
//                     description,
//                     style: TextStyle(
//                       fontSize: 14,
//                       color: Colors.grey.shade800,
//                       height: 1.5,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }









import 'package:flutter/material.dart';

import '../../../core/app_export.dart';

class DiagnosisCardWidget extends StatefulWidget {
  final String diseaseName;
  final double confidence;
  final String severity;
  final String explanation;
  final String? plantName;  // ✅ Add this
  final String? scientificName;  // ✅ Add this

  const DiagnosisCardWidget({
    Key? key,
    required this.diseaseName,
    required this.confidence,
    required this.severity,
    required this.explanation,
    this.plantName,  // ✅ Add this
    this.scientificName,  // ✅ Add this
  }) : super(key: key);

  @override
  State<DiagnosisCardWidget> createState() => _DiagnosisCardWidgetState();
}

class _DiagnosisCardWidgetState extends State<DiagnosisCardWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Color _getConfidenceColor() {
    if (widget.confidence >= 80) {
      return Colors.green;
    } else if (widget.confidence >= 60) {
      return Colors.orange;
    } else {
      return Colors.red;
    }
  }

  Color _getSeverityColor() {
    switch (widget.severity.toLowerCase()) {
      case 'low':
        return Colors.green;
      case 'moderate':
      case 'medium':
        return Colors.orange;
      case 'high':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  IconData _getSeverityIcon() {
    switch (widget.severity.toLowerCase()) {
      case 'low':
        return Icons.check_circle;
      case 'moderate':
      case 'medium':
        return Icons.warning_amber;
      case 'high':
        return Icons.error;
      default:
        return Icons.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Card(
        elevation: 4,
        shadowColor: Colors.black.withValues(alpha: 0.1),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Container(
          padding: EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Colors.white,
                Colors.grey.shade50,
              ],
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with disease name and icon
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.lightTheme.primaryColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.medical_services,
                      color: AppTheme.lightTheme.primaryColor,
                      size: 28,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      // children: [
                      //   Text(
                      //     'Diagnosis',
                      //     style: TextStyle(
                      //       fontSize: 12,
                      //       color: Colors.grey[600],
                      //       fontWeight: FontWeight.w500,
                      //     ),
                      //   ),
                      //   SizedBox(height: 4),
                      //   Text(
                      //     widget.diseaseName,
                      //     style: TextStyle(
                      //       fontSize: 18,
                      //       fontWeight: FontWeight.bold,
                      //       color: Colors.black87,
                      //     ),
                      //   ), 
                      // ],

                      
// In the build method, after the disease name, add:
children: [
  Text(
    'Diagnosis',
    style: TextStyle(
      fontSize: 18,
      color: Colors.black87,
      fontWeight: FontWeight.bold,
    ),
  ),
  SizedBox(height: 4),
  Text(
    "Disease: ${widget.diseaseName}",
    style: TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.bold,
      color: Colors.black87,
    ),
  ),
  // ✅ ADD PLANT NAME
  if (widget.plantName != null) ...[
    SizedBox(height: 4),
    Text(
      'Plant Name: ${widget.plantName}',
      style: TextStyle(
        fontSize: 15,
        color: Colors.black87,
        fontWeight: FontWeight.bold,
      ),
    ),
  ],
  // ✅ ADD SCIENTIFIC NAME
  if (widget.scientificName != null) ...[
    SizedBox(height: 2),
    Text(
      "Scientific Name: ${widget.scientificName!}",
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w500,
        color: Colors.black87,
        fontStyle: FontStyle.italic,
      ),
    ),
  ],
],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),

              // Confidence and severity metrics
              Row(
                children: [
                  Expanded(
                    child: _buildMetricCard(
                      'Confidence',
                      '${widget.confidence.toStringAsFixed(1)}%',
                      _getConfidenceColor(),
                      Icons.analytics,
                      true,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: _buildMetricCard(
                      'Severity',
                      widget.severity,
                      _getSeverityColor(),
                      _getSeverityIcon(),
                      false,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20),

              // Explanation section
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () {
                    setState(() {
                      _isExpanded = !_isExpanded;
                    });
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.blue.shade200,
                        width: 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.help_outline,
                              size: 22,
                              color: Colors.blue.shade700,
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Why this diagnosis?',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                  color: Colors.blue.shade900,
                                ),
                              ),
                            ),
                            Icon(
                              _isExpanded
                                  ? Icons.expand_less
                                  : Icons.expand_more,
                              color: Colors.blue.shade700,
                            ),
                          ],
                        ),
                        AnimatedCrossFade(
                          firstChild: SizedBox.shrink(),
                          secondChild: Padding(
                            padding: EdgeInsets.only(top: 12),
                            child: Text(
                              widget.explanation,
                              style: TextStyle(
                                fontSize: 14,
                                height: 1.6,
                                color: Colors.grey.shade700,
                              ),
                            ),
                          ),
                          crossFadeState: _isExpanded
                              ? CrossFadeState.showSecond
                              : CrossFadeState.showFirst,
                          duration: Duration(milliseconds: 300),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMetricCard(
    String label,
    String value,
    Color color,
    IconData icon,
    bool isPercentage,
  ) {
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withValues(alpha: 0.3),
          width: 2,
        ),
      ),
      child: Column(
        children: [
          // Icon
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 24,
              color: color,
            ),
          ),
          SizedBox(height: 10),
          
          // Label
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 4),
          
          // Value
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              color: color,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          
          // Progress indicator for confidence
          if (isPercentage) ...[
            SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: widget.confidence / 100,
                backgroundColor: color.withValues(alpha: 0.2),
                valueColor: AlwaysStoppedAnimation(color),
                minHeight: 4,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
