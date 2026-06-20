import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:idle_rpg/features/providers/global_providers.dart';
import 'package:idle_rpg/features/shop/shop_manager.dart';
import 'package:idle_rpg/ui/widgets/chest_open_animation.dart';
import 'package:idle_rpg/ui/widgets/chest_open_summary_dialog.dart';

class ShopScreen extends ConsumerWidget {
  const ShopScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currency = ref.watch(currencyManagerProvider);
    final stage = ref.watch(stageManagerProvider);
    final gold = currency.valueOrNull?.gold ?? 0;
    final gems = currency.valueOrNull?.gems ?? 0;
    final souls = currency.valueOrNull?.souls ?? 0;
    final stageIndex = stage.valueOrNull?.index ?? 1;

    return Scaffold(
      backgroundColor: Colors.grey.shade900,
      appBar: AppBar(
        backgroundColor: Colors.black.withValues(alpha: 0.3),
        title: const Text('Shop'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            _CurrencyBar(gold: gold, gems: gems, souls: souls),
            const SizedBox(height: 16),
            _ChestCard(
              title: 'Equipment Chest',
              subtitle: 'Contains random equipment',
              costPerUnit: 100,
              costSuffix: 'Gold',
              currencyAmount: gold,
              icon: Icons.card_giftcard,
              color: Colors.amber,
              onOpen: (quantity) => _openChest(
                context,
                ref,
                quantity,
                (q) => ref.read(shopManagerProvider).buyEquipmentChestGold(stageIndex, q),
              ),
            ),
            _ChestCard(
              title: 'Rare Equipment Chest',
              subtitle: 'Higher rarity equipment',
              costPerUnit: 10,
              costSuffix: 'Gems',
              currencyAmount: gems,
              icon: Icons.card_giftcard,
              color: Colors.cyan,
              onOpen: (quantity) => _openChest(
                context,
                ref,
                quantity,
                (q) => ref.read(shopManagerProvider).buyEquipmentChestGem(stageIndex, q),
              ),
            ),
            _ChestCard(
              title: 'Hero Chest',
              subtitle: 'Unlock a new hero',
              costPerUnit: 50,
              costSuffix: 'Gems',
              currencyAmount: gems,
              icon: Icons.person,
              color: Colors.purple,
              quantities: const [1],
              onOpen: (quantity) => _openHeroChest(
                context,
                ref,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openChest(
    BuildContext context,
    WidgetRef ref,
    int quantity,
    Future<ChestOpenResult?> Function(int quantity) purchase,
  ) async {
    final result = await purchase(quantity);
    if (result == null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Not enough currency!')),
        );
      }
      return;
    }
    ref.read(playerStatsManagerProvider.notifier).recordChestOpened();
    if (context.mounted) {
      showDialog(
        context: context,
        builder: (context) => ChestOpenSummaryDialog(result: result),
      );
    }
  }

  Future<void> _openHeroChest(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final result = await ref.read(shopManagerProvider).buyHeroChestGem();
    if (result == null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Not enough currency!')),
        );
      }
      return;
    }
    ref.read(playerStatsManagerProvider.notifier).recordChestOpened();
    if (context.mounted) {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => Dialog(
          backgroundColor: Colors.grey.shade900,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: ChestOpenAnimation(
              result: result,
              onComplete: () => Navigator.of(context).pop(),
            ),
          ),
        ),
      );
    }
  }
}

class _CurrencyBar extends StatelessWidget {
  final int gold;
  final int gems;
  final int souls;

  const _CurrencyBar({
    required this.gold,
    required this.gems,
    required this.souls,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.black.withValues(alpha: 0.3),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _CurrencyItem(icon: Icons.monetization_on, value: gold, color: Colors.amber),
            _CurrencyItem(icon: Icons.diamond, value: gems, color: Colors.cyan),
            _CurrencyItem(icon: Icons.local_fire_department, value: souls, color: Colors.purple),
          ],
        ),
      ),
    );
  }
}

class _CurrencyItem extends StatelessWidget {
  final IconData icon;
  final int value;
  final Color color;

  const _CurrencyItem({
    required this.icon,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 4),
        Text(
          value.toString(),
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}

class _ChestCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final int costPerUnit;
  final String costSuffix;
  final int currencyAmount;
  final IconData icon;
  final Color color;
  final List<int> quantities;
  final Future<void> Function(int quantity) onOpen;

  const _ChestCard({
    required this.title,
    required this.subtitle,
    required this.costPerUnit,
    required this.costSuffix,
    required this.currencyAmount,
    required this.icon,
    required this.color,
    this.quantities = const [1, 5, 10, 100],
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.black.withValues(alpha: 0.3),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(icon, color: color, size: 40),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                  Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.white70)),
                  Text(
                    '$costPerUnit $costSuffix each',
                    style: const TextStyle(fontSize: 12, color: Colors.amber),
                  ),
                ],
              ),
            ),
            Wrap(
              spacing: 4,
              runSpacing: 4,
              alignment: WrapAlignment.end,
              children: quantities.map((quantity) {
                final totalCost = costPerUnit * quantity;
                final canAfford = currencyAmount >= totalCost;
                return ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: canAfford ? color : Colors.grey,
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
