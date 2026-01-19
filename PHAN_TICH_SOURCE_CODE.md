# Phân Tích Source Code n8n

## 1. Tổng Quan

**n8n** là một nền tảng tự động hóa workflow mã nguồn mở, cho phép kết nối và tự động hóa các dịch vụ khác nhau. Được viết bằng TypeScript, n8n cung cấp giao diện visual để xây dựng workflows mà không cần code, nhưng vẫn cho phép viết code khi cần thiết.

### Thông Tin Cơ Bản
- **Version**: 2.1.1 (đã cập nhật từ 1.104.0)
- **Node.js**: >=22.16
- **Package Manager**: pnpm >=10.2.1
- **License**: Fair-code (Sustainable Use License + Enterprise License)
- **Kiến trúc**: Monorepo với Turbo

---

## 2. Kiến Trúc Tổng Thể

### 2.1. Monorepo Structure

n8n sử dụng **monorepo pattern** với các công cụ:
- **pnpm workspaces**: Quản lý dependencies
- **Turbo**: Build system và task runner
- **TypeScript**: Ngôn ngữ chính

```
n8n/
├── packages/
│   ├── cli/              # Main CLI application (entry point)
│   ├── core/             # Core workflow execution engine
│   ├── workflow/         # Workflow data structures
│   ├── nodes-base/      # Base nodes (400+ integrations)
│   ├── frontend/         # Frontend packages
│   │   ├── editor-ui/    # Main UI application
│   │   └── @n8n/        # Shared frontend packages
│   └── @n8n/            # Backend shared packages
├── cypress/             # E2E tests
└── scripts/             # Build & deployment scripts
```

### 2.2. Entry Point

**File chính**: `packages/cli/bin/n8n`

Luồng khởi động:
1. Kiểm tra Node.js version
2. Load environment variables (dotenv)
3. Load config
4. Khởi tạo Dependency Injection Container
5. Đăng ký và thực thi commands

```typescript
// packages/cli/bin/n8n
const { Container } = await import('@n8n/di');
const { CommandRegistry } = await import('../dist/command-registry.js');
await Container.get(CommandRegistry).execute();
```

---

## 3. Các Package Chính

### 3.1. CLI Package (`packages/cli/`)

**Vai trò**: Main application entry point, xử lý commands và server

**Cấu trúc chính**:
- `src/commands/`: Các CLI commands (start, worker, webhook, etc.)
- `src/server.ts`: Express server setup
- `src/controllers/`: REST API controllers
- `src/services/`: Business logic services
- `src/workflow-runner.ts`: Workflow execution orchestrator
- `src/active-workflow-manager.ts`: Quản lý active workflows

**Commands chính**:
- `start`: Khởi động n8n server
- `worker`: Chạy worker process (queue mode)
- `webhook`: Chạy webhook-only server
- `import/export`: Import/export workflows
- `user-management`: Quản lý users

### 3.2. Core Package (`packages/core/`)

**Vai trò**: Workflow execution engine - trái tim của n8n

**Chức năng chính**:
- `src/execution-engine/workflow-execute.ts`: Thực thi workflow
- `src/execution-engine/node-execution-context/`: Context cho node execution
- `src/execution-engine/routing-node.ts`: Điều hướng data giữa các nodes

**Luồng thực thi workflow**:
1. Parse workflow graph
2. Tìm start nodes (trigger nodes)
3. Thực thi từng node theo thứ tự
4. Truyền data giữa các nodes
5. Xử lý errors và retries

### 3.3. Workflow Package (`packages/workflow/`)

**Vai trò**: Định nghĩa data structures và utilities cho workflows

**Các thành phần**:
- Workflow class: Đại diện cho một workflow
- Node types: Interface cho các loại nodes
- Execution data structures
- Helper functions

### 3.4. Nodes Base (`packages/nodes-base/`)

**Vai trò**: Chứa 400+ node integrations

