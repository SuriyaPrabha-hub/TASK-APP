import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final Color? color;
  final Gradient? gradient;
  final double? width;
  final double? height;
  final VoidCallback? onTap;
  final List<BoxShadow>? shadows;
  final Border? border;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius = 24,
    this.color,
    this.gradient,
    this.width,
    this.height,
    this.onTap,
    this.shadows,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        height: height,
        margin: margin,
        padding: padding ?? const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: color ?? AppColors.backgroundWhite,
          gradient: gradient,
          borderRadius: BorderRadius.circular(borderRadius),
          border: border ??
              Border.all(
                color: gradient != null ? Colors.transparent : AppColors.glassBorder,
                width: 1,
              ),
          boxShadow: shadows ?? AppColors.softShadow,
        ),
        child: child,
      ),
    );
  }
}
