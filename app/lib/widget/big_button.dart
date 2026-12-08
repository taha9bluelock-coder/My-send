import 'package:flutter/material.dart';
import 'package:localsend_app/config/theme.dart';
import 'package:localsend_app/widget/glass/pressable.dart';
import 'package:localsend_app/widget/responsive_builder.dart';

/// Floating glass button: lifts on hover, sinks on press, glows when [filled].
class BigButton extends StatelessWidget {
  static const double desktopWidth = 100.0;
  static const double mobileWidth = 90.0;

  final IconData icon;
  final String label;
  final bool filled;
  final double? width;
  final VoidCallback onTap;

  const BigButton({
    required this.icon,
    required this.label,
    required this.filled,
    this.width,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = colorScheme.brightness == Brightness.dark;
    final sizingInformation = SizingInformation(MediaQuery.sizeOf(context).width);
    final buttonWidth = width ?? (sizingInformation.isDesktop ? desktopWidth : mobileWidth);
    final radius = BorderRadius.circular(22);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final duration = reduceMotion ? Duration.zero : const Duration(milliseconds: 220);

    return SizedBox(
      width: buttonWidth,
      height: 65.0,
      child: PressableBuilder(
        builder: (context, hovered, pressed) {
          final lift = (hovered && !pressed) ? -3.0 : 0.0;
          return AnimatedScale(
            scale: pressed ? .95 : 1,
            duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 140),
            curve: Curves.easeOutCubic,
            child: AnimatedContainer(
              duration: duration,
              curve: Curves.easeOutCubic,
              transform: Matrix4.translationValues(0, lift, 0),
              decoration: BoxDecoration(
                borderRadius: radius,
                gradient: filled ? colorScheme.primaryGradient : colorScheme.glassGradient,
                border: Border.all(color: filled ? Colors.white.withValues(alpha: .28) : colorScheme.rimColor),
                boxShadow: filled
                    ? [
                        BoxShadow(
                          color: colorScheme.primary.withValues(alpha: hovered ? .60 : .45),
                          blurRadius: hovered ? 30 : 22,
                          spreadRadius: -8,
                          offset: Offset(0, hovered ? 14 : 10),
                        ),
                      ]
                    : [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: isDark ? (hovered ? .55 : .40) : (hovered ? .16 : .10)),
                          blurRadius: hovered ? 24 : 18,
                          spreadRadius: -8,
                          offset: Offset(0, hovered ? 12 : 8),
                        ),
                      ],
              ),
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  elevation: 0,
                  shadowColor: Colors.transparent,
                  backgroundColor: Colors.transparent,
                  foregroundColor: filled ? colorScheme.onPrimary : colorScheme.onSurface,
                  shape: RoundedRectangleBorder(borderRadius: radius),
                  padding: const EdgeInsets.only(left: 2, right: 2, top: 10, bottom: 8),
                ),
                onPressed: onTap,
                child: Column(
                  mainAxisSize: MainAxisSize.max,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Icon(icon),
                    FittedBox(
                      alignment: Alignment.bottomCenter,
                      child: Text(label, maxLines: 1),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
