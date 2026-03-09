import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import 'core/presentation/connectivity_cubit.dart';
import 'di/injection_container.dart';
import 'features/auth/presentation/cubit/auth_cubit.dart';
import 'features/pos/presentation/pages/pos_home_page.dart';
import 'features/sales/presentation/bloc/cart_cubit.dart';
import 'features/sales/presentation/bloc/sales_bloc.dart';
import 'features/stock/presentation/bloc/stocks_bloc.dart';
import 'features/stock_ai/presentation/cubit/stock_ai_cubit.dart';

class PosApp extends StatelessWidget {
  const PosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<ConnectivityCubit>()..initialize()),
        BlocProvider(
          create: (_) => sl<StocksBloc>()..add(const StocksStarted()),
        ),
        BlocProvider(create: (_) => sl<SalesBloc>()..add(const SalesStarted())),
        BlocProvider(create: (_) => sl<StockAiCubit>()),
        BlocProvider(create: (_) => sl<AuthCubit>()..restoreSession()),
        BlocProvider(create: (_) => CartCubit()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Bloom POS',
        theme: _buildTheme(),
        home: const PosHomePage(),
      ),
    );
  }

  ThemeData _buildTheme() {
    final colorScheme =
        ColorScheme.fromSeed(
          seedColor: const Color(0xFFFF6B88),
          brightness: Brightness.light,
        ).copyWith(
          primary: const Color(0xFFFF6B88),
          secondary: const Color(0xFF4ED8C7),
          surface: const Color(0xFFFFF9F5),
        );

    final textTheme = GoogleFonts.nunitoTextTheme().copyWith(
      headlineSmall: GoogleFonts.fredoka(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: const Color(0xFF2B2A4C),
      ),
      titleMedium: GoogleFonts.fredoka(
        fontWeight: FontWeight.w600,
        color: const Color(0xFF2B2A4C),
      ),
    );

    return ThemeData(
      colorScheme: colorScheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: const Color(0xFFFFF9F5),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: const Color(0xFF2B2A4C),
        elevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.headlineSmall,
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      useMaterial3: true,
    );
  }
}
