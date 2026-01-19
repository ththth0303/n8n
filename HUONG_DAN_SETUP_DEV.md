# Hướng Dẫn Setup Môi Trường Development cho n8n

## 📋 Yêu Cầu Hệ Thống

### 1. Node.js
- **Version**: >= 22.16
- **Download**: https://nodejs.org/en/
- **Kiểm tra version**:
  ```bash
  node --version
  ```

### 2. pnpm (Package Manager)
- **Version**: >= 10.22.0
- **Cài đặt qua corepack** (khuyến nghị):
  ```bash
  # Enable corepack
  corepack enable
  
  # Prepare và activate pnpm
  corepack prepare --activate
  ```

**Lưu ý đặc biệt:**
- **macOS (Homebrew)**: Cần cài corepack riêng:
  ```bash
  brew install corepack
  corepack enable
  corepack prepare --activate
  ```
- **Windows**: Chạy `corepack enable` và `corepack prepare --activate` với quyền Administrator

**Kiểm tra version**:
```bash
pnpm --version
```

### 3. Build Tools

#### Debian/Ubuntu:
```bash
sudo apt-get install -y build-essential python
```

#### CentOS:
```bash
sudo yum install gcc gcc-c++ make
```

#### Windows:
```bash
npm add -g windows-build-tools
```

#### macOS:
Không cần cài thêm (đã có sẵn Xcode Command Line Tools)

### 4. Git
- Cần có Git để clone repository
- **Kiểm tra**: `git --version`

### 5. (Tùy chọn) actionlint
Chỉ cần nếu bạn muốn modify GitHub Actions workflow files:
```bash
# macOS (Homebrew)
brew install actionlint
```

---

## 🚀 Các Bước Setup

### Bước 1: Clone Repository

```bash
# Fork repository trên GitHub trước (nếu muốn contribute)
# Sau đó clone fork của bạn:
git clone https://github.com/<your_github_username>/n8n.git

# Hoặc clone trực tiếp từ n8n-io:
git clone https://github.com/n8n-io/n8n.git

# Di chuyển vào thư mục
cd n8n
```

### Bước 2: Setup Git Remote (nếu đã fork)

```bash
# Thêm upstream remote
git remote add upstream https://github.com/n8n-io/n8n.git

# Kiểm tra remotes
git remote -v
```

### Bước 3: Cài Đặt Dependencies

```bash
# Cài đặt tất cả dependencies và link các packages
pnpm install
```

**Lưu ý**: Quá trình này có thể mất vài phút vì n8n là monorepo với nhiều packages.

### Bước 4: Build Code

```bash
# Build tất cả packages
pnpm build
```

**Lưu ý**: Build có thể mất vài phút. Nếu gặp lỗi, kiểm tra:
- Node.js version >= 22.16
- pnpm version >= 10.22.0
- Build tools đã được cài đặt

### Bước 5: Khởi Động n8n

```bash
# Start n8n
pnpm start
```

Sau khi start, truy cập: **http://localhost:5678**

---

## 💻 Development Mode

### Development Mode Cơ Bản

```bash
# Chạy development mode với hot reload
pnpm dev
```

**Tính năng:**
- Tự động build code khi có thay đổi
- Restart backend khi code thay đổi
- Refresh frontend (editor-ui) tự động
- Hot Module Replacement (HMR) cho frontend

### Selective Development (Khuyến nghị)

Thay vì chạy tất cả packages, bạn có thể chạy chỉ những gì cần:

#### Backend Only:
```bash
pnpm dev:be
```
- Chạy backend và các packages liên quan
- Bỏ qua frontend packages (editor-ui, design-system)

#### Frontend Only:
```bash
pnpm dev:fe
```
- Chạy backend server và frontend dev server
- Phù hợp khi chỉ làm việc với UI

#### AI/LangChain Nodes:
```bash
pnpm dev:ai
```
- Chỉ chạy packages cần thiết cho AI node development
- Bao gồm: @n8n/nodes-langchain, n8n, n8n-core

### Hot Reload cho Nodes

Khi develop custom nodes hoặc credentials, enable hot reload:

```bash
N8N_DEV_RELOAD=true pnpm dev
```

**Lưu ý về performance:**
- File watching có thể tốn tài nguyên
- Monitor hàng nghìn files có thể ảnh hưởng CPU và memory
- Trên máy yếu, cân nhắc develop không dùng hot reload và restart thủ công

### Custom Development Workflow

#### Example 1: Develop Custom Nodes
```bash
# Terminal 1: Build và watch nodes package
cd packages/nodes-base
pnpm dev

# Terminal 2: Run CLI với hot reload
cd packages/cli
N8N_DEV_RELOAD=true pnpm dev
```

#### Example 2: Pure Frontend Development
```bash
# Terminal 1: Start backend server (không watch)
pnpm start

# Terminal 2: Run frontend dev server
cd packages/frontend/editor-ui
pnpm dev
```

#### Example 3: Develop Specific Node Package
```bash
# Terminal 1: Watch node package
cd packages/nodes-base  # hoặc custom node package của bạn
pnpm watch

# Terminal 2: Run CLI với hot reload
cd packages/cli
N8N_DEV_RELOAD=true pnpm dev
```

---

## 🧪 Testing

### Unit Tests

```bash
# Chạy tất cả tests
pnpm test

# Chạy tests cho một package cụ thể
cd packages/cli
pnpm test

# Watch mode
pnpm test:dev
```

