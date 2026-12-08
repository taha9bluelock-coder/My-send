import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:localsend_app/gen/strings.g.dart';
import 'package:localsend_app/model/persistence/color_mode.dart';
import 'package:localsend_app/provider/device_info_provider.dart';
import 'package:localsend_app/util/native/platform_check.dart';
import 'package:localsend_app/util/ui/dynamic_colors.dart';
import 'package:refena_flutter/refena_flutter.dart';
import 'package:yaru/yaru.dart' as yaru;

const _fontFamily = 'IBMPlexSansArabic';

/// Radius used by input fields (modern look).
final _borderRadius = BorderRadius.circular(20);

/// The Yaru theme keeps its own compact corners.
final _yaruBorderRadius = BorderRadius.circular(5);

const double _radiusCard = 28;
const double _radiusDialog = 32;

/// My Send: deep navy glass surfaces with an electric-blue / cyan glow (dark).
final _mySendDark = ColorScheme.fromSeed(
  seedColor: const Color(0xFF3B8CFF),
  brightness: Brightness.dark,
).copyWith(
  primary: const Color(0xFF3B8CFF),
  onPrimary: const Color(0xFF02112E),
  primaryContainer: const Color(0xFF0A2A66),
  onPrimaryContainer: const Color(0xFFBBD7FF),
  secondary: const Color(0xFF8FA6CF),
  onSecondary: const Color(0xFF030A1A),
  secondaryContainer: const Color(0xFF0F1B38),
  onSecondaryContainer: const Color(0xFFE6EEFF),
  tertiary: const Color(0xFF38D4FF),
  onTertiary: const Color(0xFF00212B),
  tertiaryContainer: const Color(0xFF083A4A),
  onTertiaryContainer: const Color(0xFFB5EEFF),
  error: const Color(0xFFF87171),
  onError: const Color(0xFF2A0707),
  errorContainer: const Color(0xFF3A1414),
  onErrorContainer: const Color(0xFFFFC9C9),
  surface: const Color(0xFF040A1C),
  onSurface: const Color(0xFFE8F0FF),
  onSurfaceVariant: const Color(0xFF8FA3C7),
  surfaceBright: const Color(0xFF1A2A52),
  surfaceContainerLowest: const Color(0xFF02060F),
  surfaceContainerLow: const Color(0xFF050E22),
  surfaceContainer: const Color(0xFF081229),
  surfaceContainerHigh: const Color(0xFF0C1A38),
  surfaceContainerHighest: const Color(0xFF122349),
  outline: const Color(0xFF6C82AD),
  outlineVariant: const Color(0xFF1B2B52),
  inverseSurface: const Color(0xFFE8F0FF),
  onInverseSurface: const Color(0xFF040A1C),
  inversePrimary: const Color(0xFF1D5FD6),
  surfaceTint: Colors.transparent,
  shadow: Colors.black,
  scrim: Colors.black,
);

/// Clean light counterpart of the same design language.
final _mySendLight = ColorScheme.fromSeed(
  seedColor: const Color(0xFF1F6BFF),
  brightness: Brightness.light,
).copyWith(
  primary: const Color(0xFF1F6BFF),
  onPrimary: Colors.white,
  primaryContainer: const Color(0xFFD9E7FF),
  onPrimaryContainer: const Color(0xFF02143F),
  secondary: const Color(0xFF4C5F85),
  onSecondary: Colors.white,
  secondaryContainer: const Color(0xFFE1E9F9),
  onSecondaryContainer: const Color(0xFF0F1B33),
  tertiary: const Color(0xFF007EA8),
  onTertiary: Colors.white,
  tertiaryContainer: const Color(0xFFCFF1FF),
  onTertiaryContainer: const Color(0xFF00222E),
  error: const Color(0xFFDC2626),
  onError: Colors.white,
  errorContainer: const Color(0xFFFDE0E0),
  onErrorContainer: const Color(0xFF410909),
  surface: const Color(0xFFF2F6FD),
  onSurface: const Color(0xFF0B1426),
  onSurfaceVariant: const Color(0xFF4C5F85),
  surfaceContainerLowest: Colors.white,
  surfaceContainerLow: const Color(0xFFF8FAFE),
  surfaceContainer: Colors.white,
  surfaceContainerHigh: const Color(0xFFEAF0FA),
  surfaceContainerHighest: const Color(0xFFDFE7F5),
  outline: const Color(0xFF7F91B5),
  outlineVariant: const Color(0xFFD5DFF0),
  inverseSurface: const Color(0xFF0B1426),
  onInverseSurface: const Color(0xFFE8F0FF),
  inversePrimary: const Color(0xFF5EA2FF),
  surfaceTint: Colors.transparent,
  shadow: Colors.black,
  scrim: Colors.black,
);

