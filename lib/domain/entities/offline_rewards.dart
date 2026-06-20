import 'package:equatable/equatable.dart';

import 'package:idle_rpg/domain/domain.dart';

class OfflineRewards extends Equatable {
  final Duration duration;
  final int gold;
  final List<Equipment> equipment;
  final int souls;
  final bool claimed;

  const OfflineRewards({
    this.duration = Duration.zero,
    this.gold = 0,
    this.equipment = const [],
    this.souls = 0,
    this.claimed = false,
  });

  OfflineRewards copyWith({
    Duration? duration,
    int? gold,
    List<Equipment>? equipment,
    int? souls,
    bool? claimed,
  }) {
    return OfflineRewards(
      duration: duration ?? this.duration,
      gold: gold ?? this.gold,
      equipment: equipment ?? this.equipment,
      souls: souls ?? this.souls,
      claimed: claimed ?? this.claimed,
    );
  }

  @override
  List<Object?> get props => [duration, gold, equipment, souls, claimed];
}
