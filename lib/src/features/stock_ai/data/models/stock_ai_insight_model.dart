import '../../domain/entities/stock_ai_insight.dart';

class StockAiInsightModel extends StockAiInsight {
  const StockAiInsightModel({
    required super.summary,
    required super.riskLevel,
    required super.recommendedAction,
    required super.suggestedReorderQty,
    required super.confidence,
    required super.signals,
    required super.model,
  });

  factory StockAiInsightModel.fromJson(Map<String, dynamic> json) {
    return StockAiInsightModel(
      summary: json['summary']?.toString() ?? 'No summary provided.',
      riskLevel: stockRiskLevelFromString(json['riskLevel']?.toString() ?? ''),
      recommendedAction:
          json['recommendedAction']?.toString() ??
          'Review stock levels and trend data.',
      suggestedReorderQty: _toInt(json['suggestedReorderQty']),
      confidence: _toDouble(json['confidence']).clamp(0, 1),
      signals: _toStringList(json['signals']),
      model: json['model']?.toString() ?? 'gemini',
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) {
      return value;
    }

    if (value is num) {
      return value.round();
    }

    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static double _toDouble(dynamic value) {
    if (value is double) {
      return value;
    }

    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(value?.toString() ?? '') ?? 0.0;
  }

  static List<String> _toStringList(dynamic value) {
    if (value is List) {
      return value.map((item) => item.toString()).toList();
    }

    return const [];
  }
}
