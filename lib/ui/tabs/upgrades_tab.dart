import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:idle_rpg/core/utils/extensions.dart';
import 'package:idle_rpg/domain/domain.dart';
import 'package:idle_rpg/features/providers/global_providers.dart';
import 'package:idle_rpg/features/upgrades/global_upgrades_manager.dart';
import 'package:idle_rpg/ui/widgets/game_card.dart';

class UpgradesTab extends ConsumerWidget {
  const UpgradesTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currency = ref.watch(currencyManagerProvider).valueOrNull;
    final gold = currency?.gold ?? 0;
    final data = ref.watch(globalUpgradesManagerProvider).valueOrNull;

    if (data == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return GridView.builder(
      padding: const EdgeInsets.all(10),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.45,
      ),
      itemCount: UpgradeType.values.length,
      itemBuilder: (context, index) {
        final type = UpgradeType.values[index];
        final level = data.levelOf(type);
        final cost = GlobalUpgradesManager.upgradeCost(level);
        final effect = _effectText(type, level);
        final canAfford = gold >= cost;

        return _UpgradeCard(
          type: type,
          level: level,
          effect: effect,
          cost: cost,
          canAfford: canAfford,
        );
      },
    );
  }

  String _effectText(UpgradeType type, int level) {
    return switch (type) {
      UpgradeType.power => '+${(GlobalUpgradesManager.damageBonus(level) * 100).toStringAsFixed(0)}% DMG',
      UpgradeType.vitality => '+${(GlobalUpgradesManager.healthBonus(level) * 100).toStringAsFixed(0)}% HP',
      UpgradeType.attackSpeed => '+${(GlobalUpgradesManager.attackSpeedBonus(level) * 100).toStringAsFixed(0)}% SPD',
      UpgradeType.goldGain => '+${(GlobalUpgradesManager.goldGainBonus(level) * 100).toStringAsFixed(0)}% Gold',
      UpgradeType.bossHunter => '+${(GlobalUpgradesManager.bossHunterBonus(level) * 100).toStringAsFixed(0)}% Boss Gold',
      UpgradeType.lootLuck => '+${(GlobalUpgradesManager.lootLuckBonus(level) * 100).toStringAsFixed(0)}% Loot',
      UpgradeType.soulHarvest => '+${(GlobalUpgradesManager.soulHarvestBonus(level) * 100).toStringAsFixed(0)}% Souls',
      UpgradeType.critChance => '+${(GlobalUpgradesManager.critChanceBonus(level) * 100).toStringAsFixed(0)}% Crit',
      UpgradeType.critDamage => '+${(GlobalUpgradesManager.critDamageBonus(level) * 100).toStringAsFixed(0)}% Crit DMG',
    };
  }
}

class _UpgradeCard extends ConsumerWidget {
  final UpgradeType type;
  final int level;
  final String effect;
  final int cost;
  final bool canAfford;

  const _UpgradeCard({
    required this.type,
    required this.level,
    required this.effect,
    required this.cost,
    required this.canAfford,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return GameCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.amber.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(_icon, color: Colors.amber, size: 20),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  type.displayName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Lv $level',
            style: TextStyle(fontSize: 12, color: Colors.grey.shade400),
          ),
          const SizedBox(height: 2),
          Text(
            effect,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.amber),
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: canAfford ? Colors.amber : Colors.grey.shade700,
                foregroundColor: canAfford ? Colors.black : Colors.white54,
                padding: const EdgeInsets.symmetric(vertical: 6),
                minimumSize: const Size(double.infinity, 34),
              ),
              onPressed: () async {
                final success = await ref.read(globalUpgradesManagerProvider.notifier).upgradeLevel(
                  type,
                  ref.read(currencyManagerProvider.notifier),
                );
                if (success) {
                  await ref.read(saveManagerProvider.notifier).saveGame();
                }
              },
              child: Text(
                '${cost.compact()} Gold',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData get _icon => switch (type) {
    UpgradeType.power => Icons.flash_on,
    UpgradeType.vitality => Icons.favorite,
    UpgradeType.attackSpeed => Icons.bolt,
    UpgradeType.goldGain => Icons.monetization_on,
    UpgradeType.bossHunter => Icons.local_fire_department,
    UpgradeType.lootLuck => Icons.auto_awesome,
    UpgradeType.soulHarvest => Icons.bubble_chart,
    UpgradeType.critChance => Icons.center_focus_strong,
    UpgradeType.critDamage => Icons.whatshot,
  };
}
