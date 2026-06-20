import 'package:idle_rpg/data/models/quest_model.dart';
import 'package:idle_rpg/domain/entities/daily_quests.dart';

class DailyQuestsModel extends DailyQuests {
  const DailyQuestsModel({
    super.quests,
    super.streak,
    super.lastClaimDate,
    required super.generatedAt,
  });

  factory DailyQuestsModel.fromJson(Map<String, dynamic> json) {
    return DailyQuestsModel(
      quests: (json['quests'] as List<dynamic>?)
              ?.map((e) => QuestModel.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      streak: json['streak'] as int? ?? 0,
      lastClaimDate: json['lastClaimDate'] == null
          ? null
          : DateTime.parse(json['lastClaimDate'] as String),
      generatedAt: json['generatedAt'] == null
          ? DateTime.now()
          : DateTime.parse(json['generatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'quests': quests
          .map(
            (e) => QuestModel(
              id: e.id,
              type: e.type,
              tier: e.tier,
              target: e.target,
              progress: e.progress,
              rewardType: e.rewardType,
              rewardAmount: e.rewardAmount,
              claimed: e.claimed,
              completedAt: e.completedAt,
            ).toJson(),
          )
          .toList(),
      'streak': streak,
      'lastClaimDate': lastClaimDate?.toIso8601String(),
      'generatedAt': generatedAt.toIso8601String(),
    };
  }
}
