# Docker Testing Script for Success Story Refiner
# This script tests if Docker is properly working with the application

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "   Docker Testing Script" -ForegroundColor Cyan
Write-Host "   Success Story Refiner" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

$testsPassed = 0
$testsFailed = 0

# Function to print test result
function Test-Result {
    param(
        [bool]$success,
        [string]$message
    )
    if ($success) {
        Write-Host "✅ PASS: $message" -ForegroundColor Green
        $script:testsPassed++
    } else {
        Write-Host "❌ FAIL: $message" -ForegroundColor Red
        $script:testsFailed++
    }
}

# Test 1: Docker Installation
Write-Host "[Test 1] Checking Docker installation..." -ForegroundColor Yellow
try {
    $dockerVersion = docker --version 2>&1
    if ($LASTEXITCODE -eq 0) {
        Test-Result $true "Docker is installed: $dockerVersion"
    } else {
        Test-Result $false "Docker is not installed or not in PATH"
    }
} catch {
    Test-Result $false "Docker is not installed: $($_.Exception.Message)"
}

# Test 2: Docker Compose
Write-Host "`n[Test 2] Checking Docker Compose..." -ForegroundColor Yellow
try {
    $composeVersion = docker-compose --version 2>&1
    if ($LASTEXITCODE -eq 0) {
        Test-Result $true "Docker Compose is installed: $composeVersion"
    } else {
        Test-Result $false "Docker Compose is not installed"
    }
} catch {
    Test-Result $false "Docker Compose is not installed: $($_.Exception.Message)"
}

# Test 3: Docker is running
Write-Host "`n[Test 3] Checking if Docker daemon is running..." -ForegroundColor Yellow
try {
    $dockerInfo = docker info 2>&1
    if ($LASTEXITCODE -eq 0) {
        Test-Result $true "Docker daemon is running"
    } else {
        Test-Result $false "Docker daemon is not running. Please start Docker Desktop."
        Write-Host "Exiting tests..." -ForegroundColor Red
        exit 1
    }
} catch {
    Test-Result $false "Docker daemon is not running: $($_.Exception.Message)"
    exit 1
}

# Test 4: Check for .env file
Write-Host "`n[Test 4] Checking for .env file..." -ForegroundColor Yellow
if (Test-Path ".env") {
    Test-Result $true ".env file exists"
    
    # Check if API key is set
    $envContent = Get-Content .env -Raw
    if ($envContent -match "OPENAI_API_KEY=.+") {
        Test-Result $true "OPENAI_API_KEY is configured in .env"
    } else {
        Test-Result $false "OPENAI_API_KEY is not set in .env file"
        Write-Host "   Please add: OPENAI_API_KEY=your-key-here" -ForegroundColor Yellow
    }
} else {
    Test-Result $false ".env file not found"
    Write-Host "   Create .env file with: OPENAI_API_KEY=your-key-here" -ForegroundColor Yellow
}

# Test 5: Check if image exists
Write-Host "`n[Test 5] Checking for Docker image..." -ForegroundColor Yellow
$imageExists = docker images success-story-refiner:latest --format "{{.Repository}}" 2>&1
if ($imageExists -match "success-story-refiner") {
    Test-Result $true "Docker image exists"
    
    # Get image size
    $imageSize = docker images success-story-refiner:latest --format "{{.Size}}"
    Write-Host "   Image size: $imageSize" -ForegroundColor Cyan
} else {
    Test-Result $false "Docker image not found. Run: docker-compose build"
}

# Test 6: Check if container is running
Write-Host "`n[Test 6] Checking if container is running..." -ForegroundColor Yellow
$containerRunning = docker ps --filter "name=success-story-refiner" --format "{{.Names}}" 2>&1
if ($containerRunning -match "success-story-refiner") {
    Test-Result $true "Container is running"
    
    # Get container status
    $containerStatus = docker ps --filter "name=success-story-refiner" --format "{{.Status}}"
    Write-Host "   Status: $containerStatus" -ForegroundColor Cyan
} else {
    Test-Result $false "Container is not running. Run: docker-compose up -d"
    Write-Host "   Skipping remaining tests..." -ForegroundColor Yellow
    Write-Host "`n========================================" -ForegroundColor Cyan
    Write-Host "Tests Passed: $testsPassed" -ForegroundColor Green
    Write-Host "Tests Failed: $testsFailed" -ForegroundColor Red
    Write-Host "========================================" -ForegroundColor Cyan
    exit 0
}

# Test 7: Check container health
Write-Host "`n[Test 7] Checking container health..." -ForegroundColor Yellow
try {
    $healthStatus = docker inspect success-story-refiner --format='{{.State.Health.Status}}' 2>&1
    if ($healthStatus -eq "healthy") {
        Test-Result $true "Container is healthy"
    } elseif ($healthStatus -eq "starting") {
        Test-Result $false "Container is still starting. Wait 40 seconds and try again."
    } else {
        Test-Result $false "Container health check failed: $healthStatus"
    }
} catch {
    Write-Host "   Health check not available yet (container may be starting)" -ForegroundColor Yellow
}

# Test 8: Check if port 5000 is listening
Write-Host "`n[Test 8] Checking port binding..." -ForegroundColor Yellow
$portCheck = docker port success-story-refiner 5000 2>&1
if ($portCheck -match "0.0.0.0:5000" -or $portCheck -match ":::5000") {
    Test-Result $true "Port 5000 is properly bound"
} else {
    Test-Result $false "Port 5000 is not bound correctly"
}

