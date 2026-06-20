import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:idle_rpg/domain/domain.dart';
import 'package:idle_rpg/features/currency/currency_manager.dart';
import 'package:idle_rpg/features/inventory/inventory_manager.dart';
import 'package:idle_rpg/features/stage/stage_manager.dart';

class OnlineRewardsManager extends StateNotifier<AsyncValue<OnlineRewards>> {
  static final Random _random = Random();

  final CurrencyManager _currencyManager;
  final InventoryManager _inventoryManager;
  final StageManager _stageManager;
  final GenerateLoot _generateLoot;
  final Future<void> Function() _saveGame;

  OnlineRewardsManager({
    required CurrencyManager currencyManager,
    required InventoryManager inventoryManager,
    required StageManager stageManager,
    required GenerateLoot generateLoot,
    required Future<void> Function() saveGame,
  })  : _currencyManager = currencyManager,
        _inventoryManager = inventoryManager,
        _stageManager = stageManager,
        _generateLoot = generateLoot,
        _saveGame = saveGame,
        super(const AsyncValue.data(OnlineRewards()));

  void load(OnlineRewards rewards) {
    state = AsyncValue.data(rewards);
  }

  void tick() {
    final current = state.valueOrNull;
    if (current == null) return;
    if (current.storedRewards >= OnlineRewards.maxStoredRewards) return;

    var elapsed = current.elapsedSeconds + 1;
    var stored = current.storedRewards;
    if (elapsed >= OnlineRewards.intervalSeconds) {
      stored++;
      elapsed = 0;
    }
    if (stored != current.storedRewards || elapsed != current.elapsedSeconds) {
      state = AsyncValue.data(
        current.copyWith(
          elapsedSeconds: elapsed,
          storedRewards: stored,
          lastUpdated: DateTime.now(),
        ),
      );
    }
  }

  Future<void> claim() async {
    final current = state.valueOrNull;
    if (current == null || current.storedRewards <= 0) return;

    await _grantReward();

    final stored = current.storedRewards - 1;
    state = AsyncValue.data(
      current.copyWith(
        elapsedSeconds: 0,
        storedRewards: stored,
        lastUpdated: DateTime.now(),
      ),
    );
    await _saveGame();
  }

  Future<void> _grantReward() async {
    final stage = _stageManager.state.valueOrNull;
    if (stage == null) return;

    final gold = _calculateGold(stage.index);
    await _currencyManager.addGold(gold);
    await _grantBasicChest(stage.index);
  }

  int _calculateGold(int stageIndex) {
    return (100 * pow(1.05, stageIndex)).toInt();
  }

  Future<void> _grantBasicChest(int stageIndex) async {
    final loot = _generateLoot.call(
      enemy: _dummyEnemy(stageIndex),
      isBoss: false,
    );
    if (loot.equipment != null) {
      await _inventoryManager.addEquipment(loot.equipment!);
    }
  }

  static Enemy _dummyEnemy(int stageIndex) {
    return Enemy(
      id: 'online_reward_enemy_${_random.nextInt(100000)}',
      name: 'Online Reward Enemy',
      level: stageIndex,
      maxHealth: 100,
      damage: 10,
      attackSpeed: 1,
      rewardGold: 0,
      rewardExperience: 0,
    );
  }
}
