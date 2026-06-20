import 'package:flutter/material.dart' hide Hero;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:idle_rpg/domain/domain.dart';
import 'package:idle_rpg/features/providers/global_providers.dart';
import 'package:idle_rpg/ui/core/ui_constants.dart';

class BagTab extends ConsumerStatefulWidget {
  const BagTab({super.key});

  @override
  ConsumerState<BagTab> createState() => _BagTabState();
}

class _BagTabState extends ConsumerState<BagTab> {
  EquipmentType _selectedType = EquipmentType.values.first;
  final Set<String> _selectedIds = {};

  void _onSelectType(EquipmentType type) {
    setState(() {
      _selectedType = type;
      _selectedIds.clear();
    });
  }

  void _toggleSelection(Equipment equipment) {
    setState(() {
      if (_selectedIds.contains(equipment.id)) {
        _selectedIds.remove(equipment.id);
      } else {
        _selectedIds.add(equipment.id);
      }
    });
  }

  List<Equipment> _filteredInventory() {
    final inventory = ref.read(inventoryManagerProvider).valueOrNull ?? [];
    return inventory.where((e) => e.type == _selectedType).toList();
  }

  List<Equipment> _selectedItems() {
    return _filteredInventory().where((e) => _selectedIds.contains(e.id)).toList();
  }

