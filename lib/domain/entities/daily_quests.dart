import 'package:equatable/equatable.dart';

import 'package:idle_rpg/domain/entities/quest.dart';

class DailyQuests extends Equatable {
  final List<Quest> quests;
  final int streak;
  final DateTime? lastClaimDate;
  final DateTime generatedAt;

  const DailyQuests({
    this.quests = const [],
    this.streak = 0,
    this.lastClaimDate,
    required this.generatedAt,
  });

  bool get hasClaimable => quests.any((q) => q.isComplete && !q.claimed);

  DailyQuests copyWith({
    List<Quest>? quests,
    int? streak,
    DateTime? lastClaimDate,
    DateTime? generatedAt,
  }) {
    return DailyQuests(
      quests: quests ?? this.quests,
      streak: streak ?? this.streak,
      lastClaimDate: lastClaimDate ?? this.lastClaimDate,
      generatedAt: generatedAt ?? this.generatedAt,
    );
  }

  @override
  List<Object?> get props => [quests, streak, lastClaimDate, generatedAt];
}
