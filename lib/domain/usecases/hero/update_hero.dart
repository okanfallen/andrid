import 'package:idle_rpg/domain/domain.dart';

class UpdateHero {
  final HeroRepository _repository;

  const UpdateHero(this._repository);

  Future<void> call(List<Hero> heroes) => _repository.write(heroes);
}
