# Giải Thích Các Thành Phần: Main, Worker, và Runner

## 📋 Tổng Quan

n8n cluster architecture bao gồm 3 loại thành phần chính:

1. **Main Instance** - Xử lý API, UI, và quản lý workflows
2. **Worker Instance** - Thực thi workflows từ queue
3. **Runner** - Thực thi code của người dùng (JavaScript/Python) trong sandbox

## 🎯 Main Instance

### Vai Trò

**Main Instance** là thành phần chính của n8n, chịu trách nhiệm:

- ✅ **API Server**: Xử lý HTTP requests (REST API)
- ✅ **Web UI**: Serve frontend application
- ✅ **Workflow Management**: Tạo, sửa, xóa, activate/deactivate workflows
- ✅ **User Management**: Quản lý users, credentials, projects
- ✅ **Task Broker**: Quản lý và phân phối tasks đến runners
- ✅ **Queue Management**: Đưa workflow executions vào queue
- ✅ **Database Operations**: Read/write workflows, credentials, executions

### Khi Nào Cần

- **Bắt buộc**: Luôn cần ít nhất 1 main instance
- **Multiple Mains**: Cần cho High Availability (HA) và load balancing
- **Enterprise License**: Cần license để chạy multiple main instances

### Configuration

```bash
# Main instance (default)
# Không cần command đặc biệt, chạy mặc định

# Environment variables
DB_TYPE=postgresdb
EXECUTIONS_MODE=queue  # Queue mode
N8N_MULTI_MAIN_SETUP_ENABLED=true  # Enable multi-main (Enterprise)
N8N_RUNNERS_ENABLED=true  # Enable task runners
```

### Ports

- **5678**: Main API và UI
- **5679**: Task Broker (cho runners)

### Responsibilities

```
Main Instance
├── API Endpoints (/rest/*)
│   ├── Workflows CRUD
│   ├── Executions
│   ├── Credentials
│   └── Users
├── Web UI (Frontend)
├── Task Broker (:5679)
│   └── Distribute code execution tasks
└── Queue Producer
    └── Add workflow executions to Redis queue
```

### Example Flow

```
User Request → Main Instance
    ├── Create/Edit Workflow → Save to DB
    ├── Activate Workflow → Add to queue
    └── View Executions → Query from DB
```

## ⚙️ Worker Instance

### Vai Trò

**Worker Instance** là thành phần xử lý workflow executions từ queue:

- ✅ **Queue Consumer**: Lấy workflow executions từ Redis queue
- ✅ **Workflow Execution**: Thực thi workflows
- ✅ **Node Execution**: Chạy các nodes trong workflow
- ✅ **Result Storage**: Lưu execution results vào database
- ✅ **Task Broker**: Quản lý runners cho code execution (nếu enabled)

### Khi Nào Cần

- **Queue Mode**: Bắt buộc khi `EXECUTIONS_MODE=queue`
- **Scalability**: Thêm workers để xử lý nhiều workflows đồng thời
- **Performance**: Tách biệt execution khỏi main instance

### Configuration

```bash
# Worker instance
command: worker

# Environment variables
EXECUTIONS_MODE=queue
QUEUE_BULL_REDIS_HOST=redis
QUEUE_BULL_REDIS_PORT=6379
QUEUE_HEALTH_CHECK_ACTIVE=true
N8N_CONCURRENCY_PRODUCTION_LIMIT=10  # Max concurrent executions
```

### Ports

- **5678**: Health check endpoint
- **5679**: Task Broker (nếu runners enabled)

### Responsibilities

```
Worker Instance
├── Queue Consumer
│   └── Poll Redis for workflow executions
├── Workflow Executor
│   ├── Execute workflow nodes
│   ├── Handle errors
│   └── Store results
└── Task Broker (optional)
    └── Manage runners for code execution
```

### Example Flow

```
Redis Queue → Worker Instance
    ├── Poll for execution
    ├── Execute workflow
    │   ├── Run nodes
    │   ├── Handle data flow
    │   └── Execute code (via runners)
    └── Save results to DB
```

## 🏃 Runner

### Vai Trò

**Runner** là container riêng biệt để thực thi code của người dùng:

- ✅ **Code Execution**: Chạy JavaScript hoặc Python code từ Code Node
- ✅ **Sandboxing**: Cô lập code execution khỏi main/worker processes
- ✅ **Security**: Giới hạn quyền truy cập và resources
- ✅ **Isolation**: Mỗi runner có môi trường riêng

### Khi Nào Cần

