import 'package:flutter/material.dart';
import 'package:idle_rpg/core/utils/extensions.dart';
import 'package:idle_rpg/ui/core/ui_constants.dart';

class ResourceBar extends StatelessWidget {
  final int gold;
  final int gems;
  final int souls;

  const ResourceBar({
    super.key,
    required this.gold,
    required this.gems,
    required this.souls,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: GameColors.panel,
        border: Border(bottom: BorderSide(color: Colors.white.withValues(alpha:0.1))),
      ),
      child: Row(
        children: [
          Expanded(child: _ResourcePill(icon: Icons.monetization_on, color: GameColors.gold, value: gold, label: 'Gold')),
          const SizedBox(width: 8),
          Expanded(child: _ResourcePill(icon: Icons.diamond, color: GameColors.gems, value: gems, label: 'Gems')),
          const SizedBox(width: 8),
          Expanded(child: _ResourcePill(icon: Icons.local_fire_department, color: GameColors.souls, value: souls, label: 'Souls')),
        ],
      ),
    );
  }
}

class _ResourcePill extends StatelessWidget {
  final IconData icon;
  final Color color;
  final int value;
  final String label;

  const _ResourcePill({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: GameColors.panelLight,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha:0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 18),
          const SizedBox(width: 6),
          Expanded(
            child: AnimatedSwitcher(
              duration: UiConstants.animationMedium,
              transitionBuilder: (child, animation) => FadeTransition(opacity: animation, child: child),
              child: Text(
                value.compact(),
                key: ValueKey(value),
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
