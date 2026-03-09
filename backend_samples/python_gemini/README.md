# Python Gemini Backend (Sample)

## Run

```bash
cd backend_samples/python_gemini
cp .env.example .env
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
python app.py
```

API:
- `GET /health`
- `POST /analyze-stock`

If `GEMINI_API_KEY` is missing, this sample returns heuristic fallback output so Flutter integration can still be tested.
