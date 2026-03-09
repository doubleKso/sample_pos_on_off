import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_core/shared_core.dart';

import '../../domain/entities/stock_item.dart';
import '../../domain/usecases/download_stocks.dart';
import '../../domain/usecases/get_cached_stocks.dart';

enum StocksStatus { initial, loading, loaded, failure }

class StocksState extends Equatable {
  const StocksState({
    required this.status,
    required this.stocks,
    required this.message,
    required this.lastUpdatedAt,
  });

  const StocksState.initial()
    : status = StocksStatus.initial,
      stocks = const [],
      message = null,
      lastUpdatedAt = null;

  final StocksStatus status;
  final List<StockItem> stocks;
  final String? message;
  final DateTime? lastUpdatedAt;

  StocksState copyWith({
    StocksStatus? status,
    List<StockItem>? stocks,
    String? message,
    bool clearMessage = false,
    DateTime? lastUpdatedAt,
  }) {
    return StocksState(
      status: status ?? this.status,
      stocks: stocks ?? this.stocks,
      message: clearMessage ? null : message ?? this.message,
      lastUpdatedAt: lastUpdatedAt ?? this.lastUpdatedAt,
    );
  }

  @override
  List<Object?> get props => [status, stocks, message, lastUpdatedAt];
}

sealed class StocksEvent extends Equatable {
  const StocksEvent();

  @override
  List<Object?> get props => [];
}

class StocksStarted extends StocksEvent {
  const StocksStarted();
}

class StocksDownloadRequested extends StocksEvent {
  const StocksDownloadRequested();
}

class StocksReloadRequested extends StocksEvent {
  const StocksReloadRequested();
}

class StocksBloc extends Bloc<StocksEvent, StocksState> {
  StocksBloc({
    required GetCachedStocksUseCase getCachedStocks,
    required DownloadStocksUseCase downloadStocks,
  }) : _getCachedStocks = getCachedStocks,
       _downloadStocks = downloadStocks,
       super(const StocksState.initial()) {
    on<StocksStarted>(_onStarted);
    on<StocksDownloadRequested>(_onDownloadRequested);
    on<StocksReloadRequested>(_onReloadRequested);
  }

  final GetCachedStocksUseCase _getCachedStocks;
  final DownloadStocksUseCase _downloadStocks;

  Future<void> _onStarted(
    StocksStarted event,
    Emitter<StocksState> emit,
  ) async {
    if (state.stocks.isEmpty) {
      emit(state.copyWith(status: StocksStatus.loading, clearMessage: true));
    }

    await _loadCached(emit);
  }

  Future<void> _onReloadRequested(
    StocksReloadRequested event,
    Emitter<StocksState> emit,
  ) async {
    await _loadCached(emit);
  }

  Future<void> _onDownloadRequested(
    StocksDownloadRequested event,
    Emitter<StocksState> emit,
  ) async {
    emit(state.copyWith(status: StocksStatus.loading, clearMessage: true));

    try {
      final result = await _downloadStocks(const NoParams());
      emit(
        state.copyWith(
          status: StocksStatus.loaded,
          stocks: result.stocks,
          lastUpdatedAt: result.fetchedAt,
          message: result.downloadedFromServer
              ? 'Stock downloaded from server.'
              : 'Offline mode: loaded locally cached stock.',
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: StocksStatus.failure,
          message: 'Failed to download stock data.',
        ),
      );
    }
  }

  Future<void> _loadCached(Emitter<StocksState> emit) async {
    try {
      final stocks = await _getCachedStocks(const NoParams());

      emit(
        state.copyWith(
          status: StocksStatus.loaded,
          stocks: stocks,
          clearMessage: true,
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: StocksStatus.failure,
          message: 'Failed to load local stock cache.',
        ),
      );
    }
  }
}
