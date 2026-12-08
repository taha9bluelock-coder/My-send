import 'package:flutter/material.dart';

/// Tracks hover / press state without taking part in the gesture arena,
/// so it can wrap buttons and tiles that already handle their own taps.
class PressableBuilder extends StatefulWidget {
  final Widget Function(BuildContext context, bool hovered, bool pressed) builder;

  const PressableBuilder({required this.builder, super.key});

  @override
  State<PressableBuilder> createState() => _PressableBuilderState();
}

class _PressableBuilderState extends State<PressableBuilder> {
  bool _hovered = false;
  bool _pressed = false;

  void _set({bool? hovered, bool? pressed}) {
    final h = hovered ?? _hovered;
    final p = pressed ?? _pressed;
    if (h == _hovered && p == _pressed) {
      return;
    }
    setState(() {
      _hovered = h;
      _pressed = p;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => _set(hovered: true),
      onExit: (_) => _set(hovered: false),
      child: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (_) => _set(pressed: true),
        onPointerUp: (_) => _set(pressed: false),
        onPointerCancel: (_) => _set(pressed: false),
        child: widget.builder(context, _hovered, _pressed),
      ),
    );
  }
}

/// Smooth micro-interaction: the child sinks slightly while pressed.
class Pressable extends StatelessWidget {
  final Widget child;
  final double pressedScale;

  const Pressable({required this.child, this.pressedScale = .975, super.key});

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    return PressableBuilder(
      builder: (context, hovered, pressed) {
        return AnimatedScale(
          scale: pressed ? pressedScale : 1,
          duration: reduceMotion ? Duration.zero : const Duration(milliseconds: 140),
          curve: Curves.easeOutCubic,
          child: child,
        );
      },
    );
  }
}
