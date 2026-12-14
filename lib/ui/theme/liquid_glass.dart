import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

/// iOS-style “liquid glass” look using transparency, borders, and gradients.
/// Real backdrop blur is used sparingly — only on overlays like dialogs —
/// because [BackdropFilter] is the most expensive paint operation in Flutter.
class LiquidGlassTheme {
  static ThemeData theme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final base = ColorScheme.fromSeed(
      seedColor: const Color(0xFF5AC8FA),
      brightness: brightness,
      primary: isDark ? const Color(0xFF64D2FF) : const Color(0xFF007AFF),
    );

    final glassBorder = isDark
        ? Colors.white.withValues(alpha: 0.22)
        : Colors.white.withValues(alpha: 0.65);
    final glassFill = isDark
        ? Colors.white.withValues(alpha: 0.12)
        : Colors.white.withValues(alpha: 0.58);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: base,
      scaffoldBackgroundColor: Colors.transparent,
      appBarTheme: AppBarTheme(
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: base.onSurface,
        centerTitle: false,
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: glassFill,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: glassBorder, width: 1),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark
            ? Colors.black.withValues(alpha: 0.28)
            : Colors.white.withValues(alpha: 0.62),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: glassBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: glassBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: base.primary, width: 1.5),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 0,
        backgroundColor: base.primary.withValues(alpha: 0.85),
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(
            color: Colors.white.withValues(alpha: isDark ? 0.25 : 0.5),
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: _glassFilledStyle(isDark, base, glassBorder),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: _glassOutlinedStyle(isDark, base, glassBorder),
      ),
      textButtonTheme: TextButtonThemeData(
        style: _glassTextStyle(base, glassBorder),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: base.onSurface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(_buttonRadius),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: glassFill,
        selectedColor: base.primary.withValues(alpha: isDark ? 0.35 : 0.28),
        secondarySelectedColor: base.primary.withValues(
          alpha: isDark ? 0.35 : 0.28,
        ),
        checkmarkColor: base.primary,
        labelStyle: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: base.onSurface,
        ),
        side: BorderSide(color: glassBorder),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_buttonRadius),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark
            ? const Color(0xFF1C2438).withValues(alpha: 0.92)
            : Colors.white.withValues(alpha: 0.9),
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_buttonRadius),
          side: BorderSide(color: glassBorder),
        ),
        contentTextStyle: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w500,
          color: base.onSurface,
        ),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: isDark
            ? const Color(0xFF141A33).withValues(alpha: 0.9)
            : Colors.white.withValues(alpha: 0.9),
        elevation: 0,
        headerBackgroundColor: base.primary.withValues(
          alpha: isDark ? 0.35 : 0.22,
        ),
        headerForegroundColor: base.onSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: glassBorder),
        ),
      ),
    );
  }

  // Shared button metrics — every button style in the app uses these so
  // Filled/Outlined/Text actions line up in the same row.
  static const double _buttonHeight = 48;
  static const double _buttonRadius = 14;
  static const EdgeInsets _buttonPadding = EdgeInsets.symmetric(
    horizontal: 16,
    vertical: 12,
  );
  static const TextStyle _buttonTextStyle = TextStyle(
    fontSize: 13,
    fontWeight: FontWeight.w600,
  );

  static ButtonStyle _glassFilledStyle(
    bool isDark,
    ColorScheme base,
    Color glassBorder,
  ) {
    return FilledButton.styleFrom(
      elevation: 0,
      backgroundColor: base.primary.withValues(alpha: isDark ? 0.55 : 0.72),
      foregroundColor: Colors.white,
      padding: _buttonPadding,
      minimumSize: const Size(0, _buttonHeight),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      textStyle: _buttonTextStyle,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_buttonRadius),
        side: BorderSide(
          color: Colors.white.withValues(alpha: isDark ? 0.28 : 0.45),
        ),
      ),
    );
  }

  static ButtonStyle _glassOutlinedStyle(
    bool isDark,
    ColorScheme base,
    Color glassBorder,
  ) {
    return OutlinedButton.styleFrom(
      elevation: 0,
      foregroundColor: base.onSurface,
      padding: _buttonPadding,
      minimumSize: const Size(0, _buttonHeight),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      textStyle: _buttonTextStyle,
      side: BorderSide(color: glassBorder, width: 1.2),
      backgroundColor: isDark
          ? Colors.white.withValues(alpha: 0.06)
          : Colors.white.withValues(alpha: 0.38),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_buttonRadius),
      ),
    );
  }

  static ButtonStyle _glassTextStyle(ColorScheme base, Color glassBorder) {
    return TextButton.styleFrom(
      foregroundColor: base.primary,
      padding: _buttonPadding,
      minimumSize: const Size(0, _buttonHeight),
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      textStyle: _buttonTextStyle,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_buttonRadius),
        side: BorderSide(color: glassBorder.withValues(alpha: 0.6)),
      ),
    );
  }
}

