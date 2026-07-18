import 'dart:ui';
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// GlassContainer — Reusable Liquid Glass surface widget.
///
/// Simulates Apple-style frosted glass using [BackdropFilter] + [ImageFilter.blur],
/// layered gradients, a top-edge specular highlight, and a subtle drop shadow.
class GlassContainer extends StatelessWidget {
  const GlassContainer({
    super.key,
    required this.child,
    this.borderRadius = 20.0,
    this.blurSigma = 14.0,
    this.opacity = 0.12,
    this.padding = const EdgeInsets.all(20),
    this.margin = EdgeInsets.zero,
    this.gradient,
    this.border = true,
    this.shadow = true,
    this.topHighlight = true,
    this.width,
    this.height,
    this.isDark,
  });

  final Widget child;
  final double borderRadius;
  final double blurSigma;

  /// Fill opacity (0.0–1.0) for the white-tinted glass layer
  final double opacity;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;

  /// Optional custom gradient — overrides the default glass gradient
  final Gradient? gradient;

  /// Whether to show the 1px border highlight
  final bool border;

  /// Whether to apply the drop shadow beneath
  final bool shadow;

  /// Whether to draw the specular top-edge highlight gradient
  final bool topHighlight;

  final double? width;
  final double? height;
  final bool? isDark;

  @override
  Widget build(BuildContext context) {
    final effectiveIsDark = isDark ?? (Theme.of(context).brightness == Brightness.dark);
    final radius = Radius.circular(borderRadius);
    final rrect = RoundedRectangleBorder(borderRadius: BorderRadius.all(radius));

    return Container(
      width: width,
      height: height,
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.all(radius),
        boxShadow: shadow
            ? [
                BoxShadow(
                  color: Colors.black.withOpacity(effectiveIsDark ? 0.35 : 0.12),
                  blurRadius: 32,
                  offset: const Offset(0, 8),
                  spreadRadius: -4,
                ),
                BoxShadow(
                  color: Colors.black.withOpacity(effectiveIsDark ? 0.15 : 0.06),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.all(radius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.all(radius),
              gradient: gradient ??
                  LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: effectiveIsDark
                        ? [
                            Colors.black.withOpacity(0.35),
                            Colors.black.withOpacity(0.15),
                          ]
                        : [
                            Colors.white.withOpacity(opacity + 0.3),
                            Colors.white.withOpacity(opacity + 0.15),
                          ],
                  ),
              border: border
                  ? Border.all(
                      color: effectiveIsDark
                          ? Colors.white.withOpacity(0.12)
                          : Colors.white.withOpacity(0.6),
                      width: 1.0,
                    )
                  : null,
            ),
            child: Stack(
              children: [
                // Top-edge specular highlight
                if (topHighlight)
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      height: borderRadius,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.only(
                          topLeft: radius,
                          topRight: radius,
                        ),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.white.withOpacity(effectiveIsDark ? 0.20 : 0.40),
                            Colors.white.withOpacity(0.0),
                          ],
                        ),
                      ),
                    ),
                  ),
                // Main content
                Padding(padding: padding, child: child),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A pressable version of [GlassContainer] with scale micro-interaction.
class TappableGlassContainer extends StatefulWidget {
  const TappableGlassContainer({
    super.key,
    required this.child,
    this.onTap,
    this.borderRadius = 20.0,
    this.blurSigma = 14.0,
    this.opacity = 0.12,
    this.padding = const EdgeInsets.all(20),
    this.margin = EdgeInsets.zero,
    this.gradient,
    this.border = true,
    this.shadow = true,
    this.topHighlight = true,
    this.width,
    this.height,
    this.isDark,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double borderRadius;
  final double blurSigma;
  final double opacity;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry margin;
  final Gradient? gradient;
  final bool border;
  final bool shadow;
  final bool topHighlight;
  final double? width;
  final double? height;
  final bool? isDark;

  @override
  State<TappableGlassContainer> createState() => _TappableGlassContainerState();
}

class _TappableGlassContainerState extends State<TappableGlassContainer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 120),
      reverseDuration: const Duration(milliseconds: 200),
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 0.96).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        widget.onTap?.call();
      },
      onTapCancel: () => _controller.reverse(),
      child: ScaleTransition(
        scale: _scaleAnim,
        child: GlassContainer(
          borderRadius: widget.borderRadius,
          blurSigma: widget.blurSigma,
          opacity: widget.opacity,
          padding: widget.padding,
          margin: widget.margin,
          gradient: widget.gradient,
          border: widget.border,
          shadow: widget.shadow,
          topHighlight: widget.topHighlight,
          width: widget.width,
          height: widget.height,
          isDark: widget.isDark,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Icon chip with tinted glass background — matches the fintech reference design
class GlassIconChip extends StatelessWidget {
  const GlassIconChip({
    super.key,
    required this.icon,
    required this.label,
    this.onTap,
    this.iconColor,
    this.backgroundColor,
    this.isDark,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Color? iconColor;
  final Color? backgroundColor;
  final bool? isDark;

  @override
  Widget build(BuildContext context) {
    final effectiveIsDark = isDark ?? Theme.of(context).brightness == Brightness.dark;
    final color = iconColor ?? AppColors.accentBlue;
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GlassContainer(
            borderRadius: 16,
            blurSigma: 10,
            opacity: 0.15,
            padding: const EdgeInsets.all(14),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                color.withOpacity(0.25),
                color.withOpacity(0.10),
              ],
            ),
            isDark: effectiveIsDark,
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: effectiveIsDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
            ),
          ),
        ],
      ),
    );
  }
}
