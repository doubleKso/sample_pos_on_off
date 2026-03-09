import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../sales/presentation/bloc/sales_bloc.dart';
import '../../../stock/presentation/bloc/stocks_bloc.dart';

class SummaryStrip extends StatelessWidget {
  const SummaryStrip({super.key});

  @override
  Widget build(BuildContext context) {
    final stocks = context.select((StocksBloc bloc) => bloc.state.stocks);
    final salesState = context.watch<SalesBloc>().state;

    final totalUnits = stocks.fold<int>(0, (sum, item) => sum + item.quantity);
    final money = NumberFormat.currency(symbol: '\$');

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        _SummaryCard(
          title: 'Items',
          value: '${stocks.length}',
          subtitle: '$totalUnits in stock',
          color: const Color(0xFFFFD9E2),
        ),
        _SummaryCard(
          title: 'Today',
          value: money.format(salesState.todayRevenue),
          subtitle: '${salesState.dailySales.length} transactions',
          color: const Color(0xFFD8FFF8),
        ),
        _SummaryCard(
          title: 'Pending',
          value: '${salesState.pendingSalesCount}',
          subtitle: 'waiting upload',
          color: const Color(0xFFFFF2CB),
        ),
      ],
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.color,
  });

  final String title;
  final String value;
  final String subtitle;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final width = (MediaQuery.of(context).size.width - 40) / 2;

    return Container(
      width: width < 170 ? double.infinity : width,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 6),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w800,
              color: const Color(0xFF2B2A4C),
            ),
          ),
          const SizedBox(height: 2),
          Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
