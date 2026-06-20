import 'package:idle_rpg/domain/domain.dart';

abstract class InventoryRepository {
  Future<List<Equipment>?> read();
  Future<void> write(List<Equipment> inventory);
  Future<void> delete();
}
