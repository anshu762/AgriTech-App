import 'package:flutter/material.dart';

import '../../../core/app_export.dart';

class SearchBarWidget extends StatefulWidget {
  final Function(String) onSearchChanged;
  final String hintText;
  final TextEditingController? controller;

  const SearchBarWidget({
    Key? key,
    required this.onSearchChanged,
    this.hintText = 'Search records...',
    this.controller,
  }) : super(key: key);

  @override
  State<SearchBarWidget> createState() => _SearchBarWidgetState();
}

class _SearchBarWidgetState extends State<SearchBarWidget>
    with SingleTickerProviderStateMixin {
  late TextEditingController _controller;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  bool _isSearching = false;
  bool _isFocused = false;
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? TextEditingController();
    _controller.addListener(_onSearchChanged);
    
    _focusNode.addListener(() {
      setState(() {
        _isFocused = _focusNode.hasFocus;
      });
    });

    _animationController = AnimationController(
      duration: Duration(milliseconds: 200),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _controller.dispose();
    }
    _focusNode.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final bool wasSearching = _isSearching;
    setState(() {
      _isSearching = _controller.text.isNotEmpty;
    });
    
    if (_isSearching && !wasSearching) {
      _animationController.forward();
    } else if (!_isSearching && wasSearching) {
      _animationController.reverse();
    }
    
    widget.onSearchChanged(_controller.text);
  }

  void _clearSearch() {
    _controller.clear();
    widget.onSearchChanged('');
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: AnimatedContainer(
        duration: Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _isFocused
                ? AppTheme.lightTheme.primaryColor
                : Colors.grey.withValues(alpha: 0.3),
            width: _isFocused ? 2 : 1,
          ),
          boxShadow: _isFocused
              ? [
                  BoxShadow(
                    color: AppTheme.lightTheme.primaryColor
                        .withValues(alpha: 0.15),
                    blurRadius: 12,
                    offset: Offset(0, 4),
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
        ),
        child: Row(
          children: [
            // Search Icon
            Padding(
              padding: EdgeInsets.only(left: 16, right: 8),
              child: AnimatedContainer(
                duration: Duration(milliseconds: 200),
                child: Icon(
                  Icons.search,
                  size: 22,
                  color: _isFocused
                      ? AppTheme.lightTheme.primaryColor
                      : Colors.grey[600],
                ),
              ),
            ),

            // Text Field
            Expanded(
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
                decoration: InputDecoration(
                  hintText: widget.hintText,
                  hintStyle: TextStyle(
                    fontSize: 15,
                    color: Colors.grey[500],
                    fontWeight: FontWeight.w400,
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 14,
                  ),
                  isDense: true,
                ),
              ),
            ),

            // Clear Button with Fade Animation
            FadeTransition(
              opacity: _fadeAnimation,
              child: _isSearching
                  ? Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: _clearSearch,
                        borderRadius: BorderRadius.circular(20),
                        child: Container(
                          padding: EdgeInsets.all(8),
                          margin: EdgeInsets.only(right: 8),
                          child: Icon(
                            Icons.close,
                            size: 20,
                            color: Colors.grey[600],
                          ),
                        ),
                      ),
                    )
                  : SizedBox.shrink(),
            ),

            // Voice Search Button (Optional)
            // if (!_isSearching)
            //   Padding(
            //     padding: EdgeInsets.only(right: 8),
            //     child: Material(
            //       color: Colors.transparent,
            //       child: InkWell(
            //         onTap: () {
            //           // Implement voice search
            //           ScaffoldMessenger.of(context).showSnackBar(
            //             SnackBar(
            //               content: Text('Voice search coming soon!'),
            //               behavior: SnackBarBehavior.floating,
            //               duration: Duration(seconds: 2),
            //             ),
            //           );
            //         },
            //         borderRadius: BorderRadius.circular(20),
            //         child: Container(
            //           padding: EdgeInsets.all(8),
            //           child: Icon(
            //             Icons.mic,
            //             size: 20,
            //             color: Colors.grey[600],
            //           ),
            //         ),
            //       ),
            //     ),
            //   ),
          ],
        ),
      ),
    );
  }
}
