# Task Broker và Cluster/HA trong n8n

## 🔌 N8N_RUNNERS_TASK_BROKER_URI là gì?

### Định Nghĩa

`N8N_RUNNERS_TASK_BROKER_URI` là **URI của Task Broker** chạy trên main n8n instance mà runners container cần kết nối đến.

### Format

```bash
N8N_RUNNERS_TASK_BROKER_URI=http://n8n:5679
# hoặc
N8N_RUNNERS_TASK_BROKER_URI=http://localhost:5679
# hoặc
N8N_RUNNERS_TASK_BROKER_URI=http://host.docker.internal:5679
```

### Mục Đích

- **Runners container** sử dụng URI này để:
  1. Kết nối WebSocket đến Task Broker
  2. Authenticate với auth token
  3. Nhận và thực thi tasks
  4. Gửi kết quả về

### Ví Dụ

```yaml
# docker-compose.yml
services:
  n8n:
    image: n8nio/n8n:local
    environment:
      - N8N_RUNNERS_ENABLED=true
      - N8N_RUNNERS_MODE=external
      - N8N_RUNNERS_BROKER_LISTEN_ADDRESS=0.0.0.0
      - N8N_RUNNERS_AUTH_TOKEN=secret-token
    ports:
      - "5678:5678"  # Main API
      - "5679:5679"  # Task Broker

  runners:
    image: n8nio/runners:local
    environment:
      - N8N_RUNNERS_TASK_BROKER_URI=http://n8n:5679
      - N8N_RUNNERS_AUTH_TOKEN=secret-token
    depends_on:
      - n8n
```

## 🛠️ Công Nghệ Task Broker

### Architecture

Task Broker sử dụng **hybrid HTTP + WebSocket** architecture:

```
┌─────────────────────────────────┐
│      Task Broker Server         │
│  (packages/cli/src/task-runners │
│   /task-broker/)                │
│                                 │
│  ┌──────────────────────────┐  │
│  │  HTTP Server (Express)   │  │
│  │  Port: 5679              │  │
│  │                          │  │
│  │  - /auth (POST)          │  │
│  │  - /healthz (GET)        │  │
│  │  - /_ws (WebSocket)       │  │
│  └──────────────────────────┘  │
│                                 │
│  ┌──────────────────────────┐  │
│  │  WebSocket Server (ws)   │  │
│  │  - Real-time messaging   │  │
│  │  - Heartbeat/ping-pong   │  │
│  │  - Task distribution    │  │
│  └──────────────────────────┘  │
└─────────────────────────────────┘
```

### Công Nghệ Sử Dụng

#### 1. **WebSocket (ws library)**

**File:** `packages/cli/src/task-runners/task-broker/task-broker-ws-server.ts`