  void _showMergeConfirmation() {
    final selectedItems = _selectedItems();
    if (selectedItems.length != 5) return;
    final currentType = selectedItems.first.type;
    final currentRarity = selectedItems.first.rarity;
    final nextRarity = _nextRarity(currentRarity);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: GameColors.panel,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(UiConstants.borderRadius)),
        title: const Text('Confirm Merge'),
        content: Text(
          'Merge 5 ${currentRarity.displayName} ${currentType.displayName}s into 1 ${nextRarity.displayName} ${currentType.displayName}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.purple),
            onPressed: () async {
              final merged = _createMergedEquipment(selectedItems, nextRarity, currentType);
              final ids = selectedItems.map((e) => e.id).toList();
              await ref.read(inventoryManagerProvider.notifier).mergeItems(ids, merged);
              _selectedIds.clear();
              ref.read(dailyQuestsManagerProvider.notifier).recordMerge(1);
              ref.read(battlePassManagerProvider.notifier).addXp(5);
              if (!context.mounted) return;
              Navigator.of(context).pop();
              _showMergeResult(context, currentRarity, nextRarity, merged);
              await ref.read(saveManagerProvider.notifier).saveGame();
              setState(() {});
            },
            child: const Text('Merge'),
          ),
        ],
      ),
    );
  }

  Rarity _nextRarity(Rarity rarity) {
    final index = Rarity.values.indexOf(rarity);
    return index < Rarity.values.length - 1 ? Rarity.values[index + 1] : Rarity.radiant;
  }

  void _showMergeResult(
    BuildContext context,
    Rarity oldRarity,
    Rarity newRarity,
    Equipment merged,
  ) {
    final settings = ref.read(settingsManagerProvider).valueOrNull;
    if (settings != null && !settings.lootPopupsEnabled) return;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: GameColors.panel,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(UiConstants.borderRadius)),
        title: const Center(
          child: Text(
            'Merged Successfully',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  oldRarity.displayName,
                  style: TextStyle(
                    color: oldRarity.color,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Icon(Icons.arrow_downward, color: Colors.white70),
                ),
                Text(
                  newRarity.displayName,
                  style: TextStyle(
                    color: newRarity.color,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Icon(
              _equipmentIcon(merged.type),
              color: merged.rarity.color,
              size: 48,
            ),
            const SizedBox(height: 8),
            Text(
              merged.name,
              style: TextStyle(
                color: merged.rarity.color,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
            Text(
              'Lvl ${merged.level}',
              style: const TextStyle(fontSize: 12, color: Colors.white70),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Equipment _createMergedEquipment(List<Equipment> consumed, Rarity nextRarity, EquipmentType type) {
    final level = (consumed.map((e) => e.level).reduce((a, b) => a + b) / consumed.length).round();
    final multipliers = {
      Rarity.common: 1.0,
      Rarity.uncommon: 2.0,
      Rarity.rare: 4.0,
      Rarity.epic: 8.0,
      Rarity.legendary: 16.0,
      Rarity.radiant: 32.0,
    };
    final base = consumed.first;
    final ratio = (multipliers[nextRarity] ?? 1.0) / (multipliers[base.rarity] ?? 1.0);
    return base.copyWith(
      id: 'merged_${DateTime.now().millisecondsSinceEpoch}',
      name: '${nextRarity.displayName} ${type.displayName}',
      type: type,
      rarity: nextRarity,
      level: level,
      healthBonus: (base.healthBonus * ratio).ceil(),
      damageBonus: (base.damageBonus * ratio).ceil(),
      attackSpeedBonus: base.attackSpeedBonus * ratio,
      defenseBonus: (base.defenseBonus * ratio).ceil(),
      dodgeBonus: base.dodgeBonus * ratio,
    );
  }

  @override
  Widget build(BuildContext context) {
    final inventory = ref.watch(inventoryManagerProvider).valueOrNull ?? [];
    final filtered = inventory.where((e) => e.type == _selectedType).toList();
    final selectedItems = _selectedItems();
    final selectedRarity = selectedItems.isNotEmpty ? selectedItems.first.rarity : null;
    final selectedType = selectedItems.isNotEmpty ? selectedItems.first.type : null;
    final sameTypeRarity = selectedRarity != null &&
        selectedItems.every((e) => e.rarity == selectedRarity && e.type == selectedType);
    final canMerge = sameTypeRarity && selectedItems.length == 5 && selectedRarity != Rarity.radiant;
    final nextRarity = selectedRarity != null ? _nextRarity(selectedRarity) : null;

    return Column(
      children: [
        _CategorySelector(
          selected: _selectedType,
          onSelect: _onSelectType,
        ),
        Expanded(
          child: Stack(
            children: [
              filtered.isEmpty
                  ? const Center(
                      child: Text(
                        'No items in this category.',
                        style: TextStyle(color: Colors.white70),
                      ),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.all(6),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 6,
                        mainAxisSpacing: 4,
                        crossAxisSpacing: 4,
                        childAspectRatio: 1.0,
                      ),
                      itemCount: filtered.length,
                      itemBuilder: (context, index) => _SelectableItemTile(
                        equipment: filtered[index],
                        selected: _selectedIds.contains(filtered[index].id),
                        onToggle: () => _toggleSelection(filtered[index]),
                        onOpen: (ref) => _showItemActions(context, ref, filtered[index]),
                      ),
                    ),
              if (_selectedIds.isNotEmpty)
                Positioned(
                  right: 12,
                  bottom: 12,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (canMerge && nextRarity != null && selectedType != null)
                        Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.8),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.amber),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                '${selectedRarity.displayName} ${selectedType.displayName}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: selectedRarity.color,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const Icon(Icons.arrow_downward, size: 14, color: Colors.white70),
                              Text(
                                '${nextRarity.displayName} ${selectedType.displayName}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: nextRarity.color,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      FloatingActionButton.extended(
                        heroTag: 'merge_fab',
                        backgroundColor: canMerge ? Colors.purple : Colors.grey,
                        onPressed: canMerge ? _showMergeConfirmation : null,
                        icon: const Icon(Icons.merge_type, size: 18),
                        label: Text('${selectedItems.length} / 5'),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  void _showItemActions(BuildContext context, WidgetRef ref, Equipment equipment) {
    showDialog(
      context: context,
      builder: (context) => _ItemActionDialog(equipment: equipment),
    );
  }
}

class _CategorySelector extends StatelessWidget {
  final EquipmentType selected;
  final void Function(EquipmentType) onSelect;

  const _CategorySelector({
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
      color: GameColors.panel,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: EquipmentType.values.map((type) {
            final isSelected = type == selected;
            return Padding(
              padding: const EdgeInsets.only(right: 6),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => onSelect(type),
                  borderRadius: BorderRadius.circular(10),
                  child: AnimatedContainer(
                    duration: UiConstants.animationFast,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.amber.withValues(alpha: 0.2) : GameColors.panelLight,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isSelected ? Colors.amber : Colors.white.withValues(alpha: 0.1),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _equipmentIcon(type),
                          size: 16,
                          color: isSelected ? Colors.amber : Colors.white70,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          type.displayName,
                          style: TextStyle(
                            color: isSelected ? Colors.amber : Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _SelectableItemTile extends ConsumerWidget {
  final Equipment equipment;
  final bool selected;
  final VoidCallback onToggle;
  final void Function(WidgetRef ref) onOpen;

  const _SelectableItemTile({
    required this.equipment,
    required this.selected,
    required this.onToggle,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return InkWell(
      onTap: () => onOpen(ref),
      child: Container(
        decoration: BoxDecoration(
          color: selected ? equipment.rarity.color.withValues(alpha: 0.15) : Colors.black.withValues(alpha: 0.3),
          border: Border.all(
            color: selected ? Colors.amber : equipment.rarity.color,
            width: selected ? 2 : 1.5,
          ),
          borderRadius: BorderRadius.circular(8),
          boxShadow: selected
              ? [
                  BoxShadow(color: Colors.amber.withValues(alpha: 0.3), blurRadius: 6),
                ]
              : null,
        ),
        padding: const EdgeInsets.all(2),
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _equipmentIcon(equipment.type),
                  color: equipment.rarity.color,
                  size: 22,
                ),
                const SizedBox(height: 2),
                Text(
                  'Lvl ${equipment.level}',
                  style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold),
                ),
                Text(
                  equipment.rarity.displayName,
                  style: TextStyle(fontSize: 7, color: equipment.rarity.color),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onToggle,
                borderRadius: BorderRadius.circular(3),
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: selected ? Colors.amber : Colors.black.withValues(alpha: 0.6),
                    border: Border.all(
                      color: selected ? Colors.amber : Colors.white70,
                      width: 1,
                    ),
                    borderRadius: BorderRadius.circular(3),
                  ),
                  child: selected
                      ? const Icon(Icons.check, size: 12, color: Colors.black)
                      : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ItemActionDialog extends ConsumerWidget {
  final Equipment equipment;

  const _ItemActionDialog({required this.equipment});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AlertDialog(
      backgroundColor: GameColors.panel,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(UiConstants.borderRadius)),
      title: Text(equipment.name),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${equipment.rarity.displayName} | Lvl ${equipment.level}',
            style: TextStyle(color: equipment.rarity.color, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          const Text('Stats:', style: TextStyle(fontWeight: FontWeight.bold)),
          ..._statLines(),
          const SizedBox(height: 12),
          Text('Sell price: ${_sellPrice(equipment)} Gold'),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () async {
            ref.read(inventoryManagerProvider.notifier).removeEquipment(equipment.id);
            ref.read(currencyManagerProvider.notifier).addGold(_sellPrice(equipment));
            Navigator.of(context).pop();
            await ref.read(saveManagerProvider.notifier).saveGame();
          },
          child: const Text('Sell', style: TextStyle(color: Colors.amber)),
        ),
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
            _showEquipDialog(context, ref);
          },
          child: const Text('Equip', style: TextStyle(color: Colors.blue)),
        ),
      ],
    );
  }

  List<Widget> _statLines() {
    return [
      if (equipment.healthBonus > 0) Text('HP: +${equipment.healthBonus}'),
      if (equipment.damageBonus > 0) Text('DMG: +${equipment.damageBonus}'),
      if (equipment.attackSpeedBonus > 0) Text('SPD: +${equipment.attackSpeedBonus.toStringAsFixed(2)}'),
      if (equipment.defenseBonus > 0) Text('DEF: +${equipment.defenseBonus}'),
      if (equipment.dodgeBonus > 0) Text('DODGE: +${equipment.dodgeBonus.toStringAsFixed(2)}'),
    ];
  }

  void _showEquipDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => _EquipDialog(equipment: equipment),
    );
  }
}

class _EquipDialog extends ConsumerWidget {
  final Equipment equipment;

  const _EquipDialog({required this.equipment});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final heroes = ref.watch(heroManagerProvider).valueOrNull ?? [];

    return AlertDialog(
      backgroundColor: GameColors.panel,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(UiConstants.borderRadius)),
      title: Text('Equip ${equipment.name}'),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: heroes.length,
          itemBuilder: (context, index) {
            final hero = heroes[index];
            return ListTile(
              leading: const _HeroCircle(size: 36),
              title: Text(hero.name),
              subtitle: Text('Items: ${hero.equipment.length}'),
              onTap: () async {
                final oldItem = hero.equipment[equipment.type];
                ref.read(inventoryManagerProvider.notifier).removeEquipment(equipment.id);
                ref.read(heroManagerProvider.notifier).equip(hero, equipment);
                if (oldItem != null) {
                  ref.read(inventoryManagerProvider.notifier).addEquipment(oldItem);
                }
                Navigator.of(context).pop();
                await ref.read(saveManagerProvider.notifier).saveGame();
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

class _HeroCircle extends StatelessWidget {
  final double size;

  const _HeroCircle({this.size = 36});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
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
