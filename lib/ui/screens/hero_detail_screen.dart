import 'package:flutter/material.dart' hide Hero;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:idle_rpg/domain/domain.dart';
import 'package:idle_rpg/features/providers/global_providers.dart';

class HeroDetailScreen extends ConsumerWidget {
  final Hero hero;

  const HeroDetailScreen({
    super.key,
    required this.hero,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final heroes = ref.watch(heroManagerProvider).valueOrNull ?? [];
    final current = heroes.firstWhere(
      (h) => h.id == hero.id,
      orElse: () => hero,
    );
    final gold = ref.watch(currencyManagerProvider).valueOrNull?.gold ?? 0;

    return Scaffold(
      backgroundColor: Colors.grey.shade900,
      appBar: AppBar(
        backgroundColor: Colors.black.withValues(alpha: 0.3),
        title: Text(current.name),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            _UpgradeSection(
              label: 'HP',
              currentValue: current.maxHealth,
              increment: 10,
              costPerIncrement: 10,
              gold: gold,
              onUpgrade: (amount) async {
                final cost = amount * 10;
                final spent = await ref
                    .read(currencyManagerProvider.notifier)
                    .spendGold(cost);
                if (spent) {
                  ref
                      .read(heroManagerProvider.notifier)
                      .upgradeHealth(current, amount * 10);
                }
              },
            ),
            _UpgradeSection(
              label: 'Damage',
              currentValue: current.damage,
              increment: 1,
              costPerIncrement: 10,
              gold: gold,
              onUpgrade: (amount) async {
                final cost = amount * 10;
                final spent = await ref
                    .read(currencyManagerProvider.notifier)
                    .spendGold(cost);
                if (spent) {
                  ref
                      .read(heroManagerProvider.notifier)
                      .upgradeDamage(current, amount);
                }
              },
            ),
            _UpgradeSection(
              label: 'Attack Speed',
              currentValue: current.attackSpeed,
              increment: 0.01,
              costPerIncrement: 10,
              gold: gold,
              onUpgrade: (amount) async {
                final cost = amount * 10;
                final spent = await ref
                    .read(currencyManagerProvider.notifier)
                    .spendGold(cost);
                if (spent) {
                  ref
                      .read(heroManagerProvider.notifier)
                      .upgradeAttackSpeed(current, amount);
                }
              },
            ),
            const SizedBox(height: 8),
            if (current.equipment.isNotEmpty)
              const Text(
                'Equipped Items',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            const SizedBox(height: 8),
            ...current.equipment.entries.map(
              (entry) => _EquipmentSlotTile(
                hero: current,
                type: entry.key,
                equipment: entry.value,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EquipmentSlotTile extends ConsumerWidget {
  final Hero hero;
  final EquipmentType type;
  final Equipment equipment;

  const _EquipmentSlotTile({
    required this.hero,
    required this.type,
    required this.equipment,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      color: Colors.black.withValues(alpha: 0.3),
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        side: BorderSide(color: equipment.rarity.color, width: 2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    type.displayName,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade400,
                    ),
                  ),
                  Text(
                    equipment.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'HP +${equipment.healthBonus} | DMG +${equipment.damageBonus} | SPD +${equipment.attackSpeedBonus.toStringAsFixed(2)}',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade400),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.remove_circle, color: Colors.red),
              onPressed: () {
                ref.read(heroManagerProvider.notifier).unequip(hero, type);
                ref.read(inventoryManagerProvider.notifier).addEquipment(equipment);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _UpgradeSection extends StatelessWidget {
  final String label;
  final num currentValue;
  final num increment;
  final int costPerIncrement;
  final int gold;
  final void Function(int amount) onUpgrade;

  const _UpgradeSection({
    required this.label,
    required this.currentValue,
    required this.increment,
    required this.costPerIncrement,
    required this.gold,
    required this.onUpgrade,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.black.withValues(alpha: 0.3),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  currentValue.toString(),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.amber,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _UpgradeButton(
                  amount: 1,
                  increment: increment,
                  cost: costPerIncrement,
                  gold: gold,
                  onUpgrade: onUpgrade,
                ),
                const SizedBox(width: 8),
                _UpgradeButton(
                  amount: 10,
                  increment: increment,
                  cost: costPerIncrement * 10,
                  gold: gold,
                  onUpgrade: onUpgrade,
                ),
                const SizedBox(width: 8),
                _UpgradeButton(
                  amount: 100,
                  increment: increment,
                  cost: costPerIncrement * 100,
                  gold: gold,
                  onUpgrade: onUpgrade,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _UpgradeButton extends StatelessWidget {
  final int amount;
  final num increment;
  final int cost;
  final int gold;
  final void Function(int amount) onUpgrade;

  const _UpgradeButton({
    required this.amount,
    required this.increment,
    required this.cost,
    required this.gold,
    required this.onUpgrade,
  });

  @override
  Widget build(BuildContext context) {
    final canAfford = gold >= cost;
    final gain = (amount * increment).toStringAsFixed(
      increment is int ? 0 : 2,
    );

    return Expanded(
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: canAfford ? Colors.blue : Colors.grey,
          padding: const EdgeInsets.symmetric(vertical: 12),
        ),
        onPressed: canAfford ? () => onUpgrade(amount) : null,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '+$amount',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '+$gain',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey.shade300,
              ),
            ),
            Text(
              '$cost Gold',
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey.shade400,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
