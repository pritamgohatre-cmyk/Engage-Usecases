# Docker Commands Quick Reference

## 🚀 Quick Start

```bash
# 1. Create .env file with your OpenAI API key
echo "OPENAI_API_KEY=your-key-here" > .env

# 2. Build and run with Docker Compose (RECOMMENDED)
docker-compose up -d

# 3. Access the application
# Open browser: http://localhost:5000
```

---

## 📦 Docker Compose Commands

### Build
```bash
# Build the image
docker-compose build

# Build without cache (force rebuild)
docker-compose build --no-cache

# Build with specific compose file
docker-compose -f docker-compose.yml build
```

### Run
```bash
# Start in foreground (see logs)
docker-compose up

# Start in background (detached)
docker-compose up -d

# Build and start
docker-compose up --build

# Build and start in background
docker-compose up --build -d
```

### Stop and Remove
```bash
# Stop containers
docker-compose stop

# Stop and remove containers
docker-compose down

# Stop, remove containers, and volumes
docker-compose down -v

# Force remove everything
docker-compose down -v --remove-orphans
```

### Logs
```bash
# View logs (real-time)
docker-compose logs -f

# View last 100 lines
docker-compose logs --tail=100

# View logs for specific service
docker-compose logs -f success-story-refiner
```

### Status and Info
```bash
# Check container status
docker-compose ps

# View running processes
docker-compose top

# View configuration
docker-compose config
```

### Restart
```bash
# Restart all services
docker-compose restart

# Restart specific service
docker-compose restart success-story-refiner
```

---

## 🐳 Docker CLI Commands

### Build
```bash
# Build image
docker build -t success-story-refiner:latest .

# Build without cache
docker build --no-cache -t success-story-refiner:latest .

# Build with custom tag
docker build -t success-story-refiner:v1.0.0 .
```

### Run
```bash
# Run with .env file
docker run -d \
  --name success-story-refiner \
  -p 5000:5000 \
  --env-file .env \
  --restart unless-stopped \
  success-story-refiner:latest

# Run with inline environment variables
docker run -d \
  --name success-story-refiner \
  -p 5000:5000 \
  -e OPENAI_API_KEY=your-key \
  -e LLM_MODEL=gpt-4o-mini \
  -e LLM_TEMPERATURE=0.2 \
  -e PORT=5000 \
  --restart unless-stopped \
  success-story-refiner:latest

# Run with custom port
docker run -d \
  --name success-story-refiner \
  -p 8080:5000 \
  --env-file .env \
  success-story-refiner:latest

# Run in foreground (see logs)
docker run --rm \
  --name success-story-refiner \
  -p 5000:5000 \
  --env-file .env \
  success-story-refiner:latest
```

### Stop and Remove
```bash
# Stop container
docker stop success-story-refiner

# Start stopped container
docker start success-story-refiner

# Restart container
docker restart success-story-refiner

# Remove container
docker rm success-story-refiner

# Force remove running container
docker rm -f success-story-refiner

# Remove all stopped containers
docker container prune
```

### Logs
```bash
# View logs (real-time)
docker logs -f success-story-refiner

# View last 100 lines
docker logs --tail=100 success-story-refiner

# View logs since timestamp
docker logs --since 30m success-story-refiner

# View logs with timestamps
docker logs -t success-story-refiner
```

### Inspect and Debug
```bash
# Execute command in running container
docker exec -it success-story-refiner /bin/bash

# Run command as root
docker exec -it -u root success-story-refiner /bin/bash

# View container details
docker inspect success-story-refiner

# View container processes
docker top success-story-refiner

# View container stats
docker stats success-story-refiner

# View port mappings
docker port success-story-refiner
```

---

## 🔍 Image Management

```bash
# List all images
docker images

# List specific image
docker images success-story-refiner

# Remove image
docker rmi success-story-refiner:latest

# Remove unused images
docker image prune

# Remove all unused images
docker image prune -a

# View image history
docker history success-story-refiner:latest

# Tag image
docker tag success-story-refiner:latest success-story-refiner:v1.0.0
```

---

## 📤 Export and Import

```bash
# Save image to tar file
docker save success-story-refiner:latest -o success-story-refiner.tar

# Save image to compressed tar
docker save success-story-refiner:latest | gzip > success-story-refiner.tar.gz

# Load image from tar file
docker load -i success-story-refiner.tar

# Load from compressed tar
gunzip -c success-story-refiner.tar.gz | docker load

# Export container filesystem
docker export success-story-refiner -o container.tar

# Import container filesystem
docker import container.tar success-story-refiner:imported
```

---

## 🧹 Cleanup Commands

```bash
# Remove all stopped containers
docker container prune

# Remove all unused images
docker image prune -a

# Remove all unused volumes
docker volume prune

# Remove all unused networks
docker network prune

# Remove everything unused (containers, images, volumes, networks)
docker system prune -a --volumes

# View disk usage
docker system df
```

---

## 🔐 Security Scanning

