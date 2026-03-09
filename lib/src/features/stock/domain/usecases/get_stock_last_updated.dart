import 'package:shared_core/shared_core.dart';

import '../repositories/stock_repository.dart';

class GetStockLastUpdatedUseCase implements UseCase<DateTime?, NoParams> {
  GetStockLastUpdatedUseCase(this._repository);

  final StockRepository _repository;

  @override
  Future<DateTime?> call(NoParams params) {
    return _repository.getLastUpdatedAt();
  }
}
