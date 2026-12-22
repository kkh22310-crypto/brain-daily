import 'package:flutter/material.dart';

import 'models.dart';

class Brand {
  static const primary = Color(0xFF5B4BFF);
  static const violet = Color(0xFF9B5CFF);
  static const pink = Color(0xFFFF6FA8);
  static const bg = Color(0xFFF4F3FA);
  static const ink = Color(0xFF1C1B2E);

  static const gradient = LinearGradient(
    colors: [primary, violet, pink],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static List<BoxShadow> softShadow(BuildContext context) =>
      Theme.of(context).brightness == Brightness.light
          ? [
              BoxShadow(
                  color: const Color(0xFF5B4BFF).withValues(alpha: 0.08),
                  blurRadius: 24,
                  offset: const Offset(0, 8)),
            ]
          : const [];
}

extension DomainGradient on Domain {
  LinearGradient get gradient => LinearGradient(
        colors: [color, Color.lerp(color, Colors.white, 0.35)!],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
}

ThemeData buildTheme(Brightness b) {
  final light = b == Brightness.light;
  final scheme = ColorScheme.fromSeed(seedColor: Brand.primary, brightness: b);
  final base = ThemeData(useMaterial3: true, colorScheme: scheme);
  return base.copyWith(
    scaffoldBackgroundColor: light ? Brand.bg : scheme.surface,
    textTheme: base.textTheme.apply(
      bodyColor: light ? Brand.ink : null,
      displayColor: light ? Brand.ink : null,
    ),
    cardTheme: CardThemeData(
      elevation: 0,
      color: light ? Colors.white : scheme.surfaceContainer,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        textStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: light ? Colors.white : scheme.surfaceContainer,
      indicatorColor: Brand.primary.withValues(alpha: 0.14),
      height: 70,
      surfaceTintColor: Colors.transparent,
      labelTextStyle: WidgetStateProperty.all(
          const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
    ),
  );
}
