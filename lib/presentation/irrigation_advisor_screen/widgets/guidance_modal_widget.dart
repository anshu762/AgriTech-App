import 'package:flutter/material.dart';

import '../../../core/app_export.dart';

class GuidanceModalWidget extends StatelessWidget {
  const GuidanceModalWidget({Key? key}) : super(key: key);

  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'help_outline':
        return Icons.help_outline;
      case 'close':
        return Icons.close;
      case 'agriculture':
        return Icons.agriculture;
      case 'crop_landscape':
        return Icons.crop_landscape;
      case 'layers':
        return Icons.layers;
      case 'wb_sunny':
        return Icons.wb_sunny;
      case 'schedule':
        return Icons.schedule;
      case 'eco':
        return Icons.eco;
      default:
        return Icons.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(maxHeight: screenHeight * 0.85),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 20,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Handle bar
          Container(
            width: 40,
            height: 4,
            margin: EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Header
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.primaryColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.help_outline,
                    color: AppTheme.lightTheme.primaryColor,
                    size: 24,
                  ),
                ),
                SizedBox(width: 12),
                Text(
                  'Irrigation Guidance',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                Spacer(),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(
                    Icons.close,
                    color: Colors.grey[600],
                    size: 24,
                  ),
                ),
              ],
            ),
          ),

          Divider(height: 1, color: Colors.grey[300]),

          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildGuidanceSection(
                    icon: 'agriculture',
                    title: 'Crop Selection',
                    content:
                        'Choose your crop type carefully as different crops have varying water requirements. Rice and sugarcane need more water, while crops like onion require less frequent irrigation.',
                  ),
                  SizedBox(height: 20),
                  
                  _buildGuidanceSection(
                    icon: 'crop_landscape',
                    title: 'Field Area Measurement',
                    content:
                        'Measure your field area accurately. You can use GPS apps or traditional measurement methods. Convert between hectares and acres: 1 hectare = 2.47 acres.',
                  ),
                  SizedBox(height: 20),
                  
                  _buildGuidanceSection(
                    icon: 'layers',
                    title: 'Soil Type Identification',
                    content:
                        'Clay soil retains water longer but drains slowly. Sandy soil drains quickly but needs frequent watering. Loam soil is ideal for most crops with balanced drainage.',
                  ),
                  SizedBox(height: 20),
                  
                  _buildGuidanceSection(
                    icon: 'wb_sunny',
                    title: 'Weather Considerations',
                    content:
                        'Hot, sunny weather increases water evaporation. Humid conditions reduce water loss. Recent rainfall reduces immediate irrigation needs. Always check weather forecasts.',
                  ),
                  SizedBox(height: 20),
                  
                  _buildGuidanceSection(
                    icon: 'schedule',
                    title: 'Best Practices',
                    content:
                        'Water early morning (6-8 AM) or late evening (6-8 PM) to minimize evaporation. Avoid watering during hot midday hours. Check soil moisture before watering.',
                  ),
                  SizedBox(height: 24),
                  
                  // Water Conservation Tips Box
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(16),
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: AppTheme.lightTheme.primaryColor,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Icon(
                                Icons.eco,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                            SizedBox(width: 10),
                            Text(
                              'Water Conservation Tips',
                              style: TextStyle(
                                fontSize: 15,
                                color: AppTheme.lightTheme.primaryColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12),
                        _buildBulletPoint('Use drip irrigation for water efficiency'),
                        _buildBulletPoint('Mulch around plants to retain moisture'),
                        _buildBulletPoint('Install rain gauges to monitor rainfall'),
                        _buildBulletPoint('Group plants with similar water needs'),
                        _buildBulletPoint('Check for leaks in irrigation systems regularly'),
                      ],
                    ),
                  ),
                  
                  SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGuidanceSection({
    required String icon,
    required String title,
    required String content,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppTheme.lightTheme.primaryColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: AppTheme.lightTheme.primaryColor.withValues(alpha: 0.2),
              width: 1,
            ),
          ),
          child: Icon(
            _getIconData(icon),
            color: AppTheme.lightTheme.primaryColor,
            size: 22,
          ),
        ),
        SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              SizedBox(height: 6),
              Text(
                content,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey[700],
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBulletPoint(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: EdgeInsets.only(top: 6),
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.primaryColor,
              shape: BoxShape.circle,
            ),
          ),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[800],
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
