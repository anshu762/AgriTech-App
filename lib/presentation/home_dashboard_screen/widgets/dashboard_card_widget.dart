import 'package:flutter/material.dart';
// import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class DashboardCardWidget extends StatelessWidget {
  final String title;
  final String iconName;
  final String? subtitle;
  final String? statusText;
  final Color? statusColor;
  final VoidCallback onTap;
  final bool isPrimary;

  const DashboardCardWidget({
    Key? key,
    required this.title,
    required this.iconName,
    this.subtitle,
    this.statusText,
    this.statusColor,
    required this.onTap,
    this.isPrimary = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: isPrimary
                ? LinearGradient(
                    colors: [
                      AppTheme.lightTheme.primaryColor,
                      AppTheme.lightTheme.primaryColor
                          .withValues(alpha: 0.85),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : null,
            color: isPrimary ? null : Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: isPrimary
                    ? AppTheme.lightTheme.primaryColor.withValues(alpha: 0.3)
                    : Colors.black.withValues(alpha: 0.08),
                blurRadius: isPrimary ? 12 : 6,
                offset: Offset(0, isPrimary ? 4 : 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  // Icon Container
                  Container(
                    width: isPrimary ? 56 : 48,
                    height: isPrimary ? 56 : 48,
                    decoration: BoxDecoration(
                      color: isPrimary
                          ? Colors.white.withValues(alpha: 0.25)
                          : AppTheme.lightTheme.colorScheme.primary
                              .withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Icon(
                        _getIconData(iconName),
                        color: isPrimary
                            ? Colors.white
                            : AppTheme.lightTheme.colorScheme.primary,
                        size: isPrimary ? 28 : 24,
                      ),
                    ),
                  ),
                  SizedBox(width: 12),
                  // Text Content
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: isPrimary
                                ? Colors.white
                                : Colors.black87,
                            fontSize: isPrimary ? 18 : 16,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (subtitle != null) ...[
                          SizedBox(height: 4),
                          Text(
                            subtitle!,
                            style: TextStyle(
                              color: isPrimary
                                  ? Colors.white.withValues(alpha: 0.9)
                                  : Colors.grey[600],
                              fontSize: 13,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (!isPrimary)
                    Icon(
                      Icons.arrow_forward_ios,
                      size: 16,
                      color: Colors.grey[400],
                    ),
                ],
              ),
              if (statusText != null) ...[
                SizedBox(height: 12),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: isPrimary
                        ? Colors.white.withValues(alpha: 0.2)
                        : (statusColor?.withValues(alpha: 0.1) ??
                            AppTheme.lightTheme.colorScheme.primary
                                .withValues(alpha: 0.1)),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: isPrimary
                              ? Colors.white
                              : (statusColor ??
                                  AppTheme.lightTheme.colorScheme.primary),
                          shape: BoxShape.circle,
                        ),
                      ),
                      SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          statusText!,
                          style: TextStyle(
                            color: isPrimary
                                ? Colors.white
                                : (statusColor ??
                                    AppTheme.lightTheme.colorScheme.primary),
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  IconData _getIconData(String iconName) {
    switch (iconName) {
      case 'camera_alt':
        return Icons.camera_alt;
      case 'folder':
        return Icons.folder;
      case 'water_drop':
        return Icons.water_drop;
      case 'map':
        return Icons.map;
      case 'home':
        return Icons.home;
      case 'history':
        return Icons.history;
      case 'insights':
        return Icons.insights;
      case 'person':
        return Icons.person;
      default:
        return Icons.help_outline;
    }
  }
}