- **Code Node**: Bắt buộc khi sử dụng Code Node (JavaScript/Python)
- **Security**: Cần cho production để isolate user code
- **Scalability**: Có thể scale runners độc lập

### Configuration

```bash
# Runner container
image: n8nio/runners:local

# Environment variables
N8N_RUNNERS_TASK_BROKER_URI=http://n8n_main:5679
N8N_RUNNERS_AUTH_TOKEN=secret-token
```

### Ports

- **5680**: Task Runner Launcher
- **5681**: JavaScript Runner health check
- **5682**: Python Runner health check

### Responsibilities

```
Runner Container
├── Task Runner Launcher (:5680)
│   └── Manage runner lifecycle
├── JavaScript Runner (:5681)
│   └── Execute JS code
└── Python Runner (:5682)
    └── Execute Python code
```

### Example Flow

```
Code Node → Main/Worker
    ├── Send code to Task Broker
    ├── Task Broker → Runner
    ├── Runner executes code in sandbox
    └── Runner → Task Broker → Main/Worker → Continue workflow
```

## 🔄 Tương Tác Giữa Các Thành Phần

### Architecture Flow

```
┌─────────────────────────────────────────────────────────┐
│                    User Request                         │
└────────────────────┬────────────────────────────────────┘
                     │
                     ▼
         ┌───────────────────────┐
         │   Main Instance       │
         │   (API/UI)            │
         │   Port: 5678          │
         └───────┬───────────────┘
                 │
        ┌────────┴────────┐
        │                 │
        ▼                 ▼
┌──────────────┐  ┌──────────────┐
│   Database   │  │ Redis Queue  │
│ (PostgreSQL) │  │              │
└──────────────┘  └──────┬───────┘
                         │
                         ▼
              ┌──────────────────┐
              │ Worker Instance   │
              │ (Queue Consumer)  │
              │ Port: 5678        │
              └──────┬────────────┘
                     │
        ┌────────────┼────────────┐
        │            │            │
        ▼            ▼            ▼
┌──────────┐  ┌──────────┐  ┌──────────┐
│ Runner 1 │  │ Runner 2 │  │ Runner 3 │
│ (Code)   │  │ (Code)   │  │ (Code)   │
└──────────┘  └──────────┘  └──────────┘
```

### Workflow Execution Flow

```
1. User activates workflow
   ↓
2. Main Instance → Save to DB
   ↓
3. Main Instance → Add to Redis Queue
   ↓
4. Worker Instance → Poll queue
   ↓
5. Worker Instance → Execute workflow
   │
   ├─ Regular Nodes → Execute directly
   │
   └─ Code Node → Send to Task Broker
      ↓
      Task Broker → Runner
      ↓
      Runner → Execute code in sandbox
      ↓
      Runner → Return result to Task Broker
      ↓
      Task Broker → Worker
      ↓
6. Worker → Save execution results to DB
   ↓
7. Main Instance → User can view results in UI
```

## 📊 So Sánh

| Aspect | Main Instance | Worker Instance | Runner |
|--------|---------------|-----------------|--------|
| **Purpose** | API/UI, Management | Execute workflows | Execute user code |
| **Command** | (default) | `worker` | (container) |
| **Ports** | 5678, 5679 | 5678, 5679 | 5680, 5681, 5682 |
| **Database** | Read/Write | Read/Write | None |
| **Queue** | Producer | Consumer | None |
| **Code Execution** | Via runners | Via runners | Direct |
| **Required** | ✅ Always | ⚠️ Queue mode | ⚠️ Code Node |
| **Scaling** | Horizontal (HA) | Horizontal | Horizontal |

## 🎯 Use Cases

### Single Main (Development)

```
Main Instance
├── API/UI
├── Execute workflows (regular mode)
└── Execute code (via runners)
```

**Configuration:**
```bash
EXECUTIONS_MODE=regular  # Không cần workers
```

### Queue Mode (Production)

```
Main Instance          Redis Queue          Worker Instance
├── API/UI        →    ┌──────────┐    ←   ├── Execute workflows
├── Management         │  Queue   │        └── Save results
└── Add to queue       └──────────┘
```

**Configuration:**
```bash
EXECUTIONS_MODE=queue
QUEUE_BULL_REDIS_HOST=redis
```

### Multi-Main + Queue Mode (HA)

```
Load Balancer
    │
    ├── Main 1 ──┐
    ├── Main 2 ──┼──▶ Redis Queue ──▶ Workers
    └── Main 3 ──┘
```

