import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import 'package:shared_core/shared_core.dart';

import '../core/config/stock_ai_api_config.dart';
import '../core/presentation/connectivity_cubit.dart';
import '../features/auth/presentation/cubit/auth_cubit.dart';
import '../features/sales/data/datasources/sales_local_data_source.dart';
import '../features/sales/data/datasources/sales_remote_data_source.dart';
import '../features/sales/data/repositories/sales_repository_impl.dart';
import '../features/sales/domain/repositories/sales_repository.dart';
import '../features/sales/domain/usecases/get_daily_sales.dart';
import '../features/sales/domain/usecases/get_pending_sales_count.dart';
import '../features/sales/domain/usecases/record_sale.dart';
import '../features/sales/domain/usecases/sync_pending_sales.dart';
import '../features/sales/presentation/bloc/sales_bloc.dart';
import '../features/stock/data/datasources/stock_local_data_source.dart';
import '../features/stock/data/datasources/stock_remote_data_source.dart';
import '../features/stock/data/repositories/stock_repository_impl.dart';
import '../features/stock/domain/repositories/stock_repository.dart';
import '../features/stock/domain/usecases/download_stocks.dart';
import '../features/stock/domain/usecases/get_cached_stocks.dart';
import '../features/stock/presentation/bloc/stocks_bloc.dart';
import '../features/stock_ai/data/datasources/stock_ai_remote_data_source.dart';
import '../features/stock_ai/data/repositories/stock_ai_repository_impl.dart';
import '../features/stock_ai/domain/repositories/stock_ai_repository.dart';
import '../features/stock_ai/domain/usecases/analyze_stock_from_qr.dart';
import '../features/stock_ai/presentation/cubit/stock_ai_cubit.dart';

final sl = GetIt.instance;

Future<void> configureDependencies() async {
  if (sl.isRegistered<SharedPreferences>()) {
    return;
  }

  final sharedPreferences = await SharedPreferences.getInstance();

  sl.registerLazySingleton(() => sharedPreferences);
  sl.registerLazySingleton(() => Connectivity());
  sl.registerLazySingleton(() => const Uuid());
  sl.registerLazySingleton<http.Client>(http.Client.new);

  sl.registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl(sl()));

  sl.registerLazySingleton<StockLocalDataSource>(
    () => StockLocalDataSourceImpl(sharedPreferences: sl()),
  );
  sl.registerLazySingleton<StockRemoteDataSource>(
    StockRemoteDataSourceImpl.new,
  );

  sl.registerLazySingleton<SalesLocalDataSource>(
    () => SalesLocalDataSourceImpl(sharedPreferences: sl()),
  );
  sl.registerLazySingleton<SalesRemoteDataSource>(
    SalesRemoteDataSourceImpl.new,
  );
  sl.registerLazySingleton<StockAiRemoteDataSource>(
    () => StockAiRemoteDataSourceImpl(
      client: sl(),
      baseUrl: StockAiApiConfig.baseUrl,
    ),
  );

  sl.registerLazySingleton<StockRepository>(
    () => StockRepositoryImpl(
      localDataSource: sl(),
      remoteDataSource: sl(),
      networkInfo: sl(),
    ),
  );

  sl.registerLazySingleton<SalesRepository>(
    () => SalesRepositoryImpl(
      localDataSource: sl(),
      remoteDataSource: sl(),
      stockLocalDataSource: sl(),
      networkInfo: sl(),
      uuid: sl(),
    ),
  );
  sl.registerLazySingleton<StockAiRepository>(
    () => StockAiRepositoryImpl(remoteDataSource: sl()),
  );

  sl.registerLazySingleton(() => GetCachedStocksUseCase(sl()));
  sl.registerLazySingleton(() => DownloadStocksUseCase(sl()));
  sl.registerLazySingleton(() => AnalyzeStockFromQrUseCase(sl()));

  sl.registerLazySingleton(() => GetDailySalesUseCase(sl()));
  sl.registerLazySingleton(() => RecordSaleUseCase(sl()));
  sl.registerLazySingleton(() => SyncPendingSalesUseCase(sl()));
  sl.registerLazySingleton(() => GetPendingSalesCountUseCase(sl()));

  sl.registerFactory(
    () => StocksBloc(getCachedStocks: sl(), downloadStocks: sl()),
  );

  sl.registerFactory(
    () => SalesBloc(
      getDailySales: sl(),
      recordSale: sl(),
      syncPendingSales: sl(),
      getPendingSalesCount: sl(),
    ),
  );
  sl.registerFactory(() => StockAiCubit(sl()));
  sl.registerFactory(() => AuthCubit(sharedPreferences: sl()));

  sl.registerFactory(() => ConnectivityCubit(sl()));
}
