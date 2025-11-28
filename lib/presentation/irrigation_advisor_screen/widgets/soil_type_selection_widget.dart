import 'package:flutter/material.dart';

import '../../../core/app_export.dart';

class SoilTypeSelectionWidget extends StatelessWidget {
  final String? selectedSoilType;
  final Function(String) onSoilTypeSelected;

  const SoilTypeSelectionWidget({
    Key? key,
    required this.selectedSoilType,
    required this.onSoilTypeSelected,
  }) : super(key: key);

  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'layers':
        return Icons.layers;
      case 'eco':
        return Icons.eco;
      case 'grain':
        return Icons.grain;
      case 'info':
        return Icons.info;
      default:
        return Icons.circle;
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> soilTypes = [
      {
        'type': 'clay',
        'name': 'Clay Soil',
        'description': 'Heavy, water-retaining soil',
        'waterRetention': 'High',
        'color': Color(0xFF8D6E63),
        'icon': 'layers',
        'image':
            'https://images.unsplash.com/photo-1642714388464-9d350c8cff39',
        'semanticLabel':
            'Close-up view of dark brown clay soil with fine, compact texture and small cracks on the surface'
      },
      {
        'type': 'loam',
        'name': 'Loam Soil',
        'description': 'Balanced, ideal for most crops',
        'waterRetention': 'Medium',
        'color': Color(0xFF6D4C41),
        'icon': 'eco',
        'image':
            'https://images.unsplash.com/photo-1706225663100-1354e86470a2',
        'semanticLabel':
            'Rich dark brown loam soil with good texture, showing small organic particles and moderate moisture content'
      },
      {
        'type': 'sandy',
        'name': 'Sandy Soil',
        'description': 'Light, well-draining soil',
        'waterRetention': 'Low',
        'color': Color(0xFFD7CCC8),
        'icon': 'grain',
        'image':
            'https://images.unsplash.com/photo-1633449447912-91190b401e3a',
        'semanticLabel':
            'Light brown sandy soil with visible granular texture and loose, well-draining composition'
      },
    ];

    return Column(
      children: [
        Row(
          children: soilTypes.map((soil) {
            final bool isSelected = selectedSoilType == soil['type'];
            return Expanded(
              child: GestureDetector(
                onTap: () => onSoilTypeSelected(soil['type'] as String),
                child: AnimatedContainer(
                  duration: Duration(milliseconds: 300),
                  margin: EdgeInsets.symmetric(horizontal: 4),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected
                          ? AppTheme.lightTheme.primaryColor
                          : Colors.grey.shade300,
                      width: isSelected ? 2.5 : 1,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: AppTheme.lightTheme.primaryColor
                                  .withValues(alpha: 0.25),
                              blurRadius: 12,
                              offset: Offset(0, 4),
                            ),
                          ]
                        : [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ],
                  ),
                  child: Column(
                    children: [
                      // Soil image
                      Container(
                        height: 90,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius:
                              BorderRadius.vertical(top: Radius.circular(12)),
                        ),
                        child: Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(12)),
                              child: CustomImageWidget(
                                imageUrl: soil['image'] as String,
                                width: double.infinity,
                                height: 90,
                                fit: BoxFit.cover,
                                semanticLabel: soil['semanticLabel'] as String,
                              ),
                            ),
                            // Selected overlay
                            if (isSelected)
                              Positioned(
                                top: 8,
                                right: 8,
                                child: Container(
                                  padding: EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: AppTheme.lightTheme.primaryColor,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black
                                            .withValues(alpha: 0.3),
                                        blurRadius: 4,
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    Icons.check,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      
                      // Content
                      Padding(
                        padding: EdgeInsets.all(10),
                        child: Column(
                          children: [
                            // Icon
                            Container(
                              padding: EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? AppTheme.lightTheme.primaryColor
                                        .withValues(alpha: 0.1)
                                    : Colors.grey.shade100,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: isSelected
                                      ? AppTheme.lightTheme.primaryColor
                                          .withValues(alpha: 0.3)
                                      : Colors.grey.shade300,
                                  width: 1,
                                ),
                              ),
                              child: Icon(
                                _getIconData(soil['icon'] as String),
                                color: isSelected
                                    ? AppTheme.lightTheme.primaryColor
                                    : Colors.grey[600],
                                size: 20,
                              ),
                            ),
                            SizedBox(height: 8),
                            
                            // Name
                            Text(
                              soil['name'] as String,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.w600,
                                color: isSelected
                                    ? AppTheme.lightTheme.primaryColor
                                    : Colors.black87,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 4),
                            
                            // Description
                            Text(
                              soil['description'] as String,
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.grey[600],
                              ),
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            SizedBox(height: 8),
                            
                            // Water retention badge
                            Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: (soil['color'] as Color)
                                    .withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(6),
                                border: Border.all(
                                  color: (soil['color'] as Color)
                                      .withValues(alpha: 0.3),
                                  width: 1,
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.water_drop,
                                    size: 10,
                                    color: soil['color'] as Color,
                                  ),
                                  SizedBox(width: 3),
                                  Text(
                                    soil['waterRetention'] as String,
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: soil['color'] as Color,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }).toList(),
        ),
        
        // Info box
        if (selectedSoilType != null) ...[
          SizedBox(height: 16),
          AnimatedContainer(
            duration: Duration(milliseconds: 300),
            width: double.infinity,
            padding: EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppTheme.lightTheme.primaryColor.withValues(alpha: 0.1),
                  AppTheme.lightTheme.primaryColor.withValues(alpha: 0.05),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppTheme.lightTheme.primaryColor.withValues(alpha: 0.3),
                width: 1.5,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.primaryColor,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(
                    Icons.info,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Selected: ${soilTypes.firstWhere((soil) => soil['type'] == selectedSoilType)['name']}',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.lightTheme.primaryColor,
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        soilTypes.firstWhere((soil) =>
                                soil['type'] == selectedSoilType)['description']
                            as String,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[700],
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
    );
  }
}
