import '../entities/stock_ai_insight.dart';
import '../entities/stock_ai_request.dart';

abstract class StockAiRepository {
  Future<StockAiInsight> analyzeFromQr(StockAiRequest request);
}
