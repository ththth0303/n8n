# Docker Image Build Summary

## ✅ Build Hoàn Thành

Docker images đã được build thành công:

### Images Created

1. **n8nio/n8n:local**
   - Size: ~1.06GB
   - Main n8n application
   - Contains all compiled packages

2. **n8nio/runners:local**
   - Size: ~340MB
   - Task runners for code execution
   - Used for running user code in workflows

## 🚀 Sử Dụng Images

### Run n8n Image

```bash
# Basic run
docker run -it --rm \
  --name n8n \
  -p 5678:5678 \
  -v n8n_data:/home/node/.n8n \
  n8nio/n8n:local

# Access: http://localhost:5678
```

### Run với PostgreSQL

```bash
docker run -it --rm \
  --name n8n \
  -p 5678:5678 \
  -e DB_TYPE=postgresdb \
  -e DB_POSTGRESDB_HOST=postgres \
  -e DB_POSTGRESDB_DATABASE=n8n \
  -e DB_POSTGRESDB_USER=n8n \
  -e DB_POSTGRESDB_PASSWORD=password \
  -v n8n_data:/home/node/.n8n \
  n8nio/n8n:local
```

### Run với Full Enterprise License

```bash
# Load environment variables
source .env.full-enterprise

# Run với env vars
docker run -it --rm \
  --name n8n \
  -p 5678:5678 \
  -v n8n_data:/home/node/.n8n \
  -e N8N_DEV_FULL_LICENSE=true \
  -e N8N_DEV_FEATURES="..." \
  n8nio/n8n:local
```

## 📋 Tag và Push Images

### Tag cho Production

```bash
# Tag với version
docker tag n8nio/n8n:local n8nio/n8n:2.1.1
docker tag n8nio/n8n:local n8nio/n8n:latest

# Tag runners
docker tag n8nio/runners:local n8nio/runners:2.1.1
docker tag n8nio/runners:local n8nio/runners:latest
```

### Push to Registry

```bash
# Login to registry
docker login registry.example.com

# Push images
docker push registry.example.com/n8n:2.1.1
docker push registry.example.com/n8n:latest
docker push registry.example.com/runners:2.1.1
```

## 🔍 Verify Images

```bash
# List images
docker images | grep n8nio

# Inspect image
docker inspect n8nio/n8n:local

# Check image layers
docker history n8nio/n8n:local
```

## 📊 Build Information

- **Build Time**: Check `/tmp/n8n-docker-build.log`
- **Build Date**: $(date)
- **n8n Version**: 2.1.1
- **Node Version**: 22.21.1
- **Base Image**: n8nio/base:22.21.1

## 🎯 Next Steps

1. **Test Image Locally**: Run và test các tính năng
2. **Tag với Version**: Tag images với version chính xác
3. **Push to Registry**: Push lên registry nếu cần
4. **Deploy**: Deploy lên production environment

## 📝 Notes

- Images được build từ production build trong `compiled/`
- Runners image được build từ `dist/task-runner-javascript/`
- Images sử dụng multi-stage build để giảm size
- Base image: `n8nio/base:22.21.1`

