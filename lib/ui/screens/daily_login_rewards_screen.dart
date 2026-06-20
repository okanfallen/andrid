import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:idle_rpg/core/utils/extensions.dart';
import 'package:idle_rpg/domain/domain.dart';
import 'package:idle_rpg/features/providers/global_providers.dart';
import 'package:idle_rpg/ui/core/ui_constants.dart';
import 'package:idle_rpg/ui/widgets/game_card.dart';

class DailyLoginRewardsScreen extends ConsumerWidget {
  const DailyLoginRewardsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rewards = ref.watch(dailyLoginRewardsManagerProvider).valueOrNull;
    if (rewards == null) {
      return const Dialog(child: Center(child: CircularProgressIndicator()));
    }

    final currentDay = DailyLoginRewards.currentDayIndex();

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: SizedBox(
        width: MediaQuery.of(context).size.width * 0.6,
        height: MediaQuery.of(context).size.height * 0.55,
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
                      color: Colors.pink.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.pink),
                    ),
                    child: const Icon(Icons.card_giftcard, color: Colors.pink, size: 28),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Daily Login Rewards',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: 0.9,
                  ),
                  itemCount: 7,
                  itemBuilder: (context, index) => _DayCard(
                    dayIndex: index,
                    rewards: rewards,
                    currentDay: currentDay,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Week resets every Monday',
                style: TextStyle(fontSize: 12, color: Colors.white.withValues(alpha: 0.5)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DayCard extends ConsumerWidget {
  final int dayIndex;
  final DailyLoginRewards rewards;
  final int currentDay;

  const _DayCard({
    required this.dayIndex,
    required this.rewards,
    required this.currentDay,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dayNumber = dayIndex + 1;
    final reward = dailyLoginRewardForDay(dayIndex);
    final isClaimed = rewards.isClaimed(dayIndex);
    final isMissed = rewards.isMissed(dayIndex);
    final isAvailable = dayIndex == currentDay && rewards.canClaimToday;
    final isFuture = dayIndex > currentDay;

    final color = _rewardColor(reward);
    final icon = _rewardIcon(reward.type);
    final quantity = reward.amount > 1 ? reward.amount.compact() : '';

    return GameCard(
      padding: const EdgeInsets.all(10),
      accentColor: isAvailable ? Colors.pink : color,
      glowing: isAvailable,
      onTap: isAvailable
          ? () => _claimAndShowSummary(context, ref, dayIndex, reward)
          : null,
      child: Stack(
        children: [
          Opacity(
            opacity: isMissed || isFuture ? 0.5 : 1.0,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Day $dayNumber',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isMissed ? Colors.white54 : Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Icon(icon, color: color, size: 30),
                const SizedBox(height: 4),
                if (quantity.isNotEmpty)
                  Text(
                    quantity,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                const SizedBox(height: 4),
                Text(
                  reward.type.label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 10,
                    color: isMissed ? Colors.white54 : Colors.white70,
                  ),
                ),
              ],
            ),
          ),
          if (isClaimed)
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(UiConstants.borderRadius),
                ),
                child: const Center(
                  child: Icon(Icons.check_circle, color: Colors.green, size: 32),
                ),
              ),
            ),
          if (isMissed)
            Positioned.fill(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(UiConstants.borderRadius),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.cancel, color: Colors.white54, size: 28),
                    const SizedBox(height: 4),
                    Text(
                      'Missed',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.white.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (isAvailable)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.9),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(UiConstants.borderRadius),
                  ),
                ),
                child: const Text(
                  'CLAIM',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _claimAndShowSummary(
    BuildContext context,
    WidgetRef ref,
    int dayIndex,
    DailyLoginReward reward,
  ) {
    ref.read(dailyLoginRewardsManagerProvider.notifier).claimDay(dayIndex);
    _showRewardSummary(context, reward);
  }

  void _showRewardSummary(BuildContext context, DailyLoginReward reward) {
    showDialog(
      context: context,
      builder: (_) => _RewardSummaryDialog(reward: reward),
    );
  }
}

class _RewardSummaryDialog extends StatelessWidget {
  final DailyLoginReward reward;

  const _RewardSummaryDialog({required this.reward});

  @override
  Widget build(BuildContext context) {
    final color = _rewardColor(reward);
    final icon = _rewardIcon(reward.type);
    final quantity = reward.amount > 1 ? reward.amount.compact() : '';

    return Dialog(
      backgroundColor: Colors.transparent,
      child: GameCard(
        padding: const EdgeInsets.all(24),
        accentColor: color,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Reward Claimed!',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            const SizedBox(height: 16),
            Icon(icon, color: color, size: 48),
            const SizedBox(height: 12),
            Text(
              '${quantity.isNotEmpty ? '$quantity ' : ''}${reward.type.label}',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color),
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

Color _rewardColor(DailyLoginReward reward) {
  return switch (reward.type) {
    DailyLoginRewardType.gold => Colors.amber,
    DailyLoginRewardType.gems => Colors.cyan,
    DailyLoginRewardType.souls => Colors.purple,
    DailyLoginRewardType.equipmentChest => Colors.brown,
    DailyLoginRewardType.weaponChest => Colors.deepOrange,
    DailyLoginRewardType.epicChest => Colors.purple,
    DailyLoginRewardType.legendaryChest => Colors.orange,
  };
}

IconData _rewardIcon(DailyLoginRewardType type) {
  return switch (type) {
    DailyLoginRewardType.gold => Icons.monetization_on,
    DailyLoginRewardType.gems => Icons.diamond,
    DailyLoginRewardType.souls => Icons.bubble_chart,
    DailyLoginRewardType.equipmentChest => Icons.backpack,
    DailyLoginRewardType.weaponChest => Icons.sports_martial_arts,
    DailyLoginRewardType.epicChest => Icons.star,
    DailyLoginRewardType.legendaryChest => Icons.auto_awesome,
  };
}
