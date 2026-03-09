import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_core/shared_core.dart';

import '../models/stock_item_model.dart';

abstract class StockLocalDataSource {
  Future<List<StockItemModel>> getCachedStocks();

  Future<void> cacheStocks(List<StockItemModel> stocks);

  Future<void> decreaseStock(Map<String, int> soldQuantities);

  Future<DateTime?> getLastUpdatedAt();
}

class StockLocalDataSourceImpl implements StockLocalDataSource {
  StockLocalDataSourceImpl({required SharedPreferences sharedPreferences})
    : _sharedPreferences = sharedPreferences;

  static const _stocksKey = 'cached_stocks_v1';
  static const _updatedAtKey = 'cached_stocks_updated_at_v1';

  final SharedPreferences _sharedPreferences;

  @override
  Future<void> cacheStocks(List<StockItemModel> stocks) async {
    final jsonString = jsonEncode(stocks.map((item) => item.toJson()).toList());
    final savedStocks = await _sharedPreferences.setString(
      _stocksKey,
      jsonString,
    );
    final savedUpdatedAt = await _sharedPreferences.setString(
      _updatedAtKey,
      DateTime.now().toIso8601String(),
    );

    if (!savedStocks || !savedUpdatedAt) {
      throw const CacheException('Unable to cache stocks');
    }
  }

  @override
  Future<List<StockItemModel>> getCachedStocks() async {
    final raw = _sharedPreferences.getString(_stocksKey);
    if (raw == null || raw.isEmpty) {
      return const [];
    }

    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => StockItemModel.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> decreaseStock(Map<String, int> soldQuantities) async {
    final stocks = await getCachedStocks();
    if (stocks.isEmpty) {
      throw const CacheException('Cannot decrease stock before stock download');
    }

    final updated = stocks
        .map(
          (item) => item.copyWith(
            quantity: max(0, item.quantity - (soldQuantities[item.id] ?? 0)),
          ),
        )
        .toList();

    await cacheStocks(updated);
  }

  @override
  Future<DateTime?> getLastUpdatedAt() async {
    final raw = _sharedPreferences.getString(_updatedAtKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }

    return DateTime.tryParse(raw);
  }
}
