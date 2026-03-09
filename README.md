# Bloom POS (Flutter + Bloc + Clean Architecture)

A modern, cute, offline-first POS Flutter app built with Bloc and clean architecture.

## Features

- Bloc-driven state management (`flutter_bloc`)
- Clean architecture layering (`domain`, `data`, `presentation`)
- Stock download flow:
  - Online: downloads from remote source and caches locally
  - Offline: loads local stock cache
- Daily sale transaction flow:
  - Checkout decreases local stock
  - Online: uploads sale immediately
  - Offline: saves sale locally in pending queue
- Pending sales sync:
  - Auto-sync when connectivity comes back
  - Manual sync button in app bar
- QR stock analysis with Gemini:
  - Scan QR (or paste payload/SKU)
  - Match item from local stock cache
  - Send inventory + sales context to backend Gemini endpoint
  - Show risk level, reorder suggestion, confidence, and action
- Bottom navigation with 4 sections:
  - Stocks
  - Daily Sales
  - Scan + AI
  - Profile (local login session demo)
- Modern playful UI:
  - Gradient backgrounds
  - Rounded cards, chips, and tab layout
  - Friendly palette + expressive typography

## Project Structure

- `lib/src/core` - shared primitives (`network`, `usecase`, app-level cubits)
- `lib/src/features/stock` - stock feature (clean architecture)
- `lib/src/features/sales` - sales feature (clean architecture)
- `lib/src/features/stock_ai` - QR + Gemini stock analysis feature
- `lib/src/features/pos` - POS home page and UI widgets
- `lib/src/di` - dependency injection setup (`get_it`)
- `backend_samples/node_gemini` - sample Node backend for Gemini
- `backend_samples/python_gemini` - sample Python backend for Gemini

## Run

```bash
flutter pub get
flutter run --dart-define=STOCK_AI_API_BASE_URL=http://localhost:8080
```

For Android emulator use:

```bash
flutter run --dart-define=STOCK_AI_API_BASE_URL=http://10.0.2.2:8080
```

## Sample Gemini Backends

Pick one backend sample:

```bash
cd backend_samples/node_gemini
cp .env.example .env
npm install
npm run dev
```

or

```bash
cd backend_samples/python_gemini
cp .env.example .env
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
python app.py
```

## Verify

```bash
flutter analyze
flutter test
```
