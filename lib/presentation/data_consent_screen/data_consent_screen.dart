import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/consent_option_widget.dart';
import './widgets/learn_more_modal.dart';
import './widgets/privacy_policy_modal.dart';

class DataConsentScreen extends StatefulWidget {
  const DataConsentScreen({Key? key}) : super(key: key);

  @override
  State<DataConsentScreen> createState() => _DataConsentScreenState();
}

class _DataConsentScreenState extends State<DataConsentScreen> {
  String? _selectedOption;
  bool _canProceed = false;

  final List<Map<String, dynamic>> _consentOptions = [
    {
      'id': 'research_sharing',
      'title': 'Share for Agricultural Research',
      'description':
          'Help improve farming practices by sharing anonymized crop data with agricultural research institutions.',
      'icon': 'school',
      'learnMoreTitle': 'Research Data Sharing',
      'learnMoreContent':
          'Your anonymized crop images and field observations will be used to train better AI models for disease detection. This helps create more accurate recommendations for farmers worldwide. No personal information or location data is shared.',
      'benefits': [
        'Contribute to global agricultural research',
        'Help improve AI accuracy for all farmers',
        'Support development of new farming techniques',
        'Enable better crop disease prevention methods',
        'Assist in creating region-specific recommendations'
      ]
    },
    {
      'id': 'local_only',
      'title': 'Store Data Locally Only',
      'description':
          'Keep all your crop data private and stored only on this device for maximum privacy.',
      'icon': 'security',
      'learnMoreTitle': 'Local Data Storage',
      'learnMoreContent':
          'All your crop images, field records, and AI analysis results will be stored exclusively on your device. This ensures complete privacy but limits our ability to improve the AI models and provide enhanced recommendations.',
      'benefits': [
        'Complete data privacy and control',
        'No data transmission to external servers',
        'Offline functionality with local storage',
        'Personal field records remain private',
        'Full control over data deletion'
      ]
    }
  ];

  void _selectOption(String optionId) {
    setState(() {
      _selectedOption = optionId;
      _canProceed = true;
    });
  }

  void _showLearnMore(Map<String, dynamic> option) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => LearnMoreModal(
        title: option['learnMoreTitle'],
        content: option['learnMoreContent'],
        benefits: List<String>.from(option['benefits']),
      ),
    );
  }

  void _showPrivacyPolicy() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const PrivacyPolicyModal(),
    );
  }

  void _acceptAndContinue() {
    if (_canProceed) {
      // Store consent preference (in real app, this would be saved to local storage)
      Navigator.pushReplacementNamed(context, '/home-dashboard-screen');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            margin: EdgeInsets.all(3.w),
            decoration: BoxDecoration(
              color: AppTheme.lightTheme.colorScheme.surface,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Center(
              child: CustomIconWidget(
                iconName: 'arrow_back',
                color: AppTheme.lightTheme.colorScheme.onSurface,
                size: 20,
              ),
            ),
          ),
        ),
        title: Text(
          'Privacy & Data',
          style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w600,
            color: AppTheme.lightTheme.colorScheme.onSurface,
          ),
        ),
        centerTitle: true,
        actions: [
          Container(
            margin: EdgeInsets.only(right: 4.w),
            child: Row(
              children: [
                Container(
                  width: 2.w,
                  height: 1.h,
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.primaryColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                SizedBox(width: 1.w),
                Container(
                  width: 2.w,
                  height: 1.h,
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.primaryColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                SizedBox(width: 1.w),
                Container(
                  width: 2.w,
                  height: 1.h,
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.primaryColor,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 2.h),
                    Container(
                      padding: EdgeInsets.all(4.w),
                      decoration: BoxDecoration(
                        color: AppTheme.lightTheme.primaryColor
                            .withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppTheme.lightTheme.primaryColor
                              .withValues(alpha: 0.2),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(3.w),
                            decoration: BoxDecoration(
                              color: AppTheme.lightTheme.primaryColor
                                  .withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: CustomIconWidget(
                              iconName: 'privacy_tip',
                              color: AppTheme.lightTheme.primaryColor,
                              size: 24,
                            ),
                          ),
                          SizedBox(width: 3.w),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Your Data, Your Choice',
                                  style: AppTheme
                                      .lightTheme.textTheme.titleMedium
                                      ?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.lightTheme.primaryColor,
                                  ),
                                ),
                                SizedBox(height: 0.5.h),
                                Text(
                                  'Choose how you want to use Agritech AI while maintaining control over your agricultural data.',
                                  style: AppTheme
                                      .lightTheme.textTheme.bodyMedium
                                      ?.copyWith(
                                    color: AppTheme
                                        .lightTheme.colorScheme.onSurface,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 4.h),
                    Text(
                      'Select Your Preference',
                      style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppTheme.lightTheme.colorScheme.onSurface,
                      ),
                    ),
                    SizedBox(height: 1.h),
                    Text(
                      'Choose how you want your crop data to be handled. You can change this preference anytime in settings.',
                      style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                        color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                        height: 1.4,
                      ),
                    ),
                    SizedBox(height: 3.h),
                    ..._consentOptions
                        .map((option) => ConsentOptionWidget(
                              title: option['title'],
                              description: option['description'],
                              iconName: option['icon'],
                              isSelected: _selectedOption == option['id'],
                              onTap: () => _selectOption(option['id']),
                              onLearnMore: () => _showLearnMore(option),
                            ))
                        .toList(),
                    SizedBox(height: 3.h),
                    Center(
                      child: GestureDetector(
                        onTap: _showPrivacyPolicy,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 4.w, vertical: 2.h),
                          decoration: BoxDecoration(
                            color: AppTheme.lightTheme.colorScheme.surface,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppTheme.lightTheme.colorScheme.outline
                                  .withValues(alpha: 0.3),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CustomIconWidget(
                                iconName: 'description',
                                color: AppTheme.lightTheme.primaryColor,
                                size: 18,
                              ),
                              SizedBox(width: 2.w),
                              Text(
                                'Review Privacy Policy',
                                style: AppTheme.lightTheme.textTheme.labelLarge
                                    ?.copyWith(
                                  color: AppTheme.lightTheme.primaryColor,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 4.h),
                  ],
                ),
              ),
            ),
            Container(
              padding: EdgeInsets.all(4.w),
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.surface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 8,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 6.h,
                    child: ElevatedButton(
                      onPressed: _canProceed ? _acceptAndContinue : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _canProceed
                            ? AppTheme.lightTheme.primaryColor
                            : AppTheme.lightTheme.colorScheme.outline
                                .withValues(alpha: 0.3),
                        foregroundColor: Colors.white,
                        elevation: _canProceed ? 2 : 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Accept & Continue',
                            style: AppTheme.lightTheme.textTheme.titleMedium
                                ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(width: 2.w),
                          CustomIconWidget(
                            iconName: 'arrow_forward',
                            color: Colors.white,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 1.h),
                  Container(
                    alignment: Alignment.center,
                    child: Text(
                      _selectedOption == null
                          ? 'Please select a data preference to continue'
                          : 'You can change this preference anytime in settings',
                      style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                        color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}