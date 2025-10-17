@echo off
REM Docker Testing Script for Success Story Refiner
REM Simple batch file version

echo.
echo ========================================
echo    Docker Testing Script
echo    Success Story Refiner
echo ========================================
echo.

REM Test Docker installation
echo [Test 1] Checking Docker installation...
docker --version >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo FAIL: Docker is not installed or not in PATH
    echo Please install Docker Desktop from: https://www.docker.com/products/docker-desktop/
    pause
    exit /b 1
) else (
    docker --version
    echo PASS: Docker is installed
)

echo.
echo [Test 2] Checking Docker Compose...
docker-compose --version >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo FAIL: Docker Compose is not installed
    pause
    exit /b 1
) else (
    docker-compose --version
    echo PASS: Docker Compose is installed
)

echo.
echo [Test 3] Checking if Docker daemon is running...
docker info >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo FAIL: Docker daemon is not running
    echo Please start Docker Desktop
    pause
    exit /b 1
) else (
    echo PASS: Docker daemon is running
)

echo.
echo [Test 4] Checking for .env file...
if exist .env (
    echo PASS: .env file exists
    findstr /C:"OPENAI_API_KEY" .env >nul
    if %ERRORLEVEL% EQU 0 (
        echo PASS: OPENAI_API_KEY found in .env
    ) else (
        echo FAIL: OPENAI_API_KEY not found in .env
    )
) else (
    echo FAIL: .env file not found
    echo Create .env file with: OPENAI_API_KEY=your-key-here
)

echo.
echo [Test 5] Checking for Docker image...
docker images success-story-refiner:latest --format "{{.Repository}}" | findstr success-story-refiner >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    echo PASS: Docker image exists
    for /f "tokens=*" %%i in ('docker images success-story-refiner:latest --format "{{.Size}}"') do echo Image size: %%i
) else (
    echo FAIL: Docker image not found
    echo Run: docker-compose build
)

echo.
echo [Test 6] Checking if container is running...
docker ps --filter "name=success-story-refiner" --format "{{.Names}}" | findstr success-story-refiner >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    echo PASS: Container is running
    for /f "tokens=*" %%i in ('docker ps --filter "name=success-story-refiner" --format "{{.Status}}"') do echo Status: %%i
) else (
    echo FAIL: Container is not running
    echo Run: docker-compose up -d
    echo.
    echo Skipping remaining tests...
    goto :summary
)

echo.
echo [Test 7] Testing health endpoint...
curl -s http://localhost:5000/health >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    echo PASS: Health endpoint is accessible
    curl -s http://localhost:5000/health
) else (
    echo FAIL: Cannot access health endpoint
)

echo.
echo [Test 8] Testing home page...
curl -s -o nul -w "%%{http_code}" http://localhost:5000 | findstr "200" >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    echo PASS: Home page is accessible
) else (
    echo FAIL: Cannot access home page
)

echo.
echo [Test 9] Testing template endpoints...
curl -s -o nul -w "%%{http_code}" http://localhost:5000/style1 | findstr "200" >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    echo PASS: /style1 endpoint is accessible
) else (
    echo FAIL: Cannot access /style1
)

curl -s -o nul -w "%%{http_code}" http://localhost:5000/style2 | findstr "200" >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    echo PASS: /style2 endpoint is accessible
) else (
    echo FAIL: Cannot access /style2
)

curl -s -o nul -w "%%{http_code}" http://localhost:5000/style3 | findstr "200" >nul 2>&1
if %ERRORLEVEL% EQU 0 (
    echo PASS: /style3 endpoint is accessible
) else (
    echo FAIL: Cannot access /style3
)

:summary
echo.
echo ========================================
echo           TEST SUMMARY
echo ========================================
echo.
echo All basic tests completed!
echo.
echo For detailed testing, run: powershell -ExecutionPolicy Bypass -File test-docker.ps1
echo.
echo Quick actions:
echo   • View logs: docker-compose logs -f
echo   • Stop app: docker-compose down
echo   • Restart: docker-compose restart
echo   • Access app: http://localhost:5000
echo.
echo ========================================
echo.

pause