ThemeData getTheme(ColorMode colorMode, Color customColor, Brightness brightness, DynamicColors? dynamicColors, {required bool isTv}) {
  final theme = colorMode == ColorMode.yaru ? _getYaruTheme(brightness) : _getLocalSendTheme(colorMode, customColor, brightness, dynamicColors);
  return isTv ? _withFocusRing(theme) : theme;
}

ThemeData _getLocalSendTheme(ColorMode colorMode, Color customColor, Brightness brightness, DynamicColors? dynamicColors) {
  final colorScheme = _determineColorScheme(colorMode, customColor, brightness, dynamicColors);
  final isDark = colorScheme.brightness == Brightness.dark;
  final rim = colorScheme.rimColor;
  final strongRim = isDark ? Colors.white.withValues(alpha: .20) : Colors.black.withValues(alpha: .14);
  final floatShadow = isDark ? Colors.black.withValues(alpha: .55) : Colors.black.withValues(alpha: .18);

  final inputBorder = OutlineInputBorder(
    borderSide: BorderSide(color: rim),
    borderRadius: _borderRadius,
  );
  final inputFocusedBorder = OutlineInputBorder(
    borderSide: BorderSide(color: colorScheme.primary.withValues(alpha: .75), width: 1.5),
    borderRadius: _borderRadius,
  );

  // https://github.com/localsend/localsend/issues/52
  // Plex has no CJK glyphs, so the platform fonts stay as fallback.
  final String? platformFont;
  if (checkPlatform([TargetPlatform.windows])) {
    platformFont = switch (LocaleSettings.currentLocale) {
      AppLocale.ja => 'Yu Gothic UI',
      AppLocale.ko => 'Malgun Gothic',
      AppLocale.zhCn => 'Microsoft YaHei UI',
      AppLocale.zhHk || AppLocale.zhTw => 'Microsoft JhengHei UI',
      _ => 'Segoe UI Variable Display',
    };
  } else if (checkPlatform([TargetPlatform.linux])) {
    platformFont = switch (LocaleSettings.currentLocale) {
      AppLocale.ja => 'Noto Sans CJK JP',
      AppLocale.ko => 'Noto Sans CJK KR',
      AppLocale.zhCn => 'Noto Sans CJK SC',
      AppLocale.zhHk || AppLocale.zhTw => 'Noto Sans CJK TC',
      _ => 'Noto Sans',
    };
  } else {
    platformFont = null;
  }
  final fontFallback = <String>[?platformFont];
  final baseText = TextStyle(fontFamily: _fontFamily, fontFamilyFallback: fontFallback);

  const buttonPadding = EdgeInsets.symmetric(horizontal: 22, vertical: 12);
  final buttonText = baseText.copyWith(fontSize: 14, fontWeight: FontWeight.w600);
  final indicatorColor = colorScheme.primary.withValues(alpha: .16);

  return ThemeData(
    colorScheme: colorScheme,
    useMaterial3: true,
    // same density on all platforms so desktop matches mobile (defaults to compact on desktop)
    visualDensity: VisualDensity.standard,
    scaffoldBackgroundColor: colorScheme.surface,
    cardColor: colorScheme.surfaceContainer,
    // Smooth micro-interactions: soft ripples, gentle hover, fade-forward page transitions.
    splashFactory: InkRipple.splashFactory,
    splashColor: colorScheme.primary.withValues(alpha: .10),
    highlightColor: colorScheme.primary.withValues(alpha: .05),
    hoverColor: (isDark ? Colors.white : colorScheme.primary).withValues(alpha: .05),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
        TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
        TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
      },
    ),
    // Minimal line icons: slightly smaller, light.
    iconTheme: IconThemeData(size: 22, color: colorScheme.onSurface),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(iconSize: 22),
    ),
    fontFamily: _fontFamily,
    fontFamilyFallback: fontFallback,
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: baseText.copyWith(fontSize: 20, fontWeight: FontWeight.w600, color: colorScheme.onSurface),
    ),
    cardTheme: CardThemeData(
      color: colorScheme.surfaceContainer.withValues(alpha: isDark ? .62 : .85),
      elevation: 0,
      shadowColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_radiusCard),
        side: BorderSide(color: rim),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: colorScheme.surfaceContainerHigh.withValues(alpha: isDark ? .94 : .96),
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_radiusDialog),
        side: BorderSide(color: rim),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: colorScheme.surfaceContainerHigh.withValues(alpha: isDark ? .94 : .96),
      modalBackgroundColor: colorScheme.surfaceContainerHigh.withValues(alpha: isDark ? .94 : .96),
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(_radiusDialog)),
        side: BorderSide(color: rim),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: colorScheme.surfaceContainerHighest,
      contentTextStyle: baseText.copyWith(fontSize: 14, color: colorScheme.onSurface),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: rim),
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      height: 64,
      indicatorColor: indicatorColor,
      indicatorShape: StadiumBorder(side: BorderSide(color: colorScheme.primary.withValues(alpha: .28))),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(color: selected ? colorScheme.primary : colorScheme.onSurfaceVariant);
      }),
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return baseText.copyWith(
          fontSize: 12,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          color: selected ? colorScheme.onSurface : colorScheme.onSurfaceVariant,
        );
      }),
    ),
    navigationRailTheme: NavigationRailThemeData(
      indicatorColor: indicatorColor,
      indicatorShape: const StadiumBorder(),
      selectedIconTheme: IconThemeData(color: colorScheme.primary),
      unselectedIconTheme: IconThemeData(color: colorScheme.onSurfaceVariant),
      selectedLabelTextStyle: baseText.copyWith(fontWeight: FontWeight.w600, color: colorScheme.onSurface),
      unselectedLabelTextStyle: baseText.copyWith(fontWeight: FontWeight.w500, color: colorScheme.onSurfaceVariant),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: isDark ? Colors.white.withValues(alpha: .05) : colorScheme.surfaceContainerHigh,
      border: inputBorder,
      focusedBorder: inputFocusedBorder,
      enabledBorder: inputBorder,
      contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        elevation: 5,
        shadowColor: floatShadow,
        surfaceTintColor: Colors.transparent,
        backgroundColor: colorScheme.secondaryContainer,
        foregroundColor: colorScheme.onSecondaryContainer,
        shape: StadiumBorder(side: BorderSide(color: strongRim.withValues(alpha: .12))),
        animationDuration: const Duration(milliseconds: 220),
        padding: buttonPadding,
        textStyle: buttonText,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        elevation: 6,
        shadowColor: colorScheme.primary.withValues(alpha: .55),
        surfaceTintColor: Colors.transparent,
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        shape: StadiumBorder(side: BorderSide(color: Colors.white.withValues(alpha: .22))),
        animationDuration: const Duration(milliseconds: 220),
        padding: buttonPadding,
        textStyle: buttonText,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        side: BorderSide(color: strongRim),
        shape: const StadiumBorder(),
        padding: buttonPadding,
        textStyle: buttonText,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        textStyle: buttonText,
      ),
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: colorScheme.primary,
      foregroundColor: colorScheme.onPrimary,
      elevation: 8,
      highlightElevation: 3,
      hoverElevation: 12,
      focusElevation: 10,
      shape: StadiumBorder(side: BorderSide(color: Colors.white.withValues(alpha: .22))),
    ),
    listTileTheme: ListTileThemeData(
      iconColor: colorScheme.onSurfaceVariant,
    ),
    toggleButtonsTheme: ToggleButtonsThemeData(
      borderRadius: BorderRadius.circular(14),
      borderColor: rim,
      selectedBorderColor: colorScheme.primary.withValues(alpha: .5),
      fillColor: indicatorColor,
      selectedColor: colorScheme.primary,
      textStyle: baseText.copyWith(fontWeight: FontWeight.w600),
    ),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: ButtonStyle(
        side: WidgetStatePropertyAll(BorderSide(color: strongRim)),
        textStyle: WidgetStatePropertyAll(buttonText),
      ),
    ),
    chipTheme: ChipThemeData(
      shape: StadiumBorder(side: BorderSide(color: rim)),
      labelStyle: baseText.copyWith(fontWeight: FontWeight.w500),
    ),
    popupMenuTheme: PopupMenuThemeData(
      color: colorScheme.surfaceContainerHighest,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: rim),
      ),
      textStyle: baseText.copyWith(fontSize: 14, color: colorScheme.onSurface),
    ),
    tooltipTheme: TooltipThemeData(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: rim),
      ),
      textStyle: baseText.copyWith(fontSize: 12, color: colorScheme.onSurface),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return colorScheme.onSurface.withValues(alpha: .38);
        }
        return states.contains(WidgetState.selected) ? colorScheme.onPrimary : colorScheme.outline;
      }),
      trackColor: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        if (states.contains(WidgetState.disabled)) {
          return colorScheme.onSurface.withValues(alpha: .12);
        }
        if (selected) {
          return colorScheme.primary;
        }
        return isDark ? Colors.white.withValues(alpha: .08) : colorScheme.surfaceContainerHighest;
      }),
      trackOutlineColor: WidgetStateProperty.resolveWith((states) {
        return states.contains(WidgetState.selected) ? Colors.transparent : strongRim;
      }),
    ),
    checkboxTheme: CheckboxThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
      side: WidgetStateBorderSide.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return const BorderSide(color: Colors.transparent, width: 0);
        }
        return BorderSide(color: colorScheme.outline, width: 1.5);
      }),
    ),
    sliderTheme: SliderThemeData(
      trackHeight: 6,
      activeTrackColor: colorScheme.primary,
      inactiveTrackColor: isDark ? Colors.white.withValues(alpha: .1) : colorScheme.surfaceContainerHighest,
      thumbColor: colorScheme.primary,
      overlayColor: colorScheme.primary.withValues(alpha: .12),
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      color: colorScheme.primary,
      linearTrackColor: isDark ? Colors.white.withValues(alpha: .08) : colorScheme.surfaceContainerHighest,
    ),
    dividerTheme: DividerThemeData(color: rim, thickness: 1),
  );
}

