import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../stock/domain/entities/stock_item.dart';
import '../../../stock/presentation/bloc/stocks_bloc.dart';

class StockTab extends StatelessWidget {
  const StockTab({super.key});

  @override
  Widget build(BuildContext context) {
    final money = NumberFormat.currency(symbol: '\$');

    return BlocBuilder<StocksBloc, StocksState>(
      builder: (context, state) {
        return Column(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Stock Download Center',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            state.lastUpdatedAt == null
                                ? 'No local stock cache yet.'
                                : 'Last update: ${DateFormat('MMM d, HH:mm').format(state.lastUpdatedAt!)}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    FilledButton.icon(
                      onPressed: state.status == StocksStatus.loading
                          ? null
                          : () {
                              context.read<StocksBloc>().add(
                                const StocksDownloadRequested(),
                              );
                            },
                      icon: const Icon(Icons.download_rounded),
                      label: const Text('Download'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Builder(
                builder: (context) {
                  if (state.status == StocksStatus.loading &&
                      state.stocks.isEmpty) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (state.stocks.isEmpty) {
                    return const Center(
                      child: Text('Download stock to start selling.'),
                    );
                  }

                  return ListView.separated(
                    itemBuilder: (_, index) {
                      final stock = state.stocks[index];
                      return _StockCard(stock: stock, money: money);
                    },
                    separatorBuilder: (_, index) => const SizedBox(height: 10),
                    itemCount: state.stocks.length,
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _StockCard extends StatelessWidget {
  const _StockCard({required this.stock, required this.money});

  final StockItem stock;
  final NumberFormat money;

  @override
  Widget build(BuildContext context) {
    final lowStock = stock.quantity <= 8;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: const Color(0xFFFFEEF2),
              child: Icon(
                lowStock
                    ? Icons.error_outline_rounded
                    : Icons.inventory_2_rounded,
                color: const Color(0xFFFF6B88),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    stock.name,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text('${stock.sku}  ${money.format(stock.unitPrice)}'),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: lowStock
                    ? const Color(0xFFFFE1D8)
                    : const Color(0xFFDDFEF8),
                borderRadius: BorderRadius.circular(100),
              ),
              child: Text(
                '${stock.quantity} pcs',
                style: TextStyle(
                  color: lowStock
                      ? const Color(0xFFB0413E)
                      : const Color(0xFF056E5F),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
