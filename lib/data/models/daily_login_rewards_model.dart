import 'package:idle_rpg/domain/domain.dart';

class DailyLoginRewardsModel extends DailyLoginRewards {
  const DailyLoginRewardsModel({
    super.weekStart,
    super.claimedDays,
    super.lastClaimDate,
  });

  factory DailyLoginRewardsModel.fromJson(Map<String, dynamic> json) {
    return DailyLoginRewardsModel(
      weekStart: json['weekStart'] == null
          ? null
          : DateTime.parse(json['weekStart'] as String),
      claimedDays: (json['claimedDays'] as List<dynamic>?)
              ?.cast<int>()
              .toList() ??
          const [],
      lastClaimDate: json['lastClaimDate'] == null
          ? null
          : DateTime.parse(json['lastClaimDate'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'weekStart': weekStart?.toIso8601String(),
      'claimedDays': claimedDays,
      'lastClaimDate': lastClaimDate?.toIso8601String(),
    };
  }
}
