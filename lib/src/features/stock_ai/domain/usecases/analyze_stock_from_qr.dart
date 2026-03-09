import 'package:shared_core/shared_core.dart';

import '../entities/stock_ai_insight.dart';
import '../entities/stock_ai_request.dart';
import '../repositories/stock_ai_repository.dart';

class AnalyzeStockFromQrUseCase
    implements UseCase<StockAiInsight, StockAiRequest> {
  AnalyzeStockFromQrUseCase(this._repository);

  final StockAiRepository _repository;

  @override
  Future<StockAiInsight> call(StockAiRequest params) {
    return _repository.analyzeFromQr(params);
  }
}