**Cấu trúc**:
```
nodes-base/
├── nodes/              # Các node implementations
│   ├── HTTP/          # HTTP Request node
│   ├── Google/        # Google integrations
│   ├── Slack/         # Slack integration
│   └── ...            # 400+ nodes khác
└── credentials/        # Credential types
```

**Mỗi node bao gồm**:
- `*.node.ts`: Node implementation
- `*.node.json`: Node metadata (description, parameters)
- `*.svg`: Node icon

### 3.5. Frontend Packages

#### Editor UI (`packages/frontend/editor-ui/`)
- **Framework**: Vue 3 + TypeScript
- **Build tool**: Vite
- **UI Library**: Element Plus
- **State Management**: Pinia
- **Routing**: Vue Router

**Cấu trúc**:
- `src/components/`: Vue components
- `src/composables/`: Vue composables
- `src/stores/`: Pinia stores
- `src/views/`: Page views
- `src/api/`: API client functions

#### Design System (`packages/frontend/@n8n/design-system/`)
- Shared UI components
- Design tokens
- SCSS styles

### 3.6. Backend Shared Packages (`packages/@n8n/`)

- **`@n8n/db`**: Database layer (TypeORM)
- **`@n8n/config`**: Configuration management
- **`@n8n/di`**: Dependency Injection container
- **`@n8n/decorators`**: TypeScript decorators
- **`@n8n/permissions`**: Permission system
- **`@n8n/api-types`**: API type definitions
- **`@n8n/backend-common`**: Common backend utilities
- **`@n8n/task-runner`**: Task runner for queue mode

---

## 4. Luồng Hoạt Động

### 4.1. Khởi Động Application

```mermaid
graph TD
    A[CLI Entry Point] --> B[Load Config]
    B --> C[Init DI Container]
    C --> D[Register Commands]
    D --> E[Execute Command]
    E --> F{Command Type?}
    F -->|start| G[Start Server]
    F -->|worker| H[Start Worker]
    F -->|webhook| I[Start Webhook Server]
    G --> J[Load Nodes & Credentials]
    J --> K[Init Database]
    K --> L[Start Express Server]
    L --> M[Load Active Workflows]
```

**Chi tiết khởi động** (`packages/cli/src/commands/start.ts`):
1. Initialize crash journal
2. Load nodes và credentials
3. Initialize database connection
4. Setup license (Enterprise features)
5. Initialize services (binary data, webhooks, etc.)
6. Start Express server
7. Load và activate workflows

### 4.2. Workflow Execution Flow

```mermaid
graph TD
    A[Workflow Trigger] --> B[WorkflowRunner.run]
    B --> C{Execution Mode?}
    C -->|Queue| D[Enqueue to Redis/Bull]
    C -->|Regular| E[Run in Main Process]
    D --> F[Worker Picks Up]
    F --> E
    E --> G[WorkflowExecute.run]
    G --> H[Find Start Nodes]
    H --> I[Execute Nodes Sequentially]
    I --> J[Process Node Output]
    J --> K{More Nodes?}
    K -->|Yes| I
    K -->|No| L[Save Execution Result]
    L --> M[Return to Caller]
```

**Chi tiết execution**:
1. **WorkflowRunner** (`packages/cli/src/workflow-runner.ts`):
   - Nhận execution request
   - Quyết định queue mode hay regular mode
   - Tạo execution ID
   - Gọi execution engine

2. **WorkflowExecute** (`packages/core/src/execution-engine/workflow-execute.ts`):
   - Parse workflow graph
   - Tìm start nodes (trigger nodes)
   - Thực thi từng node:
     - Load node type
     - Execute node function
     - Process output data
     - Pass to next nodes
   - Xử lý errors và retries

3. **Node Execution**:
   - Mỗi node có `execute()` method
   - Nhận input data từ previous nodes
   - Thực hiện operation (API call, data transform, etc.)
   - Trả về output data

### 4.3. Request Flow (API)

```mermaid
graph TD
    A[HTTP Request] --> B[Express Middleware]
    B --> C[Auth Middleware]
    C --> D[Controller]
    D --> E[Service Layer]
    E --> F[Repository/DB]
    F --> G[Response]
```

