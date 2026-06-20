import 'package:flutter/material.dart';

class FloatingMenuButton extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;
  final bool hasNotification;
  final String badgeText;

  const FloatingMenuButton({
    super.key,
    required this.icon,
    this.color = Colors.amber,
    this.onTap,
    this.hasNotification = false,
    this.badgeText = '',
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.black.withValues(alpha:0.6),
            border: Border.all(color: color.withValues(alpha:0.6), width: 2),
            boxShadow: [
              BoxShadow(color: color.withValues(alpha:0.2), blurRadius: 8, spreadRadius: 1),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Icon(icon, color: Colors.white, size: 22),
              if (hasNotification)
                Positioned(
                  right: 2,
                  top: 2,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                    child: badgeText.isNotEmpty
                        ? Text(badgeText, style: const TextStyle(fontSize: 8, color: Colors.white, fontWeight: FontWeight.bold))
                        : const SizedBox(width: 6, height: 6),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
