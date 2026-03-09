import 'package:equatable/equatable.dart';

class SaleItem extends Equatable {
  const SaleItem({
    required this.stockId,
    required this.name,
    required this.quantity,
    required this.unitPrice,
  });

  final String stockId;
  final String name;
  final int quantity;
  final double unitPrice;

  double get subtotal => quantity * unitPrice;

  @override
  List<Object?> get props => [stockId, name, quantity, unitPrice];
}