**Ví dụ**: Tạo workflow
1. Request → `POST /api/v1/workflows`
2. Controller → `WorkflowsController.create()`
3. Service → `WorkflowService.create()`
4. Repository → `WorkflowRepository.save()`
5. Response → Return workflow data

---

## 5. Công Nghệ Sử Dụng

### 5.1. Backend

- **Runtime**: Node.js (>=22.16)
- **Language**: TypeScript
- **Framework**: Express.js 5.x
- **ORM**: TypeORM (custom fork: `@n8n/typeorm`)
- **Database**: 
  - SQLite (default)
  - PostgreSQL
  - MySQL/MariaDB
- **Queue**: Bull (Redis-based)
- **DI Container**: Custom (`@n8n/di`)
- **Validation**: Zod
- **Authentication**: JWT, OAuth2, SAML, LDAP
- **WebSockets**: ws library

### 5.2. Frontend

- **Framework**: Vue 3 (Composition API)
- **Language**: TypeScript
- **Build Tool**: Vite
- **UI Library**: Element Plus
- **State Management**: Pinia
- **Routing**: Vue Router 4
- **Styling**: SCSS + Tailwind CSS
- **Icons**: unplugin-icons
- **Code Editor**: CodeMirror

### 5.3. Testing

- **Unit Tests**: Jest
- **E2E Tests**: Cypress
- **Playwright**: For some tests
- **Vitest**: For some packages

### 5.4. DevOps & Build

- **Monorepo**: pnpm workspaces + Turbo
- **Linting**: ESLint + Biome
- **Formatting**: Biome
- **CI/CD**: GitHub Actions (implied)
- **Docker**: Docker images for deployment

---

## 6. Database Schema

### 6.1. Main Entities

**Workflows**:
- `id`, `name`, `nodes`, `connections`, `active`, `settings`
- `tags`, `pinData`, `versionId`

**Executions**:
- `id`, `workflowId`, `finished`, `stoppedAt`
- `workflowData`, `data` (execution results)
- `mode` (manual, trigger, webhook, etc.)

**Credentials**:
- `id`, `name`, `type`, `data` (encrypted)
- `nodesAccess` (permissions)

**Users**:
- `id`, `email`, `password` (hashed)
- `firstName`, `lastName`, `role`

**Settings**:
- Key-value pairs for application settings

### 6.2. Database Layer

**Location**: `packages/@n8n/db/`

- **Entities**: TypeORM entities
- **Repositories**: Data access layer
- **Migrations**: Database migrations
- **Seeds**: Initial data

---

## 7. Security Features

### 7.1. Authentication & Authorization

- **JWT**: Token-based authentication
- **OAuth2**: Third-party authentication
- **SAML**: Enterprise SSO
- **LDAP**: Directory service integration
- **MFA**: Multi-factor authentication
- **RBAC**: Role-based access control

### 7.2. Data Protection

- **Credential Encryption**: Encrypted storage
- **XSS Protection**: Input sanitization
- **CSRF Protection**: CSRF tokens
- **Rate Limiting**: Express rate limit
- **Helmet**: Security headers

### 7.3. Enterprise Features

- **Audit Logs**: Track user actions
- **Security Audit**: Vulnerability scanning
- **Environment Variables**: Secure storage
- **External Secrets**: Integration with secret managers

---

## 8. Scaling & Performance

### 8.1. Queue Mode

**Regular Mode**: Single process execution
**Queue Mode**: Distributed execution với Redis + Bull

**Components**:
- **Main Instance**: API server, workflow management
- **Worker Instances**: Execute workflows
- **Webhook Instances**: Handle webhooks only

### 8.2. Multi-Main Setup

Enterprise feature cho high availability:
- Multiple main instances
- Leader election
- Shared state via Redis

### 8.3. Caching

- **Redis**: Queue, pub/sub, caching
- **In-memory**: Local caching

---

## 9. Extension Points

### 9.1. Custom Nodes

Developers có thể tạo custom nodes:
- Implement `INodeType` interface
- Define node metadata (JSON)
- Package as npm package

