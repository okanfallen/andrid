import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:idle_rpg/core/utils/extensions.dart';
import 'package:idle_rpg/features/providers/global_providers.dart';
import 'package:idle_rpg/ui/core/ui_constants.dart';
import 'package:idle_rpg/ui/widgets/game_card.dart';

class RebirthTab extends ConsumerWidget {
  const RebirthTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stage = ref.watch(stageManagerProvider);
    final passive = ref.watch(passiveBonusesManagerProvider);
    final playerStats = ref.watch(playerStatsManagerProvider);
    final stageValue = stage.valueOrNull;
    final passiveValue = passive.valueOrNull;
    final statsValue = playerStats.valueOrNull;
    final canRebirth = (stageValue?.index ?? 1) >= 10;
    final soulsMultiplier = ref.watch(globalUpgradesManagerProvider.notifier).soulHarvestMultiplier();
    final souls = ((statsValue?.highestStage ?? 1) * 2 * soulsMultiplier).toInt();

    return ListView(
      padding: const EdgeInsets.all(10),
      children: [
        GameCard(
          accentColor: Colors.purple,
          child: Column(
            children: [
              const Icon(Icons.auto_awesome, color: Colors.purple, size: 40),
              const SizedBox(height: 8),
              Text(
                'Prestige Rebirth',
                style: GameStyles.title(context),
              ),
              const SizedBox(height: 4),
              const Text(
                'Resets stage, wave, hero levels, and hero unlocks. Only the starter hero remains. Souls, inventory, equipped items, and achievements are kept.',
                style: GameStyles.subtitle,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        GameCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Current Stage',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade400),
              ),
              const SizedBox(height: 2),
              Text(
                'Stage ${stageValue?.index ?? 1} - Wave ${stageValue?.wave ?? 1}',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const Divider(color: Colors.white24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Souls Reward',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade400),
                  ),
                  Text(
                    souls.compact(),
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.purple),
                  ),
                ],
              ),
              if (!canRebirth) ...[
                const SizedBox(height: 8),
                const GameBadge(text: 'Reach Stage 10', color: Colors.red),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Permanent Bonuses',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        const SizedBox(height: 8),
        _BonusCard(
          label: 'Damage',
          multiplier: passiveValue?.damageMultiplier ?? 1,
          icon: Icons.flash_on,
          color: Colors.red,
        ),
        _BonusCard(
          label: 'Health',
          multiplier: passiveValue?.healthMultiplier ?? 1,
          icon: Icons.favorite,
          color: Colors.green,
        ),
        _BonusCard(
          label: 'Gold',
          multiplier: passiveValue?.goldMultiplier ?? 1,
          icon: Icons.monetization_on,
          color: Colors.amber,
        ),
        _BonusCard(
          label: 'Experience',
          multiplier: passiveValue?.experienceMultiplier ?? 1,
          icon: Icons.star,
          color: Colors.blue,
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: canRebirth ? Colors.purple : Colors.grey.shade700,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: canRebirth ? () => _confirmRebirth(context, ref) : null,
            child: Text(
              canRebirth ? 'Rebirth' : 'Reach Stage 10',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _confirmRebirth(BuildContext context, WidgetRef ref) async {
    final settings = ref.read(settingsManagerProvider).valueOrNull;
    final needsConfirmation = settings?.confirmRebirthEnabled ?? true;
    var confirmed = true;
    if (needsConfirmation) {
      confirmed = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              backgroundColor: GameColors.panel,
              title: const Text('Confirm Rebirth'),
              content: const Text(
                'Your stage, wave, hero levels, and purchased heroes will reset. Only the starter hero remains. Souls, inventory, equipped items, and achievements are kept.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text('Rebirth', style: TextStyle(color: Colors.purple)),
                ),
              ],
            ),
          ) ??
          false;
    }

    if (confirmed) {
      final stage = ref.read(stageManagerProvider).valueOrNull;
      if (stage != null) {
        await ref.read(rebirthManagerProvider).rebirth(stage);
        await ref.read(saveManagerProvider.notifier).saveGame();
      }
    }
  }
}

class _BonusCard extends StatelessWidget {
  final String label;
  final double multiplier;
  final IconData icon;
  final Color color;

  const _BonusCard({
    required this.label,
    required this.multiplier,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GameCard(
        accentColor: color,
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
            Text(
              '+${((multiplier - 1) * 100).toStringAsFixed(0)}%',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: color),
            ),
          ],
        ),
      ),
    );
  }
}
