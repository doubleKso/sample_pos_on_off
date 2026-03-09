import '../entities/sale_item.dart';
import '../entities/sale_transaction.dart';

class SaleRecordResult {
  const SaleRecordResult({
    required this.transaction,
    required this.uploaded,
    required this.onlineWhenSaved,
  });

  final SaleTransaction transaction;
  final bool uploaded;
  final bool onlineWhenSaved;
}

abstract class SalesRepository {
  Future<List<SaleTransaction>> getSalesForDay(DateTime day);

  Future<SaleRecordResult> recordSale(List<SaleItem> items);

  Future<int> syncPendingSales();

  Future<int> getPendingSalesCount();
}
