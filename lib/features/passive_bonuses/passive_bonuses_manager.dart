import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:idle_rpg/domain/domain.dart';

class PassiveBonusesManager extends StateNotifier<AsyncValue<PassiveBonuses>> {
  PassiveBonusesManager() : super(const AsyncValue.data(PassiveBonuses()));

  Future<void> load(PassiveBonuses bonuses) async {
    state = await AsyncValue.guard(() => Future.value(bonuses));
  }

  Future<void> updateBonuses(PassiveBonuses bonuses) async {
    state = await AsyncValue.guard(() => Future.value(bonuses));
  }

  Future<void> applyRebirthBonus() async {
    final current = state.valueOrNull;
    if (current == null) return;
    await updateBonuses(
      current.copyWith(
        damageMultiplier: current.damageMultiplier + 0.1,
        healthMultiplier: current.healthMultiplier + 0.1,
        goldMultiplier: current.goldMultiplier + 0.1,
        experienceMultiplier: current.experienceMultiplier + 0.1,
        attackSpeedMultiplier: current.attackSpeedMultiplier + 0.1,
        dropChanceMultiplier: current.dropChanceMultiplier + 0.1,
      ),
    );
  }
}
