import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

import '../../core/app_export.dart';
import './widgets/crop_type_dropdown_widget.dart';
import './widgets/field_area_input_widget.dart';
import './widgets/guidance_modal_widget.dart';
import './widgets/irrigation_recommendations_widget.dart';
import './widgets/last_watered_picker_widget.dart';
import './widgets/soil_type_selection_widget.dart';
import './widgets/weather_conditions_widget.dart';

class IrrigationAdvisorScreen extends StatefulWidget {
  const IrrigationAdvisorScreen({Key? key}) : super(key: key);

  @override
  State<IrrigationAdvisorScreen> createState() =>
      _IrrigationAdvisorScreenState();
}

class _IrrigationAdvisorScreenState extends State<IrrigationAdvisorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fieldAreaController = TextEditingController();
  final _scrollController = ScrollController();

  // Form data
  String? _selectedCrop;
  String _selectedUnit = 'hectare';
  String? _selectedSoilType;
  DateTime? _lastWateredDate;
  Map<String, dynamic> _weatherData = {
    'type': 'sunny',
    'temperature': 28.0,
    'humidity': 65.0,
    'rainfall': 0.0,
  };

  // UI state
  bool _isLoading = false;
  bool _showRecommendations = false;
  Map<String, dynamic> _recommendations = {};

  // Validation errors
  bool _cropError = false;
  bool _areaError = false;
  bool _dateError = false;

  @override
  void dispose() {
    _fieldAreaController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF5F5F5),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Top Action Bar with smart back button
              Container(
                padding: EdgeInsets.fromLTRB(16, 16, 16, 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    // Smart back button - only shows when navigated
                    if (ModalRoute.of(context)?.canPop ?? false) ...[
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: Icon(Icons.arrow_back),
                        color: AppTheme.lightTheme.primaryColor,
                        padding: EdgeInsets.zero,
                      ),
                      SizedBox(width: 4),
                    ],
                    
                    Icon(
                      Icons.water_drop,
                      color: AppTheme.lightTheme.primaryColor,
                      size: 28,
                    ),
                    SizedBox(width: 12),
                    Text(
                      'Irrigation Advisor',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    Spacer(),
                    IconButton(
                      onPressed: _showGuidanceModal,
                      icon: Icon(
                        Icons.help_outline,
                        color: AppTheme.lightTheme.primaryColor,
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  controller: _scrollController,
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeaderSection(),
                      SizedBox(height: 24),
                      _buildFormSections(),
                      if (_showRecommendations) ...[
                        SizedBox(height: 24),
                        IrrigationRecommendationsWidget(
                          recommendations: _recommendations,
                          onSaveToCalendar: _saveToCalendar,
                          // onViewFieldMap: _viewFieldMap,
                        ),
                      ],
                      SizedBox(height: 100),
                    ],
                  ),
                ),
              ),
              _buildBottomSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderSection() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppTheme.lightTheme.primaryColor.withValues(alpha: 0.1),
            AppTheme.lightTheme.primaryColor.withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.lightTheme.primaryColor.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.primaryColor,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.lightTheme.primaryColor.withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Icon(
              Icons.water_drop,
              color: Colors.white,
              size: 28,
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Smart Water Management',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: AppTheme.lightTheme.primaryColor,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Get personalized irrigation recommendations based on your crop, soil, and weather conditions.',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[700],
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormSections() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader('Crop Information', Icons.agriculture),
        SizedBox(height: 12),
        CropTypeDropdownWidget(
          selectedCrop: _selectedCrop,
          onChanged: (value) {
            setState(() {
              _selectedCrop = value;
              _cropError = false;
            });
          },
          hasError: _cropError,
        ),
        if (_cropError) _buildErrorText('Please select a crop type'),
        SizedBox(height: 24),

        _buildSectionHeader('Field Details', Icons.crop_landscape),
        SizedBox(height: 12),
        FieldAreaInputWidget(
          controller: _fieldAreaController,
          selectedUnit: _selectedUnit,
          onUnitChanged: (unit) {
            setState(() {
              _selectedUnit = unit;
            });
          },
          hasError: _areaError,
        ),
        if (_areaError) _buildErrorText('Please enter field area'),
        SizedBox(height: 24),

        _buildSectionHeader('Soil Type', Icons.layers),
        SizedBox(height: 12),
        SoilTypeSelectionWidget(
          selectedSoilType: _selectedSoilType,
          onSoilTypeSelected: (soilType) {
            setState(() {
              _selectedSoilType = soilType;
            });
          },
        ),
        SizedBox(height: 24),

        _buildSectionHeader('Watering History', Icons.history),
        SizedBox(height: 12),
        LastWateredPickerWidget(
          selectedDate: _lastWateredDate,
          onDateSelected: (date) {
            setState(() {
              _lastWateredDate = date;
              _dateError = false;
            });
          },
          hasError: _dateError,
        ),
        if (_dateError) _buildErrorText('Please select last watered date'),
        SizedBox(height: 24),

        _buildSectionHeader('Weather Conditions', Icons.wb_sunny),
        SizedBox(height: 12),
        WeatherConditionsWidget(
          weatherData: _weatherData,
          onWeatherChanged: (data) {
            setState(() {
              _weatherData = data;
            });
          },
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(
          icon,
          color: AppTheme.lightTheme.primaryColor,
          size: 22,
        ),
        SizedBox(width: 10),
        Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 16,
            color: Colors.black87,
          ),
        ),
      ],
    );
  }

  Widget _buildErrorText(String message) {
    return Padding(
      padding: EdgeInsets.only(top: 6, left: 12),
      child: Row(
        children: [
          Icon(Icons.error_outline, size: 14, color: Colors.red),
          SizedBox(width: 6),
          Text(
            message,
            style: TextStyle(
              fontSize: 12,
              color: Colors.red,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomSection() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          width: double.infinity,
          height: 54,
          child: ElevatedButton(
            onPressed: _isLoading ? null : _getRecommendations,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.lightTheme.primaryColor,
              disabledBackgroundColor: Colors.grey[300],
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 2,
            ),
            child: _isLoading
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor: AlwaysStoppedAnimation(Colors.white),
                        ),
                      ),
                      SizedBox(width: 12),
                      Text(
                        'Calculating...',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.calculate,
                        color: Colors.white,
                        size: 22,
                      ),
                      SizedBox(width: 10),
                      Text(
                        'Get Recommendations',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  void _showGuidanceModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const GuidanceModalWidget(),
    );
  }

  Future<void> _getRecommendations() async {
    bool hasErrors = false;
    if (_selectedCrop == null) {
      setState(() => _cropError = true);
      hasErrors = true;
    }

    if (_fieldAreaController.text.isEmpty) {
      setState(() => _areaError = true);
      hasErrors = true;
    }

    if (_lastWateredDate == null) {
      setState(() => _dateError = true);
      hasErrors = true;
    }

    if (hasErrors) {
      Fluttertoast.showToast(
        msg: "Please fill in all required fields",
        toastLength: Toast.LENGTH_SHORT,
        gravity: ToastGravity.BOTTOM,
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      return;
    }

    setState(() => _isLoading = true);

    await Future.delayed(Duration(seconds: 2));

    final recommendations = _calculateRecommendations();

    setState(() {
      _isLoading = false;
      _showRecommendations = true;
      _recommendations = recommendations;
    });

    await Future.delayed(Duration(milliseconds: 400));
    _scrollController.animateTo(
      _scrollController.position.maxScrollExtent,
      duration: Duration(milliseconds: 600),
      curve: Curves.easeInOut,
    );
  }

  Map<String, dynamic> _calculateRecommendations() {
    final fieldArea = double.tryParse(_fieldAreaController.text) ?? 1.0;
    final cropWaterNeed = _getCropWaterNeed(_selectedCrop!);
    final soilMultiplier = _getSoilMultiplier(_selectedSoilType ?? 'loam');
    final weatherMultiplier = _getWeatherMultiplier();
    final daysSinceWatering = _lastWateredDate != null
        ? DateTime.now().difference(_lastWateredDate!).inDays
        : 3;

    double baseVolume = 2000 * fieldArea;
    if (_selectedUnit == 'acre') {
      baseVolume = baseVolume / 2.47;
    }

    final adjustedVolume =
        (baseVolume * cropWaterNeed * soilMultiplier * weatherMultiplier)
            .round();

    String timing = 'Early morning (6:00 AM - 8:00 AM)';
    if ((_weatherData['temperature'] as double) > 35) {
      timing =
          'Early morning (5:30 AM - 7:00 AM) or late evening (7:00 PM - 8:30 PM)';
    }

    String frequency = 'Every 3-4 days';
    if (_selectedSoilType == 'sandy') {
      frequency = 'Every 2-3 days';
    } else if (_selectedSoilType == 'clay') {
      frequency = 'Every 4-5 days';
    }

    if (daysSinceWatering > 5) {
      frequency = 'Immediate watering needed, then $frequency';
    }

    return {
      'timing': timing,
      'volume':
          '${adjustedVolume.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},')} liters',
      'frequency': frequency,
      'explanation': _generateExplanation(
          cropWaterNeed, soilMultiplier, weatherMultiplier, daysSinceWatering),
    };
  }

  double _getCropWaterNeed(String crop) {
    const cropWaterNeeds = {
      'rice': 1.5,
      'sugarcane': 1.4,
      'tomato': 1.2,
      'cotton': 1.1,
      'corn': 1.0,
      'wheat': 0.9,
      'potato': 0.8,
      'onion': 0.7,
    };
    return cropWaterNeeds[crop] ?? 1.0;
  }

  double _getSoilMultiplier(String soilType) {
    const soilMultipliers = {
      'sandy': 1.3,
      'loam': 1.0,
      'clay': 0.8,
    };
    return soilMultipliers[soilType] ?? 1.0;
  }

  double _getWeatherMultiplier() {
    double multiplier = 1.0;

    final temp = _weatherData['temperature'] as double;
    if (temp > 35) {
      multiplier += 0.3;
    } else if (temp > 30) {
      multiplier += 0.2;
    } else if (temp < 20) {
      multiplier -= 0.1;
    }

    final humidity = _weatherData['humidity'] as double;
    if (humidity < 40) {
      multiplier += 0.2;
    } else if (humidity > 80) {
      multiplier -= 0.1;
    }

    final rainfall = _weatherData['rainfall'] as double;
    if (rainfall > 20) {
      multiplier -= 0.4;
    } else if (rainfall > 10) {
      multiplier -= 0.2;
    }

    return multiplier.clamp(0.5, 2.0);
  }

  String _generateExplanation(double cropNeed, double soilMultiplier,
      double weatherMultiplier, int daysSinceWatering) {
    List<String> factors = [];

    if (cropNeed > 1.2) {
      factors.add('your crop has high water requirements');
    } else if (cropNeed < 0.9) {
      factors.add('your crop has moderate water requirements');
    }

    if (soilMultiplier > 1.1) {
      factors.add('sandy soil drains quickly requiring more frequent watering');
    } else if (soilMultiplier < 0.9) {
      factors.add('clay soil retains water well, reducing watering frequency');
    }

    if (weatherMultiplier > 1.2) {
      factors.add('current hot and dry weather increases water evaporation');
    } else if (weatherMultiplier < 0.8) {
      factors.add(
          'recent rainfall and favorable weather reduce immediate water needs');
    }

    if (daysSinceWatering > 5) {
      factors.add('it has been several days since last watering');
    }

    String explanation = 'These recommendations consider that ';
    if (factors.isNotEmpty) {
      explanation += factors.join(', ') + '. ';
    }

    explanation +=
        'The calculations optimize water usage while ensuring healthy crop growth and minimizing waste.';
    return explanation;
  }

  void _saveToCalendar() {
    Fluttertoast.showToast(
      msg: "Irrigation reminders saved to calendar",
      toastLength: Toast.LENGTH_SHORT,
      gravity: ToastGravity.BOTTOM,
      backgroundColor: AppTheme.lightTheme.primaryColor,
      textColor: Colors.white,
    );
  }

  // void _viewFieldMap() {
  //   Fluttertoast.showToast(
  //     msg: "Opening field map view...",
  //     toastLength: Toast.LENGTH_SHORT,
  //     gravity: ToastGravity.BOTTOM,
  //     backgroundColor: AppTheme.lightTheme.primaryColor,
  //     textColor: Colors.white,
  //   );
  // }
}
