import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:idle_rpg/domain/domain.dart';
import 'package:idle_rpg/features/battle_pass/battle_pass_manager.dart';
import 'package:idle_rpg/features/currency/currency_manager.dart';
import 'package:idle_rpg/features/inventory/inventory_manager.dart';
import 'package:idle_rpg/features/stage/stage_manager.dart';

class DailyQuestsManager extends StateNotifier<AsyncValue<DailyQuests>> {
  static final Random _random = Random();

  final CurrencyManager _currencyManager;
  final InventoryManager _inventoryManager;
  final StageManager _stageManager;
  final GenerateLoot _generateLoot;
  final Future<void> Function() _saveGame;
  final BattlePassManager _battlePassManager;

  DailyQuestsManager({
    required CurrencyManager currencyManager,
    required InventoryManager inventoryManager,
    required StageManager stageManager,
    required GenerateLoot generateLoot,
    required Future<void> Function() saveGame,
    required BattlePassManager battlePassManager,
  })  : _currencyManager = currencyManager,
        _inventoryManager = inventoryManager,
        _stageManager = stageManager,
        _generateLoot = generateLoot,
        _saveGame = saveGame,
        _battlePassManager = battlePassManager,
        super(const AsyncValue.loading());

  void load(DailyQuests dailyQuests) {
    final today = _dateOnly(DateTime.now());
    final generatedDate = _dateOnly(dailyQuests.generatedAt);

    if (generatedDate != today) {
      final newStreak = _calculateStreak(dailyQuests.lastClaimDate);
      state = AsyncValue.data(_generateDailyQuests(newStreak));
      _saveGame();
      return;
    }

    state = AsyncValue.data(dailyQuests);
  }

  int _calculateStreak(DateTime? lastClaimDate) {
    if (lastClaimDate == null) return 1;
    final today = _dateOnly(DateTime.now());
    final yesterday = today.subtract(const Duration(days: 1));
    final last = _dateOnly(lastClaimDate);
    if (last == today) return state.valueOrNull?.streak ?? 1;
    if (last == yesterday) return (state.valueOrNull?.streak ?? 1) + 1;
    return 1;
  }

  DateTime _dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  DailyQuests _generateDailyQuests(int streak) {
    final seed = DateTime.now().millisecondsSinceEpoch;
    final easy = _generateQuest(QuestTier.easy, '${seed}_easy');
    final medium = _generateQuest(QuestTier.medium, '${seed}_medium');
    final hard = _generateQuest(QuestTier.hard, '${seed}_hard');
    return DailyQuests(
      quests: [easy, medium, hard],
      streak: streak,
      lastClaimDate: state.valueOrNull?.lastClaimDate,
      generatedAt: DateTime.now(),
    );
  }

