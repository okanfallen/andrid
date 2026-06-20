import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:idle_rpg/core/utils/extensions.dart';
import 'package:idle_rpg/domain/domain.dart';
import 'package:idle_rpg/features/providers/global_providers.dart';
import 'package:idle_rpg/ui/widgets/game_card.dart';

class AchievementsTab extends ConsumerStatefulWidget {
  const AchievementsTab({super.key});

  @override
  ConsumerState<AchievementsTab> createState() => _AchievementsTabState();
}

class _AchievementsTabState extends ConsumerState<AchievementsTab> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final stats = ref.read(playerStatsManagerProvider).valueOrNull;
      if (stats != null) {
        ref.read(achievementManagerProvider.notifier).check(stats);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final achievements = ref.watch(achievementManagerProvider);
    final stats = ref.watch(playerStatsManagerProvider);
    final achievementsValue = achievements.valueOrNull ?? [];
    final statsValue = stats.valueOrNull;

    return ListView.builder(
      padding: const EdgeInsets.all(10),
      itemCount: achievementsValue.length,
      itemBuilder: (context, index) {
        final achievement = achievementsValue[index];
        final completed = statsValue != null &&
            ref.read(achievementManagerProvider.notifier).isCompleted(achievement, statsValue);
        return _AchievementCard(
          achievement: achievement,
          completed: completed,
          stats: statsValue,
        );
      },
    );
  }
}

class _AchievementCard extends ConsumerWidget {
  final Achievement achievement;
  final bool completed;
  final PlayerStats? stats;

  const _AchievementCard({
    required this.achievement,
    required this.completed,
    required this.stats,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = _progress();
    final claimable = completed && !achievement.claimed;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GameCard(
        glowing: claimable,
        accentColor: achievement.claimed
            ? Colors.grey
            : claimable
                ? Colors.green
                : Colors.amber,
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: achievement.claimed
                    ? Colors.grey.withValues(alpha: 0.2)
                    : claimable
                        ? Colors.green.withValues(alpha: 0.2)
                        : Colors.amber.withValues(alpha: 0.2),
              ),
              child: Icon(
                Icons.emoji_events,
                color: achievement.claimed ? Colors.grey : claimable ? Colors.green : Colors.amber,
                size: 28,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    achievement.title,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _description(),
                    style: const TextStyle(fontSize: 13, color: Colors.white70),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Reward: ${_rewardText()}',
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade400),
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: progress.clamp(0, 1).toDouble(),
                      minHeight: 6,
                      backgroundColor: Colors.grey.shade800,
                      color: claimable ? Colors.green : Colors.amber,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$progress / ${achievement.target}',
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade400),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (achievement.claimed)
              const GameBadge(text: 'Claimed', color: Colors.grey)
            else
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: claimable ? Colors.green : Colors.grey.shade700,
                  foregroundColor: claimable ? Colors.black : Colors.white54,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: claimable && stats != null
                    ? () => ref.read(achievementManagerProvider.notifier).claim(achievement, stats!)
                    : null,
                child: const Text('Claim'),
              ),
          ],
        ),
      ),
    );
  }

  String _description() {
    return switch (achievement.type) {
      AchievementType.killEnemies => 'Kill ${achievement.target} enemies',
      AchievementType.reachStage => 'Reach Stage ${achievement.target}',
      AchievementType.earnGold => 'Earn ${achievement.target} Gold',
    };
  }

  String _rewardText() {
    final parts = <String>[];
    if (achievement.rewardGold > 0) parts.add('${achievement.rewardGold.compact()} Gold');
    if (achievement.rewardGems > 0) parts.add('${achievement.rewardGems.compact()} Gems');
    if (achievement.rewardSouls > 0) parts.add('${achievement.rewardSouls.compact()} Souls');
    return parts.join(' | ');
  }

  int _progress() {
    if (stats == null) return 0;
    return switch (achievement.type) {
      AchievementType.killEnemies => stats!.enemiesKilled,
      AchievementType.reachStage => stats!.highestStage,
      AchievementType.earnGold => stats!.totalGoldEarned,
    };
  }
}
