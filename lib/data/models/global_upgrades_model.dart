import 'package:idle_rpg/domain/domain.dart';

class GlobalUpgradesModel extends GlobalUpgrades {
  const GlobalUpgradesModel({super.levels});

  factory GlobalUpgradesModel.fromJson(Map<String, dynamic>? json) {
    final map = <UpgradeType, int>{};
    final levels = json?['levels'] as Map<String, dynamic>? ?? {};
    for (final type in UpgradeType.values) {
      map[type] = (levels[type.name] as num?)?.toInt() ?? 0;
    }
    return GlobalUpgradesModel(levels: map);
  }

  Map<String, dynamic> toJson() {
    return {
      'levels': levels.map(
        (type, level) => MapEntry(type.name, level),
      ),
    };
  }
}
