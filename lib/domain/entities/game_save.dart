import 'package:equatable/equatable.dart';

import 'package:idle_rpg/domain/domain.dart';

class GameSave extends Equatable {
  final Currency currency;
  final Stage stage;
  final List<Hero> heroes;
  final List<Equipment> inventory;
  final PlayerStats playerStats;
  final PassiveBonuses passiveBonuses;
  final GlobalUpgrades globalUpgrades;
  final List<Achievement> achievements;
  final DailyQuests dailyQuests;
  final DailyLoginRewards dailyLoginRewards;
  final OnlineRewards onlineRewards;
  final Settings settings;
  final BattlePass battlePass;
  final DateTime savedAt;
  final int version;

  const GameSave({
    required this.currency,
    required this.stage,
    required this.heroes,
    required this.inventory,
    required this.playerStats,
    required this.passiveBonuses,
    required this.globalUpgrades,
    required this.achievements,
    required this.dailyQuests,
    this.dailyLoginRewards = const DailyLoginRewards(),
    this.onlineRewards = const OnlineRewards(),
    required this.settings,
    required this.battlePass,
    required this.savedAt,
    this.version = 1,
  });

  @override
  List<Object?> get props => [
        currency,
        stage,
        heroes,
        inventory,
        playerStats,
        passiveBonuses,
        globalUpgrades,
        achievements,
        dailyQuests,
        dailyLoginRewards,
        onlineRewards,
        settings,
        battlePass,
        savedAt,
        version,
      ];
}
