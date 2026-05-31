import 'package:flutter/material.dart';

class BlipColors {
  const BlipColors._();

  static const purple = Color(0xFF6C63FF);
  static const purpleLight = Color(0xFF8B84FF);
  static const purpleDark = Color(0xFF5146FF);

  static const background = Color(0xFF0A0F1F);
  static const surface = Color(0xFF111827);
  static const elevatedSurface = Color(0xFF1A2238);
  static const border = Color(0xFF2B3447);

  static const primaryText = Color(0xFFFFFFFF);
  static const secondaryText = Color(0xFFAAB3C5);
  static const mutedText = Color(0xFF6B7280);

  static const income = Color(0xFF22C55E);
  static const expense = Color(0xFFEF4444);
  static const debt = Color(0xFFF59E0B);
  static const neutral = Color(0xFF60A5FA);
  static const info = Color(0xFF3B82F6);
}

class BlipRadii {
  const BlipRadii._();

  static const card = 24.0;
  static const button = 16.0;
}

class BlipSpacing {
  const BlipSpacing._();

  static const xs = 6.0;
  static const sm = 12.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
}

class BlipTheme {
  const BlipTheme._();

  static ThemeData dark() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: BlipColors.purple,
      brightness: Brightness.dark,
      primary: BlipColors.purple,
      surface: BlipColors.surface,
      error: BlipColors.expense,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      fontFamily: 'Inter',
      scaffoldBackgroundColor: BlipColors.background,
      colorScheme: colorScheme,
      textTheme: const TextTheme(
        displaySmall: TextStyle(
          color: BlipColors.primaryText,
          fontWeight: FontWeight.w700,
        ),
        headlineMedium: TextStyle(
          color: BlipColors.primaryText,
          fontWeight: FontWeight.w700,
        ),
        titleLarge: TextStyle(
          color: BlipColors.primaryText,
          fontWeight: FontWeight.w700,
        ),
        titleMedium: TextStyle(
          color: BlipColors.primaryText,
          fontWeight: FontWeight.w700,
        ),
        bodyLarge: TextStyle(
          color: BlipColors.primaryText,
          fontWeight: FontWeight.w500,
        ),
        bodyMedium: TextStyle(
          color: BlipColors.secondaryText,
          fontWeight: FontWeight.w500,
        ),
        labelLarge: TextStyle(
          color: BlipColors.primaryText,
          fontWeight: FontWeight.w500,
        ),
        labelMedium: TextStyle(
          color: BlipColors.mutedText,
          fontWeight: FontWeight.w400,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: BlipColors.primaryText,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        color: BlipColors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(BlipRadii.card),
          side: const BorderSide(color: BlipColors.border),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: BlipColors.purple,
          foregroundColor: BlipColors.primaryText,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(BlipRadii.button),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: BlipColors.elevatedSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(BlipRadii.button),
          borderSide: const BorderSide(color: BlipColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(BlipRadii.button),
          borderSide: const BorderSide(color: BlipColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(BlipRadii.button),
          borderSide: const BorderSide(color: BlipColors.purpleLight),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: BlipColors.border,
        thickness: 1,
      ),
    );
  }
}

class BlipGradientButton extends StatelessWidget {
  const BlipGradientButton({
    required this.label,
    required this.onPressed,
    this.icon,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [BlipColors.purple, BlipColors.purpleLight],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(BlipRadii.button),
        boxShadow: [
          BoxShadow(
            color: BlipColors.purple.withValues(alpha: 0.35),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: FilledButton.icon(
        onPressed: onPressed,
        icon: Icon(icon ?? Icons.add, size: 18),
        label: Text(label),
        style: FilledButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
        ),
      ),
    );
  }
}
