import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:idle_rpg/domain/domain.dart';

class CurrencyManager extends StateNotifier<AsyncValue<Currency>> {
  final GetCurrency _getCurrency;
  final UpdateCurrency _updateCurrency;

  CurrencyManager({
    required GetCurrency getCurrency,
    required UpdateCurrency updateCurrency,
  })  : _getCurrency = getCurrency,
        _updateCurrency = updateCurrency,
        super(const AsyncValue.loading()) {
    load();
  }

  Future<void> load() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _getCurrency());
  }

  Future<void> updateCurrency(Currency currency) async {
    state = await AsyncValue.guard(() async {
      await _updateCurrency(currency);
      return currency;
    });
  }

  Future<void> addGold(int amount) async {
    final currency = state.valueOrNull ?? await _getCurrency();
    state = await AsyncValue.guard(() async {
      final updated = Currency(
        id: currency.id,
        gold: currency.gold + amount,
        gems: currency.gems,
        souls: currency.souls,
      );
      await _updateCurrency(updated);
      return updated;
    });
  }

  Future<bool> spendGold(int amount) async {
    if (amount <= 0) return false;
    final currency = state.valueOrNull ?? await _getCurrency();
    if (currency.gold < amount) return false;
    state = await AsyncValue.guard(() async {
      final updated = Currency(
        id: currency.id,
        gold: currency.gold - amount,
        gems: currency.gems,
        souls: currency.souls,
      );
      await _updateCurrency(updated);
      return updated;
    });
    return (state.valueOrNull?.gold ?? -1) >= 0;
  }

  Future<bool> spendGems(int amount) async {
    if (amount <= 0) return false;
    final currency = state.valueOrNull ?? await _getCurrency();
    if (currency.gems < amount) return false;
    state = await AsyncValue.guard(() async {
      final updated = Currency(
        id: currency.id,
        gold: currency.gold,
        gems: currency.gems - amount,
        souls: currency.souls,
      );
      await _updateCurrency(updated);
      return updated;
    });
    return (state.valueOrNull?.gems ?? -1) >= 0;
  }

  Future<bool> spendSouls(int amount) async {
    if (amount <= 0) return false;
    final currency = state.valueOrNull ?? await _getCurrency();
    if (currency.souls < amount) return false;
    state = await AsyncValue.guard(() async {
      final updated = Currency(
        id: currency.id,
        gold: currency.gold,
        gems: currency.gems,
        souls: currency.souls - amount,
      );
      await _updateCurrency(updated);
      return updated;
    });
    return (state.valueOrNull?.souls ?? -1) >= 0;
  }

  Future<void> addGems(int amount) async {
    final currency = state.valueOrNull ?? await _getCurrency();
    state = await AsyncValue.guard(() async {
      final updated = Currency(
        id: currency.id,
        gold: currency.gold,
        gems: currency.gems + amount,
        souls: currency.souls,
      );
      await _updateCurrency(updated);
      return updated;
    });
  }

  Future<void> addSouls(int amount) async {
    final currency = state.valueOrNull ?? await _getCurrency();
    state = await AsyncValue.guard(() async {
      final updated = Currency(
        id: currency.id,
        gold: currency.gold,
        gems: currency.gems,
        souls: currency.souls + amount,
      );
      await _updateCurrency(updated);
      return updated;
    });
  }
}
