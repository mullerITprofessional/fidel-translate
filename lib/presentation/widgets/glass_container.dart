import 'package:flutter/material.dart';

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
    Key? key,
    required this.child,
    this.width,
    this.height,
    this.padding = const EdgeInsets.all(16),
    this.margin = const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
    this.borderRadius,
    this.gradientColors,
    this.border,
  }) : super(key: key);

  @override
  Widget build(key) {
    final isDark = Theme.of(key).brightness == Brightness.dark;
    
    // Glassmorphism styling defaults
    final defaultBorderRadius = borderRadius ?? BorderRadius.circular(20);
    
    final defaultGradient = LinearGradient(
      colors: gradientColors ?? (isDark 
          ? [
              const Color(0xFF1E2030).withOpacity(0.4),
              const Color(0xFF161722).withOpacity(0.6),
            ]
          : [
              Colors.white.withOpacity(0.85),
              Colors.white.withOpacity(0.6),
            ]),
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    final defaultBorder = border ?? Border.all(
      color: isDark 
          ? Colors.white.withOpacity(0.08)
          : Colors.black.withOpacity(0.05),
      width: 1.5,
    );

    return Container(
      width: width,
      height: height,
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: defaultBorderRadius,
        gradient: defaultGradient,
        border: defaultBorder,
        boxShadow: [
          BoxShadow(
            color: isDark 
                ? Colors.black.withOpacity(0.3)
                : Colors.black.withOpacity(0.03),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}