### 9.2. Community Packages

- Load từ npm registry
- Isolated execution
- Version management

### 9.3. Webhooks

- Custom webhook endpoints
- Dynamic webhook paths
- Webhook authentication

---

## 10. API Structure

### 10.1. REST API

**Base Path**: `/api/v1/`

**Main Endpoints**:
- `/workflows`: Workflow CRUD
- `/executions`: Execution management
- `/credentials`: Credential management
- `/users`: User management
- `/node-types`: Available nodes
- `/webhooks`: Webhook management

### 10.2. Public API

**Location**: `packages/cli/src/public-api/`

- OpenAPI/Swagger specification
- Separate authentication
- Rate limiting
- API keys

---

## 11. Development Workflow

### 11.1. Setup

```bash
# Install dependencies
pnpm install

# Build all packages
pnpm build

# Start development
pnpm dev
```

### 11.2. Commands

- `pnpm dev`: Start all services
- `pnpm dev:be`: Backend only
- `pnpm dev:fe`: Frontend only
- `pnpm test`: Run tests
- `pnpm lint`: Lint code
- `pnpm format`: Format code

### 11.3. Testing

- Unit tests: `pnpm test:backend`, `pnpm test:frontend`
- E2E tests: `pnpm dev:e2e`
- Node tests: `pnpm test:nodes`

---

## 12. Key Design Patterns

### 12.1. Dependency Injection

Sử dụng custom DI container (`@n8n/di`):
- Service decorator: `@Service()`
- Inject dependencies via constructor
- Singleton pattern

### 12.2. Command Pattern

CLI commands được implement như classes:
- `@Command()` decorator
- Extend `BaseCommand`
- Flags validation với Zod

### 12.3. Repository Pattern

Data access layer:
- TypeORM repositories
- Abstract database operations
- Easy testing với mocks

### 12.4. Event-Driven Architecture

- Event bus cho internal events
- WebSocket cho real-time updates
- Pub/Sub cho scaling mode

---

## 13. File Structure Highlights

### 13.1. Important Files

**Backend**:
- `packages/cli/src/server.ts`: Express server setup
- `packages/cli/src/workflow-runner.ts`: Workflow execution orchestrator
- `packages/core/src/execution-engine/workflow-execute.ts`: Core execution engine
- `packages/cli/src/active-workflow-manager.ts`: Active workflow management

**Frontend**:
- `packages/frontend/editor-ui/src/main.ts`: Frontend entry point
- `packages/frontend/editor-ui/src/router.ts`: Routing configuration
- `packages/frontend/editor-ui/src/stores/`: State management

**Config**:
- `packages/cli/src/config/`: Configuration schema
- `packages/@n8n/config/`: Shared config utilities

---

## 14. Tổng Kết

### 14.1. Điểm Mạnh

1. **Kiến trúc rõ ràng**: Monorepo với separation of concerns
2. **Type-safe**: TypeScript end-to-end
3. **Extensible**: Dễ dàng thêm nodes và features
4. **Scalable**: Queue mode cho distributed execution
5. **Developer-friendly**: Good tooling và documentation

### 14.2. Điểm Cần Lưu Ý

1. **Complexity**: Codebase lớn, nhiều layers
2. **Dependencies**: Nhiều dependencies, cần quản lý cẩn thận
3. **Database**: TypeORM có thể phức tạp với migrations
4. **Testing**: Cần coverage tốt hơn ở một số areas

### 14.3. Hướng Phát Triển

- AI integration (LangChain nodes)
- Better performance optimization
- Enhanced security features
- Improved developer experience
- More integrations

---

## 15. Tài Liệu Tham Khảo

- **Official Docs**: https://docs.n8n.io
- **API Reference**: `/api/v1/docs` (khi server chạy)
- **Contributing Guide**: `CONTRIBUTING.md`
- **Code Comments**: Source code có comments chi tiết

---

*Tài liệu này được tạo tự động từ phân tích source code. Để cập nhật, vui lòng xem lại source code trực tiếp.*

