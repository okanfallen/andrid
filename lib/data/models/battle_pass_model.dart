import 'package:idle_rpg/domain/domain.dart';

class BattlePassModel extends BattlePass {
  const BattlePassModel({
    super.currentLevel,
    super.currentXp,
    super.isPremium,
    super.claimedFreeLevels,
    super.claimedPremiumLevels,
  });

  factory BattlePassModel.fromJson(Map<String, dynamic> json) {
    return BattlePassModel(
      currentLevel: json['currentLevel'] as int? ?? 1,
      currentXp: json['currentXp'] as int? ?? 0,
      isPremium: json['isPremium'] as bool? ?? false,
      claimedFreeLevels: (json['claimedFreeLevels'] as List<dynamic>?)
              ?.cast<int>()
              .toList() ??
          const [],
      claimedPremiumLevels: (json['claimedPremiumLevels'] as List<dynamic>?)
              ?.cast<int>()
              .toList() ??
          const [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'currentLevel': currentLevel,
      'currentXp': currentXp,
      'isPremium': isPremium,
      'claimedFreeLevels': claimedFreeLevels,
      'claimedPremiumLevels': claimedPremiumLevels,
    };
  }
}
