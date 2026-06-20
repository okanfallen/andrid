import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flame/game.dart';

import 'package:idle_rpg/domain/domain.dart';
import 'package:idle_rpg/features/providers/global_providers.dart';
import 'package:idle_rpg/game/battle/battle_arena_game.dart';
import 'package:idle_rpg/ui/widgets/loading_indicator.dart';

class BattleArenaWidget extends ConsumerStatefulWidget {
  const BattleArenaWidget({super.key});

  @override
  ConsumerState<BattleArenaWidget> createState() => _BattleArenaWidgetState();
}

class _BattleArenaWidgetState extends ConsumerState<BattleArenaWidget> {
  BattleArenaGame? _game;

  @override
  Widget build(BuildContext context) {
    final heroes = ref.watch(heroManagerProvider);
    final enemy = ref.watch(enemyManagerProvider);
    final stage = ref.watch(stageManagerProvider);
    final passiveBonuses = ref.watch(passiveBonusesManagerProvider);
    final globalUpgrades = ref.watch(globalUpgradesManagerProvider);
    final settings = ref.watch(settingsManagerProvider);

    final heroesValue = heroes.valueOrNull;
    final enemyValue = enemy.valueOrNull;
    final stageValue = stage.valueOrNull;
    final passiveValue = passiveBonuses.valueOrNull;
    final globalUpgradesValue = globalUpgrades.valueOrNull;
    final settingsValue = settings.valueOrNull;

    if (heroesValue == null || heroesValue.isEmpty || enemyValue == null || stageValue == null || passiveValue == null || globalUpgradesValue == null) {
      return const LoadingIndicator();
    }
    final effectiveSettings = settingsValue ?? const Settings();

    final activeHeroes = heroesValue.where((h) => h.isActive).take(3).toList();
    if (activeHeroes.isEmpty) {
      return const LoadingIndicator();
    }

    final effectivePassive = ref.read(globalUpgradesManagerProvider.notifier).effectivePassiveBonuses(passiveValue);
    final activeIds = activeHeroes.map((h) => h.id).toList();
    final currentIds = _game?.heroes.map((h) => h.id).toList() ?? const [];
    final activeSetChanged = !listEquals(activeIds, currentIds);

    if (_game == null || activeSetChanged) {
      _game = BattleArenaGame(
        heroes: activeHeroes,
        enemy: enemyValue,
        stage: stageValue,
        passiveBonuses: effectivePassive,
        showDamageNumbers: effectiveSettings.damageNumbersEnabled && !effectiveSettings.lowPerformanceModeEnabled,
        showHealthBars: effectiveSettings.showHpBarsEnabled,
        screenShakeEnabled: effectiveSettings.screenShakeEnabled && !effectiveSettings.lowPerformanceModeEnabled,
        onEnemyDefeated: (isBoss, enemy) {
          final passive = ref.read(passiveBonusesManagerProvider).valueOrNull;
          final upgradesNotifier = ref.read(globalUpgradesManagerProvider.notifier);
          final effective = upgradesNotifier.effectivePassiveBonuses(passive ?? const PassiveBonuses());
          final bossMultiplier = isBoss ? upgradesNotifier.bossHunterMultiplier() : 1.0;
          final loot = ref.read(generateLootProvider).call(
            enemy: enemy,
            isBoss: isBoss,
            passiveBonuses: effective,
          );
          final totalGold = (loot.gold * effective.goldMultiplier * bossMultiplier).ceil();
          ref.read(currencyManagerProvider.notifier).addGold(totalGold);
          ref.read(playerStatsManagerProvider.notifier).recordGoldEarned(totalGold);
          ref.read(playerStatsManagerProvider.notifier).recordEnemyKill();
          ref.read(dailyQuestsManagerProvider.notifier).recordEnemyKill(1);
          ref.read(dailyQuestsManagerProvider.notifier).recordGoldEarned(totalGold);
          _game?.showFloatingGold(totalGold);
          if (loot.equipment != null) {
            ref.read(inventoryManagerProvider.notifier).addEquipment(loot.equipment!);
          }
          final previousStage = stageValue;
          ref.read(stageManagerProvider.notifier).nextWave();
          final newStage = ref.read(stageManagerProvider).valueOrNull;
          if (newStage != null) {
            ref.read(playerStatsManagerProvider.notifier).recordStage(newStage.index, newStage.wave);
            ref.read(dailyQuestsManagerProvider.notifier).recordStage(newStage.index);
            if (newStage.index > previousStage.index) {
              ref.read(battlePassManagerProvider.notifier).addXp(10);
            }
          }
          if (isBoss) {
            ref.read(dailyQuestsManagerProvider.notifier).recordBossKill(1);
            ref.read(battlePassManagerProvider.notifier).addXp(5);
            ref.read(saveManagerProvider.notifier).saveGame();
          }
        },
      );
    } else {
      for (final hero in activeHeroes) {
        _game!.updateHero(hero);
      }

      if (_game!.passiveBonuses != effectivePassive) {
        _game!.updatePassiveBonuses(effectivePassive);
      }

      if (_game!.currentStage != stageValue) {
        _game!.reset(stageValue);
      }

      _game!.updateSettings(
        showDamageNumbers: effectiveSettings.damageNumbersEnabled && !effectiveSettings.lowPerformanceModeEnabled,
        showHealthBars: effectiveSettings.showHpBarsEnabled,
        screenShakeEnabled: effectiveSettings.screenShakeEnabled && !effectiveSettings.lowPerformanceModeEnabled,
      );
    }

    return GameWidget(game: _game!);
  }
}
