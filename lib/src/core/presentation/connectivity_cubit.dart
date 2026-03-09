import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_core/shared_core.dart';

class ConnectivityState extends Equatable {
  const ConnectivityState({required this.isOnline, required this.initialized});

  final bool isOnline;
  final bool initialized;

  ConnectivityState copyWith({bool? isOnline, bool? initialized}) {
    return ConnectivityState(
      isOnline: isOnline ?? this.isOnline,
      initialized: initialized ?? this.initialized,
    );
  }

  @override
  List<Object?> get props => [isOnline, initialized];
}

class ConnectivityCubit extends Cubit<ConnectivityState> {
  ConnectivityCubit(this._networkInfo)
    : super(const ConnectivityState(isOnline: false, initialized: false));

  final NetworkInfo _networkInfo;
  StreamSubscription<bool>? _subscription;

  Future<void> initialize() async {
    final connected = await _networkInfo.isConnected;
    emit(state.copyWith(isOnline: connected, initialized: true));

    _subscription ??= _networkInfo.onStatusChange.listen((online) {
      emit(state.copyWith(isOnline: online, initialized: true));
    });
  }

  Future<void> refreshNow() async {
    final connected = await _networkInfo.isConnected;
    emit(state.copyWith(isOnline: connected, initialized: true));
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    return super.close();
  }
}
