import 'package:idle_rpg/domain/domain.dart';
import 'package:idle_rpg/features/currency/currency_manager.dart';
import 'package:idle_rpg/features/daily_quests/daily_quests_manager.dart';
import 'package:idle_rpg/features/hero/hero_manager.dart';
import 'package:idle_rpg/features/inventory/inventory_manager.dart';
import 'package:idle_rpg/features/passive_bonuses/passive_bonuses_manager.dart';
import 'package:idle_rpg/features/player_stats/player_stats_manager.dart';
import 'package:idle_rpg/features/stage/stage_manager.dart';
import 'package:idle_rpg/features/upgrades/global_upgrades_manager.dart';

class RebirthManager {
  final CurrencyManager _currencyManager;
  final StageManager _stageManager;
  final PassiveBonusesManager _passiveBonusesManager;
  final PlayerStatsManager _playerStatsManager;
  final GlobalUpgradesManager _globalUpgradesManager;
  final DailyQuestsManager _dailyQuestsManager;
  final HeroManager _heroManager;
  final InventoryManager _inventoryManager;

  RebirthManager({
    required CurrencyManager currencyManager,
    required StageManager stageManager,
    required PassiveBonusesManager passiveBonusesManager,
    required PlayerStatsManager playerStatsManager,
    required GlobalUpgradesManager globalUpgradesManager,
    required DailyQuestsManager dailyQuestsManager,
    required HeroManager heroManager,
    required InventoryManager inventoryManager,
  })  : _currencyManager = currencyManager,
        _stageManager = stageManager,
        _passiveBonusesManager = passiveBonusesManager,
        _playerStatsManager = playerStatsManager,
        _globalUpgradesManager = globalUpgradesManager,
        _dailyQuestsManager = dailyQuestsManager,
        _heroManager = heroManager,
        _inventoryManager = inventoryManager;

  Future<void> rebirth(Stage stage) async {
    final stats = _playerStatsManager.current;
    final highestStage = stats?.highestStage ?? stage.index;
    final souls = (highestStage * 2 * _globalUpgradesManager.soulHarvestMultiplier()).toInt();
    await _currencyManager.addSouls(souls);
    await _passiveBonusesManager.applyRebirthBonus();
    await _playerStatsManager.recordRebirth();
    _dailyQuestsManager.recordRebirth(1);
    await _stageManager.updateStage(
      const Stage(id: 'stage_1', name: 'Forest'),
    );
    final returnedEquipment = await _heroManager.resetHeroes();
    for (final item in returnedEquipment) {
      await _inventoryManager.addEquipment(item);
    }
  }
}
