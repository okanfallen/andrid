import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:idle_rpg/domain/domain.dart';
import 'package:idle_rpg/features/daily_quests/daily_quests_manager.dart';
import 'package:idle_rpg/features/providers/global_providers.dart';

class QuestPanel extends ConsumerWidget {
  const QuestPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dailyQuests = ref.watch(dailyQuestsManagerProvider);

    return dailyQuests.when(
      data: (data) => AlertDialog(
        backgroundColor: const Color(0xFF1A1A2E),
        title: Row(
          children: [
            const Icon(Icons.article, color: Colors.amber),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'Daily Quests',
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.amber),
              ),
            ),
            Text(
              '🔥 ${data.streak}',
              style: const TextStyle(fontSize: 14, color: Colors.orange),
            ),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: data.quests.length,
            itemBuilder: (context, index) => _QuestCard(quest: data.quests[index]),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
      loading: () => const AlertDialog(
        backgroundColor: Color(0xFF1A1A2E),
        content: Center(
          child: CircularProgressIndicator(),
        ),
      ),
      error: (_, __) => const AlertDialog(
        backgroundColor: Color(0xFF1A1A2E),
        content: Text(
          'Failed to load quests.',
          style: TextStyle(color: Colors.white70),
        ),
      ),
    );
  }
}

class _QuestCard extends ConsumerWidget {
  final Quest quest;

  const _QuestCard({required this.quest});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = quest.progress / quest.target;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: quest.isComplete && !quest.claimed ? Colors.amber : quest.tier.color,
          width: quest.isComplete && !quest.claimed ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: quest.tier.color.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: quest.tier.color),
                ),
                child: Text(
                  quest.tier.name.toUpperCase(),
                  style: TextStyle(
                    fontSize: 10,
                    color: quest.tier.color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  quest.type.label,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Icon(
                quest.rewardType.icon,
                color: _rewardColor(quest.rewardType),
                size: 18,
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            quest.rewardType.label(quest.rewardAmount),
            style: TextStyle(fontSize: 12, color: Colors.grey.shade400),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: LinearProgressIndicator(
                  value: progress.clamp(0.0, 1.0),
                  backgroundColor: Colors.grey.shade800,
                  valueColor: AlwaysStoppedAnimation(quest.tier.color),
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${quest.progress} / ${quest.target}',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (quest.isComplete && !quest.claimed)
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.amber,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                ),
                onPressed: () async {
                  final navigator = Navigator.of(context);
                  await ref.read(dailyQuestsManagerProvider.notifier).claimQuest(quest.id);
                  navigator.pop();
                },
                child: const Text(
                  'Claim',
                  style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
                ),
              ),
            )
          else if (quest.claimed)
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle, color: Colors.green, size: 16),
                SizedBox(width: 4),
                Text(
                  'Claimed',
                  style: TextStyle(color: Colors.green, fontSize: 12),
                ),
              ],
            )
          else
            const SizedBox.shrink(),
        ],
      ),
    );
  }

  Color _rewardColor(QuestRewardType type) {
    return switch (type) {
      QuestRewardType.gold => Colors.amber,
      QuestRewardType.gems => Colors.cyan,
      QuestRewardType.souls => Colors.purple,
      QuestRewardType.equipmentChest => Colors.orange,
      QuestRewardType.weaponChest => Colors.red,
    };
  }
}