```bash
# Scan with Docker Scout
docker scout cves success-story-refiner:latest

# Scan with Trivy (if installed)
trivy image success-story-refiner:latest

# Scan for vulnerabilities with detailed output
trivy image --severity HIGH,CRITICAL success-story-refiner:latest
```

---

## 🌐 Network Commands

```bash
# List networks
docker network ls

# Inspect network
docker network inspect app-network

# Create network
docker network create app-network

# Remove network
docker network rm app-network

# Connect container to network
docker network connect app-network success-story-refiner

# Disconnect container from network
docker network disconnect app-network success-story-refiner
```

---

## 📊 Monitoring

```bash
# View resource usage (CPU, Memory, Network)
docker stats success-story-refiner

# View all container stats
docker stats

# View events
docker events

# View events for specific container
docker events --filter container=success-story-refiner
```

---

## 🧪 Testing

```bash
# Test health endpoint
curl http://localhost:5000/health

# Test health endpoint (PowerShell)
Invoke-WebRequest -Uri http://localhost:5000/health

# Test with verbose output
curl -v http://localhost:5000/health

# Expected response:
# {"env_key_set":true,"dotenv_path":"","model":"gpt-4o-mini"}
```

---

## 🔄 Update Workflow

```bash
# 1. Stop current container
docker-compose down

# 2. Pull latest code (if from git)
git pull

# 3. Rebuild image
docker-compose build --no-cache

# 4. Start new container
docker-compose up -d

# 5. View logs to verify
docker-compose logs -f
```

---

## 🚨 Troubleshooting Commands

```bash
# Check container status
docker ps -a

# Check container logs
docker logs --tail=50 success-story-refiner

# Check container health
docker inspect --format='{{json .State.Health}}' success-story-refiner

# Check environment variables
docker exec success-story-refiner printenv

# Check specific environment variable
docker exec success-story-refiner printenv OPENAI_API_KEY

# Test network connectivity
docker exec success-story-refiner ping -c 3 api.openai.com

# Check running processes
docker exec success-story-refiner ps aux

# Check port bindings
docker port success-story-refiner

# Check disk usage
docker exec success-story-refiner df -h
```

---

## 🎯 Common Scenarios

### Scenario 1: Fresh Start
```bash
docker-compose down -v
docker-compose build --no-cache
docker-compose up -d
docker-compose logs -f
```

### Scenario 2: Quick Restart
```bash
docker-compose restart
docker-compose logs -f
```

### Scenario 3: Update Code and Redeploy
```bash
# Pull latest changes
git pull

# Rebuild and restart
docker-compose up --build -d

# Check logs
docker-compose logs -f
```

### Scenario 4: Debug Application
```bash
# Access container shell
docker-compose exec success-story-refiner /bin/bash

# Check application files
ls -la

# Check environment
printenv

# Exit shell
exit
```

### Scenario 5: Change Port
```bash
# Edit docker-compose.yml, change ports to "8080:5000"
# Then restart
docker-compose down
docker-compose up -d
```

### Scenario 6: View Real-time Logs
```bash
# Watch logs from all services
docker-compose logs -f --tail=100
```

---

## 📝 Environment Variables

```bash
# View all environment variables in container
docker exec success-story-refiner env

# Set environment variable for docker run
docker run -e VAR_NAME=value ...

# Use environment file
docker run --env-file .env ...

# Check specific variable
docker exec success-story-refiner printenv OPENAI_API_KEY
```

---

## 🏷️ Tagging and Versioning

```bash
# Tag current image
docker tag success-story-refiner:latest success-story-refiner:v1.0.0

# Build with version tag
docker build -t success-story-refiner:v1.0.0 .

# List all tags
docker images success-story-refiner

# Push to registry (if applicable)
docker push your-registry/success-story-refiner:v1.0.0
```

---

## 💡 Best Practices

1. **Always use `.env` file** for sensitive data (never hardcode in compose file)
2. **Use Docker Compose** for easier management
3. **Run in detached mode** (`-d`) for production
4. **Monitor logs regularly** with `docker-compose logs -f`
5. **Clean up regularly** with `docker system prune`
6. **Use health checks** to ensure service availability
7. **Limit resources** in production (CPU, memory)
8. **Use versioned tags** instead of `latest` in production
9. **Backup volumes** before major changes
10. **Test locally** before deploying to production

---

## 🆘 Emergency Commands

```bash
# Stop all containers immediately
docker stop $(docker ps -q)

# Remove all containers
docker rm -f $(docker ps -aq)

# Remove all images
docker rmi -f $(docker images -q)

# Full system cleanup (DANGER: removes everything)
docker system prune -a --volumes -f
```

---

## 📚 Additional Resources

- [Docker Documentation](https://docs.docker.com/)
- [Docker Compose Documentation](https://docs.docker.com/compose/)
- [FastAPI Documentation](https://fastapi.tiangolo.com/)
- [Best Practices for Dockerfile](https://docs.docker.com/develop/dev-best-practices/)

---

**Need help? Check logs first: `docker-compose logs -f`** 📋

