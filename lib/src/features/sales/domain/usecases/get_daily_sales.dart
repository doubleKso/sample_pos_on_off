import 'package:shared_core/shared_core.dart';

import '../entities/sale_transaction.dart';
import '../repositories/sales_repository.dart';

class GetDailySalesParams {
  const GetDailySalesParams(this.day);

  final DateTime day;
}

class GetDailySalesUseCase
    implements UseCase<List<SaleTransaction>, GetDailySalesParams> {
  GetDailySalesUseCase(this._repository);

  final SalesRepository _repository;

  @override
  Future<List<SaleTransaction>> call(GetDailySalesParams params) {
    return _repository.getSalesForDay(params.day);
  }
}
