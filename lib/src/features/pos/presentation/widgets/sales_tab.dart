import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../sales/domain/entities/sale_item.dart';
import '../../../sales/domain/entities/sale_transaction.dart';
import '../../../sales/presentation/bloc/cart_cubit.dart';
import '../../../sales/presentation/bloc/sales_bloc.dart';
import '../../../stock/domain/entities/stock_item.dart';
import '../../../stock/presentation/bloc/stocks_bloc.dart';

class SalesTab extends StatefulWidget {
  const SalesTab({super.key});

  @override
  State<SalesTab> createState() => _SalesTabState();
}

class _SalesTabState extends State<SalesTab> {
  String? _selectedStockId;
  int _quantity = 1;

  @override
  Widget build(BuildContext context) {
    final stockState = context.watch<StocksBloc>().state;
    final stocks = stockState.stocks;

    if (stocks.isNotEmpty && !_containsStock(stocks, _selectedStockId)) {
      _selectedStockId = stocks.first.id;
    }

    return Column(
      children: [
        _ComposerCard(
          stocks: stocks,
          selectedStockId: _selectedStockId,
          quantity: _quantity,
          onStockChanged: (value) => setState(() => _selectedStockId = value),
          onQuantityChanged: (value) => setState(() => _quantity = value),
          onAddToCart: () => _addToCart(context, stocks),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: _SalesAndCartList(onCheckout: () => _checkout(context)),
        ),
      ],
    );
  }

  bool _containsStock(List<StockItem> stocks, String? stockId) {
    if (stockId == null) {
      return false;
    }

    return stocks.any((stock) => stock.id == stockId);
  }

  void _addToCart(BuildContext context, List<StockItem> stocks) {
    if (_selectedStockId == null) {
      return;
    }

    final selected = stocks.firstWhere((stock) => stock.id == _selectedStockId);
    final cartState = context.read<CartCubit>().state;
    final alreadyInCart = cartState.quantityFor(selected.id);
    final available = selected.quantity - alreadyInCart;

    if (available <= 0) {
      _showMessage(context, 'No stock left for ${selected.name}.');
      return;
    }

    final qtyToAdd = _quantity > available ? available : _quantity;
    context.read<CartCubit>().addItem(selected, qtyToAdd);

    if (qtyToAdd < _quantity) {
      _showMessage(context, 'Added only $qtyToAdd due to stock limit.');
    }
  }

  void _checkout(BuildContext context) {
    final cartItems = context.read<CartCubit>().state.items;
    if (cartItems.isEmpty) {
      return;
    }

    final saleItems = cartItems
        .map(
          (item) => SaleItem(
            stockId: item.stock.id,
            name: item.stock.name,
            quantity: item.quantity,
            unitPrice: item.stock.unitPrice,
          ),
        )
        .toList();

    context.read<SalesBloc>().add(SaleSubmitted(saleItems));
  }

  void _showMessage(BuildContext context, String text) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(text)));
  }
}

class _ComposerCard extends StatelessWidget {
  const _ComposerCard({
    required this.stocks,
    required this.selectedStockId,
    required this.quantity,
    required this.onStockChanged,
    required this.onQuantityChanged,
    required this.onAddToCart,
  });

  final List<StockItem> stocks;
  final String? selectedStockId;
  final int quantity;
  final ValueChanged<String?> onStockChanged;
  final ValueChanged<int> onQuantityChanged;
  final VoidCallback onAddToCart;

  @override
  Widget build(BuildContext context) {
    final canSell = stocks.isNotEmpty;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Row(
              children: [
                Text(
                  'Create Sale',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const Spacer(),
                Text(
                  canSell ? 'Ready' : 'Need stock',
                  style: TextStyle(
                    color: canSell
                        ? const Color(0xFF0D8A7A)
                        : const Color(0xFFB66A00),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: canSell ? selectedStockId : null,
              hint: const Text('Select stock item'),
              items: stocks
                  .map(
                    (stock) => DropdownMenuItem(
                      value: stock.id,
                      child: Text('${stock.name} (${stock.quantity})'),
                    ),
                  )
                  .toList(),
              onChanged: canSell ? onStockChanged : null,
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                IconButton.filledTonal(
                  onPressed: canSell && quantity > 1
                      ? () => onQuantityChanged(quantity - 1)
                      : null,
                  icon: const Icon(Icons.remove),
                ),
                const SizedBox(width: 8),
                Text(
                  '$quantity',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: canSell
                      ? () => onQuantityChanged(quantity + 1)
                      : null,
                  icon: const Icon(Icons.add),
                ),
                const Spacer(),
                FilledButton.icon(
                  onPressed: canSell ? onAddToCart : null,
                  icon: const Icon(Icons.add_shopping_cart_rounded),
                  label: const Text('Add to cart'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SalesAndCartList extends StatelessWidget {
  const _SalesAndCartList({required this.onCheckout});

  final VoidCallback onCheckout;

  @override
  Widget build(BuildContext context) {
    final money = NumberFormat.currency(symbol: '\$');

    return ListView(
      children: [
        BlocBuilder<CartCubit, CartState>(
          builder: (context, cartState) {
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Cart (${cartState.totalItems})',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const Spacer(),
                        Text(
                          money.format(cartState.totalAmount),
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(color: const Color(0xFFFF6B88)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (cartState.items.isEmpty)
                      const Text('Cart is empty')
                    else
                      ...cartState.items.map(
                        (item) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          title: Text('${item.stock.name} x${item.quantity}'),
                          subtitle: Text(money.format(item.subtotal)),
                          trailing: IconButton(
                            onPressed: () => context
                                .read<CartCubit>()
                                .removeItem(item.stock.id),
                            icon: const Icon(Icons.delete_outline_rounded),
                          ),
                        ),
                      ),
                    const SizedBox(height: 8),
                    BlocBuilder<SalesBloc, SalesState>(
                      builder: (context, salesState) {
                        final busy =
                            salesState.status == SalesStatus.submitting;
                        return FilledButton.icon(
                          onPressed: cartState.items.isEmpty || busy
                              ? null
                              : onCheckout,
                          icon: busy
                              ? const SizedBox.square(
                                  dimension: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.point_of_sale_rounded),
                          label: Text(busy ? 'Saving sale...' : 'Checkout'),
                        );
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 12),
        Text(
          'Today\'s Transactions',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        BlocBuilder<SalesBloc, SalesState>(
          builder: (context, state) {
            if (state.dailySales.isEmpty) {
              return const Card(
                child: Padding(
                  padding: EdgeInsets.all(14),
                  child: Text('No sale transactions yet today.'),
                ),
              );
            }

            return Column(
              children: state.dailySales
                  .map((sale) => _SaleHistoryTile(sale: sale, money: money))
                  .toList(),
            );
          },
        ),
      ],
    );
  }
}

class _SaleHistoryTile extends StatelessWidget {
  const _SaleHistoryTile({required this.sale, required this.money});

  final SaleTransaction sale;
  final NumberFormat money;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: sale.synced
              ? const Color(0xFFDDFEF8)
              : const Color(0xFFFFF2CB),
          child: Icon(
            sale.synced ? Icons.cloud_done_rounded : Icons.cloud_off_rounded,
            color: sale.synced
                ? const Color(0xFF0A7F71)
                : const Color(0xFFA97700),
          ),
        ),
        title: Text(money.format(sale.totalAmount)),
        subtitle: Text(
          '${DateFormat('HH:mm').format(sale.createdAt)}  •  ${sale.items.length} items',
        ),
      ),
    );
  }
}
