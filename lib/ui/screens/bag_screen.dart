import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:idle_rpg/domain/domain.dart';
import 'package:idle_rpg/features/providers/global_providers.dart';

class BagScreen extends ConsumerWidget {
  const BagScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inventory = ref.watch(inventoryManagerProvider);
    final items = inventory.valueOrNull ?? [];

    return Scaffold(
      backgroundColor: Colors.grey.shade900,
      appBar: AppBar(
        backgroundColor: Colors.black.withValues(alpha: 0.3),
        title: const Text('Bag'),
        centerTitle: true,
      ),
      body: items.isEmpty
          ? const Center(child: Text('No items yet.'))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: items.length,
              itemBuilder: (context, index) => _EquipmentCard(
                equipment: items[index],
              ),
            ),
    );
  }
}

class _EquipmentCard extends ConsumerWidget {
  final Equipment equipment;

  const _EquipmentCard({required this.equipment});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      color: Colors.black.withValues(alpha: 0.3),
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        side: BorderSide(color: equipment.rarity.color, width: 2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  _equipmentIcon(equipment.type),
                  color: equipment.rarity.color,
                  size: 40,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        equipment.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        equipment.rarity.displayName,
                        style: TextStyle(
                          fontSize: 14,
                          color: equipment.rarity.color,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              'Level ${equipment.level}',
              style: TextStyle(fontSize: 14, color: Colors.grey.shade400),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                if (equipment.healthBonus > 0)
                  _StatChip(label: '+${equipment.healthBonus} HP'),
                if (equipment.damageBonus > 0)
                  _StatChip(label: '+${equipment.damageBonus} DMG'),
                if (equipment.attackSpeedBonus > 0)
                  _StatChip(label: '+${equipment.attackSpeedBonus.toStringAsFixed(2)} SPD'),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                    ),
                    onPressed: () => _showEquipDialog(context, ref),
                    child: const Text('Equip'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber,
                    ),
                    onPressed: () => _sell(context, ref),
                    child: Text('Sell (${_sellPrice(equipment)})'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey,
                    ),
                    onPressed: () => _showInspectDialog(context),
                    child: const Text('Inspect'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showEquipDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => _EquipDialog(equipment: equipment),
    );
  }

  void _showInspectDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => _InspectDialog(equipment: equipment),
    );
  }

  void _sell(BuildContext context, WidgetRef ref) {
    final price = _sellPrice(equipment);
    ref.read(inventoryManagerProvider.notifier).removeEquipment(equipment.id);
    ref.read(currencyManagerProvider.notifier).addGold(price);
  }
}

class _EquipDialog extends ConsumerWidget {
  final Equipment equipment;

  const _EquipDialog({required this.equipment});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final heroes = ref.watch(heroManagerProvider).valueOrNull ?? [];

    return AlertDialog(
      backgroundColor: Colors.grey.shade900,
      title: Text('Equip ${equipment.name}'),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: heroes.length,
          itemBuilder: (context, index) {
            final hero = heroes[index];
            return ListTile(
              leading: const Icon(Icons.person, color: Colors.blue),
              title: Text(hero.name),
              subtitle: Text('Items: ${hero.equipment.length}'),
              onTap: () {
                final oldItem = hero.equipment[equipment.type];
                ref.read(inventoryManagerProvider.notifier).removeEquipment(equipment.id);
                ref.read(heroManagerProvider.notifier).equip(hero, equipment);
                if (oldItem != null) {
                  ref.read(inventoryManagerProvider.notifier).addEquipment(oldItem);
                }
                Navigator.of(context).pop();
              },
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}

class _InspectDialog extends StatelessWidget {
  final Equipment equipment;

  const _InspectDialog({required this.equipment});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.grey.shade900,
      title: Text(equipment.name),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            equipment.rarity.displayName,
            style: TextStyle(
              color: equipment.rarity.color,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text('Type: ${equipment.type.displayName}'),
          Text('Level: ${equipment.level}'),
          const SizedBox(height: 12),
          const Text('Stats:', style: TextStyle(fontWeight: FontWeight.bold)),
          Text('HP: +${equipment.healthBonus}'),
          Text('DMG: +${equipment.damageBonus}'),
          Text('SPD: +${equipment.attackSpeedBonus.toStringAsFixed(2)}'),
          const SizedBox(height: 12),
          Text('Sell price: ${_sellPrice(equipment)} Gold'),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;

  const _StatChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Chip(
      backgroundColor: Colors.black.withValues(alpha: 0.4),
      label: Text(
        label,
        style: const TextStyle(fontSize: 12, color: Colors.white),
      ),
    );
  }
}

IconData _equipmentIcon(EquipmentType type) {
  return switch (type) {
    EquipmentType.weapon => Icons.sports_martial_arts,
    EquipmentType.helmet => Icons.security,
    EquipmentType.armor => Icons.shield,
    EquipmentType.gloves => Icons.pan_tool,
    EquipmentType.boots => Icons.run_circle,
    EquipmentType.accessory => Icons.star,
  };
}

int _sellPrice(Equipment equipment) {
  final multiplier = switch (equipment.rarity) {
    Rarity.common => 1,
    Rarity.uncommon => 2,
    Rarity.rare => 5,
    Rarity.epic => 10,
    Rarity.legendary => 25,
    Rarity.radiant => 100,
  };
  return multiplier * equipment.level * 5;
}
