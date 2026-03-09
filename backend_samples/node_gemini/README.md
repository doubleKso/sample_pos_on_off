# Node Gemini Backend (Sample)

## Run

```bash
cd backend_samples/node_gemini
cp .env.example .env
npm install
npm run dev
```

API:
- `GET /health`
- `POST /analyze-stock`

If `GEMINI_API_KEY` is missing, this sample returns heuristic fallback output so Flutter integration can still be tested.
