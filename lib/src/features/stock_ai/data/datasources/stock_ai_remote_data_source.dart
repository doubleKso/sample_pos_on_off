import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_core/shared_core.dart';

import '../../../../core/config/stock_ai_api_config.dart';
import '../../domain/entities/stock_ai_request.dart';
import '../models/stock_ai_insight_model.dart';

abstract class StockAiRemoteDataSource {
  Future<StockAiInsightModel> analyzeFromQr(StockAiRequest request);
}

class StockAiRemoteDataSourceImpl implements StockAiRemoteDataSource {
  StockAiRemoteDataSourceImpl({
    required http.Client client,
    required String baseUrl,
  }) : _client = client,
       _baseUrl = baseUrl;

  final http.Client _client;
  final String _baseUrl;

  @override
  Future<StockAiInsightModel> analyzeFromQr(StockAiRequest request) async {
    final uri = Uri.parse(_baseUrl).resolve(StockAiApiConfig.analyzePath);

    final response = await _client
        .post(
          uri,
          headers: const {'Content-Type': 'application/json'},
          body: jsonEncode(request.toJson()),
        )
        .timeout(const Duration(seconds: 20));

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ServerException(
        'Gemini backend returned HTTP ${response.statusCode}.',
      );
    }

    final data = jsonDecode(response.body);
    if (data is! Map<String, dynamic>) {
      throw const ServerException('Gemini backend response is invalid JSON.');
    }

    return StockAiInsightModel.fromJson(data);
  }
}
