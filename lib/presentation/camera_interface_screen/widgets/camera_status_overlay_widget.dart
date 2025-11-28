import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class CameraStatusOverlayWidget extends StatelessWidget {
  final String flashMode;
  final bool isFocused;
  final bool isProcessing;
  final String processingStatus;

  const CameraStatusOverlayWidget({
    Key? key,
    required this.flashMode,
    required this.isFocused,
    required this.isProcessing,
    required this.processingStatus,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 6.h,
      left: 4.w,
      right: 4.w,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Flash mode indicator
          if (flashMode.isNotEmpty)
            Container(
              padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomIconWidget(
                    iconName: _getFlashIcon(flashMode),
                    color: _getFlashColor(flashMode),
                    size: 16,
                  ),
                  SizedBox(width: 1.w),
                  Text(
                    flashMode.toUpperCase(),
                    style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),

          // Focus indicator
          if (isFocused)
            Container(
              padding: EdgeInsets.all(2.w),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.6),
                shape: BoxShape.circle,
              ),
              child: CustomIconWidget(
                iconName: 'center_focus_strong',
                color: AppTheme.lightTheme.colorScheme.tertiary,
                size: 20,
              ),
            ),
        ],
      ),
    );
  }

  String _getFlashIcon(String mode) {
    switch (mode.toLowerCase()) {
      case 'on':
        return 'flash_on';
      case 'off':
        return 'flash_off';
      case 'auto':
        return 'flash_auto';
      case 'torch':
        return 'flashlight_on';
      default:
        return 'flash_off';
    }
  }

  Color _getFlashColor(String mode) {
    switch (mode.toLowerCase()) {
      case 'on':
      case 'torch':
        return AppTheme.lightTheme.colorScheme.tertiary;
      case 'auto':
        return Colors.orange;
      default:
        return Colors.white;
    }
  }
}

class ProcessingOverlayWidget extends StatelessWidget {
  final String status;
  final double? progress;

  const ProcessingOverlayWidget({
    Key? key,
    required this.status,
    this.progress,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: Colors.black.withValues(alpha: 0.8),
      child: Center(
        child: Container(
          width: 80.w,
          padding: EdgeInsets.all(6.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2),
                blurRadius: 20,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Processing animation
              Container(
                width: 16.w,
                height: 16.w,
                child: Stack(
                  children: [
                    CircularProgressIndicator(
                      strokeWidth: 4,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppTheme.lightTheme.colorScheme.primary,
                      ),
                      value: progress,
                    ),
                    Center(
                      child: CustomIconWidget(
                        iconName: 'psychology',
                        color: AppTheme.lightTheme.colorScheme.primary,
                        size: 32,
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 3.h),

              // Status text
              Text(
                'AI Analysis in Progress',
                style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),

              SizedBox(height: 1.h),

              Text(
                status,
                style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),

              if (progress != null) ...[
                SizedBox(height: 2.h),
                LinearProgressIndicator(
                  value: progress,
                  backgroundColor: AppTheme.lightTheme.colorScheme.primary
                      .withValues(alpha: 0.2),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppTheme.lightTheme.colorScheme.primary,
                  ),
                ),
                SizedBox(height: 1.h),
                Text(
                  '${((progress ?? 0) * 100).toInt()}% Complete',
                  style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
