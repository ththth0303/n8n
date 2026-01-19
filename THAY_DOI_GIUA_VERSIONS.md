# Tổng Hợp Thay Đổi Giữa Version 1.104.0 và 2.1.1

## 📊 Tổng Quan

- **Version cũ**: 1.104.0
- **Version mới**: 2.1.1
- **Số commits**: ~2318 commits
- **Thời gian phát hành**: 2.0.0 (08/12/2025) → 2.1.1 (17/12/2025)

---

## 🚨 Breaking Changes (Thay Đổi Phá Vỡ)

### 1. **Version 2.0.0 - Runners Image**

**Thay đổi:**
- Lệnh `npm` không còn khả dụng trong image `n8nio/runners`
- Chỉ có `pnpm` được hỗ trợ cho package management

**Hành động cần thiết:**
- Nếu bạn đang extend `n8nio/runners` image và sử dụng `npm` để cài dependencies
- Thay thế tất cả lệnh `npm install` bằng `pnpm install` trong Dockerfile hoặc scripts

### 2. **Version 1.122.0 - Third-party Dependencies**

**Thay đổi:**
- Cách thêm third-party dependencies vào `n8nio/runners` image đã thay đổi

**Hành động cần thiết:**
- Nếu bạn đang thêm dependencies qua `package.json` và `extras.txt`
- Cần extend image theo hướng dẫn mới: https://docs.n8n.io/hosting/configuration/task-runners/#adding-extra-dependencies

### 3. **Version 1.113.0 - Git Node Bare Repositories**

**Thay đổi:**
- Hỗ trợ bare repositories trong Git Node bị loại bỏ trong cloud version (lý do bảo mật)
- Thêm env variable `N8N_GIT_NODE_DISABLE_BARE_REPOS` cho self-hosted

**Hành động cần thiết:**
- Nếu workflows sử dụng Git Node với bare git repositories

### 4. **Version 1.109.0 - Webhook HTML Responses**

**Thay đổi:**
- Webhook HTML responses được sandbox trong iframe (từ 1.103.1)
- Cơ chế sandboxing chuyển sang dùng `Content-Security-Policy` header thay vì `iframe`

**Hành động cần thiết:**
- Nếu workflows trả về HTML responses từ `Webhook Trigger` node hoặc `Respond to Webhook` node

### 5. **Version 1.107.0 - CLI Flag Removal**

**Thay đổi:**
- CLI flag `--reinstallMissingPackages` đã bị xóa (deprecated từ 1.154.0)

**Hành động cần thiết:**
- Chuyển sang dùng env variable `N8N_REINSTALL_MISSING_PACKAGES`

### 6. **Version 1.103.0 - Webhook Node responseData**

**Thay đổi:**
- Không còn cho phép sử dụng `responseData` trong Webhook node
- Được sandbox trong iframe, có thể break workflows dùng browser APIs như `localStorage` và `fetch`

**Hành động cần thiết:**
- Nếu workflow sử dụng Webhook node với JavaScript trong `responseData` để gọi `fetch` hoặc truy cập `localStorage`

### 7. **Version 1.102.0 - Task Runner Security Flag**

**Thay đổi:**
- Flag `N8N_RUNNERS_ALLOW_PROTOTYPE_MUTATION` được thay bằng `N8N_RUNNERS_INSECURE_MODE`
- Flag mới disable tất cả security measures của task runner

**Hành động cần thiết:**
- Nếu đang dùng flag cũ, chuyển sang `N8N_RUNNERS_INSECURE_MODE=true` (cẩn thận với security)

### 8. **Version 1.98.0 - Node.js Version**

**Thay đổi:**
- Node.js version tối thiểu: **v20** (từ v18)

**Hành động cần thiết:**
- Upgrade Node.js lên v20 hoặc cao hơn

---

## ✨ Tính Năng Mới Quan Trọng

### Version 2.1.1 (17/12/2025)

**Bug Fixes:**
- Fix AI builder connection validation
- Fix error running evaluations in queue mode
- Fix workflow nodes không update khi activate/deactivate
- Fix Chat hub model selection

### Version 2.1.0 (15/12/2025)

**Tính năng mới:**
- **AI Agent Node v3**: Hỗ trợ thinking mode cho Anthropic models
- **AI Agent Tool Node v3**: Version mới với nhiều cải tiến
- **Workflow History**: Tự động tạo history records khi import workflows
- **Chat Hub**: Cải thiện model selection và streaming
- **Data Table Node**: Convert dates to ISO strings
- **Node Feature Flags**: Hệ thống feature flags cho nodes

**Bug Fixes:**
- Fix AI Agent maxIterations handling
- Fix webhook trigger node tests
- Fix workflow sharing modal
- Fix data table date handling
- Fix MCP client node dynamic registration

### Version 2.0.0 (08/12/2025) - Major Release

**Tính năng chính:**
- **Breaking Changes Audit System**: Hệ thống kiểm tra breaking changes tự động
- **Workflow History**: Lịch sử thay đổi workflows cho tất cả users
- **Workflow Descriptions**: Thêm mô tả cho workflows
- **Improved Workflow Search**: Tìm kiếm workflows tốt hơn
- **Breaking Change Audit Page**: UI để xem breaking changes
- **Custom Encryption Keys**: Hỗ trợ encryption keys tùy chỉnh cho import/export
- **MySQL/MariaDB Support**: Thêm hỗ trợ MySQL và MariaDB
- **OAuth for MCP Server**: OAuth support cho MCP server
- **SAML JIT Provisioning**: Just-in-time role provisioning cho SAML login
- **Distroless Runners Image**: Image mới cho runners (bảo mật hơn)

