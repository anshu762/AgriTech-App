import 'package:flutter/material.dart';

import '../../../core/app_export.dart';

class LastWateredPickerWidget extends StatelessWidget {
  final DateTime? selectedDate;
  final Function(DateTime) onDateSelected;
  final bool hasError;

  const LastWateredPickerWidget({
    Key? key,
    required this.selectedDate,
    required this.onDateSelected,
    this.hasError = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _selectDate(context),
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: Duration(milliseconds: 200),
          width: double.infinity,
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: hasError
                  ? Colors.red
                  : selectedDate != null
                      ? AppTheme.lightTheme.primaryColor.withValues(alpha: 0.5)
                      : Colors.grey.shade300,
              width: hasError || selectedDate != null ? 2 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: selectedDate != null
                    ? AppTheme.lightTheme.primaryColor.withValues(alpha: 0.08)
                    : Colors.black.withValues(alpha: 0.05),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              // Water drop icon
              Container(
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: selectedDate != null
                      ? AppTheme.lightTheme.primaryColor.withValues(alpha: 0.1)
                      : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: selectedDate != null
                        ? AppTheme.lightTheme.primaryColor.withValues(alpha: 0.3)
                        : Colors.grey.shade300,
                    width: 1,
                  ),
                ),
                child: Icon(
                  Icons.water_drop,
                  color: selectedDate != null
                      ? AppTheme.lightTheme.primaryColor
                      : Colors.grey[600],
                  size: 22,
                ),
              ),
              SizedBox(width: 14),
              
              // Date info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      selectedDate != null
                          ? _formatDate(selectedDate!)
                          : 'Select last watered date',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: selectedDate != null
                            ? FontWeight.w600
                            : FontWeight.w500,
                        color: selectedDate != null
                            ? Colors.black87
                            : Colors.grey[600],
                      ),
                    ),
                    if (selectedDate != null) ...[
                      SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            _getDaysAgoIcon(selectedDate!),
                            size: 14,
                            color: _getDaysAgoColor(selectedDate!),
                          ),
                          SizedBox(width: 4),
                          Text(
                            _getDaysAgo(selectedDate!),
                            style: TextStyle(
                              fontSize: 12,
                              color: _getDaysAgoColor(selectedDate!),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              
              // Calendar icon
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.lightTheme.primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.calendar_today,
                  color: AppTheme.lightTheme.primaryColor,
                  size: 20,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now().subtract(Duration(days: 1)),
      firstDate: DateTime.now().subtract(Duration(days: 30)),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppTheme.lightTheme.primaryColor,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black87,
            ),
            dialogBackgroundColor: Colors.white,
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != selectedDate) {
      onDateSelected(picked);
    }
  }

  String _formatDate(DateTime date) {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _getDaysAgo(DateTime date) {
    final difference = DateTime.now().difference(date).inDays;
    if (difference == 0) {
      return 'Watered today';
    } else if (difference == 1) {
      return '1 day ago';
    } else {
      return '$difference days ago';
    }
  }

  IconData _getDaysAgoIcon(DateTime date) {
    final difference = DateTime.now().difference(date).inDays;
    if (difference <= 2) {
      return Icons.check_circle;
    } else if (difference <= 5) {
      return Icons.warning_amber;
    } else {
      return Icons.error;
    }
  }

  Color _getDaysAgoColor(DateTime date) {
    final difference = DateTime.now().difference(date).inDays;
    if (difference <= 2) {
      return Colors.green; // Recent watering
    } else if (difference <= 5) {
      return Colors.orange; // Warning - moderate time
    } else {
      return Colors.red; // Too long ago - urgent
    }
  }
}
