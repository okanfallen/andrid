import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:idle_rpg/core/core.dart';
import 'package:idle_rpg/data/data.dart';
import 'package:idle_rpg/domain/domain.dart';
import 'package:idle_rpg/features/achievements/achievement_manager.dart';
import 'package:idle_rpg/features/battle_pass/battle_pass_manager.dart';
import 'package:idle_rpg/features/currency/currency_manager.dart';
import 'package:idle_rpg/features/daily_login_rewards/daily_login_rewards_manager.dart';
import 'package:idle_rpg/features/daily_quests/daily_quests_manager.dart';
import 'package:idle_rpg/features/enemy/enemy_manager.dart';
import 'package:idle_rpg/features/online_rewards/online_rewards_manager.dart';
import 'package:idle_rpg/features/hero/hero_manager.dart';
import 'package:idle_rpg/features/inventory/inventory_manager.dart';
import 'package:idle_rpg/features/offline_rewards/offline_rewards_manager.dart';
import 'package:idle_rpg/features/passive_bonuses/passive_bonuses_manager.dart';
import 'package:idle_rpg/features/player_stats/player_stats_manager.dart';
import 'package:idle_rpg/features/rebirth/rebirth_manager.dart';
import 'package:idle_rpg/features/save/save_manager.dart';
import 'package:idle_rpg/features/settings/settings_manager.dart';
import 'package:idle_rpg/features/shop/shop_manager.dart';
import 'package:idle_rpg/features/stage/stage_manager.dart';
import 'package:idle_rpg/features/upgrades/global_upgrades_manager.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError(
    'Initialize SharedPreferences in main.dart before app startup.',
  ),
);

final assetManagerProvider = Provider<AssetManager>(
  (ref) => AssetManager(),
);

final localSaveDataSourceProvider = Provider<LocalSaveDataSource>(
  (ref) => LocalSaveDataSourceImpl(
    preferences: ref.watch(sharedPreferencesProvider),
  ),
);

final remoteSaveDataSourceProvider = Provider<RemoteSaveDataSource>(
  (ref) => RemoteSaveDataSourceImpl(),
);

final saveRepositoryProvider = Provider<SaveRepository>(
  (ref) => SaveRepositoryImpl(
    local: ref.watch(localSaveDataSourceProvider),
    remote: ref.watch(remoteSaveDataSourceProvider),
  ),
);

final saveManagerProvider = StateNotifierProvider<SaveManager, AsyncValue<GameSave>>(
  (ref) => SaveManager(
    ref,
    saveRepository: ref.watch(saveRepositoryProvider),
  ),
);

final settingsManagerProvider = StateNotifierProvider<SettingsManager, AsyncValue<Settings>>(
  (ref) => SettingsManager(
    saveGame: () => ref.read(saveManagerProvider.notifier).saveGame(),
  ),
);

final battlePassManagerProvider = StateNotifierProvider<BattlePassManager, AsyncValue<BattlePass>>(
  (ref) => BattlePassManager(
    currencyManager: ref.watch(currencyManagerProvider.notifier),
    inventoryManager: ref.watch(inventoryManagerProvider.notifier),
    stageManager: ref.watch(stageManagerProvider.notifier),
    generateLoot: ref.watch(generateLootProvider),
    saveGame: () => ref.read(saveManagerProvider.notifier).saveGame(),
  ),
);

final heroRepositoryProvider = Provider<HeroRepository>(
  (ref) => HeroRepositoryImpl(
    dataSource: ref.watch(localSaveDataSourceProvider),
  ),
);

final enemyRepositoryProvider = Provider<EnemyRepository>(
  (ref) => EnemyRepositoryImpl(
    dataSource: ref.watch(localSaveDataSourceProvider),
  ),
);

final stageRepositoryProvider = Provider<StageRepository>(
  (ref) => StageRepositoryImpl(
    dataSource: ref.watch(localSaveDataSourceProvider),
  ),
);

