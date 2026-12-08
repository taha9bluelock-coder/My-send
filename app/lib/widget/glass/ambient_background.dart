import 'package:flutter/material.dart';

/// Deep navy page background with a subtle, slowly drifting ambient glow.
/// Put a transparent [Scaffold] inside it.
class AmbientBackground extends StatefulWidget {
  final Widget child;

  /// Faint My Send swoosh behind the content (used on the home page).
  final bool showSwoosh;

  const AmbientBackground({required this.child, this.showSwoosh = false, super.key});

  @override
  State<AmbientBackground> createState() => _AmbientBackgroundState();
}

class _AmbientBackgroundState extends State<AmbientBackground> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: const Duration(seconds: 26));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
            // ignore: discarded_futures
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _glow(Alignment center, Color color, double alpha, double radius) {
    return Positioned.fill(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: center,
            radius: radius,
            colors: [color.withValues(alpha: alpha), color.withValues(alpha: 0)],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = cs.brightness == Brightness.dark;
    return ColoredBox(
      color: cs.surface,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) {
                    final t = Curves.easeInOut.transform(_controller.value);
                    return Stack(
                      fit: StackFit.expand,
                      children: [
                        _glow(Alignment(.95 - .30 * t, -1.05 + .16 * t), cs.primary, isDark ? .15 : .09, .95),
                        _glow(Alignment(-1.0 + .25 * t, 1.05 - .14 * t), cs.tertiary, isDark ? .09 : .05, .85),
                        if (widget.showSwoosh)
                          Positioned(
                            left: -160,
                            bottom: 40,
                            child: Opacity(
                              opacity: isDark ? .16 : .08,
                              child: Image.asset('assets/img/my_send_swoosh.png', width: 560),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
          widget.child,
        ],
      ),
    );
  }
}
