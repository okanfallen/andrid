import 'package:equatable/equatable.dart';

class OnlineRewards extends Equatable {
  final int elapsedSeconds;
  final int storedRewards;
  final DateTime? lastUpdated;

  static const int intervalSeconds = 600;
  static const int maxStoredRewards = 3;

  const OnlineRewards({
    this.elapsedSeconds = 0,
    this.storedRewards = 0,
    this.lastUpdated,
  });

  bool get hasClaimable => storedRewards > 0;

  bool get isMaxed => storedRewards >= maxStoredRewards;

  Duration get elapsed => Duration(seconds: elapsedSeconds);

  double get progress =>
      elapsedSeconds.clamp(0, intervalSeconds) / intervalSeconds;

  OnlineRewards copyWith({
    int? elapsedSeconds,
    int? storedRewards,
    DateTime? lastUpdated,
  }) {
    return OnlineRewards(
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      storedRewards: storedRewards ?? this.storedRewards,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  @override
  List<Object?> get props => [elapsedSeconds, storedRewards, lastUpdated];
}
