import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:idle_rpg/features/providers/global_providers.dart';

class RebirthScreen extends ConsumerWidget {
  const RebirthScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stage = ref.watch(stageManagerProvider);
    final passive = ref.watch(passiveBonusesManagerProvider);
    final stageValue = stage.valueOrNull;
    final passiveValue = passive.valueOrNull;
    final souls = stageValue == null ? 0 : stageValue.index * 10 + stageValue.wave;

    return Scaffold(
      backgroundColor: Colors.grey.shade900,
      appBar: AppBar(
        backgroundColor: Colors.black.withValues(alpha: 0.3),
        title: const Text('Rebirth'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Rebirth resets your current stage but keeps heroes, equipment, inventory, and gold.',
                style: TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 16),
              Card(
                color: Colors.black.withValues(alpha: 0.3),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Current Stage: ${stageValue?.index ?? 1} - Wave ${stageValue?.wave ?? 1}',
                        style: const TextStyle(fontSize: 18),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Souls Reward: $souls',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.purple,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Permanent Bonuses',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              _BonusText(
                label: 'Damage',
                multiplier: passiveValue?.damageMultiplier ?? 1,
              ),
              _BonusText(
                label: 'Health',
                multiplier: passiveValue?.healthMultiplier ?? 1,
              ),
              _BonusText(
                label: 'Gold',
                multiplier: passiveValue?.goldMultiplier ?? 1,
              ),
              _BonusText(
                label: 'Experience',
                multiplier: passiveValue?.experienceMultiplier ?? 1,
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  onPressed: () => _confirmRebirth(context, ref),
                  child: const Text(
                    'Rebirth',
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmRebirth(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey.shade900,
        title: const Text('Confirm Rebirth'),
        content: const Text(
          'Your current stage will reset. Heroes, equipment, inventory, and gold will remain.',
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
    );

    if (confirmed == true) {
      final stage = ref.read(stageManagerProvider).valueOrNull;
      if (stage != null) {
        await ref.read(rebirthManagerProvider).rebirth(stage);
      }
      if (context.mounted) {
        Navigator.of(context).pop();
      }
    }
  }
}

class _BonusText extends StatelessWidget {
  final String label;
  final double multiplier;

  const _BonusText({required this.label, required this.multiplier});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        '$label: ${((multiplier - 1) * 100).toStringAsFixed(0)}% bonus',
        style: TextStyle(fontSize: 14, color: Colors.grey.shade400),
      ),
    );
  }
}