- **Protocol**: WebSocket (ws:// hoặc wss://)
- **Library**: `ws` (Node.js WebSocket library)
- **Purpose**: Real-time bidirectional communication

**Features:**
- ✅ Persistent connection
- ✅ Heartbeat/ping-pong để detect connection health
- ✅ Binary và text message support
- ✅ Auto-reconnection handling

**Message Flow:**
```typescript
// Runner connects
ws://n8n:5679/_ws?id={runnerId}

// Broker sends
{ type: 'broker:inforequest' }

// Runner responds
{ 
  type: 'runner:info',
  types: ['javascript', 'python'],
  name: 'runner-1'
}

// Broker confirms
{ type: 'broker:runnerregistered' }

// Task execution
{ 
  type: 'broker:tasksettings',
  taskId: 'task-123',
  settings: { code: '...', ... }
}
```

#### 2. **HTTP Server (Express)**

**File:** `packages/cli/src/task-runners/task-broker/task-broker-server.ts`

- **Framework**: Express.js
- **Purpose**: Authentication và health checks

**Endpoints:**

1. **POST `/auth`**
   - Purpose: Tạo grant token cho runner
   - Auth: Rate limited (5 requests/second)
   - Response: `{ grantToken: "..." }`

2. **GET `/healthz`**
   - Purpose: Health check
   - Response: `{ status: "ok" }`

3. **WebSocket Upgrade `/_ws`**
   - Purpose: Upgrade HTTP connection to WebSocket
   - Auth: Token-based authentication

#### 3. **Task Broker Service**

**File:** `packages/cli/src/task-runners/task-broker/task-broker.service.ts`

**Core Components:**

- **Task Matching**: Match tasks với available runners
- **Task Queue**: Manage pending tasks và offers
- **Runner Registry**: Track connected runners
- **Timeout Management**: Handle task timeouts
- **Error Handling**: Handle task failures

**Key Methods:**

```typescript
class TaskBroker {
  // Register runner
  registerRunner(runner: TaskRunner, callback: MessageCallback)
  
  // Request task execution
  requestTask(requesterId: string, taskType: string, settings: unknown)
  
  // Handle runner messages
  onRunnerMessage(runnerId: string, message: RunnerMessage)
  
  // Task lifecycle
  taskDoneHandler(taskId: string, data: TaskResultData)
  taskErrorHandler(taskId: string, error: Error)
}
```

### Message Types

**Broker → Runner:**
- `broker:inforequest` - Request runner info
- `broker:runnerregistered` - Confirm registration
- `broker:tasksettings` - Send task to execute
- `broker:taskcancel` - Cancel task
- `broker:rpcresponse` - RPC response
- `broker:taskdataresponse` - Data response

**Runner → Broker:**
- `runner:info` - Runner capabilities
- `runner:taskoffer` - Offer to execute task
- `runner:taskaccepted` - Accept task
- `runner:taskrejected` - Reject task
- `runner:taskdone` - Task completed
- `runner:taskerror` - Task failed
- `runner:taskdatarequest` - Request workflow data
- `runner:rpc` - RPC call to main n8n

### Security

1. **Authentication Token**
   ```bash
   N8N_RUNNERS_AUTH_TOKEN=secret-token
   ```

2. **Rate Limiting**
   - 5 requests/second per endpoint

3. **WebSocket Validation**
   - Token check on upgrade
   - Runner ID validation

4. **Message Validation**
   - JSON schema validation
   - Type checking

## 🏗️ Cluster và High Availability

### ✅ n8n Hỗ Trợ Cluster/HA

n8n có **full support** cho clustering và high availability thông qua:

1. **Multiple Main Instances** (Enterprise feature)
2. **Queue Mode** với Redis
3. **Load Balancing** với NGINX/Caddy
4. **Pub/Sub** với Redis cho coordination

### Architecture

```
                    ┌─────────────┐
                    │ Load Balancer│
                    │ (NGINX/Caddy)│
                    └──────┬───────┘
                           │
        ┌──────────────────┼──────────────────┐
        │                  │                  │
   ┌────▼────┐       ┌────▼────┐       ┌────▼────┐
   │ n8n     │       │ n8n     │       │ n8n     │
   │ Main 1  │       │ Main 2  │       │ Main 3  │
   └────┬────┘       └────┬────┘       └────┬────┘
        │                 │                 │
        └─────────────────┼─────────────────┘
                          │
        ┌─────────────────┼─────────────────┐
        │                 │                 │
   ┌────▼────┐       ┌────▼────┐       ┌────▼────┐
   │ Redis   │       │PostgreSQL│       │ Workers │
   │(Queue)  │       │  (DB)    │       │         │
   └─────────┘       └──────────┘       └─────────┘
```

### 1. Multiple Main Instances

**Feature:** `feat:multipleMainInstances` (Enterprise)

**Configuration:**

```bash
# Enable multi-main
N8N_MULTI_MAIN_SETUP_ENABLED=true

# Queue mode required
EXECUTIONS_MODE=queue
QUEUE_BULL_REDIS_HOST=redis
QUEUE_BULL_REDIS_PORT=6379

# Proxy hops (for load balancer)
N8N_PROXY_HOPS=1
```

**Benefits:**
- ✅ High availability
- ✅ Load distribution
- ✅ Zero-downtime deployments
- ✅ Horizontal scaling

**Requirements:**
- Enterprise license
- Shared PostgreSQL database
- Shared Redis instance
- Load balancer (NGINX/Caddy)

### 2. Queue Mode

**Purpose:** Distribute workflow executions across workers

**Configuration:**

```bash
EXECUTIONS_MODE=queue
QUEUE_BULL_REDIS_HOST=redis
QUEUE_BULL_REDIS_PORT=6379
QUEUE_BULL_REDIS_PASSWORD=password
```

**Components:**

- **Main Instances**: Handle API requests, UI, workflow management
- **Worker Instances**: Execute workflows from queue
- **Redis**: Queue backend (Bull queue)

**Architecture:**

```
Main Instance          Redis Queue          Worker Instances
┌─────────────┐       ┌──────────┐       ┌─────────────┐
│  API/UI     │──────▶│  Queue   │◀──────│  Worker 1   │
│  Workflow   │       │  (Bull)  │       │  Executes   │
│  Management │       └──────────┘       │  Workflows  │
└─────────────┘                          └─────────────┘
                                          ┌─────────────┐
                                          │  Worker 2   │
                                          │  Executes   │
                                          │  Workflows  │
                                          └─────────────┘
```

### 3. Load Balancing

#### NGINX Configuration

**File:** `packages/testing/containers/n8n-test-container-dependencies.ts`

```nginx
upstream backend {
    ip_hash;  # Sticky sessions
    server n8n_main1:5678;
    server n8n_main2:5678;
    server n8n_main3:5678;
    keepalive 32;
}

server {
    listen 80;
    
    location / {
        proxy_pass http://backend;
        proxy_set_header Host $http_host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        
        # WebSocket support
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_http_version 1.1;
        proxy_buffering off;
    }
    
    # Real-time push endpoint
    location /rest/push {
        proxy_pass http://backend;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_read_timeout 3600s;
        proxy_send_timeout 3600s;
    }
}
```

#### Caddy Configuration

```caddy
:80 {
    reverse_proxy n8n_main1:5678 n8n_main2:5678 n8n_main3:5678 {
        lb_policy first
        health_uri /healthz
        health_interval 10s
    }
    
    request_body {
        max_size 50MB
    }
}
```

### 4. Redis Pub/Sub

**Purpose:** Coordination giữa multiple instances

**Use Cases:**
- Workflow activation/deactivation events
- Settings updates
- License updates
- External secrets updates

**Configuration:**

```bash
# Redis connection
QUEUE_BULL_REDIS_HOST=redis
QUEUE_BULL_REDIS_PORT=6379
```

**Implementation:**

- **Publisher**: `packages/cli/src/scaling/pubsub/publisher.service.ts`
- **Subscriber**: `packages/cli/src/scaling/pubsub/subscriber.service.ts`

### Docker Compose Example

```yaml
version: '3.8'

services:
  redis:
    image: redis:7-alpine
    ports:
      - "6379:6379"
    healthcheck:
      test: ['CMD', 'redis-cli', 'ping']
      interval: 5s

  postgres:
    image: postgres:16
    environment:
      POSTGRES_DB: n8n
      POSTGRES_USER: n8n
      POSTGRES_PASSWORD: password
    volumes:
      - postgres_data:/var/lib/postgresql/data

  nginx:
    image: nginx:alpine
    ports:
      - "80:80"
    volumes:
      - ./nginx.conf:/etc/nginx/nginx.conf
    depends_on:
      - n8n_main1
      - n8n_main2

  n8n_main1:
    image: n8nio/n8n:local
    environment:
      - N8N_MULTI_MAIN_SETUP_ENABLED=true
      - EXECUTIONS_MODE=queue
      - QUEUE_BULL_REDIS_HOST=redis
      - DB_TYPE=postgresdb
      - DB_POSTGRESDB_HOST=postgres
      - N8N_PROXY_HOPS=1
    depends_on:
      - postgres
      - redis

  n8n_main2:
    image: n8nio/n8n:local
    environment:
      - N8N_MULTI_MAIN_SETUP_ENABLED=true
      - EXECUTIONS_MODE=queue
      - QUEUE_BULL_REDIS_HOST=redis
      - DB_TYPE=postgresdb
      - DB_POSTGRESDB_HOST=postgres
      - N8N_PROXY_HOPS=1
    depends_on:
      - postgres
      - redis

  worker1:
    image: n8nio/n8n:local
    command: worker
    environment:
      - EXECUTIONS_MODE=queue
      - QUEUE_BULL_REDIS_HOST=redis
      - DB_TYPE=postgresdb
      - DB_POSTGRESDB_HOST=postgres
    depends_on:
      - postgres
      - redis

volumes:
  postgres_data:
```

## 📊 So Sánh

| Feature | Single Instance | Queue Mode | Multi-Main |
|---------|----------------|------------|------------|
| **HA** | ❌ | ✅ | ✅✅ |
| **Scalability** | ❌ | ✅ | ✅✅ |
| **Load Balancing** | ❌ | ❌ | ✅ |
| **Zero Downtime** | ❌ | ⚠️ | ✅ |
| **License** | Community | Community | Enterprise |
| **Redis Required** | ❌ | ✅ | ✅ |
| **PostgreSQL Required** | ❌ | ✅ | ✅ |

## 🔍 Monitoring

### Health Checks

```bash
# Main instance health
curl http://n8n:5678/healthz

# Task Broker health
curl http://n8n:5679/healthz

# Worker health
curl http://worker:5678/healthz/readiness
```

### Metrics

- **Queue Metrics**: Bull queue stats
- **Worker Metrics**: Active workers, job processing
- **Instance Metrics**: CPU, memory, connections

## 🎯 Best Practices

1. **Use PostgreSQL** cho production (không dùng SQLite)
2. **Enable Queue Mode** cho scalability
3. **Use Load Balancer** với sticky sessions
4. **Monitor Redis** connection và queue size
5. **Set N8N_PROXY_HOPS** khi dùng load balancer
6. **Use Health Checks** cho auto-recovery
7. **Separate Runners** cho code execution isolation

## 📚 Tài Liệu Tham Khảo

- [Task Runners Docs](https://docs.n8n.io/hosting/configuration/task-runners/)
- [Queue Mode Docs](https://docs.n8n.io/hosting/scaling/queue-mode/)
- [Multiple Main Instances](https://docs.n8n.io/hosting/scaling/multiple-main-instances/)
- [Load Balancing](https://docs.n8n.io/hosting/scaling/load-balancing/)

