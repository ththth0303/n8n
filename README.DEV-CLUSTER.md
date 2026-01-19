# n8n Dev Cluster với Full Enterprise License

## 🎯 Mục Đích

Setup này dùng để **test và phát triển** n8n cluster với full enterprise features mà không cần license thật.

## ✨ Features

- ✅ **Full Enterprise License** (via `N8N_DEV_FULL_LICENSE=true`)
- ✅ **2 Main Instances** (HA)
- ✅ **2 Worker Instances** (Job Queue)
- ✅ **4 Runner Containers** (Code Execution)
- ✅ **PostgreSQL** (Database)
- ✅ **Redis** (Queue Backend)
- ✅ **NGINX** (Load Balancer)

## 🚀 Quick Start

### 1. Start Cluster

```bash
# Start all services
docker-compose -f docker-compose.dev-cluster.yml up -d

# View logs
docker-compose -f docker-compose.dev-cluster.yml logs -f

# Check status
docker-compose -f docker-compose.dev-cluster.yml ps
```

### 2. Access n8n

- **URL**: http://localhost:8080
- **Initial Setup**: Tạo owner account lần đầu tiên

### 3. Verify Cluster

```bash
# Check main instances
curl http://localhost:8080/healthz

# Check specific instance
docker-compose -f docker-compose.dev-cluster.yml exec n8n_main1 wget -qO- http://localhost:5678/healthz

# Check workers
docker-compose -f docker-compose.dev-cluster.yml exec n8n_worker1 wget -qO- http://localhost:5678/healthz/readiness
```

## 📊 Services

### Main Instances

- **n8n_main1**: Port 5678 (internal)
- **n8n_main2**: Port 5678 (internal)
- **Access**: Via NGINX on port 8080

### Worker Instances

- **n8n_worker1**: Processes workflows from queue
- **n8n_worker2**: Processes workflows from queue

### Task Runners

- **n8n_runners_main1**: Connected to main1
- **n8n_runners_main2**: Connected to main2
- **n8n_runners_worker1**: Connected to worker1
- **n8n_runners_worker2**: Connected to worker2

### Infrastructure

- **PostgreSQL**: Port 5432
- **Redis**: Port 6379
- **NGINX**: Port 8080

## 🔍 Monitoring

### View Logs

```bash
# All services
docker-compose -f docker-compose.dev-cluster.yml logs -f

# Specific service
docker-compose -f docker-compose.dev-cluster.yml logs -f n8n_main1

# Last 100 lines
docker-compose -f docker-compose.dev-cluster.yml logs --tail=100 n8n_main1
```

### Check Health

```bash
# Main instances
docker-compose -f docker-compose.dev-cluster.yml exec n8n_main1 wget -qO- http://localhost:5678/healthz
docker-compose -f docker-compose.dev-cluster.yml exec n8n_main2 wget -qO- http://localhost:5678/healthz

# Workers
docker-compose -f docker-compose.dev-cluster.yml exec n8n_worker1 wget -qO- http://localhost:5678/healthz/readiness
docker-compose -f docker-compose.dev-cluster.yml exec n8n_worker2 wget -qO- http://localhost:5678/healthz/readiness

# Database
docker-compose -f docker-compose.dev-cluster.yml exec postgres pg_isready -U n8n

# Redis
docker-compose -f docker-compose.dev-cluster.yml exec redis redis-cli ping
```

### Check License

```bash
# Check license status in logs
docker-compose -f docker-compose.dev-cluster.yml logs n8n_main1 | grep -i license

# Should see: "🔧 DEV MODE: Feature ... enabled via N8N_DEV_FULL_LICENSE"
```

## 🧪 Testing Cluster

### 1. Test Load Balancing

```bash
# Make multiple requests - should be distributed
for i in {1..10}; do
  curl -s http://localhost:8080/healthz | head -1
done
```

### 2. Test Workflow Execution

1. Create a workflow in n8n UI
2. Activate workflow
3. Check which worker processes it:
   ```bash
   docker-compose -f docker-compose.dev-cluster.yml logs n8n_worker1 | grep "Executing workflow"
   docker-compose -f docker-compose.dev-cluster.yml logs n8n_worker2 | grep "Executing workflow"
   ```

