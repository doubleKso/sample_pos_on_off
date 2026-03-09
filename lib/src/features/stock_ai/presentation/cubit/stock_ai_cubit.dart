import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/stock_ai_insight.dart';
import '../../domain/entities/stock_ai_request.dart';
import '../../domain/usecases/analyze_stock_from_qr.dart';

enum StockAiStatus { initial, analyzing, success, failure }

class StockAiState extends Equatable {
  const StockAiState({
    required this.status,
    required this.scannedCode,
    required this.matchedStockLabel,
    required this.insight,
    required this.errorMessage,
  });

  const StockAiState.initial()
    : status = StockAiStatus.initial,
      scannedCode = null,
      matchedStockLabel = null,
      insight = null,
      errorMessage = null;

  final StockAiStatus status;
  final String? scannedCode;
  final String? matchedStockLabel;
  final StockAiInsight? insight;
  final String? errorMessage;

  StockAiState copyWith({
    StockAiStatus? status,
    String? scannedCode,
    String? matchedStockLabel,
    StockAiInsight? insight,
    String? errorMessage,
    bool clearInsight = false,
    bool clearError = false,
  }) {
    return StockAiState(
      status: status ?? this.status,
      scannedCode: scannedCode ?? this.scannedCode,
      matchedStockLabel: matchedStockLabel ?? this.matchedStockLabel,
      insight: clearInsight ? null : insight ?? this.insight,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    status,
    scannedCode,
    matchedStockLabel,
    insight,
    errorMessage,
  ];
}

class StockAiCubit extends Cubit<StockAiState> {
  StockAiCubit(this._analyzeStockFromQr) : super(const StockAiState.initial());

  final AnalyzeStockFromQrUseCase _analyzeStockFromQr;

  Future<void> analyze({
    required StockAiRequest request,
    required String matchedStockLabel,
  }) async {
    emit(
      state.copyWith(
        status: StockAiStatus.analyzing,
        scannedCode: request.scannedCode,
        matchedStockLabel: matchedStockLabel,
        clearInsight: true,
        clearError: true,
      ),
    );

    try {
      final insight = await _analyzeStockFromQr(request);
      emit(
        state.copyWith(
          status: StockAiStatus.success,
          insight: insight,
          clearError: true,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: StockAiStatus.failure,
          errorMessage:
              'Failed to analyze with Gemini backend. Check API URL and backend server.',
          clearInsight: true,
        ),
      );
    }
  }

  void clear() {
    emit(const StockAiState.initial());
  }
}
