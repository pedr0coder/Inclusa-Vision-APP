import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../theme/app_colors.dart';

class AccessibleCard extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  final String? semanticsLabel;
  final String? semanticsHint;
  final EdgeInsetsGeometry? padding;
  final Color? backgroundColor;

  const AccessibleCard({
    super.key, required this.child, this.onTap,
    this.semanticsLabel, this.semanticsHint,
    this.padding, this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = backgroundColor ?? (isDark ? kCardDark : kSurface);
    final border = isDark ? kBorderDark : kBorderLight;
    return Semantics(
      label: semanticsLabel,
      hint: semanticsHint,
      button: onTap != null,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          splashColor: kPrimary.withOpacity(0.08),
          highlightColor: kPrimary.withOpacity(0.04),
          child: Container(
            padding: padding ?? const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: border),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class BusTimeButton extends StatelessWidget {
  final String time;
  final String lineNumber;
  final VoidCallback onTap;

  const BusTimeButton({
    super.key, required this.time,
    required this.lineNumber, required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Horário $time para a linha $lineNumber. Toque para selecionar.',
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          constraints: const BoxConstraints(minWidth: 60, minHeight: 48),
          decoration: BoxDecoration(
            color: kPrimaryContainer,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: kPrimary.withOpacity(0.3)),
          ),
          child: Text(
            time,
            style: GoogleFonts.inter(
              fontSize: 13, fontWeight: FontWeight.w600, color: kPrimaryDark,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
