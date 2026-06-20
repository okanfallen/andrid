import 'package:idle_rpg/core/core.dart';
import 'package:idle_rpg/data/data.dart';
import 'package:idle_rpg/domain/domain.dart';

class HeroRepositoryImpl implements HeroRepository {
  final LocalSaveDataSource _dataSource;

  HeroRepositoryImpl({required LocalSaveDataSource dataSource})
      : _dataSource = dataSource;

  @override
  Future<List<Hero>?> read() async {
    final data = await _dataSource.read();
    if (data == null) return null;
    final heroesData = data[AppConstants.heroPrefsKey] as List<dynamic>?;
    if (heroesData == null) return null;
    return heroesData
        .cast<Map<String, dynamic>>()
        .map(HeroModel.fromJson)
        .toList();
  }

  @override
  Future<void> write(List<Hero> heroes) async {
    final current = await _dataSource.read() ?? {};
    current[AppConstants.heroPrefsKey] = heroes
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
        .toList();
    await _dataSource.write(current);
  }

  @override
  Future<void> delete() async {
    final current = await _dataSource.read() ?? {};
    current.remove(AppConstants.heroPrefsKey);
    await _dataSource.write(current);
  }
}
