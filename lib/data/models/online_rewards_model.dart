import 'package:idle_rpg/domain/domain.dart';

class OnlineRewardsModel extends OnlineRewards {
  const OnlineRewardsModel({
    super.elapsedSeconds,
    super.storedRewards,
    super.lastUpdated,
  });

  factory OnlineRewardsModel.fromJson(Map<String, dynamic> json) {
    return OnlineRewardsModel(
      elapsedSeconds: json['elapsedSeconds'] as int? ?? 0,
      storedRewards: json['storedRewards'] as int? ?? 0,
      lastUpdated: json['lastUpdated'] == null
          ? null
          : DateTime.parse(json['lastUpdated'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'elapsedSeconds': elapsedSeconds,
      'storedRewards': storedRewards,
      'lastUpdated': lastUpdated?.toIso8601String(),
    };
  }
}
