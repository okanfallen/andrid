import 'package:idle_rpg/domain/domain.dart';

class PlayerStatsModel extends PlayerStats {
  const PlayerStatsModel({
    super.enemiesKilled,
    super.totalGoldEarned,
    super.highestStage,
    super.highestWave,
    super.chestsOpened,
    super.rebirths,
    super.totalPlayTimeSeconds,
  });

  factory PlayerStatsModel.fromJson(Map<String, dynamic> json) {
    return PlayerStatsModel(
      enemiesKilled: json['enemiesKilled'] as int? ?? 0,
      totalGoldEarned: json['totalGoldEarned'] as int? ?? 0,
      highestStage: json['highestStage'] as int? ?? 1,
      highestWave: json['highestWave'] as int? ?? 1,
      chestsOpened: json['chestsOpened'] as int? ?? 0,
      rebirths: json['rebirths'] as int? ?? 0,
      totalPlayTimeSeconds: json['totalPlayTimeSeconds'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'enemiesKilled': enemiesKilled,
      'totalGoldEarned': totalGoldEarned,
      'highestStage': highestStage,
      'highestWave': highestWave,
      'chestsOpened': chestsOpened,
      'rebirths': rebirths,
      'totalPlayTimeSeconds': totalPlayTimeSeconds,
    };
  }
}
