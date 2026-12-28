import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

/// The app's look, matching the website (app/globals.css): quiet, solid
/// surfaces. Violet is the one accent; brass is only for music (chords, keys).
/// Screens should prefer `Theme.of(context).colorScheme` over the raw colors:
/// primary is the accent for text and icons, primaryContainer fills buttons,
/// secondary is brass, surfaceContainer is a card.
class Sanctuary {
  // Dark. Each has a light twin below; [tone] picks between them.
  static const accent = Color(0xFFB3A2FF);
  static const music = Color(0xFFE6BA68);
  static const teal = Color(0xFF78C6D3);
  static const rose = Color(0xFFF093B4);
  static const success = Color(0xFF7FCF9F);
  static const destructive = Color(0xFFFF8792);

  static const radiusSm = 8.0;
  static const radiusMd = 10.0;
  static const radiusLg = 16.0;

  static Color tone(BuildContext context, Color color) {
    if (Theme.of(context).brightness == Brightness.dark) return color;
    return switch (color) {
      accent => const Color(0xFF5B3FD1),
      music => const Color(0xFF8A5600),
      teal => const Color(0xFF0F6B7C),
      rose => const Color(0xFFA92D63),
      success => const Color(0xFF1C6F43),
      destructive => const Color(0xFFB3263E),
      _ => color,
    };
  }

  static ThemeData buildTheme([Brightness brightness = Brightness.dark]) {
    final isDark = brightness == Brightness.dark;
    final base = ThemeData(brightness: brightness, useMaterial3: true);

    Color pick(int dark, int light) => Color(isDark ? dark : light);
    final fg = pick(0xFFF0EEF6, 0xFF1A1822);
    final mutedColor = pick(0xFFA19DB1, 0xFF615D70);
    final surface = pick(0xFF0F0E14, 0xFFF7F6FA);
    final card = pick(0xFF16151D, 0xFFFFFFFF);
    final line = pick(0xFF292634, 0xFFE5E2EC);
    final lineStrong = pick(0xFF403C50, 0xFFCFCADB);
    final primary = pick(0xFFB3A2FF, 0xFF5B3FD1);
    final fill = pick(0xFF6B4FE0, 0xFF5B3FD1);
    final errorColor = pick(0xFFFF8792, 0xFFB3263E);

    // Material's own sizes, without its extra letter spacing: Inter doesn't need it.
    final textTheme = GoogleFonts.interTextTheme(
            Typography.englishLike2021.merge(base.textTheme))
        .apply(
      bodyColor: fg,
      displayColor: fg,
      letterSpacingFactor: 0,
    );

    final colorScheme = base.colorScheme.copyWith(
      surface: surface,
      surfaceContainerLowest: surface,
      surfaceContainerLow: card,
      surfaceContainer: card,
      surfaceContainerHigh: pick(0xFF1E1C27, 0xFFFFFFFF),
      surfaceContainerHighest: pick(0xFF23212D, 0xFFF1EFF6),
      onSurface: fg,
      onSurfaceVariant: mutedColor,
      primary: primary,
      onPrimary: pick(0xFF15121F, 0xFFFFFFFF),
      primaryContainer: fill,
      onPrimaryContainer: Colors.white,
      secondary: pick(0xFFE6BA68, 0xFF8A5600),
      onSecondary: pick(0xFF15121F, 0xFFFFFFFF),
      secondaryContainer: pick(0xFF2E2B3A, 0xFFE7E1FB),
      onSecondaryContainer: fg,
      error: errorColor,
      onError: pick(0xFF15121F, 0xFFFFFFFF),
      outline: lineStrong,
      outlineVariant: line,
    );

    return base.copyWith(
      scaffoldBackgroundColor: surface,
      canvasColor: surface,
      colorScheme: colorScheme,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: fg,
        // Most screens use a transparent bar, which Flutter takes for a dark
        // one, leaving white status icons on a light page.
        systemOverlayStyle: (isDark
                ? SystemUiOverlayStyle.light
                : SystemUiOverlayStyle.dark)
            .copyWith(statusBarColor: Colors.transparent),
        titleTextStyle: display(fontSize: 20, color: fg),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: fill,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 44),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMd),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          textStyle: GoogleFonts.inter(fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: fg,
          backgroundColor: card,
          minimumSize: const Size(0, 44),
          side: BorderSide(color: lineStrong),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radiusMd),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          textStyle: GoogleFonts.inter(fontWeight: FontWeight.w600),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: fill,
        foregroundColor: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(radiusLg)),
      ),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colorScheme.surfaceContainerHigh,
        showDragHandle: true,
      ),
      dividerTheme: DividerThemeData(color: line, space: 1, thickness: 1),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? const Color(0xFF1B1923) : Colors.white,
        hintStyle: TextStyle(color: mutedColor),
        alignLabelWithHint: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: BorderSide(color: lineStrong),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: BorderSide(color: lineStrong),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(radiusMd),
          borderSide: BorderSide(color: primary, width: 1.5),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      ),
      cardTheme: CardThemeData(
        color: card,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radiusLg),
          side: BorderSide(color: line),
        ),
      ),
      // Consistent, subtle page transition for pushed routes (detail/compose)
      // on both platforms. Tab switches use an IndexedStack, so they stay
      // instant — only pushed MaterialPages pick this up.
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: _SubtlePageTransitions(),
          TargetPlatform.iOS: _SubtlePageTransitions(),
        },
      ),
    );
  }

  /// Display font (Bricolage Grotesque) — use for headings and the brand mark.
  /// Leave [color] null to inherit the theme's foreground (so headings follow
  /// light/dark automatically); pass a color only to override.
  static TextStyle display({
    double fontSize = 24,
    FontWeight fontWeight = FontWeight.w600,
    Color? color,
  }) =>
      GoogleFonts.bricolageGrotesque(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        letterSpacing: -0.01 * fontSize,
      );

  /// Mono font (JetBrains Mono) — chords, keys, numbers and code.
  static TextStyle mono({
    double fontSize = 12,
    FontWeight fontWeight = FontWeight.w500,
    Color? color,
    double letterSpacing = 0,
  }) =>
      GoogleFonts.jetBrainsMono(
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        letterSpacing: letterSpacing,
      );

  /// The small name above a control or a group.
  static TextStyle label({Color? color, FontWeight fontWeight = FontWeight.w500}) =>
      GoogleFonts.inter(fontSize: 13, fontWeight: fontWeight, color: color);
}

