import 'package:shared_core/shared_core.dart';

import '../entities/stock_item.dart';
import '../repositories/stock_repository.dart';

class GetCachedStocksUseCase implements UseCase<List<StockItem>, NoParams> {
  GetCachedStocksUseCase(this._repository);

  final StockRepository _repository;

  @override
  Future<List<StockItem>> call(NoParams params) {
    return _repository.getCachedStocks();
  }
}
