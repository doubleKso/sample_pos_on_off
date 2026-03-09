import 'package:shared_core/shared_core.dart';

import '../repositories/sales_repository.dart';

class SyncPendingSalesUseCase implements UseCase<int, NoParams> {
  SyncPendingSalesUseCase(this._repository);

  final SalesRepository _repository;

  @override
  Future<int> call(NoParams params) {
    return _repository.syncPendingSales();
  }
}
