@echo off
echo ====================================
echo    FastAPI Success Story Refiner
echo ====================================
echo.
echo Starting your converted FastAPI application...
echo.
cd /d "C:\Users\pritam.gohatre\UseCase1_Updated"
call ".venv\Scripts\activate.bat"

echo Virtual environment activated.
echo Installing/updating dependencies...
pip install fastapi uvicorn python-multipart httpx python-dotenv

echo.
echo Starting server on http://localhost:8000
echo Press CTRL+C in this window to stop the server
echo.
set PORT=8000
python app.py
pause