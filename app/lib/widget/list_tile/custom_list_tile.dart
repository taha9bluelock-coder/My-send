import 'package:flutter/material.dart';
import 'package:localsend_app/widget/glass/glass_card.dart';
import 'package:localsend_app/widget/glass/pressable.dart';
import 'package:localsend_app/widget/tv_focus_ring.dart';

class CustomListTile extends StatelessWidget {
  final Widget? icon;
  final Widget title;
  final Widget subTitle;
  final Widget? trailing;
  final EdgeInsets padding;
  final VoidCallback? onTap;

  const CustomListTile({
    this.icon,
    required this.title,
    required this.subTitle,
    this.trailing,
    this.padding = const EdgeInsets.all(15),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const borderRadius = BorderRadius.all(Radius.circular(22));
    const shape = RoundedRectangleBorder(borderRadius: borderRadius);
    return Pressable(
      pressedScale: .985,
      child: GlassCard(
        borderRadius: borderRadius,
        blur: 12,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: borderRadius,
            child: TvFocusRing(
              shape: shape,
              child: Padding(
                padding: padding,
                child: Row(
                  children: [
                    if (icon != null) ...[
                      icon!,
                      const SizedBox(width: 15),
                    ],
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          FittedBox(
                            child: title,
                          ),
                          const SizedBox(height: 5),
                          subTitle,
                        ],
                      ),
                    ),
                    ?trailing,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
