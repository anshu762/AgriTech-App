import 'package:flutter/material.dart';

import '../../../core/app_export.dart';

class CropTypeDropdownWidget extends StatelessWidget {
  final String? selectedCrop;
  final Function(String?) onChanged;
  final bool hasError;

  const CropTypeDropdownWidget({
    Key? key,
    required this.selectedCrop,
    required this.onChanged,
    this.hasError = false,
  }) : super(key: key);

  IconData _getCropIcon(String iconName) {
    switch (iconName) {
      case 'local_florist':
        return Icons.local_florist;
      case 'grass':
        return Icons.grass;
      case 'eco':
        return Icons.eco;
      case 'agriculture':
        return Icons.agriculture;
      case 'cloud':
        return Icons.cloud;
      case 'nature':
        return Icons.nature;
      case 'circle':
        return Icons.circle;
      case 'radio_button_unchecked':
        return Icons.radio_button_unchecked;
      default:
        return Icons.eco;
    }
  }

  Color _getWaterNeedColor(String waterNeed) {
    switch (waterNeed) {
      case 'Very High':
        return Colors.red;
      case 'High':
        return Colors.orange;
      case 'Medium':
        return Colors.blue;
      case 'Low':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> cropTypes = [
      {
        'value': 'tomato',
        'label': 'Tomato',
        'icon': 'local_florist',
        'waterNeed': 'High'
      },
      {
        'value': 'wheat',
        'label': 'Wheat',
        'icon': 'grass',
        'waterNeed': 'Medium'
      },
      {
        'value': 'rice',
        'label': 'Rice',
        'icon': 'eco',
        'waterNeed': 'Very High'
      },
      {
        'value': 'corn',
        'label': 'Corn',
        'icon': 'agriculture',
        'waterNeed': 'Medium'
      },
      {
        'value': 'cotton',
        'label': 'Cotton',
        'icon': 'cloud',
        'waterNeed': 'High'
      },
      {
        'value': 'sugarcane',
        'label': 'Sugarcane',
        'icon': 'nature',
        'waterNeed': 'Very High'
      },
      {
        'value': 'potato',
        'label': 'Potato',
        'icon': 'circle',
        'waterNeed': 'Medium'
      },
      {
        'value': 'onion',
        'label': 'Onion',
        'icon': 'radio_button_unchecked',
        'waterNeed': 'Low'
      },
    ];

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: hasError ? Colors.red : Colors.grey.shade300,
          width: hasError ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedCrop,
          hint: Padding(
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Row(
              children: [
                Icon(
                  Icons.agriculture,
                  color: Colors.grey[600],
                  size: 20,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Select Crop Type',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ),
              ],
            ),
          ),
          selectedItemBuilder: (context) {
            return cropTypes.map((crop) {
              return Padding(
                padding: EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: AppTheme.lightTheme.primaryColor
                            .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Icon(
                        _getCropIcon(crop['icon'] as String),
                        color: AppTheme.lightTheme.primaryColor,
                        size: 16,
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        crop['label'] as String,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              );
            }).toList();
          },
          isExpanded: true,
          icon: Padding(
            padding: EdgeInsets.only(right: 14),
            child: Icon(
              Icons.keyboard_arrow_down,
              color: Colors.grey[600],
              size: 22,
            ),
          ),
          dropdownColor: Colors.white,
          borderRadius: BorderRadius.circular(12),
          elevation: 8,
          menuMaxHeight: 450,
          items: cropTypes.map((crop) {
            final waterNeedColor = _getWaterNeedColor(crop['waterNeed'] as String);
            
            return DropdownMenuItem<String>(
              value: crop['value'] as String,
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        color: AppTheme.lightTheme.primaryColor
                            .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Icon(
                        _getCropIcon(crop['icon'] as String),
                        color: AppTheme.lightTheme.primaryColor,
                        size: 16,
                      ),
                    ),
                    SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            crop['label'] as String,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 2),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.water_drop,
                                size: 9,
                                color: waterNeedColor,
                              ),
                              SizedBox(width: 3),
                              Flexible(
                                child: Text(
                                  crop['waterNeed'] as String,
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: waterNeedColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    if (selectedCrop == crop['value']) ...[
                      SizedBox(width: 6),
                      Icon(
                        Icons.check_circle,
                        color: AppTheme.lightTheme.primaryColor,
                        size: 16,
                      ),
                    ],
                  ],
                ),
              ),
            );
          }).toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
