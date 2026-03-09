import 'package:equatable/equatable.dart';

class StockItem extends Equatable {
  const StockItem({
    required this.id,
    required this.name,
    required this.sku,
    required this.unitPrice,
    required this.quantity,
  });

  final String id;
  final String name;
  final String sku;
  final double unitPrice;
  final int quantity;

  StockItem copyWith({
    String? id,
    String? name,
    String? sku,
    double? unitPrice,
    int? quantity,
  }) {
    return StockItem(
      id: id ?? this.id,
      name: name ?? this.name,
      sku: sku ?? this.sku,
      unitPrice: unitPrice ?? this.unitPrice,
      quantity: quantity ?? this.quantity,
    );
  }

  @override
  List<Object?> get props => [id, name, sku, unitPrice, quantity];
}
