import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/presentation/connectivity_cubit.dart';
import '../../../auth/presentation/widgets/profile_tab.dart';
import '../../../sales/presentation/bloc/cart_cubit.dart';
import '../../../sales/presentation/bloc/sales_bloc.dart';
import '../../../stock/presentation/bloc/stocks_bloc.dart';
import '../../../stock_ai/presentation/widgets/stock_ai_tab.dart';
import '../widgets/sales_tab.dart';
import '../widgets/stock_tab.dart';
import '../widgets/summary_strip.dart';

class PosHomePage extends StatefulWidget {
  const PosHomePage({super.key});

  @override
  State<PosHomePage> createState() => _PosHomePageState();
}

class _PosHomePageState extends State<PosHomePage> {
  int _selectedIndex = 0;

  static const List<String> _titles = [
    'Bloom POS',
    'Daily Sales',
    'Scan + AI',
    'Profile',
  ];

  @override
  Widget build(BuildContext context) {
    final showSummary = _selectedIndex != 3;

    return MultiBlocListener(
      listeners: [
        BlocListener<SalesBloc, SalesState>(
          listenWhen: (previous, current) =>
              previous.message != current.message && current.message != null,
          listener: (context, state) {
            final text = state.message;
            if (text == null || text.isEmpty) {
              return;
            }

            ScaffoldMessenger.of(context)
              ..clearSnackBars()
              ..showSnackBar(SnackBar(content: Text(text)));
          },
        ),
        BlocListener<SalesBloc, SalesState>(
          listenWhen: (previous, current) =>
              previous.submissionTick != current.submissionTick,
          listener: (context, state) {
            context.read<CartCubit>().clear();
            context.read<StocksBloc>().add(const StocksReloadRequested());
          },
        ),
        BlocListener<ConnectivityCubit, ConnectivityState>(
          listenWhen: (previous, current) =>
              previous.isOnline != current.isOnline,
          listener: (context, state) {
            if (state.isOnline) {
              context.read<SalesBloc>().add(const PendingSalesSyncRequested());
            }
          },
        ),
      ],
      child: Scaffold(
        appBar: AppBar(
          title: Text(_titles[_selectedIndex]),
          actions: _buildActions(context),
        ),
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFFFFFAF2), Color(0xFFF8F2FF), Color(0xFFEFFFFB)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
              child: Column(
                children: [
                  if (showSummary) const SummaryStrip(),
                  if (showSummary) const SizedBox(height: 12),
                  Expanded(
                    child: IndexedStack(
                      index: _selectedIndex,
                      children: const [
                        StockTab(),
                        SalesTab(),
                        StockAiTab(),
                        ProfileTab(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) {
            setState(() => _selectedIndex = index);
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.inventory_2_rounded),
              label: 'Stocks',
            ),
            NavigationDestination(
              icon: Icon(Icons.receipt_long_rounded),
              label: 'Daily Sales',
            ),
            NavigationDestination(
              icon: Icon(Icons.qr_code_scanner_rounded),
              label: 'Scan + AI',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildActions(BuildContext context) {
    return [
      BlocBuilder<ConnectivityCubit, ConnectivityState>(
        builder: (context, state) {
          return Container(
            margin: const EdgeInsets.only(right: 8),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: state.isOnline
                  ? const Color(0xFFDDFEF8)
                  : const Color(0xFFFFE1D8),
              borderRadius: BorderRadius.circular(100),
            ),
            child: Row(
              children: [
                Icon(
                  state.isOnline ? Icons.wifi_rounded : Icons.wifi_off_rounded,
                  size: 16,
                  color: state.isOnline
                      ? const Color(0xFF0A7F71)
                      : const Color(0xFFB0413E),
                ),
                const SizedBox(width: 4),
                Text(
                  state.isOnline ? 'Online' : 'Offline',
                  style: TextStyle(
                    color: state.isOnline
                        ? const Color(0xFF0A7F71)
                        : const Color(0xFFB0413E),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          );
        },
      ),
      if (_selectedIndex != 3)
        IconButton(
          onPressed: () =>
              context.read<SalesBloc>().add(const PendingSalesSyncRequested()),
          tooltip: 'Sync pending sales',
          icon: const Icon(Icons.cloud_upload_rounded),
        ),
      IconButton(
        onPressed: () => context.read<ConnectivityCubit>().refreshNow(),
        tooltip: 'Refresh connection',
        icon: const Icon(Icons.sync_rounded),
      ),
      const SizedBox(width: 8),
    ];
  }
}