Future<void> updateSystemOverlayStyle(BuildContext context) async {
  final brightness = Theme.of(context).brightness;
  await updateSystemOverlayStyleWithBrightness(brightness);
}

Future<void> updateSystemOverlayStyleWithBrightness(Brightness brightness) async {
  if (checkPlatform([TargetPlatform.android])) {
    // See https://github.com/flutter/flutter/issues/90098
    final darkMode = brightness == Brightness.dark;
    final androidSdkInt = RefenaScope.defaultRef.read(deviceInfoProvider).androidSdkInt ?? 0;
    final bool edgeToEdge = androidSdkInt >= 29;

    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge); // ignore: unawaited_futures

    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: brightness == Brightness.light ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: edgeToEdge ? Colors.transparent : (darkMode ? Colors.black : Colors.white),
        systemNavigationBarContrastEnforced: false,
        systemNavigationBarIconBrightness: darkMode ? Brightness.light : Brightness.dark,
      ),
    );
  } else {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarBrightness: brightness, // iOS
        statusBarColor: Colors.transparent, // Not relevant to this issue
      ),
    );
  }
}

extension ThemeDataExt on ThemeData {
  /// This is the actual [cardColor] being used.
  Color get cardColorWithElevation {
    return ElevationOverlay.applySurfaceTint(cardColor, colorScheme.surfaceTint, 1);
  }
}

