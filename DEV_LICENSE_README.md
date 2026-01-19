# ✅ Dev License Đã Được Enable

## 🎉 Đã Hoàn Thành

1. ✅ **Patch đã được apply** vào `packages/cli/src/license.ts`
2. ✅ **Config file đã được tạo** tại `.env.dev-license`

## 🚀 Cách Sử Dụng

### Bước 1: Load Environment Variables

```bash
source .env.dev-license
```

Hoặc set manual:

```bash
export N8N_DEV_FEATURES="sharing,ldap,saml,oidc,sourceControl,variables,externalSecrets,advancedPermissions,apiKeyScopes,workflowDiffs,customRoles,folders,insights:viewSummary,insights:viewDashboard,insights:viewHourlyData"
```

### Bước 2: Start n8n

```bash
pnpm start
```

### Bước 3: Kiểm Tra

Truy cập: http://localhost:5678/settings/usage

Hoặc check trong browser console:

```javascript
// Check enterprise features
const settings = await fetch('/rest/settings').then(r => r.json());
console.log('Enterprise Features:', settings.enterprise);
```

## 📋 Features Đã Enable

Các features sau đã được enable trong dev mode:

- ✅ `feat:sharing` - Workflow & Credential Sharing
- ✅ `feat:ldap` - LDAP Authentication
- ✅ `feat:saml` - SAML SSO
- ✅ `feat:oidc` - OIDC SSO
- ✅ `feat:sourceControl` - Source Control (Git)
- ✅ `feat:variables` - Environment Variables
- ✅ `feat:externalSecrets` - External Secrets
- ✅ `feat:advancedPermissions` - Advanced Permissions
- ✅ `feat:apiKeyScopes` - API Key Scopes
- ✅ `feat:workflowDiffs` - Workflow Diffs
- ✅ `feat:customRoles` - Custom Roles
- ✅ `feat:folders` - Folders
- ✅ `feat:insights:viewSummary` - Insights Summary
- ✅ `feat:insights:viewDashboard` - Insights Dashboard
- ✅ `feat:insights:viewHourlyData` - Insights Hourly Data

## 🔧 Customize Features

Để enable thêm hoặc bớt features, sửa environment variable:

```bash
# Enable chỉ một số features
export N8N_DEV_FEATURES="sharing,ldap,saml"

# Hoặc enable tất cả
export N8N_DEV_FEATURES="sharing,ldap,saml,oidc,sourceControl,variables,externalSecrets,advancedPermissions,apiKeyScopes,workflowDiffs,customRoles,folders,insights:viewSummary,insights:viewDashboard,insights:viewHourlyData,mfaEnforcement,logStreaming,advancedExecutionFilters,debugInEditor,binaryDataS3,multipleMainInstances,workerView,aiBuilder,dynamicCredentials"
```

## ⚠️ Lưu Ý Quan Trọng

1. **Không commit code đã modify** (`packages/cli/src/license.ts`)
2. **Revert patch trước khi commit**:
   ```bash
   git checkout packages/cli/src/license.ts
   ```
3. **Chỉ sử dụng trong development local**
4. **File `.env.dev-license` đã được gitignore** (không commit)

## 🔄 Revert Patch

Nếu muốn revert patch:

```bash
git checkout packages/cli/src/license.ts
```

Hoặc manually sửa lại method `isLicensed` về:

```typescript
isLicensed(feature: BooleanLicenseFeature) {
  return this.manager?.hasFeatureEnabled(feature) ?? false;
}
```

## 📝 Logs

Khi start n8n với dev license, bạn sẽ thấy log:

```
🔧 DEV MODE: Feature feat:sharing enabled via N8N_DEV_FEATURES
🔧 DEV MODE: Feature feat:ldap enabled via N8N_DEV_FEATURES
...
```

## 🎯 Test Features

Sau khi start, bạn có thể test:

1. **Workflow Sharing**: Tạo workflow và thử share với user khác
2. **Source Control**: Vào Settings > Source Control
3. **Variables**: Vào Settings > Variables
4. **External Secrets**: Vào Settings > External Secrets
5. **LDAP/SAML/OIDC**: Vào Settings > SSO

## 📚 Tài Liệu

- Chi tiết: `HUONG_DAN_TAO_LICENSE_DEV.md`
- Danh sách features: `TINH_NANG_ENTERPRISE.md`

---

**Happy Coding! 🚀**

