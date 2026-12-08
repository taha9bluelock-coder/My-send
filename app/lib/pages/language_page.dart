import 'package:flutter/material.dart';
import 'package:localsend_app/gen/strings.g.dart';
import 'package:localsend_app/provider/settings_provider.dart';
import 'package:localsend_app/util/i18n.dart';
import 'package:localsend_app/widget/glass/ambient_background.dart';
import 'package:localsend_app/widget/glass/glass_card.dart';
import 'package:localsend_app/widget/responsive_list_view.dart';
import 'package:localsend_app/widget/tv_focus_ring.dart';
import 'package:refena_flutter/refena_flutter.dart';

class LanguagePage extends StatelessWidget {
  const LanguagePage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = Translations.of(context);
    final activeLocale = context.ref.watch(settingsProvider.select((s) => s.locale));
    const shape = RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(18)));
    return AmbientBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(t.settingsTab.general.language),
      ),
      body: ResponsiveListView(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
        children: [
          ...[
            null,
            ...AppLocale.values,
          ].map((locale) {
            return TvFocusRing.around(
              shape: shape,
              child: GlassCard(
                margin: const EdgeInsets.only(bottom: 8),
                borderRadius: const BorderRadius.all(Radius.circular(18)),
                blur: 0,
                child: Material(
                  type: MaterialType.transparency,
                  child: ListTile(
                shape: shape,
                onTap: () async {
                  await context.ref.notifier(settingsProvider).setLocale(locale);
                  if (locale == null) {
                    await LocaleSettings.useDeviceLocale();
                  } else {
                    await LocaleSettings.setLocale(locale);
                  }
                },
                title: Row(
                  children: [
                    Flexible(
                      child: Text(locale?.getLocaleName() ?? t.settingsTab.general.languageOptions.system),
                    ),
                    if (locale == activeLocale) ...[
                      const SizedBox(width: 10),
                      Icon(Icons.check_circle_outline, color: Theme.of(context).colorScheme.primary),
                    ],
                  ],
                ),
              ),
                ),
              ),
            );
          }),
        ],
      ),
      ),
    );

  }
}
