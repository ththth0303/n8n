# Healthcheck Cluster n8n

## 📋 Tổng Quan

Scripts để healthcheck và monitor n8n cluster, xem các thành phần nào đang chạy và số lượng.

## 🔧 Scripts Available

### 1. Full Healthcheck

**File:** `scripts/healthcheck-cluster.sh`

**Usage:**
```bash
./scripts/healthcheck-cluster.sh [docker-compose-file]
```

**Output:**
- Services status (tất cả containers)
- Service counts (Main, Worker, Runner, Infrastructure)
- Health checks (chi tiết từng service)
- Summary (healthy/unhealthy counts)
- Access URL

**Example:**
```bash
./scripts/healthcheck-cluster.sh docker-compose.dev-cluster.yml
```

### 2. Quick Healthcheck

**File:** `scripts/quick-healthcheck.sh`

**Usage:**
```bash
./scripts/quick-healthcheck.sh [docker-compose-file]
```

**Output:**
- Component counts (ngắn gọn)
- Health summary
- Access status

**Example:**
```bash
./scripts/quick-healthcheck.sh docker-compose.dev-cluster.yml
```

### 3. JSON Healthcheck

**File:** `scripts/healthcheck-json.sh`

**Usage:**
```bash
./scripts/healthcheck-json.sh [docker-compose-file]
```

**Output:**
- JSON format (cho monitoring tools)
- Component counts và health status
- Cluster status (healthy/degraded)

**Example:**
```bash
./scripts/healthcheck-json.sh docker-compose.dev-cluster.yml | jq
```

## 📊 Output Examples

### Full Healthcheck

```
🔍 n8n Cluster Health Check
================================

📋 Using: docker-compose.dev-cluster.yml

📊 Services Status:
-------------------
NAME                      STATUS                    IMAGE
n8n-dev-main-1            Up (healthy)              n8nio/n8n:local
n8n-dev-main-2            Up (healthy)              n8nio/n8n:local
...

📈 Service Counts:
------------------
   Main Instances: 2
   Worker Instances: 2
   Runner Containers: 4
   PostgreSQL: 1
   Redis: 1
   NGINX: 1

🏥 Health Checks:
-----------------
   ✅ PostgreSQL: Healthy
   ✅ Redis: Healthy
   Main Instances:
      ✅ n8n_main1: Healthy
      ✅ n8n_main2: Healthy
   ...

📊 Summary:
-----------
   Total Services: 11
   Healthy Mains: 2 / 2
   Ready Workers: 2 / 2
   Running Runners: 4 / 4

🌐 Access:
   http://localhost:8080
```

### Quick Healthcheck

```
🔍 Quick Cluster Status
======================

📊 Components:
   Main Instances: 2
   Worker Instances: 2
   Runner Containers: 4

🏥 Health:
   ✅ Healthy: 4
   ❌ Unhealthy: 0

🌐 Access: http://localhost:8080 ✅
```

### JSON Healthcheck

```json
{
  "cluster": {
    "components": {
      "main_instances": {
        "total": 2,
        "healthy": 2,
        "unhealthy": 0
      },
      "worker_instances": {
        "total": 2,
        "ready": 2,
        "not_ready": 0
      },
      "runner_containers": {
        "total": 4,
        "running": 4,
        "stopped": 0
      }
    },
    "status": "healthy",
    "access": "http://localhost:8080"
  }
}
```

## 🔍 Manual Healthcheck

### Check Services

```bash
# List all services
docker-compose -f docker-compose.dev-cluster.yml ps

# Count by type
docker-compose -f docker-compose.dev-cluster.yml ps --services | grep main | wc -l
docker-compose -f docker-compose.dev-cluster.yml ps --services | grep worker | wc -l
docker-compose -f docker-compose.dev-cluster.yml ps --services | grep runners | wc -l
```

### Check Health

```bash
# Main instance
docker-compose -f docker-compose.dev-cluster.yml exec n8n_main1 wget -qO- http://localhost:5678/healthz

# Worker
docker-compose -f docker-compose.dev-cluster.yml exec n8n_worker1 wget -qO- http://localhost:5678/healthz/readiness

# PostgreSQL
docker-compose -f docker-compose.dev-cluster.yml exec postgres pg_isready -U n8n

# Redis
docker-compose -f docker-compose.dev-cluster.yml exec redis redis-cli ping
```

### Check Load Balancer

```bash
# NGINX health
curl http://localhost:8080/healthz

# Check which instance served the request
for i in {1..5}; do
  curl -s http://localhost:8080/healthz | jq -r '.instance // "unknown"'
done
```

## 📈 Monitoring

### Continuous Monitoring

```bash
# Watch healthcheck every 30 seconds
watch -n 30 ./scripts/quick-healthcheck.sh docker-compose.dev-cluster.yml
```

### Log to File

```bash
# Log healthcheck results
./scripts/healthcheck-json.sh docker-compose.dev-cluster.yml >> healthcheck.log
```

### Integration với Monitoring Tools

```bash
# Prometheus metrics format
./scripts/healthcheck-json.sh | jq -r '
  "n8n_main_instances_total " + (.cluster.components.main_instances.total | tostring),
  "n8n_main_instances_healthy " + (.cluster.components.main_instances.healthy | tostring),
  "n8n_worker_instances_total " + (.cluster.components.worker_instances.total | tostring),
  "n8n_worker_instances_ready " + (.cluster.components.worker_instances.ready | tostring)
'
```

## 🎯 Use Cases

### 1. Quick Status Check

```bash
./scripts/quick-healthcheck.sh
```

### 2. Detailed Health Check

```bash
./scripts/healthcheck-cluster.sh
```

### 3. Monitoring Integration

```bash
./scripts/healthcheck-json.sh | jq
```

### 4. Alerting

```bash
# Check if cluster is healthy
STATUS=$(./scripts/healthcheck-json.sh | jq -r '.cluster.status')
if [ "$STATUS" != "healthy" ]; then
  echo "Alert: Cluster is $STATUS"
  # Send alert...
fi
```

## 🔧 Troubleshooting

### Services Not Found

```bash
# Check if docker-compose file exists
ls -la docker-compose*.yml

# Check if services are running
docker-compose -f docker-compose.dev-cluster.yml ps
```

### Health Check Fails

```bash
# Check logs
docker-compose -f docker-compose.dev-cluster.yml logs n8n_main1

# Check container status
docker-compose -f docker-compose.dev-cluster.yml ps n8n_main1
```

### Wrong Counts

```bash
# Verify service names
docker-compose -f docker-compose.dev-cluster.yml ps --services

# Check manually
docker ps --filter "name=n8n" --format "{{.Names}}"
```

## 📚 Tài Liệu Tham Khảo

- [Docker Compose CLI](https://docs.docker.com/compose/reference/)
- [n8n Health Endpoints](https://docs.n8n.io/hosting/configuration/health/)
- [Monitoring Best Practices](https://docs.n8n.io/hosting/scaling/monitoring/)

