# Hướng Dẫn Đóng Gói Docker Image cho n8n

## 📋 Tổng Quan

n8n cung cấp script để build Docker image sau khi build application. Quy trình bao gồm:
1. **Build application** (`build-n8n.mjs`) - Compile code và tạo production build
2. **Dockerize** (`dockerize-n8n.mjs`) - Build Docker image từ production build

## 🚀 Quick Start

### Cách 1: Build Docker Image (Khuyến nghị)

```bash
# Build application và Docker image
pnpm build:docker
```

Script này sẽ:
1. Build tất cả packages
2. Tạo production build trong `compiled/`
3. Build Docker image `n8nio/n8n:local`

### Cách 2: Build từng bước

```bash
# Bước 1: Build application
pnpm build:n8n

# Bước 2: Build Docker image
node scripts/dockerize-n8n.mjs
```

## 📦 Các Script Build Docker

### 1. `build:docker` - Build chuẩn

```bash
pnpm build:docker
```

- Build application
- Build Docker image `n8nio/n8n:local`
- Build runners image `n8nio/runners:local`

### 2. `build:docker:coverage` - Build với coverage

```bash
pnpm build:docker:coverage
```

- Build với code coverage enabled
- Dùng cho testing

### 3. `build:docker:scan` - Build và scan security

```bash
pnpm build:docker:scan
```

- Build image
- Scan security vulnerabilities

### 4. `build:docker:test` - Build và test

```bash
pnpm build:docker:test
```

- Build image
- Run container tests

## 🔧 Customize Docker Image

### Environment Variables

```bash
# Custom image name và tag
export IMAGE_BASE_NAME="mycompany/n8n"
export IMAGE_TAG="v2.1.1-custom"
pnpm build:docker

# Hoặc cho runners
export RUNNERS_IMAGE_BASE_NAME="mycompany/n8n-runners"
pnpm build:docker
```

### Build Arguments

Dockerfile sử dụng các build args:

- `NODE_VERSION`: Node.js version (default: 22.21.1)
- `N8N_VERSION`: n8n version (default: snapshot)
- `N8N_RELEASE_TYPE`: Release type (dev, stable, nightly)

```bash
# Build với custom version
docker build \
  --build-arg NODE_VERSION=22.21.1 \
  --build-arg N8N_VERSION=2.1.1 \
  --build-arg N8N_RELEASE_TYPE=stable \
  -t n8nio/n8n:2.1.1 \
  -f docker/images/n8n/Dockerfile \
  .
```

## 📁 Cấu Trúc Build

### Production Build Output

Sau khi chạy `build:n8n`, các file được tạo:

```
compiled/                    # Production build của n8n
├── packages/
│   ├── cli/                 # Compiled CLI
│   ├── core/               # Compiled core
│   └── ...
└── ...

dist/
└── task-runner-javascript/ # Task runner build
```

### Docker Image Structure

```
n8nio/n8n:local
├── Base: n8nio/base:22.21.1
├── Working Dir: /home/node
├── n8n: /usr/local/lib/node_modules/n8n
├── Binary: /usr/local/bin/n8n
└── Data: /home/node/.n8n
```

## 🐳 Dockerfile Chi Tiết

### Stage 1: System Dependencies

```dockerfile
FROM n8nio/base:${NODE_VERSION} AS system-deps
```

- Base image với Node.js và system dependencies
- Image: `n8nio/base:22.21.1`

### Stage 2: Runtime

```dockerfile
FROM system-deps AS runtime

# Copy compiled application
COPY ./compiled /usr/local/lib/node_modules/n8n

# Install dependencies
RUN npm rebuild sqlite3

# Create symlink
RUN ln -s /usr/local/lib/node_modules/n8n/bin/n8n /usr/local/bin/n8n

# Setup user
USER node
ENTRYPOINT ["tini", "--", "/docker-entrypoint.sh"]
```

## 🔨 Build Process Chi Tiết

### Bước 1: Build Application (`build-n8n.mjs`)

```bash
# 1. Clean previous build
rm -rf compiled/
rm -rf dist/task-runner-javascript/

# 2. Install dependencies
pnpm install --frozen-lockfile

# 3. Build all packages
pnpm build

# 4. Create production build
# - Copy compiled files to compiled/
# - Prune unnecessary files
# - Prepare for deployment
```

### Bước 2: Build Docker Image (`dockerize-n8n.mjs`)

```bash
# 1. Check prerequisites (Docker/Podman)
# 2. Build n8n image
docker build \
  --platform linux/amd64 \
  --build-arg TARGETPLATFORM=linux/amd64 \
  -t n8nio/n8n:local \
  -f docker/images/n8n/Dockerfile \
  .

# 3. Build runners image
docker build \
  --platform linux/amd64 \
  --build-arg TARGETPLATFORM=linux/amd64 \
  -t n8nio/runners:local \
  -f docker/images/runners/Dockerfile \
  .
```

