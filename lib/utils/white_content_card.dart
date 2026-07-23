import 'package:flutter/material.dart';
import 'package:fintrack_flutter/theme/app_theme.dart';

class WhiteContentCard extends StatelessWidget {
  final String title;
  final Widget child;
  final Widget? trailing; // Perfect for action buttons or picker dropdowns
  final EdgeInsetsGeometry padding;

  const WhiteContentCard({
    super.key,
    required this.title,
    required this.child,
    this.trailing,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha:0.05),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Card Header Row
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
                ),
                if(trailing != null) trailing!,
              ],
            ),
          ),
          // Content Layout Slot
          Padding(
            padding: padding,
            child: child,
          ),
        ],
      ),
    );
  }
}