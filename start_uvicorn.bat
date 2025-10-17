@echo off
echo Starting FastAPI Success Story Refiner with Uvicorn...
echo.
cd /d "C:\Users\pritam.gohatre\UseCase1_Updated"
call ".venv\Scripts\activate.bat"
uvicorn app:create_app --factory --host 0.0.0.0 --port 5000 --reload
pause