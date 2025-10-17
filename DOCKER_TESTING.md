# Docker Testing Guide

This guide provides step-by-step instructions to test if Docker is properly working with your Success Story Refiner application.

## 🔍 Pre-requisites Check

### Step 1: Verify Docker Installation

```bash
# Check Docker version
docker --version

# Expected output: Docker version 20.10.x or higher
```

```bash
# Check Docker Compose version
docker-compose --version

# Expected output: Docker Compose version v2.x.x or higher
```

```bash
# Verify Docker is running
docker info

# Should show system information without errors
```

### Step 2: Test Docker with Hello World

```bash
# Run Docker hello-world image
docker run hello-world

# Expected: Success message "Hello from Docker!"
```

**✅ If all above commands work, Docker is properly installed!**

---

## 🏗️ Build Testing

### Step 3: Create .env File

First, create your `.env` file:

```bash
# Create .env file with your API key
echo OPENAI_API_KEY=your-actual-api-key-here > .env
echo LLM_MODEL=gpt-4o-mini >> .env
echo LLM_TEMPERATURE=0.2 >> .env
echo PORT=5000 >> .env
```

**Verify .env file:**
```bash
# Windows PowerShell
Get-Content .env

# Expected output:
# OPENAI_API_KEY=your-actual-api-key-here
# LLM_MODEL=gpt-4o-mini
# LLM_TEMPERATURE=0.2
# PORT=5000
```

### Step 4: Build the Docker Image

```bash
# Build using Docker Compose
docker-compose build

# Expected: Build completes successfully without errors
# Look for: "Successfully tagged success-story-refiner:latest"
```

**Verify the image was created:**

```bash
# List Docker images
docker images | findstr success-story-refiner

# Expected output:
# success-story-refiner   latest   <image-id>   <time>   <size>
```

**Check image size:**
```bash
docker images success-story-refiner:latest

# Expected: Image size around 200-350 MB
```

---

## 🚀 Runtime Testing

### Step 5: Start the Container

```bash
# Start container in detached mode
docker-compose up -d

# Expected output:
# Creating network "usecase1_updated_app-network" done
# Creating success-story-refiner ... done
```

### Step 6: Verify Container is Running

```bash
# Check container status
docker-compose ps

# Expected output showing container as "Up"
# NAME                    STATUS              PORTS
# success-story-refiner   Up (healthy)        0.0.0.0:5000->5000/tcp
```

**Alternative command:**
```bash
docker ps

# Should show success-story-refiner container running
```

### Step 7: Check Container Logs

```bash
# View container logs
docker-compose logs

# Expected: No errors, should see startup messages
# Look for: "Uvicorn running on http://0.0.0.0:5000"
```

**Watch logs in real-time:**
```bash
docker-compose logs -f

# Press Ctrl+C to stop watching
```

---

## 🧪 Application Testing

### Step 8: Test Health Endpoint

```bash
# Using curl (if installed)
curl http://localhost:5000/health

# Expected output:
# {"env_key_set":true,"dotenv_path":"","model":"gpt-4o-mini"}
```

**PowerShell alternative:**
```powershell
# Using PowerShell
Invoke-WebRequest -Uri http://localhost:5000/health | Select-Object -Expand Content

# Expected: JSON response with env_key_set: true
```

**Using browser:**
- Open: http://localhost:5000/health
- Expected: JSON response showing configuration

### Step 9: Test Web Interface

```bash
# Open the main application page
# Method 1: Using browser
start http://localhost:5000

# Method 2: PowerShell
Start-Process "http://localhost:5000"
```

**Expected results:**
- ✅ Page loads successfully
- ✅ Shows "Success Story Refiner" interface
- ✅ Has text area for story input
- ✅ Has template selection options
- ✅ Has submit button

### Step 10: Test Application Functionality

**Manual test - Submit a test story:**

1. Open http://localhost:5000 in your browser
2. Enter this test story:

```
Our team successfully migrated 100 legacy applications to the cloud.
The project reduced infrastructure costs by 40% and improved system performance.
We completed the migration in 6 months with zero downtime.
Visit our blog at https://example.com/success for more details.
```

3. Select "Style 1" template
4. Click "Refine Story"

**Expected results:**
- ✅ Story is processed without errors
- ✅ Refined HTML output is displayed
- ✅ Output follows STAR format (Situation, Task, Action, Result)
- ✅ URL is preserved as clickable link
- ✅ HTML source is available for download

---

## 🔬 Deep Testing

### Step 11: Test All Endpoints

**Test Style 1 Endpoint:**
```bash
# Using curl
curl -X GET http://localhost:5000/style1

# Expected: HTML page loads successfully
```

