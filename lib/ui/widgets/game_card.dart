import 'package:flutter/material.dart';
import 'package:idle_rpg/ui/core/ui_constants.dart';

class GameCard extends StatelessWidget {
  final Widget child;
  final Color? accentColor;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final bool glowing;

  const GameCard({
    super.key,
    required this.child,
    this.accentColor,
    this.padding = const EdgeInsets.all(UiConstants.cardPadding),
    this.onTap,
    this.glowing = false,
  });

  @override
  Widget build(BuildContext context) {
    final accent = accentColor ?? Colors.transparent;
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            GameColors.panel,
            GameColors.panelLight,
          ],
        ),
        borderRadius: BorderRadius.circular(UiConstants.borderRadius),
        border: Border.all(
          color: accent != Colors.transparent ? accent.withValues(alpha:0.4) : Colors.white.withValues(alpha:0.1),
          width: 1.5,
        ),
        boxShadow: glowing
            ? [
                BoxShadow(color: accent.withValues(alpha:0.3), blurRadius: 12, spreadRadius: 2),
              ]
            : [
                BoxShadow(color: Colors.black.withValues(alpha:0.3), blurRadius: 6, offset: const Offset(0, 3)),
              ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(UiConstants.borderRadius),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onTap,
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
  }
}

class GameBadge extends StatelessWidget {
  final String text;
  final Color color;
  final bool small;

  const GameBadge({
    super.key,
    required this.text,
    this.color = Colors.green,
    this.small = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: small ? 6 : 10, vertical: small ? 3 : 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha:0.2),
        border: Border.all(color: color.withValues(alpha:0.6)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: small ? 9 : 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