  Quest _generateQuest(QuestTier tier, String seed) {
    final easyTypes = [
      QuestType.killEnemies,
      QuestType.killBosses,
      QuestType.openChests,
      QuestType.collectOfflineRewards,
      QuestType.earnGold,
      QuestType.mergeItems,
    ];
    final mediumTypes = [
      QuestType.killEnemies,
      QuestType.killBosses,
      QuestType.mergeItems,
      QuestType.upgradeHeroes,
      QuestType.earnGold,
      QuestType.reachStage,
    ];
    final hardTypes = [
      QuestType.killEnemies,
      QuestType.performRebirths,
      QuestType.mergeItems,
      QuestType.upgradeHeroes,
      QuestType.reachStage,
      QuestType.earnGold,
    ];

    final types = switch (tier) {
      QuestTier.easy => easyTypes,
      QuestTier.medium => mediumTypes,
      QuestTier.hard => hardTypes,
    };
    final type = types[_random.nextInt(types.length)];

    final target = switch (tier) {
      QuestTier.easy => switch (type) {
          QuestType.killEnemies => 100,
          QuestType.killBosses => 5,
          QuestType.performRebirths => 1,
          QuestType.mergeItems => 10,
          QuestType.upgradeHeroes => 20,
          QuestType.openChests => 5,
          QuestType.earnGold => 10000,
          QuestType.collectOfflineRewards => 1,
          QuestType.reachStage => 20,
        },
      QuestTier.medium => switch (type) {
          QuestType.killEnemies => 500,
          QuestType.killBosses => 10,
          QuestType.performRebirths => 5,
          QuestType.mergeItems => 25,
          QuestType.upgradeHeroes => 50,
          QuestType.openChests => 15,
          QuestType.earnGold => 100000,
          QuestType.collectOfflineRewards => 1,
          QuestType.reachStage => 50,
        },
      QuestTier.hard => switch (type) {
          QuestType.killEnemies => 1000,
          QuestType.killBosses => 20,
          QuestType.performRebirths => 10,
          QuestType.mergeItems => 50,
          QuestType.upgradeHeroes => 100,
          QuestType.openChests => 30,
          QuestType.earnGold => 500000,
          QuestType.collectOfflineRewards => 1,
          QuestType.reachStage => 100,
        },
    };

    final reward = _rewardForTier(tier);

    return Quest(
      id: 'quest_${tier.name}_$seed',
      type: type,
      tier: tier,
      target: target,
      rewardType: reward.type,
      rewardAmount: reward.amount,
    );
  }

  ({QuestRewardType type, int amount}) _rewardForTier(QuestTier tier) {
    final options = switch (tier) {
      QuestTier.easy => [
          (type: QuestRewardType.gold, amount: 5000),
          (type: QuestRewardType.gems, amount: 5),
          (type: QuestRewardType.equipmentChest, amount: 1),
        ],
      QuestTier.medium => [
          (type: QuestRewardType.gold, amount: 25000),
          (type: QuestRewardType.gems, amount: 15),
          (type: QuestRewardType.souls, amount: 5),
          (type: QuestRewardType.weaponChest, amount: 1),
        ],
      QuestTier.hard => [
          (type: QuestRewardType.gold, amount: 100000),
          (type: QuestRewardType.gems, amount: 50),
          (type: QuestRewardType.souls, amount: 20),
          (type: QuestRewardType.weaponChest, amount: 2),
        ],
    };
    return _pick(options);
  }

  ({QuestRewardType type, int amount}) _pick(
    List<({QuestRewardType type, int amount})> options,
  ) {
    return options[_random.nextInt(options.length)];
  }

  void _updateProgress(QuestType type, int Function(int current, int target) updater) {
    final current = state.valueOrNull;
    if (current == null) return;

    var completedQuests = 0;
    final updated = current.quests.map((quest) {
      if (quest.type != type) return quest;
      final newProgress = updater(quest.progress, quest.target).clamp(0, quest.target);
      final completed = newProgress >= quest.target && quest.completedAt == null;
      if (completed) completedQuests++;
      return quest.copyWith(
        progress: newProgress,
        completedAt: completed ? DateTime.now() : quest.completedAt,
      );
    }).toList();

    if (completedQuests > 0) {
      _battlePassManager.addXp(50 * completedQuests);
    }
    state = AsyncValue.data(current.copyWith(quests: updated));
  }

  void recordEnemyKill(int count) {
    _updateProgress(QuestType.killEnemies, (current, target) => current + count);
  }

  void recordBossKill(int count) {
    _updateProgress(QuestType.killBosses, (current, target) => current + count);
  }

  void recordRebirth(int count) {
    _updateProgress(QuestType.performRebirths, (current, target) => current + count);
  }

  void recordMerge(int count) {
    _updateProgress(QuestType.mergeItems, (current, target) => current + count);
  }

  void recordHeroUpgrade(int count) {
    _updateProgress(QuestType.upgradeHeroes, (current, target) => current + count);
  }

  void recordChestOpen(int count) {
    _updateProgress(QuestType.openChests, (current, target) => current + count);
  }

  void recordGoldEarned(int amount) {
    _updateProgress(QuestType.earnGold, (current, target) => current + amount);
  }

