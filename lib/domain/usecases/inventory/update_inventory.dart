import 'package:idle_rpg/domain/domain.dart';

class UpdateInventory {
  final InventoryRepository _repository;

  const UpdateInventory(this._repository);

  Future<void> call(List<Equipment> inventory) => _repository.write(inventory);
}
