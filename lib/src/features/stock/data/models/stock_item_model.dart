import '../../domain/entities/stock_item.dart';

class StockItemModel extends StockItem {
  const StockItemModel({
    required super.id,
    required super.name,
    required super.sku,
    required super.unitPrice,
    required super.quantity,
  });

  factory StockItemModel.fromJson(Map<String, dynamic> json) {
    return StockItemModel(
      id: json['id'] as String,
      name: json['name'] as String,
      sku: json['sku'] as String,
      unitPrice: (json['unitPrice'] as num).toDouble(),
      quantity: json['quantity'] as int,
    );
  }

  factory StockItemModel.fromEntity(StockItem item) {
    return StockItemModel(
      id: item.id,
      name: item.name,
      sku: item.sku,
      unitPrice: item.unitPrice,
      quantity: item.quantity,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'sku': sku,
      'unitPrice': unitPrice,
      'quantity': quantity,
    };
  }

  @override
  StockItemModel copyWith({
    String? id,
    String? name,
    String? sku,
    double? unitPrice,
    int? quantity,
  }) {
    return StockItemModel(
      id: id ?? this.id,
      name: name ?? this.name,
      sku: sku ?? this.sku,
      unitPrice: unitPrice ?? this.unitPrice,
      quantity: quantity ?? this.quantity,
    );
  }
}