final currencyRepositoryProvider = Provider<CurrencyRepository>(
  (ref) => CurrencyRepositoryImpl(
    dataSource: ref.watch(localSaveDataSourceProvider),
  ),
);

final getHeroProvider = Provider<GetHero>(
  (ref) => GetHero(ref.watch(heroRepositoryProvider)),
);

final updateHeroProvider = Provider<UpdateHero>(
  (ref) => UpdateHero(ref.watch(heroRepositoryProvider)),
);

final getEnemyProvider = Provider<GetEnemy>(
  (ref) => GetEnemy(ref.watch(enemyRepositoryProvider)),
);

final updateEnemyProvider = Provider<UpdateEnemy>(
  (ref) => UpdateEnemy(ref.watch(enemyRepositoryProvider)),
);

final getStageProvider = Provider<GetStage>(
  (ref) => GetStage(ref.watch(stageRepositoryProvider)),
);

final updateStageProvider = Provider<UpdateStage>(
  (ref) => UpdateStage(ref.watch(stageRepositoryProvider)),
);

final getCurrencyProvider = Provider<GetCurrency>(
  (ref) => GetCurrency(ref.watch(currencyRepositoryProvider)),
);

final updateCurrencyProvider = Provider<UpdateCurrency>(
  (ref) => UpdateCurrency(ref.watch(currencyRepositoryProvider)),
);

final heroManagerProvider = StateNotifierProvider<HeroManager, AsyncValue<List<Hero>>>(
  (ref) => HeroManager(
    getHero: ref.watch(getHeroProvider),
    updateHero: ref.watch(updateHeroProvider),
    dailyQuestsManager: ref.watch(dailyQuestsManagerProvider.notifier),
  ),
);

final enemyManagerProvider = StateNotifierProvider<EnemyManager, AsyncValue<Enemy>>(
  (ref) => EnemyManager(
    getEnemy: ref.watch(getEnemyProvider),
    updateEnemy: ref.watch(updateEnemyProvider),
  ),
);

final stageManagerProvider = StateNotifierProvider<StageManager, AsyncValue<Stage>>(
  (ref) => StageManager(
    getStage: ref.watch(getStageProvider),
    updateStage: ref.watch(updateStageProvider),
  ),
);

final currencyManagerProvider =
    StateNotifierProvider<CurrencyManager, AsyncValue<Currency>>(
  (ref) => CurrencyManager(
    getCurrency: ref.watch(getCurrencyProvider),
    updateCurrency: ref.watch(updateCurrencyProvider),
  ),
);

final inventoryRepositoryProvider = Provider<InventoryRepository>(
  (ref) => InventoryRepositoryImpl(
    dataSource: ref.watch(localSaveDataSourceProvider),
  ),
);

final getInventoryProvider = Provider<GetInventory>(
  (ref) => GetInventory(ref.watch(inventoryRepositoryProvider)),
);

final updateInventoryProvider = Provider<UpdateInventory>(
  (ref) => UpdateInventory(ref.watch(inventoryRepositoryProvider)),
);

final inventoryManagerProvider =
    StateNotifierProvider<InventoryManager, AsyncValue<List<Equipment>>>(
  (ref) => InventoryManager(
    getInventory: ref.watch(getInventoryProvider),
    updateInventory: ref.watch(updateInventoryProvider),
  ),
);

final generateLootProvider = Provider<GenerateLoot>(
  (ref) => const GenerateLoot(),
);

final playerStatsManagerProvider =
    StateNotifierProvider<PlayerStatsManager, AsyncValue<PlayerStats>>(
  (ref) => PlayerStatsManager(),
);

final passiveBonusesManagerProvider =
    StateNotifierProvider<PassiveBonusesManager, AsyncValue<PassiveBonuses>>(
  (ref) => PassiveBonusesManager(),
);

final globalUpgradesManagerProvider =
    StateNotifierProvider<GlobalUpgradesManager, AsyncValue<GlobalUpgrades>>(
  (ref) => GlobalUpgradesManager(),
);

