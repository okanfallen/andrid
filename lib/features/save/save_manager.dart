import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:idle_rpg/core/core.dart';
import 'package:idle_rpg/domain/domain.dart';
import 'package:idle_rpg/features/achievements/achievement_manager.dart';
import 'package:idle_rpg/features/providers/global_providers.dart';

class SaveManager extends StateNotifier<AsyncValue<GameSave>> {
  final Ref _ref;
  final SaveRepository _saveRepository;
  Timer? _autoSaveTimer;

  SaveManager(
    this._ref, {
    required SaveRepository saveRepository,
  })  : _saveRepository = saveRepository,
        super(const AsyncValue.loading()) {
    loadGame();
  }

  Future<void> loadGame() async {
    state = const AsyncValue.loading();
    try {
      final save = await _saveRepository.load();
      if (save != null && save.version == AppConstants.saveVersion) {
        _updateManagers(save);
        state = AsyncValue.data(save);
        return;
      }
      final defaultSave = await _createDefaultSave();
      await _saveRepository.save(defaultSave);
      _updateManagers(defaultSave);
      state = AsyncValue.data(defaultSave);
    } catch (e) {
      final defaultSave = await _createDefaultSave();
      await _saveRepository.save(defaultSave);
      _updateManagers(defaultSave);
      state = AsyncValue.data(defaultSave);
    }
  }

  void _updateManagers(GameSave save) {
    _ref.read(currencyManagerProvider.notifier).updateCurrency(save.currency);
    _ref.read(heroManagerProvider.notifier).updateHeroes(save.heroes);
    _ref.read(stageManagerProvider.notifier).updateStage(save.stage);
    _ref.read(inventoryManagerProvider.notifier).updateInventory(save.inventory);
    _ref.read(playerStatsManagerProvider.notifier).load(save.playerStats);
    _ref.read(passiveBonusesManagerProvider.notifier).load(save.passiveBonuses);
    _ref.read(globalUpgradesManagerProvider.notifier).load(save.globalUpgrades);
    _ref.read(achievementManagerProvider.notifier).load(save.achievements);
    _ref.read(settingsManagerProvider.notifier).load(save.settings);
    _ref.read(battlePassManagerProvider.notifier).load(save.battlePass);
    _ref.read(dailyLoginRewardsManagerProvider.notifier).load(save.dailyLoginRewards);
    _ref.read(onlineRewardsManagerProvider.notifier).load(save.onlineRewards);
  }

  Future<GameSave> _createDefaultSave() async {
    final currency = await _ref.read(getCurrencyProvider).call();
    final heroes = await _ref.read(getHeroProvider).call();
    final stage = await _ref.read(getStageProvider).call();
    final inventory = await _ref.read(getInventoryProvider).call();
    return GameSave(
      currency: currency,
      stage: stage,
      heroes: heroes,
      inventory: inventory,
      playerStats: const PlayerStats(),
      passiveBonuses: const PassiveBonuses(),
      globalUpgrades: const GlobalUpgrades(),
      achievements: defaultAchievements,
      dailyQuests: DailyQuests(
        generatedAt: DateTime.now().subtract(const Duration(days: 1)),
        quests: const [],
      ),
      settings: const Settings(),
      battlePass: const BattlePass(),
      savedAt: DateTime.now(),
      version: AppConstants.saveVersion,
    );
  }

  Future<void> saveGame() async {
    final currency = _ref.read(currencyManagerProvider).valueOrNull;
    final heroes = _ref.read(heroManagerProvider).valueOrNull;
    final stage = _ref.read(stageManagerProvider).valueOrNull;
    final inventory = _ref.read(inventoryManagerProvider).valueOrNull;
    final playerStats = _ref.read(playerStatsManagerProvider).valueOrNull;
    final passiveBonuses = _ref.read(passiveBonusesManagerProvider).valueOrNull;
    final globalUpgrades = _ref.read(globalUpgradesManagerProvider).valueOrNull;
    final achievements = _ref.read(achievementManagerProvider).valueOrNull;
    final dailyQuests = _ref.read(dailyQuestsManagerProvider).valueOrNull;
    final settings = _ref.read(settingsManagerProvider).valueOrNull;
    final battlePass = _ref.read(battlePassManagerProvider).valueOrNull;
    final dailyLoginRewards = _ref.read(dailyLoginRewardsManagerProvider).valueOrNull;
    final onlineRewards = _ref.read(onlineRewardsManagerProvider).valueOrNull;

    if (currency == null || heroes == null || stage == null || inventory == null || playerStats == null || passiveBonuses == null || globalUpgrades == null || achievements == null || dailyQuests == null || settings == null || battlePass == null || dailyLoginRewards == null || onlineRewards == null) {
      return;
    }

    final save = GameSave(
      currency: currency,
      stage: stage,
      heroes: heroes,
      inventory: inventory,
      playerStats: playerStats,
      passiveBonuses: passiveBonuses,
      globalUpgrades: globalUpgrades,
      achievements: achievements,
      dailyQuests: dailyQuests,
      dailyLoginRewards: dailyLoginRewards,
      onlineRewards: onlineRewards,
      settings: settings,
      battlePass: battlePass,
      savedAt: DateTime.now(),
      version: AppConstants.saveVersion,
    );

    state = await AsyncValue.guard(() async {
      await _saveRepository.save(save);
      return save;
    });
  }

  void startAutoSave() {
    _autoSaveTimer?.cancel();
    _autoSaveTimer = Timer.periodic(
      const Duration(seconds: 10),
      (_) => saveGame(),
    );
  }

  void stopAutoSave() {
    _autoSaveTimer?.cancel();
    _autoSaveTimer = null;
  }

  Future<void> clearGame() async {
    state = await AsyncValue.guard(() async {
      await _saveRepository.clear();
      final defaultSave = await _createDefaultSave();
      await _saveRepository.save(defaultSave);
      return defaultSave;
    });
  }

  @override
  void dispose() {
    stopAutoSave();
    super.dispose();
  }
}
