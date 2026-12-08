import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:localsend_app/config/theme.dart';

/// Layered glass surface:
/// 1. soft drop shadow, 2. blurred backdrop, 3. translucent tinted fill,
/// 4. top sheen, 5. thin light border.
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry margin;
  final EdgeInsetsGeometry? padding;
  final BorderRadius borderRadius;

  /// Backdrop blur sigma. Use 0 to skip the blur (cheaper inside long lists).
  final double blur;

  /// Disables the drop shadow, e.g. for nested glass.
  final bool flat;

  const GlassCard({
    required this.child,
    this.margin = EdgeInsets.zero,
    this.padding,
    this.borderRadius = const BorderRadius.all(Radius.circular(24)),
    this.blur = 16,
    this.flat = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    Widget surface = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        gradient: cs.glassGradient,
        border: Border.all(color: cs.rimColor, width: 1),
      ),
      position: DecorationPosition.background,
      child: DecoratedBox(
        // top sheen: the light catching the upper edge of the glass
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          gradient: cs.glassSheen,
        ),
        child: padding == null ? child : Padding(padding: padding!, child: child),
      ),
    );

    surface = ClipRRect(
      borderRadius: borderRadius,
      child: blur > 0 ? BackdropFilter(filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur), child: surface) : surface,
    );

    return Padding(
      padding: margin,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          boxShadow: flat ? null : cs.glassShadow,
        ),
        child: surface,
      ),
    );
  }
}