**Cải tiến:**
- **AI Builder**: Nhiều cải tiến cho AI workflow builder
- **Editor**: Simplified empty layout, better UX
- **Expression Editor**: Preview HTML/Markdown trong results pane
- **Data Tables**: Global row search, improved UI
- **Security**: Nhiều cải tiến bảo mật

---

## 🔧 Cải Tiến Kỹ Thuật

### Core Engine
- **Workflow Execution**: Cải thiện performance và error handling
- **Queue Mode**: Fix nhiều bugs trong queue mode
- **Binary Data**: Cải thiện xử lý binary data
- **Execution Data**: Tối ưu query execution data từ DB

### Security
- **Task Runner**: Harden security restrictions
- **Native Python Runner**: Bảo mật tốt hơn
- **SAML**: Chỉ cho phép relative redirects
- **HTTP Proxy**: Custom agent để handle proxies
- **Distroless Image**: Image nhẹ và bảo mật hơn

### Database
- **MySQL/MariaDB Support**: Thêm hỗ trợ mới
- **Workflow Index**: Build index khi server start
- **Query Optimization**: Tối ưu queries

### API
- **Public API**: Cải thiện schema specs
- **Dynamic Node Parameters**: Hỗ trợ trong Public API schema
- **Breaking Changes API**: API để check breaking changes

---

## 🐛 Bug Fixes Quan Trọng

### Version 2.1.x
- Fix AI Agent tool execution issues
- Fix webhook trigger node registration
- Fix workflow activation/deactivation events
- Fix data table date conversion
- Fix MCP client node issues
- Fix chat hub file upload với streaming

### Version 2.0.x
- Fix workflow execution data handling
- Fix partial execution với loops
- Fix subworkflow binary duplication
- Fix webhook HTML response sandboxing
- Fix credential save validation
- Fix many AI-related bugs

---

## 📝 Migration Guide

### 1. Backup Dữ Liệu
```bash
# Export workflows và credentials
n8n export:workflow --backup --output=backups/latest/
n8n export:credentials --backup --output=backups/latest/
```

### 2. Upgrade Node.js
- Đảm bảo Node.js >= v20

### 3. Update Dependencies
```bash
pnpm install
```

### 4. Check Breaking Changes
- Sử dụng Breaking Changes Audit Page trong UI
- Review các breaking changes liên quan đến workflows của bạn

### 5. Update Workflows
- Kiểm tra và update các workflows sử dụng:
  - Webhook nodes với `responseData`
  - Git Node với bare repositories
  - Custom runners với `npm`

### 6. Test Thoroughly
- Test tất cả workflows quan trọng
- Kiểm tra queue mode nếu đang sử dụng
- Verify AI workflows nếu có

---

## 🎯 Các Thay Đổi Theo Category

### AI/ML Features
- ✅ AI Agent Node v3 với thinking mode
- ✅ AI Agent Tool Node v3
- ✅ AI Builder improvements
- ✅ Chat Hub enhancements
- ✅ Guardrails Node mới
- ✅ Better AI tool execution

### Workflow Management
- ✅ Workflow History cho tất cả users
- ✅ Workflow Descriptions
- ✅ Improved workflow search
- ✅ Breaking Changes Audit
- ✅ Better workflow sharing

### Security
- ✅ Distroless runners image
- ✅ Hardened task runner security
- ✅ SAML improvements
- ✅ Better proxy handling
- ✅ Security fixes

### Database
- ✅ MySQL/MariaDB support
- ✅ Workflow indexing
- ✅ Query optimizations
- ✅ Better data handling

### UI/UX
- ✅ Simplified empty layout
- ✅ Better expression editor
- ✅ Improved data tables
- ✅ Better error messages
- ✅ Enhanced modals

---

## ⚠️ Lưu Ý Quan Trọng

1. **Major Version Jump**: Từ 1.x lên 2.x có nhiều breaking changes
2. **Node.js Version**: Phải upgrade lên v20
3. **Backup**: Luôn backup trước khi upgrade
4. **Testing**: Test kỹ các workflows quan trọng
5. **Breaking Changes**: Sử dụng Breaking Changes Audit để check
6. **Documentation**: Đọc kỹ changelog và breaking changes docs

---

## 📚 Tài Liệu Tham Khảo

- **CHANGELOG.md**: Chi tiết tất cả thay đổi
- **BREAKING-CHANGES.md**: Danh sách breaking changes
- **Migration Guide**: https://docs.n8n.io
- **Release Notes**: Xem trên GitHub releases

---

## 🔄 So Sánh Nhanh

| Aspect | 1.104.0 | 2.1.1 |
|--------|---------|-------|
| Node.js | >=18 | >=20 |
| Runners | npm + pnpm | pnpm only |
| Workflow History | Limited | Full support |
| Breaking Changes Audit | ❌ | ✅ |
| MySQL/MariaDB | ❌ | ✅ |
| AI Agent v3 | ❌ | ✅ |
| Distroless Image | ❌ | ✅ |
| Breaking Changes UI | ❌ | ✅ |

---

*Tài liệu này được tạo tự động từ CHANGELOG.md và BREAKING-CHANGES.md. Để biết chi tiết đầy đủ, vui lòng xem các file gốc.*

