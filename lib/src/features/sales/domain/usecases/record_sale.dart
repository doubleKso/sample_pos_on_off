import 'package:shared_core/shared_core.dart';

import '../entities/sale_item.dart';
import '../repositories/sales_repository.dart';

class RecordSaleParams {
  const RecordSaleParams(this.items);

  final List<SaleItem> items;
}

class RecordSaleUseCase implements UseCase<SaleRecordResult, RecordSaleParams> {
  RecordSaleUseCase(this._repository);

  final SalesRepository _repository;

  @override
  Future<SaleRecordResult> call(RecordSaleParams params) {
    return _repository.recordSale(params.items);
  }
}