### 3. Test Code Execution (Runners)

1. Create a workflow with Code Node (JavaScript or Python)
2. Execute workflow
3. Check runner logs:
   ```bash
   docker-compose -f docker-compose.dev-cluster.yml logs n8n_runners_main1
   ```

### 4. Test High Availability

```bash
# Stop one main instance
docker-compose -f docker-compose.dev-cluster.yml stop n8n_main1

# n8n should still be accessible via main2
curl http://localhost:8080/healthz

# Restart main1
docker-compose -f docker-compose.dev-cluster.yml start n8n_main1
```

## 🔧 Configuration

### Environment Variables

Tất cả config đã được set trong `docker-compose.dev-cluster.yml`:

- **N8N_DEV_FULL_LICENSE=true**: Enable all enterprise features
- **N8N_MULTI_MAIN_SETUP_ENABLED=true**: Enable multi-main
- **EXECUTIONS_MODE=queue**: Queue mode
- **N8N_RUNNERS_ENABLED=true**: Enable task runners

### Customize

Để thay đổi config, edit `docker-compose.dev-cluster.yml` và restart:

```bash
docker-compose -f docker-compose.dev-cluster.yml up -d
```

## 🛠️ Maintenance

### Stop Cluster

```bash
docker-compose -f docker-compose.dev-cluster.yml down
```

### Stop và Remove Volumes

```bash
docker-compose -f docker-compose.dev-cluster.yml down -v
```

### Restart Service

```bash
docker-compose -f docker-compose.dev-cluster.yml restart n8n_main1
```

### Update Images

```bash
docker-compose -f docker-compose.dev-cluster.yml pull
docker-compose -f docker-compose.dev-cluster.yml up -d
```

## 📋 Verify Enterprise Features

Với `N8N_DEV_FULL_LICENSE=true`, tất cả enterprise features đã được enable:

- ✅ Multiple Main Instances
- ✅ Log Streaming
- ✅ Advanced Permissions
- ✅ Source Control
- ✅ Variables
- ✅ External Secrets
- ✅ AI Builder
- ✅ And more...

Check trong n8n UI để verify các features này.

## 🐛 Troubleshooting

### Services không start

```bash
# Check logs
docker-compose -f docker-compose.dev-cluster.yml logs

# Check specific service
docker-compose -f docker-compose.dev-cluster.yml logs n8n_main1
```

### Database connection issues

```bash
# Test PostgreSQL
docker-compose -f docker-compose.dev-cluster.yml exec postgres psql -U n8n -d n8n -c "SELECT 1;"
```

### Redis connection issues

```bash
# Test Redis
docker-compose -f docker-compose.dev-cluster.yml exec redis redis-cli ping
```

### Runners không connect

```bash
# Check runner logs
docker-compose -f docker-compose.dev-cluster.yml logs n8n_runners_main1

# Check Task Broker
docker-compose -f docker-compose.dev-cluster.yml logs n8n_main1 | grep -i broker
```

### License issues

```bash
# Check license logs
docker-compose -f docker-compose.dev-cluster.yml logs n8n_main1 | grep -i "DEV MODE"

# Should see messages like:
# "🔧 DEV MODE: Feature ... enabled via N8N_DEV_FULL_LICENSE"
```

## 📚 Next Steps

1. **Test Workflows**: Tạo và test workflows
2. **Test Code Nodes**: Test JavaScript và Python code execution
3. **Test Load Balancing**: Verify requests được distribute
4. **Test HA**: Stop một instance và verify failover
5. **Monitor**: Watch logs và metrics

## ⚠️ Important Notes

- **Development Only**: Setup này chỉ dùng cho dev/testing
- **No SSL**: HTTP only (port 8080)
- **Simple Passwords**: Dùng strong passwords cho production
- **Local Images**: Có thể thay `latest` bằng `local` nếu build từ source

## 🎯 Production Migration

Khi ready cho production:
1. Use `docker-compose.production.yml`
2. Set proper environment variables
3. Use real Enterprise license
4. Enable SSL/TLS
5. Use strong passwords
6. Setup monitoring và backups