**Test Style 2 Endpoint:**
```bash
curl -X GET http://localhost:5000/style2

# Expected: HTML page loads successfully
```

**Test Style 3 Endpoint:**
```bash
curl -X GET http://localhost:5000/style3

# Expected: HTML page loads successfully
```

### Step 12: Test API with POST Request

**PowerShell test:**
```powershell
# Test POST request
$body = @{
    story = "Test story for validation"
    template_choice = "style1"
} | ConvertTo-Json

Invoke-WebRequest -Uri http://localhost:5000/refine `
    -Method POST `
    -ContentType "application/x-www-form-urlencoded" `
    -Body "story=Test+story&template_choice=style1"

# Expected: HTML response with refined story
```

### Step 13: Check Container Health

```bash
# Check health status
docker inspect success-story-refiner --format='{{json .State.Health}}'

# Expected: "Status": "healthy"
```

**Detailed health check:**
```bash
docker inspect success-story-refiner | findstr -i health

# Should show health check configuration and status
```

### Step 14: Monitor Resource Usage

```bash
# Check resource usage
docker stats success-story-refiner --no-stream

# Expected: Shows CPU, Memory, Network usage
# Memory should be under 512MB
# CPU should be reasonable (not constantly at 100%)
```

---

## 🛠️ Advanced Testing

### Step 15: Test Container Shell Access

```bash
# Access container shell
docker exec -it success-story-refiner /bin/bash

# Once inside:
whoami
# Expected: appuser

# Check Python version
python --version
# Expected: Python 3.11.x

# Check if application files exist
ls -la
# Expected: app.py, templates/, Templates_Images/

# Check environment variable
echo $OPENAI_API_KEY
# Expected: Your API key

# Exit container
exit
```

### Step 16: Test Network Connectivity

```bash
# Test internet connectivity from container
docker exec success-story-refiner ping -c 3 api.openai.com

# Expected: Successful ping responses
```

### Step 17: Test Restart Behavior

```bash
# Restart container
docker-compose restart

# Check logs after restart
docker-compose logs --tail=50

# Expected: Container restarts successfully without errors
```

### Step 18: Test Stop and Start

```bash
# Stop container
docker-compose stop

# Verify stopped
docker-compose ps
# Expected: State = "Exited"

# Start again
docker-compose start

# Verify running
docker-compose ps
# Expected: State = "Up"

# Test health endpoint again
curl http://localhost:5000/health
# Expected: Success
```

---

## ✅ Complete Testing Checklist

Use this checklist to verify everything is working:

### Docker Installation
- [ ] `docker --version` works
- [ ] `docker-compose --version` works
- [ ] `docker info` shows system info
- [ ] `docker run hello-world` succeeds

### Build Process
- [ ] `.env` file created with API key
- [ ] `docker-compose build` completes successfully
- [ ] Image appears in `docker images` list
- [ ] Image size is reasonable (~200-350MB)

### Container Runtime
- [ ] `docker-compose up -d` starts successfully
- [ ] Container shows as "Up" in `docker-compose ps`
- [ ] Container shows as "healthy" after 40 seconds
- [ ] No errors in `docker-compose logs`

### Application Endpoints
- [ ] `/health` returns JSON with `env_key_set: true`
- [ ] `/` (home page) loads in browser
- [ ] `/style1` loads successfully
- [ ] `/style2` loads successfully
- [ ] `/style3` loads successfully

### Application Functionality
- [ ] Can submit a test story
- [ ] Story gets refined by AI
- [ ] Output shows proper HTML formatting
- [ ] URLs are preserved as clickable links
- [ ] Can download HTML source

### Container Management
- [ ] Can view logs with `docker-compose logs`
- [ ] Can access shell with `docker exec`
- [ ] Can restart container successfully
- [ ] Container auto-restarts on failure
- [ ] Can stop and start container

### Resource Management
- [ ] Memory usage is under 512MB
- [ ] CPU usage is reasonable
- [ ] No memory leaks over time
- [ ] Logs are rotating properly

---

## 🐛 Troubleshooting Common Issues

### Issue 1: Container Exits Immediately

**Check logs:**
```bash
docker-compose logs
```

**Common causes:**
- Missing `.env` file
- Invalid `OPENAI_API_KEY`
- Port already in use

### Issue 2: Health Check Failing

**Check health status:**
```bash
docker inspect success-story-refiner --format='{{json .State.Health}}'
```

**Test health endpoint manually:**
```bash
curl -v http://localhost:5000/health
```

**Common causes:**
- Application not starting properly
- Port binding issue
- Health check timing issue (wait 40 seconds)

### Issue 3: Cannot Access Application

**Check if port is listening:**
```bash
# Windows
netstat -an | findstr :5000

