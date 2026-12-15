#!/usr/bin/env bash
set -e

echo "====================================================================="
echo "       AVIR-KIE: VISION-LANGUAGE MODEL DOCUMENT INTELLIGENCE"
echo "                 KHOA HOC VA CONG NGHE - DEMO KHOA LUAN"
echo "====================================================================="

cd "$(dirname "$0")"

# 1. Start FastAPI Backend (Port 8000)
echo "[1/3] Starting FastAPI Backend (Port 8000)..."
cd backend
python3 -m uvicorn api:app --host 0.0.0.0 --port 8000 &
BACKEND_PID=$!
cd ..

# 2. Start Next.js Frontend (Port 3000)
echo "[2/3] Starting Next.js Frontend (Port 3000)..."
cd frontend
npm run start -- -p 3000 &
FRONTEND_PID=$!
cd ..

# 3. Complete
echo "[3/3] System launched successfully!"
echo " - Web Interface: http://localhost:3000"
echo " - Backend API:   http://localhost:8000/docs"
echo "Press CTRL+C to stop all services."

trap "kill $BACKEND_PID $FRONTEND_PID 2>/dev/null" EXIT
wait
