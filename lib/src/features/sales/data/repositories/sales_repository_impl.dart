import 'package:uuid/uuid.dart';
import 'package:shared_core/shared_core.dart';

import '../../../stock/data/datasources/stock_local_data_source.dart';
import '../../domain/entities/sale_item.dart';
import '../../domain/entities/sale_transaction.dart';
import '../../domain/repositories/sales_repository.dart';
import '../datasources/sales_local_data_source.dart';
import '../datasources/sales_remote_data_source.dart';
import '../models/sale_item_model.dart';
import '../models/sale_transaction_model.dart';

class SalesRepositoryImpl implements SalesRepository {
  SalesRepositoryImpl({
    required SalesLocalDataSource localDataSource,
    required SalesRemoteDataSource remoteDataSource,
    required StockLocalDataSource stockLocalDataSource,
    required NetworkInfo networkInfo,
    required Uuid uuid,
  }) : _localDataSource = localDataSource,
       _remoteDataSource = remoteDataSource,
       _stockLocalDataSource = stockLocalDataSource,
       _networkInfo = networkInfo,
       _uuid = uuid;

  final SalesLocalDataSource _localDataSource;
  final SalesRemoteDataSource _remoteDataSource;
  final StockLocalDataSource _stockLocalDataSource;
  final NetworkInfo _networkInfo;
  final Uuid _uuid;

  @override
  Future<int> getPendingSalesCount() {
    return _localDataSource.getPendingSalesCount();
  }

  @override
  Future<List<SaleTransaction>> getSalesForDay(DateTime day) {
    return _localDataSource.getSalesForDay(day);
  }

  @override
  Future<SaleRecordResult> recordSale(List<SaleItem> items) async {
    final total = items.fold<double>(0, (sum, item) => sum + item.subtotal);

    final stockChanges = {
      for (final item in items) item.stockId: item.quantity,
    };

    await _stockLocalDataSource.decreaseStock(stockChanges);

    final draftSale = SaleTransactionModel(
      id: _uuid.v4(),
      createdAt: DateTime.now(),
      items: items.map(SaleItemModel.fromEntity).toList(),
      totalAmount: total,
      synced: false,
    );

    final online = await _networkInfo.isConnected;

    if (online) {
      final syncedSale = draftSale.copyWith(synced: true);
      try {
        await _remoteDataSource.uploadSale(syncedSale);
        await _localDataSource.saveSale(syncedSale);
        return SaleRecordResult(
          transaction: syncedSale,
          uploaded: true,
          onlineWhenSaved: true,
        );
      } catch (_) {
        await _localDataSource.saveSale(draftSale);
        return SaleRecordResult(
          transaction: draftSale,
          uploaded: false,
          onlineWhenSaved: true,
        );
      }
    }

    await _localDataSource.saveSale(draftSale);
    return SaleRecordResult(
      transaction: draftSale,
      uploaded: false,
      onlineWhenSaved: false,
    );
  }

  @override
  Future<int> syncPendingSales() async {
    final online = await _networkInfo.isConnected;
    if (!online) {
      return 0;
    }

    final pending = await _localDataSource.getPendingSales();
    var syncedCount = 0;

    for (final sale in pending) {
      try {
        await _remoteDataSource.uploadSale(sale.copyWith(synced: true));
        await _localDataSource.markSaleSynced(sale.id);
        syncedCount++;
      } catch (_) {
        // Keep remaining failed transactions in local queue for next sync.
      }
    }

    return syncedCount;
  }
}
