import '../../domain/entities/sale_item.dart';

class SaleItemModel extends SaleItem {
  const SaleItemModel({
    required super.stockId,
    required super.name,
    required super.quantity,
    required super.unitPrice,
  });

  factory SaleItemModel.fromJson(Map<String, dynamic> json) {
    return SaleItemModel(
      stockId: json['stockId'] as String,
      name: json['name'] as String,
      quantity: json['quantity'] as int,
      unitPrice: (json['unitPrice'] as num).toDouble(),
    );
  }

  factory SaleItemModel.fromEntity(SaleItem item) {
    return SaleItemModel(
      stockId: item.stockId,
      name: item.name,
      quantity: item.quantity,
      unitPrice: item.unitPrice,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'stockId': stockId,
      'name': name,
      'quantity': quantity,
      'unitPrice': unitPrice,
    };
  }
}
