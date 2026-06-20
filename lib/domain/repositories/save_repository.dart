import 'package:idle_rpg/domain/domain.dart';

abstract class SaveRepository {
  Future<GameSave?> load();
  Future<void> save(GameSave data);
  Future<void> clear();
}
