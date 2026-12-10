import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

/// Reusable translucent surface with a subtle background blur.
class GlassContainer extends StatelessWidget {
  final Widget child;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final BorderRadius? borderRadius;
  final List<Color>? gradientColors;
  final Border? border;

  const GlassContainer({
    super.key,
    required this.child,
    this.width,
    this.height,
    this.padding = const EdgeInsets.all(16),
    this.margin = const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
    this.borderRadius,
    this.gradientColors,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = borderRadius ?? BorderRadius.circular(20);
    final gradient = LinearGradient(
      colors: gradientColors ?? (isDark
          ? [
              const Color(0xFF292B40).withOpacity(0.62),
              const Color(0xFF11131F).withOpacity(0.76),
            ]
          : [
              Colors.white.withOpacity(0.78),
              const Color(0xFFF5F6FF).withOpacity(0.68),
            ]),
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
    final outline = border ?? Border.all(
      color: isDark ? Colors.white.withOpacity(0.13) : Colors.white.withOpacity(0.9),
      width: 1.1,
    );

    return Container(
      width: width,
      height: height,
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black.withOpacity(0.28) : const Color(0xFF64748B).withOpacity(0.10),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              gradient: gradient,
              border: outline,
              borderRadius: radius,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
