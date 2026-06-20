import 'package:idle_rpg/domain/domain.dart';

class GetCurrency {
  final CurrencyRepository _repository;

  const GetCurrency(this._repository);

  Future<Currency> call() async {
    final currency = await _repository.read();
    return currency ?? const Currency(id: 'currency_1');
  }
}
