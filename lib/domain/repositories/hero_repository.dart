import 'package:idle_rpg/domain/domain.dart';

abstract class HeroRepository {
  Future<List<Hero>?> read();
  Future<void> write(List<Hero> heroes);
  Future<void> delete();
}
