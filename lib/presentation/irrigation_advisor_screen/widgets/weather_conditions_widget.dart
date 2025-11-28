import 'package:flutter/material.dart';

import '../../../core/app_export.dart';

class WeatherConditionsWidget extends StatefulWidget {
  final Map<String, dynamic> weatherData;
  final Function(Map<String, dynamic>) onWeatherChanged;

  const WeatherConditionsWidget({
    Key? key,
    required this.weatherData,
    required this.onWeatherChanged,
  }) : super(key: key);

  @override
  State<WeatherConditionsWidget> createState() =>
      _WeatherConditionsWidgetState();
}

class _WeatherConditionsWidgetState extends State<WeatherConditionsWidget> {
  late Map<String, dynamic> _weatherData;

  @override
  void initState() {
    super.initState();
    _weatherData = Map<String, dynamic>.from(widget.weatherData);
  }

  IconData _getWeatherIcon(String iconName) {
    switch (iconName) {
      case 'wb_sunny':
        return Icons.wb_sunny;
      case 'cloud':
        return Icons.cloud;
      case 'grain':
        return Icons.grain;
      case 'cloud_queue':
        return Icons.cloud_queue;
      default:
        return Icons.wb_sunny;
    }
  }

  Color _getTemperatureColor(double temp) {
    if (temp > 35) return Colors.red;
    if (temp > 30) return Colors.orange;
    if (temp > 25) return Colors.amber;
    if (temp > 20) return Colors.green;
    return Colors.blue;
  }