extension ColorSchemeExt on ColorScheme {
  /// Thin glassy border used on cards, dock, dialogs.
  Color get rimColor => brightness == Brightness.dark ? Colors.white.withValues(alpha: .13) : Colors.black.withValues(alpha: .08);

  /// Blue top highlight for primary surfaces.
  LinearGradient get primaryGradient => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color.lerp(primary, Colors.white, .24)!, primary],
  );

  /// Translucent fill of a glass layer (light catches the top-left edge).
  LinearGradient get glassGradient => LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: brightness == Brightness.dark
        ? [Colors.white.withValues(alpha: .095), Colors.white.withValues(alpha: .035)]
        : [Colors.white.withValues(alpha: .90), Colors.white.withValues(alpha: .62)],
  );

  /// Faint highlight along the top edge of a glass layer.
  LinearGradient get glassSheen => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    stops: const [0, .45],
    colors: [Colors.white.withValues(alpha: brightness == Brightness.dark ? .06 : .35), Colors.transparent],
  );

  /// Soft floating shadow (layered: ambient glow + depth).
  List<BoxShadow> get glassShadow => [
    BoxShadow(color: primary.withValues(alpha: brightness == Brightness.dark ? .10 : .05), blurRadius: 30, spreadRadius: -10),
    BoxShadow(
      color: Colors.black.withValues(alpha: brightness == Brightness.dark ? .38 : .08),
      blurRadius: 26,
      spreadRadius: -10,
      offset: const Offset(0, 14),
    ),
  ];

  List<BoxShadow> get primaryGlow => [
    BoxShadow(color: primary.withValues(alpha: .45), blurRadius: 22, spreadRadius: -8, offset: const Offset(0, 10)),
  ];

  Color get warning {
    return Colors.orange;
  }

  Color? get secondaryContainerIfDark {
    return brightness == Brightness.dark ? secondaryContainer : null;
  }

  Color? get onSecondaryContainerIfDark {
    return brightness == Brightness.dark ? onSecondaryContainer : null;
  }
}

