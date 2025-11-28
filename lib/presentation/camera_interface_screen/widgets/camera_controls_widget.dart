import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class CameraControlsWidget extends StatelessWidget {
  final VoidCallback onCapturePressed;
  final VoidCallback onGalleryPressed;
  final VoidCallback onFlashToggle;
  final bool isFlashOn;
  final bool isCapturing;
  final bool isFlashAvailable;

  const CameraControlsWidget({
    Key? key,
    required this.onCapturePressed,
    required this.onGalleryPressed,
    required this.onFlashToggle,
    required this.isFlashOn,
    required this.isCapturing,
    required this.isFlashAvailable,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 15.h,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            Colors.black.withValues(alpha: 0.8),
          ],
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Gallery button
            _buildControlButton(
              onPressed: isCapturing ? null : onGalleryPressed,
              child: CustomIconWidget(
                iconName: 'photo_library',
                color: Colors.white,
                size: 28,
              ),
              semanticLabel: 'Open gallery to select image',
            ),

            // Capture button
            GestureDetector(
              onTap: isCapturing ? null : onCapturePressed,
              child: Semantics(
                label: isCapturing ? 'Capturing photo...' : 'Capture photo',
                child: Container(
                  width: 18.w,
                  height: 18.w,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    border: Border.all(
                      color: AppTheme.lightTheme.colorScheme.primary,
                      width: 4,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: isCapturing
                      ? Padding(
                          padding: EdgeInsets.all(3.w),
                          child: CircularProgressIndicator(
                            strokeWidth: 3,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppTheme.lightTheme.colorScheme.primary,
                            ),
                          ),
                        )
                      : Container(
                          margin: EdgeInsets.all(1.w),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppTheme.lightTheme.colorScheme.primary,
                          ),
                          child: CustomIconWidget(
                            iconName: 'camera_alt',
                            color: Colors.white,
                            size: 32,
                          ),
                        ),
                ),
              ),
            ),

            // Flash button
            _buildControlButton(
              onPressed:
                  (isCapturing || !isFlashAvailable) ? null : onFlashToggle,
              child: Stack(
                children: [
                  CustomIconWidget(
                    iconName: isFlashOn ? 'flash_on' : 'flash_off',
                    color: isFlashAvailable
                        ? (isFlashOn
                            ? AppTheme.lightTheme.colorScheme.tertiary
                            : Colors.white)
                        : Colors.grey,
                    size: 28,
                  ),
                  if (!isFlashAvailable)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.red,
                        ),
                      ),
                    ),
                ],
              ),
              semanticLabel: isFlashAvailable
                  ? (isFlashOn ? 'Turn flash off' : 'Turn flash on')
                  : 'Flash not available',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlButton({
    required VoidCallback? onPressed,
    required Widget child,
    required String semanticLabel,
  }) {
    return GestureDetector(
      onTap: onPressed,
      child: Semantics(
        label: semanticLabel,
        child: Container(
          width: 12.w,
          height: 12.w,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.black.withValues(alpha: 0.5),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.3),
              width: 1,
            ),
          ),
          child: Center(child: child),
        ),
      ),
    );
  }
}