# Expected: LISTENING on 0.0.0.0:5000
```

**Check container network:**
```bash
docker port success-story-refiner
```

**Common causes:**
- Firewall blocking port 5000
- Port already in use by another application
- Container not running

### Issue 4: API Key Not Working

**Verify API key in container:**
```bash
docker exec success-story-refiner printenv OPENAI_API_KEY
```

**Check health endpoint:**
```bash
curl http://localhost:5000/health
```

**Common causes:**
- API key not set in `.env`
- Typo in `.env` file
- `.env` file in wrong directory

---

## 📊 Expected Results Summary

### Successful Build
```
✅ Build completes in 2-5 minutes
✅ Image size: ~200-350 MB
✅ No build errors or warnings
✅ All layers cached for subsequent builds
```

### Successful Runtime
```
✅ Container starts in 5-10 seconds
✅ Health check passes after 40 seconds
✅ Application accessible on http://localhost:5000
✅ Memory usage: 100-300 MB (depending on load)
✅ CPU usage: 1-5% (idle), 10-30% (during requests)
```

### Successful API Calls
```
✅ /health returns {"env_key_set":true,...}
✅ Home page loads in < 1 second
✅ Story refinement completes in 5-15 seconds
✅ No timeout errors
✅ Proper HTML output generated
```

---

## 🎯 Quick Test Script (PowerShell)

Save this as `test-docker.ps1`:

```powershell
# Docker Test Script
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Docker Testing Script" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

# Test 1: Docker version
Write-Host "`n[Test 1] Checking Docker version..." -ForegroundColor Yellow
docker --version

# Test 2: Check if container is running
Write-Host "`n[Test 2] Checking container status..." -ForegroundColor Yellow
docker-compose ps

# Test 3: Check container health
Write-Host "`n[Test 3] Checking container health..." -ForegroundColor Yellow
docker inspect success-story-refiner --format='{{.State.Health.Status}}'

# Test 4: Test health endpoint
Write-Host "`n[Test 4] Testing health endpoint..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri http://localhost:5000/health -UseBasicParsing
    Write-Host "✅ Health endpoint working" -ForegroundColor Green
    Write-Host $response.Content
} catch {
    Write-Host "❌ Health endpoint failed" -ForegroundColor Red
    Write-Host $_.Exception.Message
}

# Test 5: Test home page
Write-Host "`n[Test 5] Testing home page..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri http://localhost:5000 -UseBasicParsing
    if ($response.StatusCode -eq 200) {
        Write-Host "✅ Home page accessible" -ForegroundColor Green
    }
} catch {
    Write-Host "❌ Home page failed" -ForegroundColor Red
    Write-Host $_.Exception.Message
}

# Test 6: Check logs for errors
Write-Host "`n[Test 6] Checking logs for errors..." -ForegroundColor Yellow
$logs = docker-compose logs --tail=20
if ($logs -match "error|Error|ERROR|exception|Exception") {
    Write-Host "⚠️ Errors found in logs" -ForegroundColor Yellow
} else {
    Write-Host "✅ No errors in recent logs" -ForegroundColor Green
}

# Test 7: Resource usage
Write-Host "`n[Test 7] Checking resource usage..." -ForegroundColor Yellow
docker stats success-story-refiner --no-stream --format "table {{.Container}}\t{{.CPUPerc}}\t{{.MemUsage}}"

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "Testing Complete!" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
```

**Run the test script:**
```powershell
.\test-docker.ps1
```

---

## 📞 Getting Help

If tests fail:

1. **Check logs first:**
   ```bash
   docker-compose logs --tail=100
   ```

2. **Verify configuration:**
   ```bash
   docker-compose config
   ```

3. **Check container details:**
   ```bash
   docker inspect success-story-refiner
   ```

4. **Test connectivity:**
   ```bash
   docker exec success-story-refiner ping -c 3 api.openai.com
   ```

5. **Review this guide's troubleshooting section**

---

## 🎉 Success Indicators

Your Docker setup is working perfectly if:

✅ All checklist items are checked  
✅ Health endpoint returns `env_key_set: true`  
✅ Can submit and refine a test story  
✅ Container stays running (doesn't restart repeatedly)  
✅ No errors in logs  
✅ Memory usage is stable  
✅ Response times are reasonable (< 15 seconds for refinement)

**Congratulations! Your Docker setup is ready for production! 🎊**

