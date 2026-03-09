import '../entities/stock_item.dart';

class StockDownloadResult {
  const StockDownloadResult({
    required this.stocks,
    required this.downloadedFromServer,
    required this.fetchedAt,
  });

  final List<StockItem> stocks;
  final bool downloadedFromServer;
  final DateTime fetchedAt;
}

abstract class StockRepository {
  Future<List<StockItem>> getCachedStocks();

  Future<StockDownloadResult> downloadStocks();

  Future<void> decreaseStock(Map<String, int> soldQuantities);

  Future<DateTime?> getLastUpdatedAt();
}