final achievementManagerProvider =
    StateNotifierProvider<AchievementManager, AsyncValue<List<Achievement>>>(
  (ref) => AchievementManager(
    currencyManager: ref.watch(currencyManagerProvider.notifier),
    battlePassManager: ref.watch(battlePassManagerProvider.notifier),
  ),
);

final shopManagerProvider = Provider<ShopManager>(
  (ref) => ShopManager(
    inventoryManager: ref.watch(inventoryManagerProvider.notifier),
    heroManager: ref.watch(heroManagerProvider.notifier),
    currencyManager: ref.watch(currencyManagerProvider.notifier),
    dailyQuestsManager: ref.watch(dailyQuestsManagerProvider.notifier),
    generateLoot: ref.watch(generateLootProvider),
    battlePassManager: ref.watch(battlePassManagerProvider.notifier),
  ),
);

final rebirthManagerProvider = Provider<RebirthManager>(
  (ref) => RebirthManager(
    currencyManager: ref.watch(currencyManagerProvider.notifier),
    stageManager: ref.watch(stageManagerProvider.notifier),
    passiveBonusesManager: ref.watch(passiveBonusesManagerProvider.notifier),
    playerStatsManager: ref.watch(playerStatsManagerProvider.notifier),
    globalUpgradesManager: ref.watch(globalUpgradesManagerProvider.notifier),
    dailyQuestsManager: ref.watch(dailyQuestsManagerProvider.notifier),
    heroManager: ref.watch(heroManagerProvider.notifier),
    inventoryManager: ref.watch(inventoryManagerProvider.notifier),
  ),
);

final offlineRewardsManagerProvider =
    StateNotifierProvider<OfflineRewardsManager, AsyncValue<OfflineRewards>>(
  (ref) => OfflineRewardsManager(
    generateLoot: ref.watch(generateLootProvider),
    currencyManager: ref.watch(currencyManagerProvider.notifier),
    inventoryManager: ref.watch(inventoryManagerProvider.notifier),
    saveGame: () => ref.read(saveManagerProvider.notifier).saveGame(),
    globalUpgradesManager: ref.watch(globalUpgradesManagerProvider.notifier),
    dailyQuestsManager: ref.watch(dailyQuestsManagerProvider.notifier),
    battlePassManager: ref.watch(battlePassManagerProvider.notifier),
  ),
);

final dailyQuestsManagerProvider =
    StateNotifierProvider<DailyQuestsManager, AsyncValue<DailyQuests>>(
  (ref) => DailyQuestsManager(
    currencyManager: ref.watch(currencyManagerProvider.notifier),
    inventoryManager: ref.watch(inventoryManagerProvider.notifier),
    saveGame: () => ref.read(saveManagerProvider.notifier).saveGame(),
    stageManager: ref.watch(stageManagerProvider.notifier),
    generateLoot: ref.watch(generateLootProvider),
    battlePassManager: ref.watch(battlePassManagerProvider.notifier),
  ),
);

final dailyLoginRewardsManagerProvider =
    StateNotifierProvider<DailyLoginRewardsManager, AsyncValue<DailyLoginRewards>>(
  (ref) => DailyLoginRewardsManager(
    currencyManager: ref.watch(currencyManagerProvider.notifier),
    inventoryManager: ref.watch(inventoryManagerProvider.notifier),
    stageManager: ref.watch(stageManagerProvider.notifier),
    generateLoot: ref.watch(generateLootProvider),
    saveGame: () => ref.read(saveManagerProvider.notifier).saveGame(),
  ),
);

final onlineRewardsManagerProvider =
    StateNotifierProvider<OnlineRewardsManager, AsyncValue<OnlineRewards>>(
  (ref) => OnlineRewardsManager(
    currencyManager: ref.watch(currencyManagerProvider.notifier),
    inventoryManager: ref.watch(inventoryManagerProvider.notifier),
    stageManager: ref.watch(stageManagerProvider.notifier),
    generateLoot: ref.watch(generateLootProvider),
    saveGame: () => ref.read(saveManagerProvider.notifier).saveGame(),
  ),
);