class GlassCanvas extends StatelessWidget {
  const GlassCanvas({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? [
                  const Color(0xFF0B1020),
                  const Color(0xFF141A33),
                  const Color(0xFF1A1228),
                ]
              : [
                  const Color(0xFFCFE9FF),
                  const Color(0xFFE8F4FF),
                  const Color(0xFFF2E8FF),
                ],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -80,
            right: -40,
            child: _Orb(
              size: 220,
              color: (isDark ? const Color(0xFF64D2FF) : const Color(0xFF007AFF))
                  .withValues(alpha: isDark ? 0.18 : 0.22),
            ),
          ),
          Positioned(
            bottom: 120,
            left: -60,
            child: _Orb(
              size: 260,
              color: (isDark ? const Color(0xFFBF5AF2) : const Color(0xFF5E5CE6))
                  .withValues(alpha: isDark ? 0.14 : 0.16),
            ),
          ),
          Positioned(
            top: 180,
            left: 40,
            child: _Orb(
              size: 120,
              color: (isDark ? const Color(0xFF32D74B) : const Color(0xFF34C759))
                  .withValues(alpha: 0.12),
            ),
          ),
          Positioned.fill(
            child: ColoredBox(
              color: isDark
                  ? const Color(0xFF080C18).withValues(alpha: 0.72)
                  : const Color(0xFFE8F0FA).withValues(alpha: 0.78),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class _Orb extends StatelessWidget {
  const _Orb({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}

class GlassScaffold extends StatelessWidget {
  const GlassScaffold({
    super.key,
    this.appBar,
    required this.body,
    this.floatingActionButton,
  });

  final PreferredSizeWidget? appBar;
  final Widget body;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) {
    return GlassCanvas(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: appBar,
        body: body,
        floatingActionButton: floatingActionButton,
      ),
    );
  }
}

class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 20,
    this.tint,
    this.blur = 0,
  });

  final Widget child;
  final EdgeInsets padding;
  final double radius;
  final Color? tint;

  /// Backdrop blur sigma. `0` (default) keeps the panel cheap — only enable
  /// on overlays that sit above busy content (dialogs, sheets).
  final double blur;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = isDark
        ? Colors.white.withValues(alpha: 0.22)
        : Colors.white.withValues(alpha: 0.58);
    final fill =
        tint ??
        (isDark
            ? Colors.black.withValues(alpha: 0.42)
            : Colors.white.withValues(alpha: 0.72));

    final panel = Container(
      padding: padding,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: border),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            fill,
            fill.withValues(alpha: (fill.a * 0.72).clamp(0.04, 1)),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.08),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );

    if (blur <= 0) return panel;

    // Clip first so the blur is confined to the rounded panel, then filter
    // the backdrop, then paint the glass fill + border on top.
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: panel,
      ),
    );
  }
}

class GlassDialogShell extends StatelessWidget {
  const GlassDialogShell({
    super.key,
    required this.title,
    required this.child,
    this.leading,
    this.onClose,
  });

  final String title;
  final Widget child;
  final Widget? leading;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: GlassPanel(
          padding: const EdgeInsets.fromLTRB(20, 16, 12, 20),
          blur: 20,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                Row(
                  children: [
                    if (leading != null) ...[leading!, const SizedBox(width: 10)],
                    Expanded(
                      child: Text(
                        title,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ),
                    IconButton(
                      onPressed: onClose,
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A tappable row styled like the rest of the glass UI — rounded panel,
/// hairline border, ink ripple. Drop-in replacement for a plain [ListTile]
/// in forms and dialogs.
class GlassTile extends StatelessWidget {
  const GlassTile({
    super.key,
    this.leading,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
  });

  final Widget? leading;
  final Widget title;
  final Widget? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return GlassPanel(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      radius: 16,
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  if (leading != null) ...[
                    IconTheme(
                      data: IconThemeData(color: colors.primary, size: 22),
                      child: leading!,
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      spacing: 2,
                      children: [
                        DefaultTextStyle(
                          style: Theme.of(context).textTheme.titleSmall!,
                          child: title,
                        ),
                        if (subtitle != null)
                          DefaultTextStyle(
                            style: Theme.of(context).textTheme.bodySmall!
                                .copyWith(
                                  color: colors.onSurface.withValues(
                                    alpha: 0.65,
                                  ),
                                ),
                            child: subtitle!,
                          ),
                      ],
                    ),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: 8),
                    trailing!,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Liquid-glass date picker — the full Material [DatePickerDialog] (calendar,
/// year selection, manual input) inside a [GlassPanel] with rounded borders.
/// Drop-in replacement for `showDatePicker`.
Future<DateTime?> showGlassDatePicker(
  BuildContext context, {
  required DateTime initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
  String? helpText,
  String? cancelText,
  String? confirmText,
}) {
  return showDialog<DateTime>(
    context: context,
    builder: (dialogContext) {
      return Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(
          horizontal: 24,
          vertical: 24,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400),
          child: GlassPanel(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            radius: 24,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: DatePickerDialog(
                initialDate: initialDate,
                firstDate: firstDate,
                lastDate: lastDate,
                helpText: helpText,
                cancelText: cancelText,
                confirmText: confirmText,
              ),
            ),
          ),
        ),
      );
    },
  );
}

class GlassPill extends StatelessWidget {
  const GlassPill({
    super.key,
    required this.label,
    required this.color,
    this.icon,
  });

  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