  void recordOfflineRewardsClaimed() {
    _updateProgress(QuestType.collectOfflineRewards, (current, target) => current + 1);
  }

  void recordStage(int stageIndex) {
    _updateProgress(QuestType.reachStage, (current, target) => stageIndex);
  }

  Future<void> claimQuest(String id) async {
    final current = state.valueOrNull;
    if (current == null) return;

    final questIndex = current.quests.indexWhere((q) => q.id == id);
    if (questIndex == -1) return;

    final quest = current.quests[questIndex];
    if (!quest.isComplete || quest.claimed) return;

    await _grantReward(quest);

    final updatedQuests = List<Quest>.from(current.quests);
    updatedQuests[questIndex] = quest.copyWith(claimed: true);

    state = AsyncValue.data(
      current.copyWith(
        quests: updatedQuests,
        lastClaimDate: DateTime.now(),
      ),
    );
    await _saveGame();
  }

  Future<void> _grantReward(Quest quest) async {
    switch (quest.rewardType) {
      case QuestRewardType.gold:
        await _currencyManager.addGold(quest.rewardAmount);
      case QuestRewardType.gems:
        await _currencyManager.addGems(quest.rewardAmount);
      case QuestRewardType.souls:
        await _currencyManager.addSouls(quest.rewardAmount);
      case QuestRewardType.equipmentChest:
      case QuestRewardType.weaponChest:
        await _grantChestReward(quest);
    }
  }

  Future<void> _grantChestReward(Quest quest) async {
    final stage = _stageManager.state.valueOrNull;
    if (stage == null) return;
    final isPremium = quest.rewardType == QuestRewardType.weaponChest;
    final count = quest.rewardAmount;
    for (var i = 0; i < count; i++) {
      final loot = _generateLoot.call(
        enemy: Enemy(
          id: 'quest_reward',
          name: 'Quest Reward',
          level: stage.index,
          maxHealth: 100,
          damage: 10,
          attackSpeed: 1,
          rewardGold: 0,
          rewardExperience: 0,
        ),
        isBoss: isPremium,
      );
      if (loot.equipment != null) {
        await _inventoryManager.addEquipment(loot.equipment!);
      }
    }
  }
}

extension QuestTierColor on QuestTier {
  Color get color {
    return switch (this) {
      QuestTier.easy => Colors.green,
      QuestTier.medium => Colors.blue,
      QuestTier.hard => Colors.purple,
    };
  }
}

extension QuestTypeDisplay on QuestType {
  String get label {
    return switch (this) {
      QuestType.killEnemies => 'Kill Enemies',
      QuestType.killBosses => 'Defeat Bosses',
      QuestType.performRebirths => 'Perform Rebirths',
      QuestType.mergeItems => 'Merge Items',
      QuestType.upgradeHeroes => 'Upgrade Heroes',
      QuestType.openChests => 'Open Chests',
      QuestType.earnGold => 'Earn Gold',
      QuestType.collectOfflineRewards => 'Collect Offline Rewards',
      QuestType.reachStage => 'Reach Stage',
    };
  }
}

extension QuestRewardTypeDisplay on QuestRewardType {
  String label(int amount) {
    return switch (this) {
      QuestRewardType.gold => '$amount Gold',
      QuestRewardType.gems => '$amount Gems',
      QuestRewardType.souls => '$amount Souls',
      QuestRewardType.equipmentChest => '$amount Equipment Chest${amount == 1 ? '' : 's'}',
      QuestRewardType.weaponChest => '$amount Weapon Chest${amount == 1 ? '' : 's'}',
    };
  }

  IconData get icon {
    return switch (this) {
      QuestRewardType.gold => Icons.monetization_on,
      QuestRewardType.gems => Icons.diamond,
      QuestRewardType.souls => Icons.local_fire_department,
      QuestRewardType.equipmentChest => Icons.card_giftcard,
      QuestRewardType.weaponChest => Icons.auto_fix_high,
    };
  }
}
