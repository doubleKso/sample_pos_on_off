import 'dart:math';

import 'package:shared_core/shared_core.dart';

import '../models/stock_item_model.dart';

abstract class StockRemoteDataSource {
  Future<List<StockItemModel>> downloadStocks();
}

class StockRemoteDataSourceImpl implements StockRemoteDataSource {
  StockRemoteDataSourceImpl() : _random = Random();

  final Random _random;

  @override
  Future<List<StockItemModel>> downloadStocks() async {
    await Future<void>.delayed(const Duration(milliseconds: 900));

    final stocks = _seedStocks
        .map(
          (stock) => stock.copyWith(
            quantity: max(0, stock.quantity + _random.nextInt(5) - 2),
          ),
        )
        .toList();

    if (stocks.isEmpty) {
      throw const ServerException('Server returned no stock data');
    }

    return stocks;
  }

  static const List<StockItemModel> _seedStocks = [
    StockItemModel(
      id: 'strawberry-milk',
      name: 'Strawberry Milk',
      sku: 'DRK-1001',
      unitPrice: 2.25,
      quantity: 42,
    ),
    StockItemModel(
      id: 'boba-brown-sugar',
      name: 'Brown Sugar Boba',
      sku: 'DRK-1002',
      unitPrice: 3.40,
      quantity: 28,
    ),
    StockItemModel(
      id: 'matcha-latte',
      name: 'Matcha Latte',
      sku: 'DRK-1003',
      unitPrice: 3.10,
      quantity: 33,
    ),
    StockItemModel(
      id: 'rainbow-donut',
      name: 'Rainbow Donut',
      sku: 'SWT-2001',
      unitPrice: 1.80,
      quantity: 19,
    ),
    StockItemModel(
      id: 'mini-croissant',
      name: 'Mini Croissant',
      sku: 'SWT-2002',
      unitPrice: 2.05,
      quantity: 21,
    ),
    StockItemModel(
      id: 'cotton-candy-cupcake',
      name: 'Cotton Candy Cupcake',
      sku: 'SWT-2003',
      unitPrice: 2.70,
      quantity: 14,
    ),
  ];
}
