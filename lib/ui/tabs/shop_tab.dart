import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:idle_rpg/features/providers/global_providers.dart';
import 'package:idle_rpg/features/shop/shop_manager.dart';
import 'package:idle_rpg/ui/widgets/chest_open_summary_dialog.dart';
import 'package:idle_rpg/ui/widgets/game_card.dart';

class ShopTab extends ConsumerWidget {
  const ShopTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currency = ref.watch(currencyManagerProvider).valueOrNull;
    final stage = ref.watch(stageManagerProvider).valueOrNull;
    final stageIndex = stage?.index ?? 1;
    final gold = currency?.gold ?? 0;
    final gems = currency?.gems ?? 0;
    final souls = currency?.souls ?? 0;
    final shop = ref.watch(shopManagerProvider);

    return ListView(
      padding: const EdgeInsets.all(10),
      children: [
        _ChestCard(
          title: 'Equipment Chest',
          description: 'Contains weapons and armor. Small chance for gems.',
          costPerUnit: 100,
          costSuffix: 'Gold',
          currencyAmount: gold,
          icon: Icons.backpack,
          color: Colors.brown,
          onOpen: (quantity) => _openChest(
            context,
            ref,
            shop.buyEquipmentChestGold(stageIndex, quantity),
          ),
        ),
        _ChestCard(
          title: 'Premium Equipment Chest',
          description: 'Higher rarity gear and bonus gems guaranteed.',
          costPerUnit: 10,
          costSuffix: 'Gems',
          currencyAmount: gems,
          icon: Icons.diamond,
          color: Colors.cyan,
          onOpen: (quantity) => _openChest(
            context,
            ref,
            shop.buyEquipmentChestGem(stageIndex, quantity),
          ),
        ),
        _ChestCard(
          title: 'Soul Weapon Chest',
          description: 'Weapons infused with soul essence. Refunds some souls.',
          costPerUnit: 100,
          costSuffix: 'Souls',
          currencyAmount: souls,
          icon: Icons.local_fire_department,
          color: Colors.purple,
          onOpen: (quantity) => _openChest(
            context,
            ref,
            shop.buySoulWeaponChest(stageIndex, quantity),
          ),
        ),
        _ChestCard(
          title: 'Soul Premium Chest',
          description: 'Rare to Radiant gear with a large soul refund.',
          costPerUnit: 500,
          costSuffix: 'Souls',
          currencyAmount: souls,
          icon: Icons.bubble_chart,
          color: Colors.orange,
          onOpen: (quantity) => _openChest(
            context,
            ref,
            shop.buySoulPremiumChest(stageIndex, quantity),
          ),
        ),
      ],
    );
  }

  Future<void> _openChest(
    BuildContext context,
    WidgetRef ref,
    Future<ChestOpenResult?> result,
  ) async {
    final openResult = await result;
    if (openResult == null) return;
    await ref.read(saveManagerProvider.notifier).saveGame();
    if (!context.mounted) return;
    final settings = ref.read(settingsManagerProvider).valueOrNull;
    if (settings == null || settings.lootPopupsEnabled) {
      await showDialog(
        context: context,
        builder: (context) => ChestOpenSummaryDialog(result: openResult),
      );
    }
  }
}

class _ChestCard extends StatelessWidget {
  final String title;
  final String description;
  final int costPerUnit;
  final String costSuffix;
  final int currencyAmount;
  final IconData icon;
  final Color color;
  final Future<void> Function(int quantity) onOpen;

  const _ChestCard({
    required this.title,
    required this.description,
    required this.costPerUnit,
    required this.costSuffix,
    required this.currencyAmount,
    required this.icon,
    required this.color,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GameCard(
        accentColor: color,
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [color, color.withValues(alpha: 0.6)],
                ),
                boxShadow: [
                  BoxShadow(color: color.withValues(alpha: 0.3), blurRadius: 10, spreadRadius: 1),
                ],
              ),
              child: Icon(icon, color: Colors.white, size: 30),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    description,
                    style: const TextStyle(fontSize: 11, color: Colors.white70),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$costPerUnit $costSuffix each',
                    style: TextStyle(fontSize: 12, color: color, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Wrap(
              spacing: 4,
              runSpacing: 4,
              alignment: WrapAlignment.end,
              children: const [1, 5, 10, 100].map((quantity) {
                final totalCost = costPerUnit * quantity;
                final canAfford = currencyAmount >= totalCost;
                return ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: canAfford ? color : Colors.grey.shade700,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    minimumSize: const Size(40, 32),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: canAfford ? () => onOpen(quantity) : null,
                  child: Text('x$quantity'),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
