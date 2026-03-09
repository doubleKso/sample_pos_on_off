import '../../domain/entities/sale_item.dart';
import '../../domain/entities/sale_transaction.dart';
import 'sale_item_model.dart';

class SaleTransactionModel extends SaleTransaction {
  const SaleTransactionModel({
    required super.id,
    required super.createdAt,
    required List<SaleItemModel> super.items,
    required super.totalAmount,
    required super.synced,
  });

  factory SaleTransactionModel.fromJson(Map<String, dynamic> json) {
    final itemJson = json['items'] as List<dynamic>;
    return SaleTransactionModel(
      id: json['id'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      items: itemJson
          .map((item) => SaleItemModel.fromJson(item as Map<String, dynamic>))
          .toList(),
      totalAmount: (json['totalAmount'] as num).toDouble(),
      synced: json['synced'] as bool,
    );
  }

  factory SaleTransactionModel.fromEntity(SaleTransaction transaction) {
    return SaleTransactionModel(
      id: transaction.id,
      createdAt: transaction.createdAt,
      items: transaction.items
          .map((item) => SaleItemModel.fromEntity(item))
          .toList(),
      totalAmount: transaction.totalAmount,
      synced: transaction.synced,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'createdAt': createdAt.toIso8601String(),
      'items': items
          .map((item) => SaleItemModel.fromEntity(item).toJson())
          .toList(),
      'totalAmount': totalAmount,
      'synced': synced,
    };
  }

  SaleTransactionModel copyWith({
    String? id,
    DateTime? createdAt,
    List<SaleItem>? items,
    double? totalAmount,
    bool? synced,
  }) {
    return SaleTransactionModel(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      items: (items ?? this.items)
          .map((item) => SaleItemModel.fromEntity(item))
          .toList(),
      totalAmount: totalAmount ?? this.totalAmount,
      synced: synced ?? this.synced,
    );
  }
}
