import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:sama_budget/theme/app_colors.dart';

/// Fond de l'application : couleur de base + 4 grands halos flous.
class GlassBackground extends StatelessWidget {
  final Widget child;
  const GlassBackground({super.key, required this.child});

  Widget _halo(Color color, double opacity, double size,
      {double? top, double? bottom, double? left, double? right}) {
    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: IgnorePointer(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(
              colors: [
                color.withValues(alpha: opacity),
                color.withValues(alpha: 0),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.background,
      child: Stack(
        children: [
          _halo(AppColors.haloBlue, 0.55, 460, top: -170, left: -170),
          _halo(AppColors.haloPale, 0.80, 440, top: -150, right: -170),
          _halo(AppColors.haloMint, 0.40, 460, bottom: -170, left: -170),
          _halo(AppColors.haloLavender, 0.45, 460, bottom: -170, right: -170),
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}

/// Surface « liquid glass » : flou d'arrière-plan, bordure fine et ombre douce.
class GlassContainer extends StatelessWidget {
  final Widget? child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double radius;
  final bool circle;
  final double? width;
  final double? height;
  final AlignmentGeometry? alignment;

  /// Variante « bleue » (carte du solde / résumé des budgets).
  final bool hero;
  final double sigma;
  final double whiteOpacity;
  final Color? tint;

  const GlassContainer({
    super.key,
    this.child,
    this.padding,
    this.margin,
    this.radius = 22,
    this.circle = false,
    this.width,
    this.height,
    this.alignment,
    this.hero = false,
    this.sigma = 22,
    this.whiteOpacity = 0.45,
    this.tint,
  });

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(radius);
    final shadowColor = hero ? AppColors.primary : AppColors.primary;
    final shadow = BoxShadow(
      color: shadowColor.withValues(alpha: hero ? 0.28 : 0.12),
      blurRadius: hero ? 30 : 34,
      offset: const Offset(0, 10),
    );
    final borderColor = Colors.white.withValues(alpha: hero ? 0.25 : 0.75);
    final effectiveSigma = hero ? 24.0 : sigma;

    final decoration = BoxDecoration(
      color: hero ? null : (tint ?? Colors.white.withValues(alpha: whiteOpacity)),
      gradient: hero
          ? LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.primary.withValues(alpha: 0.78),
                AppColors.primaryDeep.withValues(alpha: 0.90),
              ],
            )
          : null,
      shape: circle ? BoxShape.circle : BoxShape.rectangle,
      borderRadius: circle ? null : borderRadius,
      border: Border.all(color: borderColor, width: 1),
    );

    final blurred = BackdropFilter(
      filter: ImageFilter.blur(sigmaX: effectiveSigma, sigmaY: effectiveSigma),
      child: Container(
        padding: padding,
        alignment: alignment,
        decoration: decoration,
        child: child,
      ),
    );

    return Container(
      width: width,
      height: height,
      margin: margin,
      decoration: BoxDecoration(
        shape: circle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: circle ? null : borderRadius,
        boxShadow: [shadow],
      ),
      child: circle
          ? ClipOval(child: blurred)
          : ClipRRect(borderRadius: borderRadius, child: blurred),
    );
  }
}
