import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../sales/presentation/bloc/sales_bloc.dart';
import '../../../stock/domain/entities/stock_item.dart';
import '../../../stock/presentation/bloc/stocks_bloc.dart';
import '../../domain/entities/stock_ai_insight.dart';
import '../../domain/entities/stock_ai_request.dart';
import '../cubit/stock_ai_cubit.dart';
import '../utils/qr_stock_payload_parser.dart';

class StockAiTab extends StatefulWidget {
  const StockAiTab({super.key});

  @override
  State<StockAiTab> createState() => _StockAiTabState();
}

class _StockAiTabState extends State<StockAiTab> {
  final TextEditingController _codeController = TextEditingController();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final stocks = context.watch<StocksBloc>().state.stocks;

    return BlocBuilder<StockAiCubit, StockAiState>(
      builder: (context, state) {
        return ListView(
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'QR Stock Analyzer',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const Spacer(),
                        Text(
                          '${stocks.length} items',
                          style: TextStyle(
                            color: stocks.isEmpty
                                ? const Color(0xFFB66A00)
                                : const Color(0xFF0D8A7A),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Scan a product QR and ask Gemini for stock risk, reorder quantity, and action.',
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _codeController,
                      decoration: const InputDecoration(
                        labelText: 'QR payload / SKU / stock id',
                        hintText: 'e.g. DRK-1001 or {"sku":"DRK-1001"}',
                        border: OutlineInputBorder(),
                      ),
                      onSubmitted: (_) => _analyzeCurrentCode(context),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        FilledButton.tonalIcon(
                          onPressed: _scanAndAnalyze,
                          icon: const Icon(Icons.qr_code_scanner_rounded),
                          label: const Text('Scan QR'),
                        ),
                        FilledButton.icon(
                          onPressed: () => _analyzeCurrentCode(context),
                          icon: const Icon(Icons.auto_awesome_rounded),
                          label: const Text('Analyze with Gemini'),
                        ),
                        FilledButton.icon(
                          onPressed: () {
                            _codeController.clear();
                            context.read<StockAiCubit>().clear();
                          },
                          icon: const Icon(Icons.clear_rounded),
                          label: const Text('Clear'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (state.scannedCode != null || state.matchedStockLabel != null)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (state.scannedCode != null)
                        Text('Scanned: ${state.scannedCode}'),
                      if (state.matchedStockLabel != null)
                        Text('Matched: ${state.matchedStockLabel}'),
                    ],
                  ),
                ),
              ),
            if (state.status == StockAiStatus.analyzing) ...[
              const SizedBox(height: 12),
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(14),
                  child: Row(
                    children: [
                      SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                      SizedBox(width: 12),
                      Expanded(child: Text('Analyzing with Gemini backend...')),
                    ],
                  ),
                ),
              ),
            ],
            if (state.status == StockAiStatus.failure &&
                state.errorMessage != null) ...[
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Text(
                    state.errorMessage!,
                    style: const TextStyle(
                      color: Color(0xFFB0413E),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
            if (state.status == StockAiStatus.success &&
                state.insight != null) ...[
              const SizedBox(height: 12),
              _InsightCard(insight: state.insight!),
            ],
            if (state.status == StockAiStatus.initial && stocks.isNotEmpty) ...[
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Text(
                    'Sample scan targets: ${stocks.take(3).map((item) => item.sku).join(', ')}',
                  ),
                ),
              ),
            ],
            if (state.status == StockAiStatus.initial && stocks.isEmpty) ...[
              const SizedBox(height: 12),
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(14),
                  child: Text(
                    'No stock yet. Download stock first, then scan QR for analysis.',
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Future<void> _scanAndAnalyze() async {
    final scannedCode = await Navigator.of(
      context,
    ).push<String>(MaterialPageRoute(builder: (_) => const _QrScannerPage()));

    if (!mounted || scannedCode == null || scannedCode.trim().isEmpty) {
      return;
    }

    _codeController.text = scannedCode.trim();
    await _analyzeCurrentCode(context, overrideCode: scannedCode);
  }

  Future<void> _analyzeCurrentCode(
    BuildContext context, {
    String? overrideCode,
  }) async {
    final rawCode = (overrideCode ?? _codeController.text).trim();
    if (rawCode.isEmpty) {
      _showMessage(context, 'Please scan or enter a QR payload first.');
      return;
    }

    final stocks = context.read<StocksBloc>().state.stocks;
    if (stocks.isEmpty) {
      _showMessage(context, 'No stock available. Download stock first.');
      return;
    }

    final parsedPayload = QrStockPayloadParser.parse(rawCode);
    final matchedStock = _matchStock(parsedPayload, stocks);
    if (matchedStock == null) {
      _showMessage(
        context,
        'QR did not match any stock id or SKU in local inventory.',
      );
      context.read<StockAiCubit>().clear();
      return;
    }

    final salesState = context.read<SalesBloc>().state;
    final soldTodayUnits = salesState.dailySales.fold<int>(0, (sum, sale) {
      final unitsForStock = sale.items
          .where((item) => item.stockId == matchedStock.id)
          .fold<int>(0, (itemSum, item) => itemSum + item.quantity);
      return sum + unitsForStock;
    });

    final todayRevenue = salesState.dailySales.fold<double>(0, (sum, sale) {
      final revenueForStock = sale.items
          .where((item) => item.stockId == matchedStock.id)
          .fold<double>(0, (itemSum, item) => itemSum + item.subtotal);
      return sum + revenueForStock;
    });

    final totalUnitsInStore = stocks.fold<int>(
      0,
      (sum, item) => sum + item.quantity,
    );

    final request = StockAiRequest(
      scannedCode: rawCode,
      stockId: matchedStock.id,
      stockName: matchedStock.name,
      sku: matchedStock.sku,
      unitPrice: matchedStock.unitPrice,
      quantityInStock: matchedStock.quantity,
      soldTodayUnits: soldTodayUnits,
      todayRevenue: todayRevenue,
      pendingSalesCount: salesState.pendingSalesCount,
      totalCatalogItems: stocks.length,
      totalUnitsInStore: totalUnitsInStore,
    );

    await context.read<StockAiCubit>().analyze(
      request: request,
      matchedStockLabel: '${matchedStock.name} (${matchedStock.sku})',
    );
  }

  StockItem? _matchStock(ParsedQrStockPayload payload, List<StockItem> stocks) {
    String normalize(String value) => value.trim().toLowerCase();

    if (payload.stockId != null) {
      final stockId = normalize(payload.stockId!);
      for (final stock in stocks) {
        if (normalize(stock.id) == stockId) {
          return stock;
        }
      }
    }

    if (payload.sku != null) {
      final sku = normalize(payload.sku!);
      for (final stock in stocks) {
        if (normalize(stock.sku) == sku) {
          return stock;
        }
      }
    }

    final raw = normalize(payload.raw);
    for (final stock in stocks) {
      if (normalize(stock.id) == raw || normalize(stock.sku) == raw) {
        return stock;
      }
    }

    return null;
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _InsightCard extends StatelessWidget {
  const _InsightCard({required this.insight});

  final StockAiInsight insight;

  @override
  Widget build(BuildContext context) {
    final confidence = NumberFormat.percentPattern().format(insight.confidence);
    final riskColor = switch (insight.riskLevel) {
      StockRiskLevel.low => const Color(0xFF0A7F71),
      StockRiskLevel.medium => const Color(0xFFA97700),
      StockRiskLevel.high => const Color(0xFFB0413E),
    };
    final riskBg = switch (insight.riskLevel) {
      StockRiskLevel.low => const Color(0xFFDDFEF8),
      StockRiskLevel.medium => const Color(0xFFFFF2CB),
      StockRiskLevel.high => const Color(0xFFFFE1D8),
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Gemini Result',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const Spacer(),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: riskBg,
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text(
                    insight.riskLevel.name.toUpperCase(),
                    style: TextStyle(
                      color: riskColor,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(insight.summary),
            const SizedBox(height: 10),
            Text(
              'Recommended action: ${insight.recommendedAction}',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _MetricChip(
                  label: 'Reorder',
                  value: '${insight.suggestedReorderQty} pcs',
                ),
                _MetricChip(label: 'Confidence', value: confidence),
                _MetricChip(label: 'Model', value: insight.model),
              ],
            ),
            if (insight.signals.isNotEmpty) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: insight.signals
                    .map(
                      (signal) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFEEF2),
                          borderRadius: BorderRadius.circular(100),
                        ),
                        child: Text(
                          signal,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F5FF),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text('$label: $value'),
    );
  }
}

class _QrScannerPage extends StatefulWidget {
  const _QrScannerPage();

  @override
  State<_QrScannerPage> createState() => _QrScannerPageState();
}

class _QrScannerPageState extends State<_QrScannerPage> {
  final MobileScannerController _controller = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
  );
  bool _didPop = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_didPop) {
      return;
    }

    for (final barcode in capture.barcodes) {
      final rawValue = barcode.rawValue?.trim();
      if (rawValue == null || rawValue.isEmpty) {
        continue;
      }

      _didPop = true;
      Navigator.of(context).pop(rawValue);
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Product QR'),
        actions: [
          IconButton(
            onPressed: () => _controller.toggleTorch(),
            icon: const Icon(Icons.flashlight_on_rounded),
          ),
          IconButton(
            onPressed: () => _controller.switchCamera(),
            icon: const Icon(Icons.cameraswitch_rounded),
          ),
        ],
      ),
      body: Stack(
        children: [
          MobileScanner(controller: _controller, onDetect: _onDetect),
          Align(
            alignment: Alignment.bottomCenter,
            child: SafeArea(
              minimum: const EdgeInsets.all(16),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Point camera at product QR code.',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
