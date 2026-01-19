# Tại Sao Có Image n8n Runners?

## 🎯 Mục Đích Chính

**Image `n8nio/runners`** là một **sidecar container** được tách riêng khỏi main n8n container để thực thi code của người dùng một cách **cô lập và an toàn**.

## 🔒 Lý Do Tách Riêng

### 1. **Bảo Mật (Security)**

- **Cô lập code execution**: Code của người dùng chạy trong container riêng, không ảnh hưởng đến main n8n instance
- **Giảm rủi ro**: Nếu code có lỗi hoặc malicious, chỉ ảnh hưởng runner container, không ảnh hưởng n8n chính
- **Sandboxing**: Mỗi runner có môi trường sandbox riêng với giới hạn quyền truy cập

### 2. **Hiệu Năng (Performance)**

- **Tách biệt tài nguyên**: Code execution không chiếm CPU/memory của main n8n process
- **Scalability**: Có thể scale runners độc lập với main n8n instance
- **Không block**: Code execution lâu không làm chậm n8n API/UI

### 3. **Kiến Trúc Microservices**

- **Separation of Concerns**: Main n8n xử lý workflow orchestration, runners xử lý code execution
- **Dễ maintain**: Có thể update/deploy runners độc lập
- **Resource isolation**: Có thể đặt runners trên servers khác nhau

## 📦 Runners Image Chứa Gì?

### Components

1. **JavaScript Runner** (`@n8n/task-runner`)
   - Thực thi JavaScript code từ Code Node
   - Chạy trong Node.js với security flags
   - Port: `5681` (health check)

2. **Python Runner** (`@n8n/task-runner-python`)
   - Thực thi Python code từ Code Node
   - Chạy trong Python virtual environment
   - Port: `5682` (health check)

3. **Task Runner Launcher**
   - Quản lý lifecycle của runners
   - Kết nối với Task Broker trên main n8n
   - Port: `5680` (main port)

### Cấu Trúc Image

```
n8nio/runners:local
├── /opt/runners/task-runner-javascript/  # JS runner
├── /opt/runners/task-runner-python/      # Python runner
├── /usr/local/bin/task-runner-launcher   # Launcher binary
└── /etc/n8n-task-runners.json            # Config
```

## 🔄 Cách Hoạt Động

### Architecture Flow

```
┌─────────────────┐
│   n8n Main      │
│   Container     │
│                 │
│  ┌───────────┐  │
│  │Task Broker│  │◄─────┐
│  │  :5679    │  │      │
│  └───────────┘  │      │
└─────────────────┘      │
                         │
                         │ WebSocket/HTTP
                         │
┌─────────────────┐      │
│  Runners        │      │
│  Container      │      │
│                 │      │
│  ┌───────────┐  │      │
│  │ Launcher  │──┘      │
│  │  :5680    │         │
│  └───────────┘         │
│       │                │
│   ┌───┴───┐            │
│   │       │            │
│  JS      Python        │
│ :5681   :5682          │
└─────────────────┘      │
```

### Execution Flow

1. **User tạo workflow** với Code Node (JavaScript hoặc Python)
2. **n8n main** nhận workflow execution request
3. **Task Broker** (trong n8n main) gửi task đến **Runners container**
4. **Runner** thực thi code trong sandbox
5. **Runner** trả kết quả về Task Broker
6. **n8n main** tiếp tục workflow execution

## 🚀 Khi Nào Cần Runners?

### Bắt Buộc Khi:

- ✅ Sử dụng **Code Node** với JavaScript hoặc Python
- ✅ Cần **isolated code execution** cho security
- ✅ Cần **scale code execution** độc lập
- ✅ Production environment với nhiều users

### Không Cần Khi:

- ❌ Chỉ dùng built-in nodes (không có Code Node)
- ❌ Development/testing đơn giản
- ❌ Code execution trong main process là đủ

## ⚙️ Cấu Hình

### Environment Variables

**Main n8n container:**
```bash
N8N_RUNNERS_ENABLED=true
N8N_RUNNERS_MODE=external
N8N_RUNNERS_BROKER_LISTEN_ADDRESS=0.0.0.0
N8N_RUNNERS_AUTH_TOKEN=your-secret-token
```

**Runners container:**
```bash
N8N_RUNNERS_TASK_BROKER_URI=http://n8n:5679
N8N_RUNNERS_AUTH_TOKEN=your-secret-token
N8N_RUNNERS_LAUNCHER_LOG_LEVEL=info
```

### Docker Compose Example

```yaml
services:
  n8n:
    image: n8nio/n8n:local
    environment:
      - N8N_RUNNERS_ENABLED=true
      - N8N_RUNNERS_MODE=external
      - N8N_RUNNERS_AUTH_TOKEN=secret
    ports:
      - "5678:5678"

  runners:
    image: n8nio/runners:local
    environment:
      - N8N_RUNNERS_TASK_BROKER_URI=http://n8n:5679
      - N8N_RUNNERS_AUTH_TOKEN=secret
    depends_on:
      - n8n
```

## 📊 So Sánh

| Aspect | Main n8n Image | Runners Image |
|--------|----------------|---------------|
| **Size** | ~1.06GB | ~340MB |
| **Purpose** | Workflow orchestration | Code execution |
| **Ports** | 5678 (API), 5679 (Broker) | 5680 (Launcher), 5681 (JS), 5682 (Python) |
| **Dependencies** | Full n8n stack | Node.js + Python + Launcher |
| **Security** | Main application | Isolated sandbox |

## 🔍 Technical Details

### Security Features

1. **Node.js Security Flags:**
   ```bash
   --disallow-code-generation-from-strings
   --disable-proto=delete
   ```

2. **Python Sandbox:**
   - Restricted stdlib access
   - Controlled external module access
   - Process isolation

3. **Resource Limits:**
   - Task timeout
   - Memory limits
   - CPU limits (via Docker)

### Health Checks

- **JavaScript Runner**: `http://localhost:5681/health`
- **Python Runner**: `http://localhost:5682/health`
- **Launcher**: Monitors both runners

## 📚 Tài Liệu Tham Khảo

- [Official Docs: Task Runners](https://docs.n8n.io/hosting/configuration/task-runners/)
- [Code Node Documentation](https://docs.n8n.io/integrations/builtin/core-nodes/n8n-nodes-base.code/)
- [Runners README](docker/images/runners/README.md)

## 🎯 Tóm Tắt

**Runners image tồn tại để:**
1. ✅ **Bảo mật**: Cô lập code execution khỏi main n8n
2. ✅ **Hiệu năng**: Không block main process
3. ✅ **Scalability**: Scale độc lập
4. ✅ **Maintainability**: Dễ quản lý và update

Đây là một **best practice** trong kiến trúc microservices để tách biệt concerns và tăng security.

