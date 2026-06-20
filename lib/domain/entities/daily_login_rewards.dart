import 'package:equatable/equatable.dart';

enum DailyLoginRewardType {
  gold,
  gems,
  souls,
  equipmentChest,
  weaponChest,
  epicChest,
  legendaryChest,
}

class DailyLoginReward extends Equatable {
  final DailyLoginRewardType type;
  final int amount;

  const DailyLoginReward({
    required this.type,
    this.amount = 1,
  });

  @override
  List<Object?> get props => [type, amount];
}

class DailyLoginRewards extends Equatable {
  final DateTime? weekStart;
  final List<int> claimedDays;
  final DateTime? lastClaimDate;

  const DailyLoginRewards({
    this.weekStart,
    this.claimedDays = const [],
    this.lastClaimDate,
  });

  static int currentDayIndex() {
    final now = DateTime.now();
    return (now.weekday - 1) % 7;
  }

  static DateTime currentWeekStart() {
    final now = DateTime.now();
    final daysBack = now.weekday - 1;
    return DateTime(now.year, now.month, now.day - daysBack);
  }

  bool isClaimed(int dayIndex) => claimedDays.contains(dayIndex);

  bool isMissed(int dayIndex) =>
      dayIndex < currentDayIndex() && !isClaimed(dayIndex);

  bool get canClaimToday =>
      !isClaimed(currentDayIndex()) && !isMissed(currentDayIndex());

  bool get hasClaimable => canClaimToday;

  DailyLoginRewards copyWith({
    DateTime? weekStart,
    List<int>? claimedDays,
    DateTime? lastClaimDate,
  }) {
    return DailyLoginRewards(
      weekStart: weekStart ?? this.weekStart,
      claimedDays: claimedDays ?? this.claimedDays,
      lastClaimDate: lastClaimDate ?? this.lastClaimDate,
    );
  }

  @override
  List<Object?> get props => [weekStart, claimedDays, lastClaimDate];
}

extension DailyLoginRewardTypeUi on DailyLoginRewardType {
  String get label {
    return switch (this) {
      DailyLoginRewardType.gold => 'Gold',
      DailyLoginRewardType.gems => 'Gems',
      DailyLoginRewardType.souls => 'Souls',
      DailyLoginRewardType.equipmentChest => 'Equipment Chest',
      DailyLoginRewardType.weaponChest => 'Weapon Chest',
      DailyLoginRewardType.epicChest => 'Epic Chest',
      DailyLoginRewardType.legendaryChest => 'Legendary Chest',
    };
  }
}

DailyLoginReward dailyLoginRewardForDay(int dayIndex) {
  return switch (dayIndex) {
    0 => const DailyLoginReward(
        type: DailyLoginRewardType.gold,
        amount: 1000,
      ),
    1 => const DailyLoginReward(
        type: DailyLoginRewardType.equipmentChest,
      ),
    2 => const DailyLoginReward(
        type: DailyLoginRewardType.gems,
        amount: 25,
      ),
    3 => const DailyLoginReward(
        type: DailyLoginRewardType.weaponChest,
      ),
    4 => const DailyLoginReward(
        type: DailyLoginRewardType.souls,
        amount: 10,
      ),
    5 => const DailyLoginReward(
        type: DailyLoginRewardType.epicChest,
      ),
    6 => const DailyLoginReward(
        type: DailyLoginRewardType.legendaryChest,
      ),
    _ => const DailyLoginReward(type: DailyLoginRewardType.gold, amount: 100),
  };
}
