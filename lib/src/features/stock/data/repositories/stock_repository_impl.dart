import 'package:shared_core/shared_core.dart';

import '../../domain/entities/stock_item.dart';
import '../../domain/repositories/stock_repository.dart';
import '../datasources/stock_local_data_source.dart';
import '../datasources/stock_remote_data_source.dart';

class StockRepositoryImpl implements StockRepository {
  StockRepositoryImpl({
    required StockLocalDataSource localDataSource,
    required StockRemoteDataSource remoteDataSource,
    required NetworkInfo networkInfo,
  }) : _localDataSource = localDataSource,
       _remoteDataSource = remoteDataSource,
       _networkInfo = networkInfo;

  final StockLocalDataSource _localDataSource;
  final StockRemoteDataSource _remoteDataSource;
  final NetworkInfo _networkInfo;

  @override
  Future<StockDownloadResult> downloadStocks() async {
    final online = await _networkInfo.isConnected;

    if (online) {
      final stocks = await _remoteDataSource.downloadStocks();
      await _localDataSource.cacheStocks(stocks);

      return StockDownloadResult(
        stocks: stocks,
        downloadedFromServer: true,
        fetchedAt: DateTime.now(),
      );
    }

    final cached = await _localDataSource.getCachedStocks();
    return StockDownloadResult(
      stocks: cached,
      downloadedFromServer: false,
      fetchedAt: await _localDataSource.getLastUpdatedAt() ?? DateTime.now(),
    );
  }

  @override
  Future<List<StockItem>> getCachedStocks() async {
    return _localDataSource.getCachedStocks();
  }

  @override
  Future<void> decreaseStock(Map<String, int> soldQuantities) {
    return _localDataSource.decreaseStock(soldQuantities);
  }

  @override
  Future<DateTime?> getLastUpdatedAt() {
    return _localDataSource.getLastUpdatedAt();
  }
}
