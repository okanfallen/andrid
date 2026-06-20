import 'package:equatable/equatable.dart';

class PlayerStats extends Equatable {
  final int enemiesKilled;
  final int totalGoldEarned;
  final int highestStage;
  final int highestWave;
  final int chestsOpened;
  final int rebirths;
  final int totalPlayTimeSeconds;

  const PlayerStats({
    this.enemiesKilled = 0,
    this.totalGoldEarned = 0,
    this.highestStage = 1,
    this.highestWave = 1,
    this.chestsOpened = 0,
    this.rebirths = 0,
    this.totalPlayTimeSeconds = 0,
  });

  PlayerStats copyWith({
    int? enemiesKilled,
    int? totalGoldEarned,
    int? highestStage,
    int? highestWave,
    int? chestsOpened,
    int? rebirths,
    int? totalPlayTimeSeconds,
  }) {
    return PlayerStats(
      enemiesKilled: enemiesKilled ?? this.enemiesKilled,
      totalGoldEarned: totalGoldEarned ?? this.totalGoldEarned,
      highestStage: highestStage ?? this.highestStage,
      highestWave: highestWave ?? this.highestWave,
      chestsOpened: chestsOpened ?? this.chestsOpened,
      rebirths: rebirths ?? this.rebirths,
      totalPlayTimeSeconds: totalPlayTimeSeconds ?? this.totalPlayTimeSeconds,
    );
  }

  Duration get totalPlayTime => Duration(seconds: totalPlayTimeSeconds);

  @override
  List<Object?> get props => [
        enemiesKilled,
        totalGoldEarned,
        highestStage,
        highestWave,
        chestsOpened,
        rebirths,
        totalPlayTimeSeconds,
      ];
}