  Color _getHumidityColor(double humidity) {
    if (humidity > 80) return Colors.blue;
    if (humidity > 60) return Colors.cyan;
    if (humidity > 40) return Colors.teal;
    return Colors.orange;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.grey.shade300,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.orange.shade100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.wb_sunny,
                  color: Colors.orange.shade700,
                  size: 22,
                ),
              ),
              SizedBox(width: 12),
              Text(
                'Current Weather Conditions',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          SizedBox(height: 20),

          // Weather Type Dropdown
          _buildWeatherTypeDropdown(),
          SizedBox(height: 20),

          // Temperature Range
          _buildTemperatureSlider(),
          SizedBox(height: 20),

          // Humidity Level
          _buildHumiditySlider(),
          SizedBox(height: 20),

          // Recent Rainfall
          _buildRainfallInput(),
        ],
      ),
    );
  }

  Widget _buildWeatherTypeDropdown() {
    final List<Map<String, dynamic>> weatherTypes = [
      {
        'value': 'sunny',
        'label': 'Sunny',
        'icon': 'wb_sunny',
        'color': Color(0xFFFFB74D)
      },
      {
        'value': 'cloudy',
        'label': 'Cloudy',
        'icon': 'cloud',
        'color': Color(0xFF90A4AE)
      },
      {
        'value': 'rainy',
        'label': 'Rainy',
        'icon': 'grain',
        'color': Color(0xFF42A5F5)
      },
      {
        'value': 'overcast',
        'label': 'Overcast',
        'icon': 'cloud_queue',
        'color': Color(0xFF78909C)
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Weather Type',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Colors.grey[700],
          ),
        ),
        SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
            border: Border.all(color: Colors.grey.shade300),
            borderRadius: BorderRadius.circular(10),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _weatherData['type'] as String?,
              hint: Text(
                'Select weather type',
                style: TextStyle(fontSize: 14, color: Colors.grey[600]),
              ),
              isExpanded: true,
              icon: Icon(Icons.keyboard_arrow_down, color: Colors.grey[600], size: 22),
              dropdownColor: Colors.white,
              borderRadius: BorderRadius.circular(10),
              elevation: 8,
              menuMaxHeight: 300,
              selectedItemBuilder: (context) {
                return weatherTypes.map((weather) {
                  return Row(
                    children: [
                      Icon(
                        _getWeatherIcon(weather['icon'] as String),
                        color: weather['color'] as Color,
                        size: 20,
                      ),
                      SizedBox(width: 10),
                      Text(
                        weather['label'] as String,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  );
                }).toList();
              },
              items: weatherTypes.map((weather) {
                return DropdownMenuItem<String>(
                  value: weather['value'] as String,
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                    child: Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: (weather['color'] as Color).withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Icon(
                            _getWeatherIcon(weather['icon'] as String),
                            color: weather['color'] as Color,
                            size: 18,
                          ),
                        ),
                        SizedBox(width: 12),
                        Text(
                          weather['label'] as String,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _weatherData['type'] = value;
                });
                widget.onWeatherChanged(_weatherData);
              },
            ),
          ),
        ),
      ],
    );
  }


  Widget _buildTemperatureSlider() {
    final temp = _weatherData['temperature'] as double? ?? 25.0;
    final tempColor = _getTemperatureColor(temp);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(Icons.thermostat, size: 18, color: tempColor),
                SizedBox(width: 6),
                Text(
                  'Temperature',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[700],
                  ),
                ),
              ],
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: tempColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: tempColor.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              child: Text(
                '${temp.round()}°C',
                style: TextStyle(
                  fontSize: 14,
                  color: tempColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 10),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: tempColor,
            thumbColor: tempColor,
            overlayColor: tempColor.withValues(alpha: 0.2),
            inactiveTrackColor: tempColor.withValues(alpha: 0.2),
            trackHeight: 6,
            thumbShape: RoundSliderThumbShape(enabledThumbRadius: 10),
          ),
          child: Slider(
            value: temp,
            min: 10.0,
            max: 45.0,
            divisions: 35,
            onChanged: (value) {
              setState(() {
                _weatherData['temperature'] = value;
              });
              widget.onWeatherChanged(_weatherData);
            },
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('10°C', style: TextStyle(fontSize: 11, color: Colors.grey[600])),
            Text('27°C', style: TextStyle(fontSize: 11, color: Colors.grey[600])),
            Text('45°C', style: TextStyle(fontSize: 11, color: Colors.grey[600])),
          ],
        ),
      ],
    );
  }

  Widget _buildHumiditySlider() {
    final humidity = _weatherData['humidity'] as double? ?? 60.0;
    final humidityColor = _getHumidityColor(humidity);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(Icons.water_drop, size: 18, color: humidityColor),
                SizedBox(width: 6),
                Text(
                  'Humidity',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[700],
                  ),
                ),
              ],
            ),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: humidityColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: humidityColor.withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              child: Text(
                '${humidity.round()}%',
                style: TextStyle(
                  fontSize: 14,
                  color: humidityColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 10),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: humidityColor,
            thumbColor: humidityColor,
            overlayColor: humidityColor.withValues(alpha: 0.2),
            inactiveTrackColor: humidityColor.withValues(alpha: 0.2),
            trackHeight: 6,
            thumbShape: RoundSliderThumbShape(enabledThumbRadius: 10),
          ),
          child: Slider(
            value: humidity,
            min: 20.0,
            max: 100.0,
            divisions: 80,
            onChanged: (value) {
              setState(() {
                _weatherData['humidity'] = value;
              });
              widget.onWeatherChanged(_weatherData);
            },
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('20%', style: TextStyle(fontSize: 11, color: Colors.grey[600])),
            Text('60%', style: TextStyle(fontSize: 11, color: Colors.grey[600])),
            Text('100%', style: TextStyle(fontSize: 11, color: Colors.grey[600])),
          ],
        ),
      ],
    );
  }

  Widget _buildRainfallInput() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.grain, size: 18, color: Colors.blue),
            SizedBox(width: 6),
            Text(
              'Recent Rainfall (last 7 days)',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Colors.grey[700],
              ),
            ),
          ],
        ),
        SizedBox(height: 10),
        TextFormField(
          initialValue: (_weatherData['rainfall'] as double? ?? 0.0).toString(),
          keyboardType: TextInputType.numberWithOptions(decimal: true),
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          decoration: InputDecoration(
            hintText: 'Enter rainfall in mm',
            hintStyle: TextStyle(color: Colors.grey[400]),
            suffixText: 'mm',
            suffixStyle: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.blue,
            ),
            prefixIcon: Icon(
              Icons.grain,
              color: Colors.blue,
              size: 20,
            ),
            filled: true,
            fillColor: Colors.grey.shade50,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(
                  color: AppTheme.lightTheme.primaryColor, width: 2),
            ),
            contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          ),
          onChanged: (value) {
            final rainfall = double.tryParse(value) ?? 0.0;
            setState(() {
              _weatherData['rainfall'] = rainfall;
            });
            widget.onWeatherChanged(_weatherData);
          },
        ),
      ],
    );
  }
}