## 📝 Ví Dụ Build

### Build với Custom Tag

```bash
# Set environment variables
export IMAGE_BASE_NAME="mycompany/n8n"
export IMAGE_TAG="v2.1.1-production"

# Build
pnpm build:docker

# Image sẽ là: mycompany/n8n:v2.1.1-production
```

### Build cho Production

```bash
# 1. Build application
pnpm build:n8n

# 2. Build Docker image với production tag
export IMAGE_TAG="2.1.1"
export N8N_VERSION="2.1.1"
export N8N_RELEASE_TYPE="stable"
pnpm build:docker

# 3. Tag image
docker tag n8nio/n8n:2.1.1 n8nio/n8n:latest

# 4. Push to registry (nếu cần)
docker push n8nio/n8n:2.1.1
docker push n8nio/n8n:latest
```

### Build Multi-platform

```bash
# Build cho multiple platforms
docker buildx create --use
docker buildx build \
  --platform linux/amd64,linux/arm64 \
  --build-arg N8N_VERSION=2.1.1 \
  -t n8nio/n8n:2.1.1 \
  -f docker/images/n8n/Dockerfile \
  --push \
  .
```

## 🧪 Test Docker Image

### Run Image Locally

```bash
# Run n8n image
docker run -it --rm \
  --name n8n \
  -p 5678:5678 \
  -v n8n_data:/home/node/.n8n \
  n8nio/n8n:local

# Access: http://localhost:5678
```

### Test với PostgreSQL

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

## 📊 Image Sizes

Sau khi build, check image size:

```bash
docker images n8nio/n8n:local
docker images n8nio/runners:local
```

## 🔍 Troubleshooting

### Lỗi: "Cannot find module"

**Nguyên nhân**: Build chưa hoàn tất hoặc thiếu dependencies

**Giải pháp**:
```bash
# Rebuild từ đầu
rm -rf compiled/ node_modules/
pnpm install
pnpm build:n8n
pnpm build:docker
```

### Lỗi: "Docker build failed"

**Nguyên nhân**: Docker không chạy hoặc thiếu quyền

**Giải pháp**:
```bash
# Check Docker
docker ps

# Hoặc dùng Podman
export CONTAINER_ENGINE=podman
pnpm build:docker
```

### Lỗi: "Platform not supported"

**Nguyên nhân**: Architecture không được support

**Giải pháp**:
```bash
# Check architecture
uname -m

# Chỉ support: x64 (amd64), arm64
```

## 📋 Checklist Build Production

- [ ] Code đã được test
- [ ] Build application thành công (`pnpm build:n8n`)
- [ ] Build Docker image thành công (`pnpm build:docker`)
- [ ] Test image locally
- [ ] Tag image với version chính xác
- [ ] Push to registry (nếu cần)
- [ ] Document environment variables cần thiết
- [ ] Update docker-compose.yml (nếu có)

## 🚀 Production Deployment

### 1. Build Image

```bash
export IMAGE_TAG="2.1.1"
export N8N_VERSION="2.1.1"
pnpm build:docker
```

### 2. Tag và Push

```bash
# Tag
docker tag n8nio/n8n:2.1.1 registry.example.com/n8n:2.1.1
docker tag n8nio/n8n:2.1.1 registry.example.com/n8n:latest

# Push
docker push registry.example.com/n8n:2.1.1
docker push registry.example.com/n8n:latest
```

### 3. Deploy

```bash
# Pull và run
docker pull registry.example.com/n8n:2.1.1
docker run -d \
  --name n8n \
  -p 5678:5678 \
  -v n8n_data:/home/node/.n8n \
  registry.example.com/n8n:2.1.1
```

## 🔗 Tài Liệu Tham Khảo

- **Build Script**: `scripts/build-n8n.mjs`
- **Dockerize Script**: `scripts/dockerize-n8n.mjs`
- **Dockerfile**: `docker/images/n8n/Dockerfile`
- **Base Image**: `docker/images/n8n-base/Dockerfile`
- **Runners Image**: `docker/images/runners/Dockerfile`
- **Docker README**: `docker/images/n8n/README.md`

## 💡 Tips

1. **Build nhanh hơn**: Sử dụng Docker BuildKit
   ```bash
   export DOCKER_BUILDKIT=1
   pnpm build:docker
   ```

2. **Cache layers**: Docker tự động cache layers, build lần 2 sẽ nhanh hơn

3. **Multi-stage build**: Dockerfile sử dụng multi-stage để giảm image size

4. **Production build**: Luôn test image trước khi deploy production

