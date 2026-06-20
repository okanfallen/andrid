import 'package:equatable/equatable.dart';

import 'package:idle_rpg/domain/entities/upgrade_type.dart';

class GlobalUpgrades extends Equatable {
  final Map<UpgradeType, int> levels;

  const GlobalUpgrades({this.levels = const {}});

  int levelOf(UpgradeType type) => levels[type] ?? 0;

  GlobalUpgrades copyWithLevel(UpgradeType type, int level) {
    return GlobalUpgrades(
      levels: {...levels, type: level},
    );
  }

  @override
  List<Object?> get props => [levels];
}
