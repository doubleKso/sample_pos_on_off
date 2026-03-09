import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../stock/domain/entities/stock_item.dart';

class CartItem extends Equatable {
  const CartItem({required this.stock, required this.quantity});

  final StockItem stock;
  final int quantity;

  double get subtotal => stock.unitPrice * quantity;

  CartItem copyWith({StockItem? stock, int? quantity}) {
    return CartItem(
      stock: stock ?? this.stock,
      quantity: quantity ?? this.quantity,
    );
  }

  @override
  List<Object?> get props => [stock, quantity];
}

class CartState extends Equatable {
  const CartState({required this.itemsByStockId});

  const CartState.empty() : itemsByStockId = const {};

  final Map<String, CartItem> itemsByStockId;

  List<CartItem> get items => itemsByStockId.values.toList();

  int get totalItems =>
      itemsByStockId.values.fold(0, (sum, item) => sum + item.quantity);

  double get totalAmount =>
      itemsByStockId.values.fold(0, (sum, item) => sum + item.subtotal);

  int quantityFor(String stockId) => itemsByStockId[stockId]?.quantity ?? 0;

  @override
  List<Object?> get props => [itemsByStockId];
}

class CartCubit extends Cubit<CartState> {
  CartCubit() : super(const CartState.empty());

  void addItem(StockItem stock, int quantity) {
    if (quantity <= 0) {
      return;
    }

    final updated = Map<String, CartItem>.from(state.itemsByStockId);
    final existing = updated[stock.id];

    if (existing == null) {
      updated[stock.id] = CartItem(stock: stock, quantity: quantity);
    } else {
      updated[stock.id] = existing.copyWith(
        quantity: existing.quantity + quantity,
      );
    }

    emit(CartState(itemsByStockId: updated));
  }

  void removeItem(String stockId) {
    final updated = Map<String, CartItem>.from(state.itemsByStockId)
      ..remove(stockId);
    emit(CartState(itemsByStockId: updated));
  }

  void clear() {
    emit(const CartState.empty());
  }
}
