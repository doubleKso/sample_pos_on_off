import 'package:equatable/equatable.dart';

enum StockRiskLevel { low, medium, high }

StockRiskLevel stockRiskLevelFromString(String value) {
  switch (value.toLowerCase().trim()) {
    case 'high':
      return StockRiskLevel.high;
    case 'medium':
      return StockRiskLevel.medium;
    case 'low':
    default:
      return StockRiskLevel.low;
  }
}

class StockAiInsight extends Equatable {
  const StockAiInsight({
    required this.summary,
    required this.riskLevel,
    required this.recommendedAction,
    required this.suggestedReorderQty,
    required this.confidence,
    required this.signals,
    required this.model,
  });

  final String summary;
  final StockRiskLevel riskLevel;
  final String recommendedAction;
  final int suggestedReorderQty;
  final double confidence;
  final List<String> signals;
  final String model;

  @override
  List<Object?> get props => [
    summary,
    riskLevel,
    recommendedAction,
    suggestedReorderQty,
    confidence,
    signals,
    model,
  ];
}
