import 'dart:convert';

class ParsedQrStockPayload {
  const ParsedQrStockPayload({required this.raw, this.stockId, this.sku});

  final String raw;
  final String? stockId;
  final String? sku;
}

class QrStockPayloadParser {
  static ParsedQrStockPayload parse(String rawPayload) {
    final raw = rawPayload.trim();
    if (raw.isEmpty) {
      return const ParsedQrStockPayload(raw: '');
    }

    final fromJson = _tryParseJson(raw);
    if (fromJson != null) {
      return fromJson;
    }

    final fromUri = _tryParseUri(raw);
    if (fromUri != null) {
      return fromUri;
    }

    final fromPairs = _tryParsePairs(raw);
    if (fromPairs != null) {
      return fromPairs;
    }

    return ParsedQrStockPayload(raw: raw, stockId: raw, sku: raw);
  }

  static ParsedQrStockPayload? _tryParseJson(String raw) {
    if (!raw.startsWith('{') || !raw.endsWith('}')) {
      return null;
    }

    dynamic decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      return null;
    }

    if (decoded is! Map<String, dynamic>) {
      return null;
    }

    return ParsedQrStockPayload(
      raw: raw,
      stockId: _firstNonEmpty([
        decoded['stockId']?.toString(),
        decoded['stock_id']?.toString(),
        decoded['id']?.toString(),
      ]),
      sku: decoded['sku']?.toString(),
    );
  }

  static ParsedQrStockPayload? _tryParseUri(String raw) {
    final uri = Uri.tryParse(raw);
    if (uri == null) {
      return null;
    }

    if (uri.queryParameters.isEmpty) {
      return null;
    }

    return ParsedQrStockPayload(
      raw: raw,
      stockId: _firstNonEmpty([
        uri.queryParameters['stockId'],
        uri.queryParameters['stock_id'],
        uri.queryParameters['id'],
      ]),
      sku: uri.queryParameters['sku'],
    );
  }

  static ParsedQrStockPayload? _tryParsePairs(String raw) {
    final tokens = raw
        .split(RegExp(r'[|,]'))
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();

    if (tokens.isEmpty) {
      return null;
    }

    String? stockId;
    String? sku;

    for (final token in tokens) {
      final separator = token.contains(':') ? ':' : '=';
      if (!token.contains(separator)) {
        continue;
      }

      final parts = token.split(separator);
      if (parts.length < 2) {
        continue;
      }

      final key = parts.first.toLowerCase().trim();
      final value = parts.sublist(1).join(separator).trim();
      if (value.isEmpty) {
        continue;
      }

      if (key == 'sku') {
        sku = value;
        continue;
      }

      if (key == 'stock' ||
          key == 'stockid' ||
          key == 'stock_id' ||
          key == 'id') {
        stockId = value;
      }
    }

    if (stockId == null && sku == null) {
      return null;
    }

    return ParsedQrStockPayload(raw: raw, stockId: stockId, sku: sku);
  }

  static String? _firstNonEmpty(List<String?> values) {
    for (final value in values) {
      if (value != null && value.trim().isNotEmpty) {
        return value.trim();
      }
    }
    return null;
  }
}
