import 'package:idle_rpg/domain/domain.dart';

class UpdateCurrency {
  final CurrencyRepository _repository;

  const UpdateCurrency(this._repository);

  Future<void> call(Currency currency) => _repository.write(currency);
}
