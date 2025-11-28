import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/app_export.dart';

class FieldAreaInputWidget extends StatefulWidget {
  final TextEditingController controller;
  final String selectedUnit;
  final Function(String) onUnitChanged;
  final bool hasError;

  const FieldAreaInputWidget({
    Key? key,
    required this.controller,
    required this.selectedUnit,
    required this.onUnitChanged,
    this.hasError = false,
  }) : super(key: key);

  @override
  State<FieldAreaInputWidget> createState() => _FieldAreaInputWidgetState();
}

class _FieldAreaInputWidgetState extends State<FieldAreaInputWidget> {
  final FocusNode _focusNode = FocusNode();
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(() {
      setState(() {
        _isFocused = _focusNode.hasFocus;
      });
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: Duration(milliseconds: 200),
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: widget.hasError
              ? Colors.red
              : _isFocused
                  ? AppTheme.lightTheme.primaryColor
                  : Colors.grey.shade300,
          width: widget.hasError || _isFocused ? 2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: _isFocused
                ? AppTheme.lightTheme.primaryColor.withValues(alpha: 0.1)
                : Colors.black.withValues(alpha: 0.05),
            blurRadius: _isFocused ? 8 : 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Text Input Section
          Expanded(
            flex: 3,
            child: TextFormField(
              controller: widget.controller,
              focusNode: _focusNode,
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
              ],
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: Colors.black87,
              ),
              decoration: InputDecoration(
                hintText: 'Enter field area',
                hintStyle: TextStyle(
                  fontSize: 15,
                  color: Colors.grey[500],
                ),
                prefixIcon: Padding(
                  padding: EdgeInsets.all(12),
                  child: Icon(
                    Icons.crop_landscape,
                    color: _isFocused
                        ? AppTheme.lightTheme.primaryColor
                        : Colors.grey[600],
                    size: 22,
                  ),
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
              ),
            ),
          ),

          // Divider
          Container(
            width: 1,
            height: 40,
            color: Colors.grey.shade300,
            margin: EdgeInsets.symmetric(vertical: 8),
          ),

          // Unit Dropdown Section
          Expanded(
            flex: 2,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 8),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: widget.selectedUnit,
                  isExpanded: true,
                  icon: Icon(
                    Icons.keyboard_arrow_down,
                    color: Colors.grey[600],
                    size: 22,
                  ),
                  dropdownColor: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  elevation: 8,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                  items: [
                    DropdownMenuItem(
                      value: 'hectare',
                      child: Row(
                        children: [
                          Icon(
                            Icons.landscape,
                            size: 16,
                            color: AppTheme.lightTheme.primaryColor,
                          ),
                          SizedBox(width: 8),
                          Text('Hectare'),
                        ],
                      ),
                    ),
                    DropdownMenuItem(
                      value: 'acre',
                      child: Row(
                        children: [
                          Icon(
                            Icons.landscape,
                            size: 16,
                            color: AppTheme.lightTheme.primaryColor,
                          ),
                          SizedBox(width: 8),
                          Text('Acre'),
                        ],
                      ),
                    ),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      widget.onUnitChanged(value);
                    }
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
