import 'package:idle_rpg/domain/domain.dart';

abstract class CurrencyRepository {
  Future<Currency?> read();
  Future<void> write(Currency currency);
  Future<void> delete();
}
