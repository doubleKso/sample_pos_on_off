import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_core/shared_core.dart';

import '../models/sale_transaction_model.dart';

abstract class SalesLocalDataSource {
  Future<void> saveSale(SaleTransactionModel sale);

  Future<List<SaleTransactionModel>> getSalesForDay(DateTime day);

  Future<List<SaleTransactionModel>> getPendingSales();

  Future<void> markSaleSynced(String saleId);

  Future<int> getPendingSalesCount();
}

class SalesLocalDataSourceImpl implements SalesLocalDataSource {
  SalesLocalDataSourceImpl({required SharedPreferences sharedPreferences})
    : _sharedPreferences = sharedPreferences;

  static const _salesKey = 'daily_sales_transactions_v1';

  final SharedPreferences _sharedPreferences;

  @override
  Future<int> getPendingSalesCount() async {
    final sales = await _getAllSales();
    return sales.where((sale) => !sale.synced).length;
  }

  @override
  Future<List<SaleTransactionModel>> getPendingSales() async {
    final sales = await _getAllSales();
    return sales.where((sale) => !sale.synced).toList();
  }

  @override
  Future<List<SaleTransactionModel>> getSalesForDay(DateTime day) async {
    final sales = await _getAllSales();
    return sales
        .where(
          (sale) =>
              sale.createdAt.year == day.year &&
              sale.createdAt.month == day.month &&
              sale.createdAt.day == day.day,
        )
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<void> markSaleSynced(String saleId) async {
    final sales = await _getAllSales();

    final updated = sales
        .map((sale) => sale.id == saleId ? sale.copyWith(synced: true) : sale)
        .toList();

    await _persist(updated);
  }

  @override
  Future<void> saveSale(SaleTransactionModel sale) async {
    final sales = await _getAllSales();
    final updated = [sale, ...sales];
    await _persist(updated);
  }

  Future<List<SaleTransactionModel>> _getAllSales() async {
    final raw = _sharedPreferences.getString(_salesKey);
    if (raw == null || raw.isEmpty) {
      return const [];
    }

    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map(
          (item) => SaleTransactionModel.fromJson(item as Map<String, dynamic>),
        )
        .toList();
  }

  Future<void> _persist(List<SaleTransactionModel> sales) async {
    final encoded = jsonEncode(sales.map((sale) => sale.toJson()).toList());
    final saved = await _sharedPreferences.setString(_salesKey, encoded);
    if (!saved) {
      throw const CacheException('Unable to save sales cache');
    }
  }
}
