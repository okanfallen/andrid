import 'package:idle_rpg/domain/domain.dart';

class GetHero {
  final HeroRepository _repository;

  const GetHero(this._repository);

  Future<List<Hero>> call() async {
    final heroes = await _repository.read();
    return heroes ?? [const Hero(id: 'hero_1', name: 'Hero')];
  }
}
