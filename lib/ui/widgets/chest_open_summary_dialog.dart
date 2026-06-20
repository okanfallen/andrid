import 'package:flutter/material.dart';

import 'package:idle_rpg/domain/domain.dart';
import 'package:idle_rpg/features/shop/shop_manager.dart';

class ChestOpenSummaryDialog extends StatelessWidget {
  final ChestOpenResult result;

  const ChestOpenSummaryDialog({
    super.key,
    required this.result,
  });

  @override
  Widget build(BuildContext context) {
    final counts = result.rarityCounts;
    final sortedRarities = Rarity.values.where((r) => counts.containsKey(r)).toList();

    return AlertDialog(
      backgroundColor: Colors.grey.shade900,
      title: Center(
        child: Text(
          'Opened ${result.chestCount} Chest${result.chestCount == 1 ? '' : 's'}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (counts.isEmpty)
              const Text(
                'No items found.',
                style: TextStyle(color: Colors.white70),
              )
            else
              ...sortedRarities.map((rarity) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: rarity.color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${counts[rarity]} ${rarity.displayName}',
                          style: TextStyle(
                            color: rarity.color,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),
            const SizedBox(height: 12),
            if (result.gold > 0)
              _currencyLine(Icons.monetization_on, Colors.amber, '${result.gold} Gold'),
            if (result.gems > 0)
              _currencyLine(Icons.diamond, Colors.cyan, '${result.gems} Gems'),
            if (result.souls > 0)
              _currencyLine(Icons.bubble_chart, Colors.deepPurple, '${result.souls} Souls'),
            if (result.heroShards > 0)
              _currencyLine(Icons.star, Colors.orange, '${result.heroShards} Hero Shards'),
            const SizedBox(height: 12),
            if (result.equipment.isNotEmpty)
              Wrap(
                spacing: 6,
                runSpacing: 6,
                alignment: WrapAlignment.center,
                children: result.equipment.map((item) {
                  return _ItemIcon(item: item);
                }).toList(),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Collect'),
        ),
      ],
    );
  }

  Widget _currencyLine(IconData icon, Color color, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(icon, color: color, size: 16),
          const SizedBox(width: 6),
          Text(text),
        ],
      ),
    );
  }
}

class _ItemIcon extends StatelessWidget {
  final Equipment item;

  const _ItemIcon({required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.3),
        border: Border.all(color: item.rarity.color, width: 1.5),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Icon(
        _equipmentIcon(item.type),
        color: item.rarity.color,
        size: 22,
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
