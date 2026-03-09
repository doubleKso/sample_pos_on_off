import 'package:equatable/equatable.dart';

import 'sale_item.dart';

class SaleTransaction extends Equatable {
  const SaleTransaction({
    required this.id,
    required this.createdAt,
    required this.items,
    required this.totalAmount,
    required this.synced,
  });

  final String id;
  final DateTime createdAt;
  final List<SaleItem> items;
  final double totalAmount;
  final bool synced;

  @override
  List<Object?> get props => [id, createdAt, items, totalAmount, synced];
}
