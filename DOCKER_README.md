# Docker Deployment Guide

This guide provides instructions for building and running the Success Story Refiner application using Docker and Docker Compose.

## 📋 Prerequisites

- **Docker** (version 20.10+)
- **Docker Compose** (version 2.0+)
- **OpenAI API Key** (Get one from [OpenAI Platform](https://platform.openai.com/api-keys))

## 🔧 Setup

### 1. Environment Configuration

Create a `.env` file in the project root directory:

```bash
cp .env.example .env
```

Then edit `.env` and add your OpenAI API key:

```env
OPENAI_API_KEY=your-actual-api-key-here
LLM_MODEL=gpt-4o-mini
LLM_TEMPERATURE=0.2
PORT=5000
DEBUG=0
```

**⚠️ Important**: Never commit the `.env` file to version control. It contains sensitive information.

## 🐳 Docker Build and Run Commands

### Option 1: Using Docker Compose (Recommended)

Docker Compose simplifies the build and run process.

#### Build the Image

```bash
docker-compose build
```

#### Run the Container

```bash
docker-compose up
```

#### Run in Detached Mode (Background)

```bash
docker-compose up -d
```

#### View Logs

```bash
# Follow logs in real-time
docker-compose logs -f

# View last 100 lines
docker-compose logs --tail=100
```

#### Stop the Container

```bash
docker-compose down
```

#### Stop and Remove Volumes

```bash
docker-compose down -v
```

#### Rebuild and Restart

```bash
# Rebuild the image and restart
docker-compose up --build -d
```

### Option 2: Using Docker CLI Directly

If you prefer using Docker commands directly without Compose:

#### Build the Image

```bash
docker build -t success-story-refiner:latest .
```

#### Run the Container

```bash
docker run -d \
  --name success-story-refiner \
  -p 5000:5000 \
  --env-file .env \
  --restart unless-stopped \
  success-story-refiner:latest
```

#### With Manual Environment Variables

```bash
docker run -d \
  --name success-story-refiner \
  -p 5000:5000 \
  -e OPENAI_API_KEY=your-api-key-here \
  -e LLM_MODEL=gpt-4o-mini \
  -e LLM_TEMPERATURE=0.2 \
  -e PORT=5000 \
  --restart unless-stopped \
  success-story-refiner:latest
```

#### View Logs

```bash
# Follow logs
docker logs -f success-story-refiner

# View last 100 lines
docker logs --tail=100 success-story-refiner
```

#### Stop the Container

```bash
docker stop success-story-refiner
```

#### Remove the Container

```bash
docker rm success-story-refiner
```

#### Stop and Remove in One Command

```bash
docker rm -f success-story-refiner
```

## 🔍 Verification

### Check Container Status

```bash
# Using Docker Compose
docker-compose ps

# Using Docker CLI
docker ps
```

### Check Health Status

```bash
# Using curl
curl http://localhost:5000/health

# Using PowerShell (Windows)
Invoke-WebRequest -Uri http://localhost:5000/health

# Expected response:
# {"env_key_set":true,"dotenv_path":"","model":"gpt-4o-mini"}
```

### Access the Application

Open your browser and navigate to:
- **Application**: http://localhost:5000
- **Health Check**: http://localhost:5000/health

## 🛠️ Advanced Docker Commands

### Interactive Shell Access

```bash
# Using Docker Compose
docker-compose exec success-story-refiner /bin/bash

# Using Docker CLI
docker exec -it success-story-refiner /bin/bash
```

### View Container Resource Usage

```bash
docker stats success-story-refiner
```

### Inspect Container

```bash
docker inspect success-story-refiner
```

### View Container Processes

```bash
# Using Docker Compose
docker-compose top

# Using Docker CLI
docker top success-story-refiner
```

## 🔄 Update and Redeploy

### Update Application Code

After making changes to your code:

```bash
# Using Docker Compose
docker-compose down
docker-compose build --no-cache
docker-compose up -d

# Using Docker CLI
docker stop success-story-refiner
docker rm success-story-refiner
docker build --no-cache -t success-story-refiner:latest .
docker run -d --name success-story-refiner -p 5000:5000 --env-file .env success-story-refiner:latest
```

## 🐛 Troubleshooting

### Port Already in Use

If port 5000 is already in use:

**Option 1: Use a different port**

Edit `docker-compose.yml`:
```yaml
ports:
  - "8000:5000"  # Host port 8000 -> Container port 5000
```

Or for Docker CLI:
```bash
docker run -d --name success-story-refiner -p 8000:5000 --env-file .env success-story-refiner:latest
```

**Option 2: Kill the process using port 5000**

```bash
# Windows
netstat -ano | findstr :5000
taskkill /PID <process_id> /F

# Linux/macOS
lsof -ti:5000 | xargs kill -9
```

### Container Exits Immediately

Check logs to see what went wrong:

```bash
# Using Docker Compose
docker-compose logs

# Using Docker CLI
docker logs success-story-refiner
```

### API Key Not Working

Verify your API key is correctly set:

```bash
# Check environment variable inside container
docker exec success-story-refiner printenv OPENAI_API_KEY
```

### Build Fails

Try building without cache:

```bash
# Using Docker Compose
docker-compose build --no-cache

# Using Docker CLI
docker build --no-cache -t success-story-refiner:latest .
```

### Health Check Failing

Check if the application is responding:

```bash
# Using curl
curl -v http://localhost:5000/health

# View detailed container health status
docker inspect success-story-refiner | grep -A 10 Health
```

## 🏗️ Best Practices Implemented

### Security
- ✅ **Non-root user**: Application runs as user `appuser` (UID 1000)
- ✅ **No sensitive data**: `.env` file excluded from Docker image
- ✅ **Minimal base image**: Using Python slim image
- ✅ **Read-only filesystem**: Application doesn't write to disk

### Performance
- ✅ **Multi-stage build**: Smaller final image size
- ✅ **Layer caching**: Dependencies cached separately from code
- ✅ **Resource limits**: CPU and memory limits defined
- ✅ **Health checks**: Automatic health monitoring

### Maintainability
- ✅ **`.dockerignore`**: Excludes unnecessary files
- ✅ **Environment variables**: Configurable via `.env` file
- ✅ **Logging**: JSON logging with rotation
- ✅ **Restart policy**: Auto-restart on failure

## 📊 Image Information

### View Image Details

```bash
# List images
docker images | grep success-story-refiner

# View image size
docker images success-story-refiner:latest

# View image history
docker history success-story-refiner:latest
```

### Expected Image Size

Approximately **200-300 MB** (optimized with slim base image and multi-stage build)

## 🌐 Production Deployment

### Environment-Specific Configurations

For production, create separate environment files:

```bash
# .env.production
OPENAI_API_KEY=prod-api-key-here
LLM_MODEL=gpt-4o-mini
LLM_TEMPERATURE=0.2
PORT=5000
DEBUG=0
```

Then run:

```bash
docker-compose --env-file .env.production up -d
```

### Use a Reverse Proxy

For production, use nginx or traefik as a reverse proxy:

```yaml
# Example nginx configuration
server {
    listen 80;
    server_name yourdomain.com;

    location / {
        proxy_pass http://localhost:5000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
}
```

## 📦 Export and Import Docker Images

### Export Image

```bash
docker save success-story-refiner:latest | gzip > success-story-refiner.tar.gz
```

### Import Image

```bash
docker load < success-story-refiner.tar.gz
```

## 🔐 Security Scanning

Scan your Docker image for vulnerabilities:

```bash
# Using Docker Scout (built into Docker Desktop)
docker scout cves success-story-refiner:latest

# Using Trivy
trivy image success-story-refiner:latest
```

## 📝 Quick Reference

### Most Common Commands

```bash
# Start application
docker-compose up -d

# View logs
docker-compose logs -f

# Stop application
docker-compose down

# Restart application
docker-compose restart

# Rebuild and restart
docker-compose up --build -d

# Check status
docker-compose ps

# View resource usage
docker stats success-story-refiner
```

## 🎯 Next Steps

1. **Test the application**: Visit http://localhost:5000
2. **Monitor logs**: Ensure no errors in the logs
3. **Check health**: Verify `/health` endpoint returns success
4. **Test with story**: Submit a success story and verify output
5. **Scale (optional)**: Use Docker Swarm or Kubernetes for scaling

## 📞 Support

If you encounter issues:
1. Check the **Troubleshooting** section above
2. Review container logs: `docker-compose logs`
3. Verify `.env` configuration
4. Ensure OpenAI API key is valid
5. Check Docker and Docker Compose versions

---

**Happy Dockerizing! 🐳**