### Code Coverage

```bash
# Enable coverage
COVERAGE_ENABLED=true pnpm test

# Xem coverage trong folder coverage/
# Hoặc dùng VSCode extension: Coverage Gutters
```

### E2E Tests (Playwright)

```bash
# Run E2E tests locally
pnpm --filter=n8n-playwright test:local

# Interactive UI mode (debugging)
pnpm --filter=n8n-playwright test:local --ui

# Run specific tests
pnpm --filter=n8n-playwright test:local --grep="test-name"
```

---

## 🔧 Các Lệnh Hữu Ích

### Build Commands
```bash
# Build tất cả
pnpm build

# Build backend only
pnpm build:backend

# Build frontend only
pnpm build:frontend

# Build nodes only
pnpm build:nodes
```

### Linting & Formatting
```bash
# Lint code
pnpm lint

# Fix linting issues
pnpm lintfix

# Format code
pnpm format

# Check formatting
pnpm format:check
```

### Type Checking
```bash
# Type check tất cả packages
pnpm typecheck
```

### Clean
```bash
# Clean build artifacts
pnpm clean
```

### Reset
```bash
# Reset to clean state (xóa node_modules, build artifacts)
pnpm reset
```

---

## 🐳 Dev Container (Tùy chọn)

Nếu bạn có VS Code và Docker, có thể dùng Dev Container:

1. Click [link này](https://vscode.dev/redirect?url=vscode://ms-vscode-remote.remote-containers/cloneInVolume?url=https://github.com/n8n-io/n8n)
2. VS Code sẽ tự động:
   - Cài Dev Containers extension (nếu chưa có)
   - Clone source code vào container volume
   - Spin up dev container

**Lợi ích:**
- Không cần setup môi trường local
- Môi trường nhất quán
- Tự động có tất cả dependencies

---

## 📁 Cấu Trúc Thư Mục Quan Trọng

```
n8n/
├── packages/
│   ├── cli/              # CLI code (entry point)
│   ├── core/             # Core workflow execution
│   ├── workflow/         # Workflow interfaces
│   ├── nodes-base/       # Base nodes (400+ integrations)
│   ├── frontend/
│   │   ├── editor-ui/   # Vue frontend editor
│   │   └── @n8n/        # Shared frontend packages
│   └── @n8n/            # Backend shared packages
├── docker/              # Dockerfiles
├── scripts/             # Build & utility scripts
└── test-workflows/     # Test workflows
```

---

## ⚙️ Environment Variables

Tạo file `.env` trong root directory để config:

```bash
# Database
DB_TYPE=sqlite
# DB_TYPE=postgresdb
# DB_TYPE=mysqldb

# Port
N8N_PORT=5678

# Development
N8N_DEV_RELOAD=true  # Enable hot reload cho nodes

# Logging
N8N_LOG_LEVEL=debug

# ... và nhiều options khác
```

Xem thêm: https://docs.n8n.io/hosting/configuration/

---

## 🐛 Troubleshooting

### Lỗi: "pnpm: command not found"
```bash
# Enable corepack
corepack enable
corepack prepare --activate
```

### Lỗi: Build fails
- Kiểm tra Node.js version: `node --version` (>= 22.16)
- Kiểm tra pnpm version: `pnpm --version` (>= 10.22.0)
- Cài build tools (xem phần Build Tools ở trên)
- Thử clean và rebuild:
  ```bash
  pnpm clean
  pnpm install
  pnpm build
  ```

### Lỗi: Port already in use
```bash
# Thay đổi port trong .env
N8N_PORT=5679
```

### Lỗi: Out of memory
- Giảm số packages chạy trong dev mode
- Dùng selective development commands
- Tăng memory limit cho Node.js:
  ```bash
  NODE_OPTIONS="--max-old-space-size=4096" pnpm dev
  ```

### Performance Issues
- Dùng selective development (`dev:be`, `dev:fe`, `dev:ai`)
- Tắt hot reload nếu không cần
- Đóng các ứng dụng không cần thiết
- Monitor system resources

---

## 📚 Tài Liệu Tham Khảo

- **Official Docs**: https://docs.n8n.io
- **Contributing Guide**: `CONTRIBUTING.md`
- **API Documentation**: http://localhost:5678/api/v1/docs (khi server chạy)
- **Community Forum**: https://community.n8n.io

---

## ✅ Checklist Setup

- [ ] Node.js >= 22.16 đã cài
- [ ] pnpm >= 10.22.0 đã cài (qua corepack)
- [ ] Build tools đã cài (nếu cần)
- [ ] Repository đã clone
- [ ] Dependencies đã install (`pnpm install`)
- [ ] Code đã build (`pnpm build`)
- [ ] n8n đã start thành công (`pnpm start`)
- [ ] Truy cập được http://localhost:5678
- [ ] Development mode hoạt động (`pnpm dev`)

---

## 🎯 Quick Start Commands

```bash
# 1. Clone và setup
git clone https://github.com/n8n-io/n8n.git
cd n8n
pnpm install
pnpm build

# 2. Start development
pnpm dev

# 3. Hoặc start production mode
pnpm start
```

---

*Tài liệu này dựa trên CONTRIBUTING.md và package.json. Để biết thêm chi tiết, vui lòng xem các file gốc.*

