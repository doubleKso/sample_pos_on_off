class StockAiApiConfig {
  const StockAiApiConfig._();

  static const String baseUrl = String.fromEnvironment(
    'STOCK_AI_API_BASE_URL',
    defaultValue: 'http://localhost:8080',
  );

  static const String analyzePath = '/analyze-stock';
}
