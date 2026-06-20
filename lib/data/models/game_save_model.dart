import 'package:idle_rpg/data/data.dart';
import 'package:idle_rpg/domain/domain.dart';

class GameSaveModel extends GameSave {
  const GameSaveModel({
    required super.currency,
    required super.stage,
    required super.heroes,
    required super.inventory,
    required super.playerStats,
    required super.passiveBonuses,
    required super.globalUpgrades,
    required super.achievements,
    required super.dailyQuests,
    super.dailyLoginRewards,
    super.onlineRewards,
    required super.settings,
    required super.battlePass,
    required super.savedAt,
    super.version,
  });

  factory GameSaveModel.fromJson(Map<String, dynamic> json) {
    return GameSaveModel(
      currency: CurrencyModel.fromJson(
        json['currency'] as Map<String, dynamic>,
      ),
      stage: StageModel.fromJson(
        json['stage'] as Map<String, dynamic>,
      ),
      heroes: (json['heroes'] as List<dynamic>)
          .cast<Map<String, dynamic>>()
          .map(HeroModel.fromJson)
          .toList(),
      inventory: (json['inventory'] as List<dynamic>?)
              ?.cast<Map<String, dynamic>>()
              .map(EquipmentModel.fromJson)
              .toList() ??
          [],
      playerStats: PlayerStatsModel.fromJson(
        json['playerStats'] as Map<String, dynamic>? ?? {},
      ),
      passiveBonuses: PassiveBonusesModel.fromJson(
        json['passiveBonuses'] as Map<String, dynamic>? ?? {},
      ),
      globalUpgrades: GlobalUpgradesModel.fromJson(
        json['globalUpgrades'] as Map<String, dynamic>?,
      ),
      achievements: (json['achievements'] as List<dynamic>?)
              ?.cast<Map<String, dynamic>>()
              .map(AchievementModel.fromJson)
              .toList() ??
          const [],
      dailyQuests: DailyQuestsModel.fromJson(
        json['dailyQuests'] as Map<String, dynamic>? ?? {},
      ),
      dailyLoginRewards: DailyLoginRewardsModel.fromJson(
        json['dailyLoginRewards'] as Map<String, dynamic>? ?? {},
      ),
      onlineRewards: OnlineRewardsModel.fromJson(
        json['onlineRewards'] as Map<String, dynamic>? ?? {},
      ),
      settings: SettingsModel.fromJson(
        json['settings'] as Map<String, dynamic>? ?? {},
      ),
      battlePass: BattlePassModel.fromJson(
        json['battlePass'] as Map<String, dynamic>? ?? {},
      ),
      savedAt: json['savedAt'] == null
          ? DateTime.now()
          : DateTime.parse(json['savedAt'] as String),
      version: json['version'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'currency': CurrencyModel(
        id: currency.id,
        gold: currency.gold,
        gems: currency.gems,
        souls: currency.souls,
      ).toJson(),
      'stage': StageModel(
        id: stage.id,
        name: stage.name,
        index: stage.index,
        wave: stage.wave,
        enemiesPerWave: stage.enemiesPerWave,
        isBoss: stage.isBoss,
      ).toJson(),
      'heroes': heroes
          .map(
            (hero) => HeroModel(
              id: hero.id,
              name: hero.name,
              level: hero.level,
              experience: hero.experience,
              strength: hero.strength,
              agility: hero.agility,
              intelligence: hero.intelligence,
              maxHealth: hero.maxHealth,
              damage: hero.damage,
              attackSpeed: hero.attackSpeed,
              defense: hero.defense,
              dodge: hero.dodge,
              isActive: hero.isActive,
              equipment: hero.equipment,
            ).toJson(),
          )
          .toList(),
      'inventory': inventory
          .map(
            (equipment) => EquipmentModel(
              id: equipment.id,
              name: equipment.name,
              type: equipment.type,
              rarity: equipment.rarity,
              level: equipment.level,
              healthBonus: equipment.healthBonus,
              damageBonus: equipment.damageBonus,
              attackSpeedBonus: equipment.attackSpeedBonus,
            ).toJson(),
          )
          .toList(),
      'playerStats': PlayerStatsModel(
        enemiesKilled: playerStats.enemiesKilled,
        totalGoldEarned: playerStats.totalGoldEarned,
        highestStage: playerStats.highestStage,
        highestWave: playerStats.highestWave,
        chestsOpened: playerStats.chestsOpened,
        rebirths: playerStats.rebirths,
      ).toJson(),
      'passiveBonuses': PassiveBonusesModel(
        damageMultiplier: passiveBonuses.damageMultiplier,
        healthMultiplier: passiveBonuses.healthMultiplier,
        goldMultiplier: passiveBonuses.goldMultiplier,
        experienceMultiplier: passiveBonuses.experienceMultiplier,
        attackSpeedMultiplier: passiveBonuses.attackSpeedMultiplier,
        dropChanceMultiplier: passiveBonuses.dropChanceMultiplier,
        critChance: passiveBonuses.critChance,
        critDamageMultiplier: passiveBonuses.critDamageMultiplier,
      ).toJson(),
      'globalUpgrades': GlobalUpgradesModel(
        levels: globalUpgrades.levels,
      ).toJson(),
      'version': version,
      'dailyQuests': DailyQuestsModel(
        quests: dailyQuests.quests,
        streak: dailyQuests.streak,
        lastClaimDate: dailyQuests.lastClaimDate,
        generatedAt: dailyQuests.generatedAt,
      ).toJson(),
      'dailyLoginRewards': DailyLoginRewardsModel(
        weekStart: dailyLoginRewards.weekStart,
        claimedDays: dailyLoginRewards.claimedDays,
        lastClaimDate: dailyLoginRewards.lastClaimDate,
      ).toJson(),
      'onlineRewards': OnlineRewardsModel(
        elapsedSeconds: onlineRewards.elapsedSeconds,
        storedRewards: onlineRewards.storedRewards,
        lastUpdated: onlineRewards.lastUpdated,
      ).toJson(),
      'settings': SettingsModel(
        musicEnabled: settings.musicEnabled,
        soundEffectsEnabled: settings.soundEffectsEnabled,
        damageNumbersEnabled: settings.damageNumbersEnabled,
        lootPopupsEnabled: settings.lootPopupsEnabled,
        screenShakeEnabled: settings.screenShakeEnabled,
        lowPerformanceModeEnabled: settings.lowPerformanceModeEnabled,
        showHpBarsEnabled: settings.showHpBarsEnabled,
        confirmRebirthEnabled: settings.confirmRebirthEnabled,
        autoSaveEnabled: settings.autoSaveEnabled,
      ).toJson(),
      'battlePass': BattlePassModel(
        currentLevel: battlePass.currentLevel,
        currentXp: battlePass.currentXp,
        isPremium: battlePass.isPremium,
        claimedFreeLevels: battlePass.claimedFreeLevels,
        claimedPremiumLevels: battlePass.claimedPremiumLevels,
      ).toJson(),
      'achievements': achievements
          .map(
            (achievement) => AchievementModel(
              id: achievement.id,
              title: achievement.title,
              type: achievement.type,
              target: achievement.target,
              rewardGold: achievement.rewardGold,
              rewardGems: achievement.rewardGems,
              rewardSouls: achievement.rewardSouls,
              claimed: achievement.claimed,
            ).toJson(),
          )
          .toList(),
      'savedAt': savedAt.toIso8601String(),
    };
  }
}