# Test 9: Test health endpoint
Write-Host "`n[Test 9] Testing /health endpoint..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "http://localhost:5000/health" -UseBasicParsing -TimeoutSec 10
    if ($response.StatusCode -eq 200) {
        Test-Result $true "Health endpoint is accessible"
        
        # Parse JSON response
        $healthData = $response.Content | ConvertFrom-Json
        Write-Host "   API Key Set: $($healthData.env_key_set)" -ForegroundColor Cyan
        Write-Host "   Model: $($healthData.model)" -ForegroundColor Cyan
        
        if ($healthData.env_key_set -eq $true) {
            Test-Result $true "OPENAI_API_KEY is loaded in container"
        } else {
            Test-Result $false "OPENAI_API_KEY is not set in container"
        }
    } else {
        Test-Result $false "Health endpoint returned status: $($response.StatusCode)"
    }
} catch {
    Test-Result $false "Cannot access health endpoint: $($_.Exception.Message)"
}

# Test 10: Test home page
Write-Host "`n[Test 10] Testing home page (/)..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "http://localhost:5000" -UseBasicParsing -TimeoutSec 10
    if ($response.StatusCode -eq 200) {
        Test-Result $true "Home page is accessible"
        
        # Check if it contains expected content
        if ($response.Content -match "Success Story Refiner") {
            Test-Result $true "Home page contains expected content"
        } else {
            Test-Result $false "Home page content is unexpected"
        }
    } else {
        Test-Result $false "Home page returned status: $($response.StatusCode)"
    }
} catch {
    Test-Result $false "Cannot access home page: $($_.Exception.Message)"
}

# Test 11: Test style endpoints
Write-Host "`n[Test 11] Testing template endpoints..." -ForegroundColor Yellow
$endpoints = @("/style1", "/style2", "/style3")
$allPassed = $true

foreach ($endpoint in $endpoints) {
    try {
        $response = Invoke-WebRequest -Uri "http://localhost:5000$endpoint" -UseBasicParsing -TimeoutSec 10
        if ($response.StatusCode -eq 200) {
            Write-Host "   ✅ $endpoint is accessible" -ForegroundColor Green
        } else {
            Write-Host "   ❌ $endpoint returned status: $($response.StatusCode)" -ForegroundColor Red
            $allPassed = $false
        }
    } catch {
        Write-Host "   ❌ Cannot access $endpoint" -ForegroundColor Red
        $allPassed = $false
    }
}

if ($allPassed) {
    Test-Result $true "All template endpoints are accessible"
} else {
    Test-Result $false "Some template endpoints are not accessible"
}

# Test 12: Check container logs for errors
Write-Host "`n[Test 12] Checking container logs for errors..." -ForegroundColor Yellow
$logs = docker-compose logs --tail=50 2>&1
if ($logs -match "error|Error|ERROR|exception|Exception|Traceback") {
    Test-Result $false "Errors found in container logs"
    Write-Host "   Run 'docker-compose logs' to see details" -ForegroundColor Yellow
} else {
    Test-Result $true "No errors found in recent logs"
}

# Test 13: Check resource usage
Write-Host "`n[Test 13] Checking resource usage..." -ForegroundColor Yellow
try {
    $stats = docker stats success-story-refiner --no-stream --format "{{.MemUsage}},{{.CPUPerc}}" 2>&1
    $memUsage, $cpuUsage = $stats -split ","
    
    Write-Host "   Memory Usage: $memUsage" -ForegroundColor Cyan
    Write-Host "   CPU Usage: $cpuUsage" -ForegroundColor Cyan
    
    Test-Result $true "Resource usage information retrieved"
} catch {
    Test-Result $false "Could not retrieve resource usage"
}

# Test 14: Test container restart capability
Write-Host "`n[Test 14] Testing container can be restarted..." -ForegroundColor Yellow
try {
    $restartResult = docker restart success-story-refiner 2>&1
    if ($LASTEXITCODE -eq 0) {
        Test-Result $true "Container can be restarted"
        Write-Host "   Waiting 5 seconds for container to stabilize..." -ForegroundColor Cyan
        Start-Sleep -Seconds 5
        
        # Test if still accessible after restart
        $response = Invoke-WebRequest -Uri "http://localhost:5000/health" -UseBasicParsing -TimeoutSec 10
        if ($response.StatusCode -eq 200) {
            Test-Result $true "Container is accessible after restart"
        } else {
            Test-Result $false "Container not accessible after restart"
        }
    } else {
        Test-Result $false "Container restart failed"
    }
} catch {
    Test-Result $false "Error during restart test: $($_.Exception.Message)"
}

# Summary
Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "           TEST SUMMARY" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Tests Passed: $testsPassed" -ForegroundColor Green
Write-Host "Tests Failed: $testsFailed" -ForegroundColor Red
Write-Host "========================================" -ForegroundColor Cyan

if ($testsFailed -eq 0) {
    Write-Host ""
    Write-Host "🎉 All tests passed! Docker is working correctly!" -ForegroundColor Green
    Write-Host ""
    Write-Host "You can now:" -ForegroundColor Cyan
    Write-Host "  • Access the app at: http://localhost:5000" -ForegroundColor White
    Write-Host "  • View logs: docker-compose logs -f" -ForegroundColor White
    Write-Host "  • Stop app: docker-compose down" -ForegroundColor White
    Write-Host ""
} else {
    Write-Host ""
    Write-Host "⚠️ Some tests failed. Please review the errors above." -ForegroundColor Yellow
    Write-Host ""
    Write-Host "Common fixes:" -ForegroundColor Cyan
    Write-Host "  • Create .env file with OPENAI_API_KEY" -ForegroundColor White
    Write-Host "  • Build image: docker-compose build" -ForegroundColor White
    Write-Host "  • Start container: docker-compose up -d" -ForegroundColor White
    Write-Host "  • Check logs: docker-compose logs" -ForegroundColor White
    Write-Host ""
}

# Exit with appropriate code
if ($testsFailed -gt 0) {
    exit 1
} else {
    exit 0
}

