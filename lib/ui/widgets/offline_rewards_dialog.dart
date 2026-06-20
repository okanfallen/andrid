import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:idle_rpg/domain/domain.dart';
import 'package:idle_rpg/features/providers/global_providers.dart';

class OfflineRewardsDialog extends ConsumerWidget {
  const OfflineRewardsDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rewards = ref.watch(offlineRewardsManagerProvider).valueOrNull;

    if (rewards == null || rewards.claimed) {
      return const SizedBox.shrink();
    }

    final durationText = _formatDuration(rewards.duration);

    return AlertDialog(
      backgroundColor: const Color(0xFF1A1A2E),
      title: const Text(
        'Welcome Back!',
        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.amber),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Offline Time: $durationText',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(Icons.monetization_on, color: Colors.amber, size: 28),
                const SizedBox(width: 8),
                Text(
                  '${rewards.gold} Gold',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            if (rewards.souls > 0) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.local_fire_department, color: Colors.purple, size: 28),
                  const SizedBox(width: 8),
                  Text(
                    '${rewards.souls} Souls',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ],
            if (rewards.equipment.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text('Items Found:', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: rewards.equipment.map((item) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _equipmentIcon(item.type),
                        color: item.rarity.color,
                        size: 28,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.rarity.displayName,
                        style: TextStyle(
                          fontSize: 10,
                          color: item.rarity.color,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.purple,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          onPressed: () async {
            final navigator = Navigator.of(context);
            await ref.read(offlineRewardsManagerProvider.notifier).claim();
            navigator.pop();
          },
          child: const Text('Claim'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.amber,
            foregroundColor: Colors.black,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          onPressed: () async {
            final navigator = Navigator.of(context);
            await ref.read(offlineRewardsManagerProvider.notifier).claim(multiplier: 2);
            navigator.pop();
          },
          child: const Text('Claim x2'),
        ),
      ],
    );
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    if (hours > 0) {
      return '$hours h $minutes m';
    }
    return '$minutes m';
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