/// Painted under the whole app; screens themselves are transparent.
class AppBackground extends StatelessWidget {
  const AppBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      ColoredBox(color: Theme.of(context).colorScheme.surface, child: child);
}

/// A card. (Named for the frosted look it once had.)
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(Sanctuary.radiusLg),
      ),
      // Own Material, so taps on tiles inside show over the card's fill.
      child: Material(type: MaterialType.transparency, child: child),
    );
  }
}

/// Compact, on-brand placeholder for "nothing here yet" lists — a tinted icon
/// chip over a title + optional hint. Centre it inside a scrollable so
/// pull-to-refresh still works.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.accent,
  });

  final IconData icon;
  final String title;
  final String? subtitle;

  /// Accent for the icon chip. Defaults to the theme's primary when null.
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final accentColor = accent ?? cs.primary;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 52,
            height: 52,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.10),
              border: Border.all(color: accentColor.withValues(alpha: 0.30)),
              borderRadius: BorderRadius.circular(Sanctuary.radiusLg),
            ),
            child: Icon(icon, size: 24, color: accentColor),
          ),
          const SizedBox(height: 14),
          Text(title,
              textAlign: TextAlign.center,
              style: Sanctuary.display(fontSize: 16, color: cs.onSurface)),
          if ((subtitle ?? '').isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(subtitle!,
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: cs.onSurfaceVariant, fontSize: 13, height: 1.4)),
          ],
        ],
      ),
    );
  }
}

/// A gentle fade + slight upward slide for pushed routes, so screen pushes
/// feel cohesive across Android and iOS rather than platform-default. Wired in
/// via [Sanctuary.buildTheme]'s `pageTransitionsTheme`.
class _SubtlePageTransitions extends PageTransitionsBuilder {
  const _SubtlePageTransitions();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return FadeTransition(
      opacity: curved,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.02),
          end: Offset.zero,
        ).animate(curved),
        child: child,
      ),
    );
  }
}