**Configuration:**
```bash
EXECUTIONS_MODE=queue
N8N_MULTI_MAIN_SETUP_ENABLED=true
```

### With Runners (Code Execution)

```
Main/Worker → Task Broker → Runners
                │
                ├── JavaScript Runner
                └── Python Runner
```

**Configuration:**
```bash
N8N_RUNNERS_ENABLED=true
N8N_RUNNERS_MODE=external
```

## 🔍 Chi Tiết Kỹ Thuật

### Main Instance

**File:** `packages/cli/src/commands/start.ts`

```typescript
// Main instance starts normally
async init() {
  // Initialize API server
  // Initialize UI
  // Initialize workflow manager
  // Initialize task broker (if runners enabled)
}
```

**Key Components:**
- Express server (API)
- Vue.js frontend (UI)
- Workflow repository
- Task broker service
- Queue producer

### Worker Instance

**File:** `packages/cli/src/commands/worker.ts`

```typescript
// Worker instance
command: worker

// Polls Redis queue for executions
// Executes workflows
// Saves results to database
```

**Key Components:**
- Bull queue consumer
- Workflow executor
- Execution engine
- Task broker service (if runners enabled)

### Runner

**Files:**
- `packages/@n8n/task-runner/` - JavaScript runner
- `packages/@n8n/task-runner-python/` - Python runner
- `docker/images/runners/Dockerfile` - Runner image

**Key Components:**
- Task Runner Launcher
- JavaScript execution engine
- Python execution engine
- Security sandbox

## 📈 Scaling

### Scale Main Instances

```bash
# Add more main instances
docker-compose -f docker-compose.yml up -d --scale n8n_main=3
```

**Benefits:**
- High Availability
- Load distribution
- Zero-downtime deployments

### Scale Workers

```bash
# Add more workers
docker-compose -f docker-compose.yml up -d --scale n8n_worker=5
```

**Benefits:**
- More concurrent executions
- Better performance
- Handle peak loads

### Scale Runners

```bash
# Add more runner containers
docker-compose -f docker-compose.yml up -d --scale n8n_runners=10
```

**Benefits:**
- More code executions
- Better isolation
- Resource distribution

## 🎯 Best Practices

### Main Instances

1. **Minimum**: 1 instance (development)
2. **Production**: 2-3 instances (HA)
3. **Resources**: 2-4 CPU, 4-8GB RAM mỗi instance
4. **Load Balancing**: Use NGINX/Caddy với sticky sessions

### Workers

1. **Minimum**: 1 worker (small deployments)
2. **Production**: 2-5 workers (tùy workload)
3. **Resources**: 2-4 CPU, 4-8GB RAM mỗi worker
4. **Concurrency**: Set `N8N_CONCURRENCY_PRODUCTION_LIMIT` appropriately

### Runners

1. **Ratio**: 1 runner per main/worker (minimum)
2. **Scale**: Add more runners nếu có nhiều Code Nodes
3. **Resources**: 1-2 CPU, 2-4GB RAM mỗi runner
4. **Isolation**: Mỗi runner chạy trong container riêng

## 🔧 Troubleshooting

### Main Instance Issues

```bash
# Check health
curl http://localhost:5678/healthz

# Check logs
docker logs n8n-main-1

# Check database connection
docker exec n8n-main-1 wget -qO- http://localhost:5678/healthz
```

### Worker Issues

```bash
# Check readiness
curl http://localhost:5678/healthz/readiness

# Check queue connection
docker exec n8n-worker-1 redis-cli -h redis ping

# Check logs
docker logs n8n-worker-1
```

### Runner Issues

```bash
# Check runner logs
docker logs n8n-runners-main1

# Check Task Broker connection
docker exec n8n-main-1 curl http://localhost:5679/healthz

# Check runner health
docker exec n8n-runners-main1 curl http://localhost:5681/health
```

## 📚 Tóm Tắt

### Main Instance
- **Là gì**: API server và UI
- **Làm gì**: Quản lý workflows, users, credentials
- **Khi nào**: Luôn cần, có thể có nhiều (HA)

### Worker Instance
- **Là gì**: Workflow executor
- **Làm gì**: Thực thi workflows từ queue
- **Khi nào**: Cần khi dùng queue mode

### Runner
- **Là gì**: Code execution sandbox
- **Làm gì**: Chạy JavaScript/Python code
- **Khi nào**: Cần khi dùng Code Node

### Kết Hợp

```
Main (Management) → Queue → Worker (Execution) → Runner (Code)
```

Tất cả làm việc cùng nhau để tạo một hệ thống n8n scalable và reliable!

