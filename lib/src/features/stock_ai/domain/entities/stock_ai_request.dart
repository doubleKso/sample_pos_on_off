import 'package:equatable/equatable.dart';

class StockAiRequest extends Equatable {
  const StockAiRequest({
    required this.scannedCode,
    required this.stockId,
    required this.stockName,
    required this.sku,
    required this.unitPrice,
    required this.quantityInStock,
    required this.soldTodayUnits,
    required this.todayRevenue,
    required this.pendingSalesCount,
    required this.totalCatalogItems,
    required this.totalUnitsInStore,
  });

  final String scannedCode;
  final String stockId;
  final String stockName;
  final String sku;
  final double unitPrice;
  final int quantityInStock;
  final int soldTodayUnits;
  final double todayRevenue;
  final int pendingSalesCount;
  final int totalCatalogItems;
  final int totalUnitsInStore;

  Map<String, dynamic> toJson() {
    return {
      'scannedCode': scannedCode,
      'stockId': stockId,
      'stockName': stockName,
      'sku': sku,
      'unitPrice': unitPrice,
      'quantityInStock': quantityInStock,
      'soldTodayUnits': soldTodayUnits,
      'todayRevenue': todayRevenue,
      'pendingSalesCount': pendingSalesCount,
      'totalCatalogItems': totalCatalogItems,
      'totalUnitsInStore': totalUnitsInStore,
    };
  }

  @override
  List<Object?> get props => [
    scannedCode,
    stockId,
    stockName,
    sku,
    unitPrice,
    quantityInStock,
    soldTodayUnits,
    todayRevenue,
    pendingSalesCount,
    totalCatalogItems,
    totalUnitsInStore,
  ];
}
