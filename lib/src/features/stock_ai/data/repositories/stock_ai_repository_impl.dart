import '../../domain/entities/stock_ai_insight.dart';
import '../../domain/entities/stock_ai_request.dart';
import '../../domain/repositories/stock_ai_repository.dart';
import '../datasources/stock_ai_remote_data_source.dart';

class StockAiRepositoryImpl implements StockAiRepository {
  StockAiRepositoryImpl({required StockAiRemoteDataSource remoteDataSource})
    : _remoteDataSource = remoteDataSource;

  final StockAiRemoteDataSource _remoteDataSource;

  @override
  Future<StockAiInsight> analyzeFromQr(StockAiRequest request) {
    return _remoteDataSource.analyzeFromQr(request);
  }
}
