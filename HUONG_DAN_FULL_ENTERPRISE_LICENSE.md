# Hướng Dẫn Kích Hoạt FULL Enterprise License cho Development

## 🎯 Mục Đích

Kích hoạt **TẤT CẢ** tính năng Enterprise trong n8n cho môi trường development, bao gồm:
- ✅ Log Streaming
- ✅ Tất cả SSO (LDAP, SAML, OIDC)
- ✅ Advanced Permissions
- ✅ Source Control
- ✅ Variables
- ✅ External Secrets
- ✅ AI Features
- ✅ Insights
- ✅ Và tất cả features khác...

## 🚀 Quick Start

### Bước 1: Tạo Config File

```bash
./scripts/enable-full-enterprise-license.sh
```

Script này sẽ tạo file `.env.full-enterprise` với tất cả features enabled.

### Bước 2: Rebuild Code (Nếu cần)

```bash
# Nếu đã modify license.ts, cần rebuild
cd packages/cli
pnpm build
cd ../..
```

### Bước 3: Start n8n với Full Enterprise License

```bash
./scripts/start-with-full-enterprise.sh
```

Hoặc manual:

```bash
source .env.full-enterprise
pnpm start
```

## 📋 Cách Hoạt Động

### Environment Variable: `N8N_DEV_FULL_LICENSE`

Khi set `N8N_DEV_FULL_LICENSE=true`, code sẽ:

1. **Enable TẤT CẢ features** trong `isLicensed()`:
   ```typescript
   if (process.env.N8N_DEV_FULL_LICENSE === 'true') {
     return true; // Enable ALL features
   }
   ```

2. **Unlimited tất cả quotas**:
   - Users: Unlimited
   - Workflows: Unlimited
   - Variables: Unlimited
   - Team Projects: Unlimited
   - AI Credits: Unlimited
   - Workflow History: No prune limit

3. **Plan Name**: Hiển thị "Enterprise Dev"

## ✅ Features Được Enable

### Authentication & SSO
- ✅ LDAP Authentication
- ✅ SAML SSO
- ✅ OIDC SSO
- ✅ MFA Enforcement

### Collaboration
- ✅ Workflow & Credential Sharing
- ✅ Advanced Permissions
- ✅ Custom Roles
- ✅ Project Roles (Admin, Editor, Viewer)

### DevOps
- ✅ Source Control (Git)
- ✅ Environment Variables
- ✅ External Secrets
- ✅ Log Streaming

### Security
- ✅ API Key Scopes
- ✅ Workflow Diffs
- ✅ Audit Logs

### Monitoring & Debugging
- ✅ Advanced Execution Filters
- ✅ Debug in Editor
- ✅ Worker View

### AI Features
- ✅ AI Assistant
- ✅ Ask AI
- ✅ AI Builder
- ✅ AI Credits

### Organization
- ✅ Folders
- ✅ Insights (Summary, Dashboard, Hourly Data)
- ✅ Team Projects

### Infrastructure
- ✅ Binary Data S3
- ✅ Multiple Main Instances

## 🔍 Kiểm Tra License

### 1. Check Backend

```bash
curl http://localhost:5678/rest/license | jq
```

Response sẽ có:
```json
{
  "license": {
    "planName": "Enterprise Dev",
    "planId": "..."
  },
  "usage": {
    "activeWorkflowTriggers": {
      "value": 0,
      "limit": -1
    },
    "users": {
      "value": 1,
      "limit": -1
    }
  }
}
```

### 2. Check Frontend Settings

Truy cập: http://localhost:5678/rest/settings

Hoặc trong browser console:
```javascript
const settings = await fetch('/rest/settings').then(r => r.json());
console.log('Enterprise Features:', settings.enterprise);
console.log('Plan Name:', settings.license.planName);
```

### 3. Kiểm Tra Log Streaming

Truy cập: http://localhost:5678/settings/log-streaming

Nếu thấy giao diện Log Streaming (không phải "Available on Enterprise plan"), nghĩa là đã enable thành công!

## 📝 Code Modifications

### File: `packages/cli/src/license.ts`

Đã modify các methods sau:

1. **`isLicensed()`**: Enable tất cả features nếu `N8N_DEV_FULL_LICENSE=true`
2. **`getUsersLimit()`**: Return unlimited nếu full license
3. **`getTriggerLimit()`**: Return unlimited nếu full license
4. **`getVariablesLimit()`**: Return unlimited nếu full license
5. **`getTeamProjectLimit()`**: Return unlimited nếu full license
6. **`getAiCredits()`**: Return unlimited nếu full license
7. **`getWorkflowHistoryPruneLimit()`**: Return unlimited nếu full license
8. **`isWithinUsersLimit()`**: Always return true nếu full license
9. **`getPlanName()`**: Return "Enterprise Dev" nếu full license

## ⚠️ Lưu Ý Quan Trọng

1. **CHỈ dùng cho Development**: Không dùng trong production!
2. **Không commit code modify**: Code modify license.ts chỉ nên dùng local
3. **Rebuild sau khi modify**: Nếu modify code, cần rebuild trước khi start
4. **Environment variable**: Phải set trước khi start n8n

## 🔧 Troubleshooting

### Vấn đề: Features vẫn chưa enable

**Giải pháp:**
1. Kiểm tra env var đã được set:
   ```bash
   echo $N8N_DEV_FULL_LICENSE
   # Phải output: true
   ```

2. Rebuild code:
   ```bash
   cd packages/cli
   pnpm build
   cd ../..
   ```

3. Restart n8n với env var:
   ```bash
   source .env.full-enterprise
   pnpm start
   ```

### Vấn đề: Log Streaming vẫn hiện "Available on Enterprise plan"

**Giải pháp:**
1. Check frontend service có load license state đúng không
2. Clear browser cache
3. Restart n8n và refresh browser

## 📚 Tài Liệu Tham Khảo

- License Service: `packages/cli/src/license.ts`
- Frontend Service: `packages/cli/src/services/frontend.service.ts`
- License Constants: `packages/@n8n/constants/src/index.ts`
- Tất cả Enterprise Features: `TINH_NANG_ENTERPRISE.md`

## 🎉 Kết Quả

Sau khi enable full enterprise license, bạn sẽ có:

- ✅ Tất cả enterprise features hoạt động
- ✅ Unlimited quotas
- ✅ Plan name hiển thị "Enterprise Dev"
- ✅ Có thể test và phát triển đầy đủ như Enterprise Edition chính thức

