import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:idle_rpg/core/utils/extensions.dart';
import 'package:idle_rpg/domain/domain.dart';
import 'package:idle_rpg/features/providers/global_providers.dart';
import 'package:idle_rpg/ui/widgets/game_card.dart';

class OnlineRewardsScreen extends ConsumerWidget {
  const OnlineRewardsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rewards = ref.watch(onlineRewardsManagerProvider).valueOrNull;
    final stage = ref.watch(stageManagerProvider).valueOrNull;
    if (rewards == null) {
      return const Dialog(child: Center(child: CircularProgressIndicator()));
    }

    final elapsed = rewards.elapsed;
    const total = Duration(seconds: OnlineRewards.intervalSeconds);
    final formattedElapsed =
        '${elapsed.inMinutes.toString().padLeft(2, '0')}:${(elapsed.inSeconds % 60).toString().padLeft(2, '0')}';
    final formattedTotal =
        '${total.inMinutes.toString().padLeft(2, '0')}:${(total.inSeconds % 60).toString().padLeft(2, '0')}';
    final estimatedGold = stage == null
        ? 0
        : (100 * (1 + stage.index * 0.05)).toInt();

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: SizedBox(
        width: MediaQuery.of(context).size.width * 0.5,
        height: MediaQuery.of(context).size.height * 0.45,
        child: GameCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.blue.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.blue),
                    ),
                    child: const Icon(Icons.hourglass_top, color: Colors.blue, size: 28),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Online Rewards',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                '$formattedElapsed / $formattedTotal',
                style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: rewards.progress,
                  minHeight: 12,
                  backgroundColor: Colors.white.withValues(alpha: 0.1),
                  color: Colors.blue,
                ),
              ),
              const SizedBox(height: 16),
              GameCard(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    const Icon(Icons.backpack, color: Colors.brown, size: 28),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${estimatedGold.compact()} Gold',
                            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'Basic Equipment Chest',
                            style: TextStyle(fontSize: 12, color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                    if (rewards.storedRewards > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.green.withValues(alpha: 0.2),
                          border: Border.all(color: Colors.green),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${rewards.storedRewards} Ready',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.green),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (rewards.isMaxed)
                const Text(
                  'Max rewards stored. Claim to continue.',
                  style: TextStyle(fontSize: 12, color: Colors.orange),
                ),
              const Spacer(),
              if (rewards.hasClaimable)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    onPressed: () => _claimAndShowSummary(context, ref, estimatedGold),
                    child: Text(
                      'Claim ${rewards.storedRewards > 1 ? '${rewards.storedRewards} Rewards' : 'Reward'}',
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                  ),
                )
              else
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white24,
                      foregroundColor: Colors.white54,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      disabledBackgroundColor: Colors.white24,
                    ),
                    onPressed: null,
                    child: const Text(
                      'Keep Playing',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _claimAndShowSummary(BuildContext context, WidgetRef ref, int estimatedGold) {
    ref.read(onlineRewardsManagerProvider.notifier).claim();
    _showRewardSummary(context, estimatedGold);
  }

  void _showRewardSummary(BuildContext context, int gold) {
    showDialog(
      context: context,
      builder: (_) => _RewardSummaryDialog(gold: gold),
    );
  }
}

class _RewardSummaryDialog extends StatelessWidget {
  final int gold;

  const _RewardSummaryDialog({required this.gold});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: GameCard(
        padding: const EdgeInsets.all(24),
        accentColor: Colors.amber,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Online Reward Claimed!',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 16),
            const Icon(Icons.monetization_on, color: Colors.amber, size: 48),
            const SizedBox(height: 12),
            Text(
              '${gold.compact()} Gold',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.amber),
            ),
            const SizedBox(height: 8),
            const Icon(Icons.backpack, color: Colors.brown, size: 32),
            const SizedBox(height: 4),
            const Text(
              'Basic Equipment Chest',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white70),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Awesome'),
            ),
          ],
        ),
      ),
    );
  }
}
