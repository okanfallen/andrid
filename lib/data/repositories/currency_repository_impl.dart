import 'package:idle_rpg/core/core.dart';
import 'package:idle_rpg/data/data.dart';
import 'package:idle_rpg/domain/domain.dart';

class CurrencyRepositoryImpl implements CurrencyRepository {
  final LocalSaveDataSource _dataSource;

  CurrencyRepositoryImpl({required LocalSaveDataSource dataSource})
      : _dataSource = dataSource;

  @override
  Future<Currency?> read() async {
    final data = await _dataSource.read();
    if (data == null) return null;
    final currencyData =
        data[AppConstants.currencyPrefsKey] as Map<String, dynamic>?;
    if (currencyData == null) return null;
    return CurrencyModel.fromJson(currencyData);
  }

  @override
  Future<void> write(Currency currency) async {
    final current = await _dataSource.read() ?? {};
    current[AppConstants.currencyPrefsKey] = CurrencyModel(
      id: currency.id,
      gold: currency.gold,
      gems: currency.gems,
      souls: currency.souls,
    ).toJson();
    await _dataSource.write(current);
  }

  @override
  Future<void> delete() async {
    final current = await _dataSource.read() ?? {};
    current.remove(AppConstants.currencyPrefsKey);
    await _dataSource.write(current);
  }
}
