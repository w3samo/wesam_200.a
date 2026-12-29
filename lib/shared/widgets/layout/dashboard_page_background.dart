import 'package:flutter/material.dart';
import 'package:tenders_platform/core/constants/colors.dart';

class DashboardPageBackground extends StatelessWidget {
  final Widget child;
  final double? maxWidth; // ✅ أضف هذا السطر (اجعله optional)

  const DashboardPageBackground({
    super.key,
    required this.child,
    this.maxWidth,
  });

  @override
  Widget build(BuildContext context) {
    final Widget constrained = maxWidth == null
        ? child
        : Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth!),
              child: child,
            ),
          );
    final Widget content = SizedBox(width: double.infinity, child: constrained);
    return Stack(
      children: [
        Positioned.fill(
          child: Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFFF4F8FF),
                  Color(0xFFEAF2FF),
                  Color(0xFFF8FBFF),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
        ),
        Positioned(
          top: -90,
          left: -30,
          child: _bgCircle(
            220,
            AppColors.primary.withValues(alpha: 0.10),
          ),
        ),
        Positioned(
          top: 210,
          right: -60,
          child: _bgCircle(
            180,
            AppColors.secondary.withValues(alpha: 0.10),
          ),
        ),
        Positioned(
          bottom: -100,
          left: -50,
          child: _bgCircle(
            230,
            AppColors.primaryLight.withValues(alpha: 0.10),
          ),
        ),
        content,
      ],
    );
  }

  Widget _bgCircle(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
      ),
    );
  }
}

class DashboardSurfaceCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;

  const DashboardSurfaceCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFDDE8FF)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.07),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}
