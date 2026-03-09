import json
import os
from typing import Any

from dotenv import load_dotenv
from flask import Flask, jsonify, request
from flask_cors import CORS
from google import genai
from google.genai import types

load_dotenv()

PORT = int(os.getenv('PORT', '8080'))
MODEL = os.getenv('GEMINI_MODEL', 'gemini-2.5-flash')
API_KEY = os.getenv('GEMINI_API_KEY', '').strip()

app = Flask(__name__)
CORS(app)

client = genai.Client(api_key=API_KEY) if API_KEY else None
if client is None:
  print(
    '[WARN] GEMINI_API_KEY is missing. Falling back to deterministic heuristic output.'
  )


@app.get('/health')
def health() -> tuple[Any, int]:
  return jsonify({'ok': True, 'model': MODEL, 'hasGeminiKey': bool(API_KEY)}), 200


@app.post('/analyze-stock')
def analyze_stock() -> tuple[Any, int]:
  payload = request.get_json(silent=True)
  valid, data_or_error = validate_request(payload)
  if not valid:
    return jsonify({'error': data_or_error}), 400

  payload = data_or_error

  try:
    insight = (
      generate_gemini_insight(payload)
      if client is not None
      else build_heuristic_insight(payload)
    )
    return jsonify(insight), 200
  except Exception as error:  # noqa: BLE001
    return jsonify({'error': f'Gemini analysis failed: {error}'}), 500


def validate_request(body: Any) -> tuple[bool, dict[str, Any] | str]:
  if not isinstance(body, dict):
    return False, 'Request body must be a JSON object.'

  value = {
    'scannedCode': to_str(body.get('scannedCode')),
    'stockId': to_str(body.get('stockId')),
    'stockName': to_str(body.get('stockName')),
    'sku': to_str(body.get('sku')),
    'unitPrice': to_float(body.get('unitPrice')),
    'quantityInStock': to_int(body.get('quantityInStock')),
    'soldTodayUnits': to_int(body.get('soldTodayUnits')),
    'todayRevenue': to_float(body.get('todayRevenue')),
    'pendingSalesCount': to_int(body.get('pendingSalesCount')),
    'totalCatalogItems': to_int(body.get('totalCatalogItems')),
    'totalUnitsInStore': to_int(body.get('totalUnitsInStore')),
  }

  if not value['stockId'] or not value['stockName'] or not value['sku']:
    return False, 'stockId, stockName, and sku are required.'

  if value['quantityInStock'] < 0 or value['soldTodayUnits'] < 0:
    return (
      False,
      'quantityInStock and soldTodayUnits must be zero or positive.',
    )

  return True, value


def generate_gemini_insight(payload: dict[str, Any]) -> dict[str, Any]:
  prompt = '\n'.join(
    [
      'You are a retail POS stock-risk analyst.',
      'Return JSON only with this schema:',
      '{"summary":string,"riskLevel":"low|medium|high","recommendedAction":string,"suggestedReorderQty":number,"confidence":number,"signals":string[],"model":string}',
      'Rules:',
      '- confidence must be between 0 and 1',
      '- suggestedReorderQty must be >= 0',
      '- keep summary under 35 words',
      '- do not include markdown or extra keys',
      '',
      f'Input: {json.dumps(payload)}',
    ]
  )

  response = client.models.generate_content(
    model=MODEL,
    contents=prompt,
    config=types.GenerateContentConfig(
      response_mime_type='application/json',
      temperature=0.2,
    ),
  )

  raw_text = response.text or '{}'
  parsed = json.loads(raw_text)
  return normalize_insight(parsed)


def build_heuristic_insight(payload: dict[str, Any]) -> dict[str, Any]:
  qty = payload['quantityInStock']
  sold = payload['soldTodayUnits']
  velocity_safe = max(sold, 1)
  days_cover = qty / velocity_safe

  risk_level = 'low'
  if qty <= 6 or days_cover < 2:
    risk_level = 'high'
  elif qty <= 14 or days_cover < 4:
    risk_level = 'medium'

  target_cover_days = 5
  suggested_reorder_qty = max(0, round(target_cover_days * velocity_safe - qty))

  if risk_level == 'high':
    action = 'Reorder immediately and monitor next 24 hours sales.'
  elif risk_level == 'medium':
    action = 'Prepare replenishment in the next cycle.'
  else:
    action = 'No urgent reorder needed; keep normal monitoring.'

  insight = {
    'summary': (
      f"{payload['stockName']} ({payload['sku']}) shows {risk_level} "
      'stock risk with current sales pace.'
    ),
    'riskLevel': risk_level,
    'recommendedAction': action,
    'suggestedReorderQty': suggested_reorder_qty,
    'confidence': 0.66,
    'signals': [
      f'In-stock: {qty} units',
      f'Sold today: {sold} units',
      f'Estimated cover: {days_cover:.1f} days',
    ],
    'model': f'{MODEL} (heuristic-fallback)',
  }

  return normalize_insight(insight)


def normalize_insight(raw: dict[str, Any]) -> dict[str, Any]:
  if not isinstance(raw, dict):
    raw = {}

  risk = normalize_risk(to_str(raw.get('riskLevel')))

  signals: list[str]
  if isinstance(raw.get('signals'), list):
    signals = [str(item) for item in raw.get('signals', [])]
  else:
    signals = []

  return {
    'summary': to_str(raw.get('summary')) or 'No summary generated.',
    'riskLevel': risk,
    'recommendedAction': to_str(raw.get('recommendedAction'))
    or 'Review sales trend and stock availability.',
    'suggestedReorderQty': max(0, to_int(raw.get('suggestedReorderQty'))),
    'confidence': clamp(to_float(raw.get('confidence')), 0.0, 1.0),
    'signals': signals,
    'model': to_str(raw.get('model')) or MODEL,
  }


def normalize_risk(value: str) -> str:
  lowered = value.lower().strip()
  if lowered in {'low', 'medium', 'high'}:
    return lowered
  return 'low'


def to_str(value: Any) -> str:
  return '' if value is None else str(value).strip()


def to_float(value: Any) -> float:
  try:
    return float(value)
  except (TypeError, ValueError):
    return 0.0


def to_int(value: Any) -> int:
  try:
    return int(round(float(value)))
  except (TypeError, ValueError):
    return 0


def clamp(value: float, min_value: float, max_value: float) -> float:
  return max(min_value, min(max_value, value))


if __name__ == '__main__':
  app.run(host='0.0.0.0', port=PORT, debug=True)
