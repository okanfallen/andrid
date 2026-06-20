import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:idle_rpg/core/utils/hero_progression.dart';
import 'package:idle_rpg/domain/domain.dart';
import 'package:idle_rpg/features/daily_quests/daily_quests_manager.dart';

class HeroManager extends StateNotifier<AsyncValue<List<Hero>>> {
  final GetHero _getHero;
  final UpdateHero _updateHero;
  final DailyQuestsManager _dailyQuestsManager;

  HeroManager({
    required GetHero getHero,
    required UpdateHero updateHero,
    required DailyQuestsManager dailyQuestsManager,
  })  : _getHero = getHero,
        _updateHero = updateHero,
        _dailyQuestsManager = dailyQuestsManager,
        super(const AsyncValue.loading()) {
    load();
  }

  Future<void> load() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _getHero());
  }

  Future<void> updateHeroes(List<Hero> heroes) async {
    state = await AsyncValue.guard(() async {
      await _updateHero(heroes);
      return heroes;
    });
  }

  Future<void> rename(String name) async {
    state = await AsyncValue.guard(() async {
      final heroes = await _getHero();
      if (heroes.isEmpty) return heroes;
      final first = heroes.first;
      final updated = Hero(
        id: first.id,
        name: name,
        level: first.level,
        experience: first.experience,
        strength: first.strength,
        agility: first.agility,
        intelligence: first.intelligence,
        maxHealth: first.maxHealth,
        damage: first.damage,
        attackSpeed: first.attackSpeed,
        defense: first.defense,
        dodge: first.dodge,
        isActive: first.isActive,
        equipment: first.equipment,
      );
      final updatedList = [updated, ...heroes.sublist(1)];
      await _updateHero(updatedList);
      return updatedList;
    });
  }

  int get currentCount => state.valueOrNull?.length ?? 0;

  int get activeCount => state.valueOrNull?.where((h) => h.isActive).length ?? 0;

  Future<bool> addHero(Hero hero) async {
    final current = state.valueOrNull ?? [];
    final updated = [...current, hero];
    await updateHeroes(updated);
    return true;
  }

  Future<void> purchaseHero() async {
    final current = state.valueOrNull ?? [];
    final activeCount = current.where((h) => h.isActive).length;
    final index = current.length;
    final newHero = Hero(
      id: 'hero_${index + 1}',
      name: 'Hero ${index + 1}',
      maxHealth: HeroProgression.baseHealth(index),
      damage: HeroProgression.baseDamage(index),
      attackSpeed: HeroProgression.baseAttackSpeed(index),
      defense: HeroProgression.baseDefense(index),
      dodge: HeroProgression.baseDodge(index),
      isActive: activeCount < 3,
    );
    await addHero(newHero);
  }

  Future<void> setActive(Hero hero, bool active) async {
    final current = state.valueOrNull ?? [];
    if (active) {
      final activeCount = current.where((h) => h.isActive).length;
      if (activeCount >= 3) return;
    } else {
      final activeCount = current.where((h) => h.isActive).length;
      if (activeCount <= 1) return;
    }
    await _updateHeroStat(
      hero,
      (h) => h.copyWith(isActive: active),
    );
  }

  Future<void> upgradeHealth(Hero hero, int amount) async {
    await _updateHeroStat(
      hero,
      (h) => h.copyWith(maxHealth: h.maxHealth + amount),
    );
  }

  Future<void> upgradeDamage(Hero hero, int amount) async {
    await _updateHeroStat(
      hero,
      (h) => h.copyWith(damage: h.damage + amount),
    );
  }

  Future<void> upgradeAttackSpeed(Hero hero, int amount) async {
    await _updateHeroStat(
      hero,
      (h) => h.copyWith(
        attackSpeed: (h.attackSpeed - amount * 0.02).clamp(0.2, double.infinity),
      ),
    );
  }

  Future<void> upgradeHero(Hero hero, int levels) async {
    await _updateHeroStat(
      hero,
      (h) => h.copyWith(
        level: h.level + levels,
        maxHealth: h.maxHealth + levels * 10,
        damage: h.damage + levels,
        attackSpeed: (h.attackSpeed - levels * 0.02).clamp(0.2, double.infinity),
      ),
    );
    _dailyQuestsManager.recordHeroUpgrade(levels);
  }

  Future<List<Equipment>> resetHeroes() async {
    final current = state.valueOrNull ?? [];
    if (current.isEmpty) return [];
    final starter = current.first;
    final returnedEquipment = <Equipment>[];
    for (var i = 1; i < current.length; i++) {
      returnedEquipment.addAll(current[i].equipment.values);
    }
    final resetHero = Hero(
      id: starter.id,
      name: starter.name,
      level: 1,
      experience: 0,
      strength: 1,
      agility: 1,
      intelligence: 1,
      maxHealth: HeroProgression.baseHealth(0),
      damage: HeroProgression.baseDamage(0),
      attackSpeed: HeroProgression.baseAttackSpeed(0),
      defense: HeroProgression.baseDefense(0),
      dodge: HeroProgression.baseDodge(0),
      isActive: true,
      equipment: starter.equipment,
    );
    await updateHeroes([resetHero]);
    return returnedEquipment;
  }

  Future<void> _updateHeroStat(Hero hero, Hero Function(Hero) updater) async {
    final current = state.valueOrNull ?? [];
    final index = current.indexWhere((h) => h.id == hero.id);
    if (index < 0) return;
    final updated = [...current];
    updated[index] = updater(current[index]);
    await updateHeroes(updated);
  }

  Future<void> equip(Hero hero, Equipment equipment) async {
    await _updateHeroStat(
      hero,
      (h) => h.copyWith(
        equipment: {...h.equipment, equipment.type: equipment},
      ),
    );
  }

  Future<void> unequip(Hero hero, EquipmentType type) async {
    await _updateHeroStat(
      hero,
      (h) => h.copyWith(
        equipment: {...h.equipment}..remove(type),
      ),
    );
  }
}
