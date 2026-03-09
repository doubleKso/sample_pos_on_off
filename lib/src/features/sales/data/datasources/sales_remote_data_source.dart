import '../models/sale_transaction_model.dart';

abstract class SalesRemoteDataSource {
  Future<void> uploadSale(SaleTransactionModel sale);
}

class SalesRemoteDataSourceImpl implements SalesRemoteDataSource {
  @override
  Future<void> uploadSale(SaleTransactionModel sale) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
  }
}
