import 'package:flutter/material.dart';

import '../../../core/app_export.dart';

class MultimodalEnhancementWidget extends StatefulWidget {
  final Function(Map<String, dynamic>) onRecalculate;

  const MultimodalEnhancementWidget({
    Key? key,
    required this.onRecalculate,
  }) : super(key: key);

  @override
  State<MultimodalEnhancementWidget> createState() =>
      _MultimodalEnhancementWidgetState();
}

class _MultimodalEnhancementWidgetState
    extends State<MultimodalEnhancementWidget> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _expandAnimation;
  
  double _soilMoisture = 50.0;
  final TextEditingController _temperatureController = TextEditingController(text: '29');
  String _selectedWeather = 'Sunny';
  bool _isExpanded = false;

  final List<Map<String, dynamic>> _weatherOptions = [
    {'name': 'Sunny', 'icon': Icons.wb_sunny, 'color': Colors.orange},
    {'name': 'Cloudy', 'icon': Icons.cloud, 'color': Colors.grey},
    {'name': 'Rainy', 'icon': Icons.water_drop, 'color': Colors.blue},
    {'name': 'Humid', 'icon': Icons.water, 'color': Colors.teal},
    {'name': 'Windy', 'icon': Icons.air, 'color': Colors.cyan},
    {'name': 'Foggy', 'icon': Icons.cloud_queue, 'color': Colors.blueGrey},
  ];

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: Duration(milliseconds: 300),
      vsync: this,
    );
    _expandAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    _temperatureController.dispose();
    super.dispose();
  }

  void _toggleExpanded() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (_isExpanded) {
        _animationController.forward();
      } else {
        _animationController.reverse();
      }
    });
  }

  void _handleRecalculate() {
    final data = {
      'soilMoisture': _soilMoisture,
      'temperature': double.tryParse(_temperatureController.text) ?? 0.0,
      'weather': _selectedWeather,
    };
    widget.onRecalculate(data);
  }

  IconData _getWeatherIcon(String weather) {
    final option = _weatherOptions.firstWhere(
      (opt) => opt['name'] == weather,
      orElse: () => _weatherOptions[0],
    );
    return option['icon'] as IconData;
  }

  Color _getWeatherColor(String weather) {
    final option = _weatherOptions.firstWhere(
      (opt) => opt['name'] == weather,
      orElse: () => _weatherOptions[0],
    );
    return option['color'] as Color;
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
              Colors.blue.shade50.withValues(alpha: 0.3),
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: _toggleExpanded,
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppTheme.lightTheme.primaryColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.tune,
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
                              'Enhance Analysis',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                            if (!_isExpanded) ...[
                              SizedBox(height: 4),
                              Text(
                                'Add environmental data for better accuracy',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      AnimatedRotation(
                        turns: _isExpanded ? 0.5 : 0,
                        duration: Duration(milliseconds: 300),
                        child: Icon(
                          Icons.expand_more,
                          size: 24,
                          color: AppTheme.lightTheme.primaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Expandable content
            SizeTransition(
              sizeFactor: _expandAnimation,
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Divider(height: 1),
                    SizedBox(height: 20),

                    // Soil moisture slider
                    _buildSoilMoistureSlider(),
                    SizedBox(height: 24),

                    // Temperature input
                    _buildTemperatureInput(),
                    SizedBox(height: 24),

                    // Weather dropdown
                    _buildWeatherDropdown(),
                    SizedBox(height: 24),

                    // Recalculate button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _handleRecalculate,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.lightTheme.primaryColor,
                          padding: EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 2,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.refresh, size: 20, color: Colors.white),
                            SizedBox(width: 8),
                            Text(
                              'Recalculate Analysis',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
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

  Widget _buildSoilMoistureSlider() {
    Color moistureColor = _soilMoisture < 30
        ? Colors.red
        : _soilMoisture < 60
            ? Colors.orange
            : Colors.blue;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.water_drop, size: 20, color: moistureColor),
            SizedBox(width: 8),
            Text(
              'Soil Moisture',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ],
        ),
        SizedBox(height: 12),
        
        Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: moistureColor.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: moistureColor.withValues(alpha: 0.3),
              width: 1,
            ),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${_soilMoisture.round()}%',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: moistureColor,
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: moistureColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _soilMoisture < 30
                          ? 'Low'
                          : _soilMoisture < 60
                              ? 'Medium'
                              : 'High',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 8),
              SliderTheme(
                data: SliderTheme.of(context).copyWith(
                  activeTrackColor: moistureColor,
                  thumbColor: moistureColor,
                  overlayColor: moistureColor.withValues(alpha: 0.2),
                  inactiveTrackColor: moistureColor.withValues(alpha: 0.2),
                  trackHeight: 6,
                  thumbShape: RoundSliderThumbShape(enabledThumbRadius: 10),
                ),
                child: Slider(
                  value: _soilMoisture,
                  min: 0,
                  max: 100,
                  divisions: 20,
                  onChanged: (value) {
                    setState(() {
                      _soilMoisture = value;
                    });
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('0%', style: TextStyle(fontSize: 11, color: Colors.grey[600])),
                  Text('50%', style: TextStyle(fontSize: 11, color: Colors.grey[600])),
                  Text('100%', style: TextStyle(fontSize: 11, color: Colors.grey[600])),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTemperatureInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.thermostat, size: 20, color: Colors.orange),
            SizedBox(width: 8),
            Text(
              'Temperature',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
          ],
        ),
        SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade300),
          ),
          child: TextField(
            controller: _temperatureController,
            keyboardType: TextInputType.numberWithOptions(decimal: true),
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            decoration: InputDecoration(
              hintText: 'Enter temperature',
              hintStyle: TextStyle(color: Colors.grey[400]),
              suffixText: '°C',
              suffixStyle: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.orange,
              ),
              prefixIcon: Icon(Icons.device_thermostat, color: Colors.orange, size: 22),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWeatherDropdown() {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Icon(
            _getWeatherIcon(_selectedWeather),
            size: 20,
            color: _getWeatherColor(_selectedWeather),
          ),
          SizedBox(width: 8),
          Text(
            'Weather Conditions',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
        ],
      ),
      SizedBox(height: 12),
      Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: DropdownButtonFormField<String>(
          value: _selectedWeather,
          decoration: InputDecoration(
            prefixIcon: Icon(
              _getWeatherIcon(_selectedWeather),
              color: _getWeatherColor(_selectedWeather),
              size: 22,
            ),
            border: InputBorder.none,
            contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
          // ✅ ADD THIS: Style for selected text
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: Colors.black87, // ← Makes text clearly visible
          ),
          // ✅ ADD THIS: Style for dropdown icon
          iconEnabledColor: Colors.grey[700],
          dropdownColor: Colors.white, // ← White background for dropdown menu
          items: _weatherOptions.map((weather) {
            return DropdownMenuItem<String>(
              value: weather['name'] as String,
              child: Row(
                children: [
                  Icon(
                    weather['icon'] as IconData,
                    size: 18,
                    color: weather['color'] as Color,
                  ),
                  SizedBox(width: 10),
                  Text(
                    weather['name'] as String,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87, 
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              setState(() {
                _selectedWeather = value;
              });
            }
          },
        ),
      ),
    ],
  );
}
}