extension InputDecorationThemeExt on InputDecorationThemeData {
  BorderRadius get borderRadius => _borderRadius;
}

/// A remote has no pointer, so the subtle default focus highlight is the only hint of where the user is.
/// The ring is drawn outside the focused element, so one color contrasts with the page behind every element.
BorderSide tvFocusRing(ColorScheme colorScheme) {
  return BorderSide(color: colorScheme.onSurface, width: 2, strokeAlign: BorderSide.strokeAlignOutside);
}

ThemeData _withFocusRing(ThemeData theme) {
  final ring = tvFocusRing(theme.colorScheme);

  ButtonStyle withRing(ButtonStyle? style) {
    final side = style?.side;
    return (style ?? const ButtonStyle()).copyWith(
      side: WidgetStateProperty.resolveWith((states) => states.contains(WidgetState.focused) ? ring : side?.resolve(states)),
    );
  }

  return theme.copyWith(
    elevatedButtonTheme: ElevatedButtonThemeData(style: withRing(theme.elevatedButtonTheme.style)),
    filledButtonTheme: FilledButtonThemeData(style: withRing(theme.filledButtonTheme.style)),
    outlinedButtonTheme: OutlinedButtonThemeData(style: withRing(theme.outlinedButtonTheme.style)),
    textButtonTheme: TextButtonThemeData(style: withRing(theme.textButtonTheme.style)),
    iconButtonTheme: IconButtonThemeData(style: withRing(theme.iconButtonTheme.style)),
  );
}

ColorScheme _determineColorScheme(ColorMode mode, Color customColor, Brightness brightness, DynamicColors? dynamicColors) {
  final defaultColorScheme = ColorScheme.fromSeed(
    seedColor: Colors.teal,
    brightness: brightness,
  );

  final colorScheme = switch (mode) {
    ColorMode.system => brightness == Brightness.light ? dynamicColors?.light : dynamicColors?.dark,
    ColorMode.localsend => brightness == Brightness.light ? _mySendLight : _mySendDark,
    ColorMode.oled => (dynamicColors?.dark ?? defaultColorScheme).copyWith(
      surface: Colors.black,
    ),
    ColorMode.yaru => throw 'Should reach here',
    ColorMode.custom => ColorScheme.fromSeed(
      seedColor: customColor,
      brightness: brightness,
    ),
  };

  return colorScheme ?? defaultColorScheme;
}

ThemeData _getYaruTheme(Brightness brightness) {
  final baseTheme = brightness == Brightness.light ? yaru.yaruLight : yaru.yaruDark;
  final colorScheme = baseTheme.colorScheme;

  final lightInputBorder = OutlineInputBorder(
    borderSide: BorderSide(color: colorScheme.secondaryContainer),
    borderRadius: _yaruBorderRadius,
  );

  final darkInputBorder = OutlineInputBorder(
    borderSide: BorderSide(color: colorScheme.secondaryContainer),
    borderRadius: _yaruBorderRadius,
  );

  InputDecorationThemeData;

  return baseTheme.copyWith(
    // same density on all platforms so desktop matches mobile (defaults to compact on desktop)
    visualDensity: VisualDensity.standard,
    navigationBarTheme: colorScheme.brightness == Brightness.dark
        ? NavigationBarThemeData(
            iconTheme: WidgetStateProperty.all(const IconThemeData(color: Colors.white)),
          )
        : null,
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: colorScheme.secondaryContainer,
      border: colorScheme.brightness == Brightness.light ? lightInputBorder : darkInputBorder,
      focusedBorder: colorScheme.brightness == Brightness.light ? lightInputBorder : darkInputBorder,
      enabledBorder: colorScheme.brightness == Brightness.light ? lightInputBorder : darkInputBorder,
      contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 10),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        foregroundColor: colorScheme.brightness == Brightness.dark ? Colors.white : null,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
    ),
  );
}
