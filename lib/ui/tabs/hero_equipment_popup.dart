import 'package:flutter/material.dart' hide Hero;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:idle_rpg/domain/domain.dart';
import 'package:idle_rpg/features/providers/global_providers.dart';
import 'package:idle_rpg/ui/core/ui_constants.dart';

class HeroEquipmentPopup extends ConsumerWidget {
  final Hero hero;

  const HeroEquipmentPopup({super.key, required this.hero});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final heroes = ref.watch(heroManagerProvider).valueOrNull ?? [];
    final current = heroes.firstWhere(
      (h) => h.id == hero.id,
      orElse: () => hero,
    );

    return AlertDialog(
      backgroundColor: GameColors.panel,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(UiConstants.borderRadius)),
      title: Row(
        children: [
          const _HeroCircle(),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              '${current.name} Equipment',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
      content: SizedBox(
        width: MediaQuery.of(context).size.width * 0.5,
        height: MediaQuery.of(context).size.height * 0.4,
        child: GridView.count(
          crossAxisCount: 2,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.1,
          children: EquipmentType.values.map((type) {
            return _SlotTile(
              hero: current,
              type: type,
              equipped: current.equipment[type],
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _SlotTile extends ConsumerWidget {
  final Hero hero;
  final EquipmentType type;
  final Equipment? equipped;

  const _SlotTile({
    required this.hero,
    required this.type,
    required this.equipped,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return InkWell(
      onTap: () => _showSlotPicker(context, ref),
      child: Container(
        decoration: BoxDecoration(
          color: GameColors.panelLight,
          border: Border.all(
            color: equipped?.rarity.color ?? Colors.grey.shade700,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              _equipmentIcon(type),
              color: equipped?.rarity.color ?? Colors.grey,
              size: 28,
            ),
            const SizedBox(height: 4),
            Text(
              type.displayName,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade400),
            ),
            if (equipped != null) ...[
              const SizedBox(height: 4),
              Text(
                'Lvl ${equipped!.level}',
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
              ),
              Text(
                equipped!.rarity.displayName,
                style: TextStyle(fontSize: 9, color: equipped!.rarity.color),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _showSlotPicker(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => _SlotPickerDialog(
        hero: hero,
        type: type,
      ),
    );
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
}

class _SlotPickerDialog extends ConsumerWidget {
  final Hero hero;
  final EquipmentType type;

  const _SlotPickerDialog({
    required this.hero,
    required this.type,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inventory = ref.watch(inventoryManagerProvider).valueOrNull ?? [];
    final candidates = inventory.where((e) => e.type == type).toList();

    return AlertDialog(
      backgroundColor: GameColors.panel,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(UiConstants.borderRadius)),
      title: Text('Select ${type.displayName}'),
      content: SizedBox(
        width: MediaQuery.of(context).size.width * 0.5,
        height: MediaQuery.of(context).size.height * 0.4,
        child: candidates.isEmpty
            ? const Center(
                child: Text(
                  'No items available.',
                  style: TextStyle(color: Colors.white70),
                ),
              )
            : GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  childAspectRatio: 0.8,
                ),
                itemCount: candidates.length,
                itemBuilder: (context, index) {
                  final item = candidates[index];
                  return InkWell(
                    onTap: () async {
                      final oldItem = hero.equipment[type];
                      ref.read(inventoryManagerProvider.notifier).removeEquipment(item.id);
                      ref.read(heroManagerProvider.notifier).equip(hero, item);
                      if (oldItem != null) {
                        ref.read(inventoryManagerProvider.notifier).addEquipment(oldItem);
                      }
                      Navigator.of(context).pop();
                      await ref.read(saveManagerProvider.notifier).saveGame();
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: GameColors.panelLight,
                        border: Border.all(color: item.rarity.color, width: 2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.all(4),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _equipmentIcon(item.type),
                            color: item.rarity.color,
                            size: 28,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Lvl ${item.level}',
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            item.rarity.displayName,
                            style: TextStyle(fontSize: 9, color: item.rarity.color),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        if (hero.equipment[type] != null)
          TextButton(
            onPressed: () async {
              final equipped = hero.equipment[type]!;
              ref.read(heroManagerProvider.notifier).unequip(hero, type);
              ref.read(inventoryManagerProvider.notifier).addEquipment(equipped);
              Navigator.of(context).pop();
              await ref.read(saveManagerProvider.notifier).saveGame();
            },
            child: const Text('Unequip', style: TextStyle(color: Colors.red)),
          ),
      ],
    );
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
}

class _HeroCircle extends StatelessWidget {
  const _HeroCircle();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.blue, Colors.deepPurple],
        ),
      ),
      child: const Icon(Icons.person, color: Colors.white, size: 20),
    );
  }
}
