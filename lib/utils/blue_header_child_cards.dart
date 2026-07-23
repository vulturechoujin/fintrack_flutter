import 'package:flutter/material.dart';

class BlueHeaderChildCard extends StatelessWidget {
  final Widget child;

  const BlueHeaderChildCard({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha:0.10),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Colors.white.withValues(alpha:0.16),
          width: 1,
        ),
      ),
      child: child,
    );
  }
}