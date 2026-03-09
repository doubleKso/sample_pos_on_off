import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_core/shared_core.dart';

import '../../domain/entities/sale_item.dart';
import '../../domain/entities/sale_transaction.dart';
import '../../domain/usecases/get_daily_sales.dart';
import '../../domain/usecases/get_pending_sales_count.dart';
import '../../domain/usecases/record_sale.dart';
import '../../domain/usecases/sync_pending_sales.dart';

enum SalesStatus { initial, loading, ready, submitting, syncing, failure }

class SalesState extends Equatable {
  const SalesState({
    required this.status,
    required this.dailySales,
    required this.pendingSalesCount,
    required this.todayRevenue,
    required this.message,
    required this.submissionTick,
  });

  const SalesState.initial()
    : status = SalesStatus.initial,
      dailySales = const [],
      pendingSalesCount = 0,
      todayRevenue = 0,
      message = null,
      submissionTick = 0;

  final SalesStatus status;
  final List<SaleTransaction> dailySales;
  final int pendingSalesCount;
  final double todayRevenue;
  final String? message;
  final int submissionTick;

  SalesState copyWith({
    SalesStatus? status,
    List<SaleTransaction>? dailySales,
    int? pendingSalesCount,
    double? todayRevenue,
    String? message,
    bool clearMessage = false,
    int? submissionTick,
  }) {
    return SalesState(
      status: status ?? this.status,
      dailySales: dailySales ?? this.dailySales,
      pendingSalesCount: pendingSalesCount ?? this.pendingSalesCount,
      todayRevenue: todayRevenue ?? this.todayRevenue,
      message: clearMessage ? null : message ?? this.message,
      submissionTick: submissionTick ?? this.submissionTick,
    );
  }

  @override
  List<Object?> get props => [
    status,
    dailySales,
    pendingSalesCount,
    todayRevenue,
    message,
    submissionTick,
  ];
}

sealed class SalesEvent extends Equatable {
  const SalesEvent();

  @override
  List<Object?> get props => [];
}

class SalesStarted extends SalesEvent {
  const SalesStarted();
}

class SalesReloadRequested extends SalesEvent {
  const SalesReloadRequested();
}

class SaleSubmitted extends SalesEvent {
  const SaleSubmitted(this.items);

  final List<SaleItem> items;

  @override
  List<Object?> get props => [items];
}

class PendingSalesSyncRequested extends SalesEvent {
  const PendingSalesSyncRequested();
}

class SalesBloc extends Bloc<SalesEvent, SalesState> {
  SalesBloc({
    required GetDailySalesUseCase getDailySales,
    required RecordSaleUseCase recordSale,
    required SyncPendingSalesUseCase syncPendingSales,
    required GetPendingSalesCountUseCase getPendingSalesCount,
  }) : _getDailySales = getDailySales,
       _recordSale = recordSale,
       _syncPendingSales = syncPendingSales,
       _getPendingSalesCount = getPendingSalesCount,
       super(const SalesState.initial()) {
    on<SalesStarted>(_onStarted);
    on<SalesReloadRequested>(_onReloadRequested);
    on<SaleSubmitted>(_onSaleSubmitted);
    on<PendingSalesSyncRequested>(_onSyncRequested);
  }

  final GetDailySalesUseCase _getDailySales;
  final RecordSaleUseCase _recordSale;
  final SyncPendingSalesUseCase _syncPendingSales;
  final GetPendingSalesCountUseCase _getPendingSalesCount;

  Future<void> _onStarted(SalesStarted event, Emitter<SalesState> emit) async {
    emit(state.copyWith(status: SalesStatus.loading, clearMessage: true));
    await _loadDailySales(emit);
  }

  Future<void> _onReloadRequested(
    SalesReloadRequested event,
    Emitter<SalesState> emit,
  ) async {
    await _loadDailySales(emit);
  }

  Future<void> _onSaleSubmitted(
    SaleSubmitted event,
    Emitter<SalesState> emit,
  ) async {
    if (event.items.isEmpty) {
      return;
    }

    emit(state.copyWith(status: SalesStatus.submitting, clearMessage: true));

    try {
      final result = await _recordSale(RecordSaleParams(event.items));
      await _loadDailySales(emit);

      emit(
        state.copyWith(
          status: SalesStatus.ready,
          submissionTick: state.submissionTick + 1,
          message: result.uploaded
              ? 'Sale uploaded to server successfully.'
              : 'Sale saved locally. Will upload when online.',
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: SalesStatus.failure,
          message: 'Failed to record this sale transaction.',
        ),
      );
    }
  }

  Future<void> _onSyncRequested(
    PendingSalesSyncRequested event,
    Emitter<SalesState> emit,
  ) async {
    emit(state.copyWith(status: SalesStatus.syncing, clearMessage: true));

    try {
      final syncedCount = await _syncPendingSales(const NoParams());
      await _loadDailySales(emit);

      emit(
        state.copyWith(
          status: SalesStatus.ready,
          message: syncedCount > 0
              ? 'Synced $syncedCount pending sale(s).'
              : 'Nothing synced. You may be offline or fully synced.',
        ),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: SalesStatus.failure,
          message: 'Failed to sync pending sales.',
        ),
      );
    }
  }

  Future<void> _loadDailySales(Emitter<SalesState> emit) async {
    final now = DateTime.now();
    final dailySales = await _getDailySales(GetDailySalesParams(now));
    final pending = await _getPendingSalesCount(const NoParams());
    final revenue = dailySales.fold<double>(
      0,
      (sum, sale) => sum + sale.totalAmount,
    );

    emit(
      state.copyWith(
        status: SalesStatus.ready,
        dailySales: dailySales,
        pendingSalesCount: pending,
        todayRevenue: revenue,
      ),
    );
  }
}
