import 'package:idle_rpg/domain/domain.dart';

abstract class StageRepository {
  Future<Stage?> read();
  Future<void> write(Stage stage);
  Future<void> delete();
}
