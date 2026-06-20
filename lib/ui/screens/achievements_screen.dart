import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:idle_rpg/domain/domain.dart';
import 'package:idle_rpg/features/providers/global_providers.dart';

class AchievementsScreen extends ConsumerStatefulWidget {
  const AchievementsScreen({super.key});

  @override
  ConsumerState<AchievementsScreen> createState() => _AchievementsScreenState();
}

class _AchievementsScreenState extends ConsumerState<AchievementsScreen> {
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

    return Scaffold(
      backgroundColor: Colors.grey.shade900,
      appBar: AppBar(
        backgroundColor: Colors.black.withValues(alpha: 0.3),
        title: const Text('Achievements'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView.builder(
          padding: const EdgeInsets.all(12),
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
        ),
      ),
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

    return Card(
      color: Colors.black.withValues(alpha: 0.3),
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Icon(
          Icons.emoji_events,
          color: achievement.claimed ? Colors.grey : Colors.amber,
          size: 40,
        ),
        title: Text(
          achievement.title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_description()),
            const SizedBox(height: 4),
            Text(
              'Reward: ${_rewardText()}',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade400),
            ),
            const SizedBox(height: 4),
            LinearProgressIndicator(
              value: progress.clamp(0, 1).toDouble(),
              backgroundColor: Colors.grey.shade800,
              color: claimable ? Colors.green : Colors.amber,
            ),
            Text(
              '$progress / ${achievement.target}',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade400),
            ),
          ],
        ),
        trailing: achievement.claimed
            ? const Chip(label: Text('Claimed'))
            : ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: claimable ? Colors.green : Colors.grey,
                ),
                onPressed: claimable && stats != null
                    ? () => ref.read(achievementManagerProvider.notifier).claim(achievement, stats!)
                    : null,
                child: const Text('Claim'),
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
    if (achievement.rewardGold > 0) parts.add('${achievement.rewardGold} Gold');
    if (achievement.rewardGems > 0) parts.add('${achievement.rewardGems} Gems');
    if (achievement.rewardSouls > 0) parts.add('${achievement.rewardSouls} Souls');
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
