import 'package:shared_core/shared_core.dart';

import '../repositories/stock_repository.dart';

class DownloadStocksUseCase implements UseCase<StockDownloadResult, NoParams> {
  DownloadStocksUseCase(this._repository);

  final StockRepository _repository;

  @override
  Future<StockDownloadResult> call(NoParams params) {
    return _repository.downloadStocks();
  }
}
