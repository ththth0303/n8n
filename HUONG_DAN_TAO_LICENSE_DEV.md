# Hướng Dẫn Tạo License Dev để Test Tính Năng Enterprise

## 📋 Tổng Quan

Trong môi trường development, bạn có thể enable các tính năng Enterprise bằng cách:
1. **Sử dụng Ephemeral License** (N8N_LICENSE_CERT) - Khuyến nghị
2. **Sử dụng Activation Key** (N8N_LICENSE_ACTIVATION_KEY)
3. **Modify code để bypass license check** (Chỉ cho dev local)

## 🎯 Phương Pháp 1: Sử dụng Ephemeral License (Khuyến nghị)

### Cách hoạt động

n8n hỗ trợ **ephemeral license** thông qua environment variable `N8N_LICENSE_CERT`. License này được load trực tiếp từ env var và không cần kết nối đến license server.

### Tạo Ephemeral License

Ephemeral license là một JSON string được encode. Bạn có thể tạo một license dev đơn giản:

#### Option A: Sử dụng License từ n8n (Nếu có)

Nếu bạn có access đến license server của n8n, có thể request một ephemeral license:

```bash
# Request ephemeral license từ license server
curl -X POST https://license.n8n.io/v1/ephemeral \
  -H "Content-Type: application/json" \
  -d '{
    "tenantId": 1,
    "productIdentifier": "n8n-2.1.1",
    "features": ["feat:sharing", "feat:ldap", "feat:saml", "feat:oidc"]
  }'
```

#### Option B: Tạo License Dev đơn giản (Local Development)

**⚠️ Lưu ý**: Đây chỉ là cách để test local, không phải license thực sự. Bạn cần modify code để bypass validation.

### Sử dụng Environment Variable

```bash
# Set ephemeral license
export N8N_LICENSE_CERT='{"features":["feat:sharing","feat:ldap"],"planName":"Enterprise Dev"}'

# Hoặc trong .env file
echo 'N8N_LICENSE_CERT={"features":["feat:sharing","feat:ldap"],"planName":"Enterprise Dev"}' >> .env
```

## 🔑 Phương Pháp 2: Sử dụng Activation Key

### Cách hoạt động

Bạn có thể sử dụng activation key để activate license từ license server:

```bash
# Set activation key
export N8N_LICENSE_ACTIVATION_KEY="your-activation-key-here"

# Start n8n
pnpm start
```

License sẽ được activate tự động khi start n8n.

### Lấy Activation Key

1. **Từ n8n Cloud**: Nếu bạn có account n8n Cloud, có thể lấy activation key từ dashboard
2. **Request Trial**: Sử dụng API để request trial license
3. **Development License**: Liên hệ n8n để xin development license

## 🛠️ Phương Pháp 3: Modify Code để Bypass License Check (Chỉ Dev Local)

### ⚠️ Cảnh Báo

**CHỈ SỬ DỤNG CHO DEVELOPMENT LOCAL!** Không commit code này lên repository.

### Cách 1: Modify License Service

Tạo file patch để bypass license check:

```typescript
// packages/cli/src/license.ts (temporary modification)

// Thêm vào đầu class License
private devMode = process.env.NODE_ENV === 'development' && process.env.N8N_DEV_LICENSE === 'true';

// Modify isLicensed method
isLicensed(feature: string): boolean {
  if (this.devMode) {
    // Enable tất cả features trong dev mode
    return true;
  }
  // Original implementation
  return this.manager?.isLicensed(feature) ?? false;
}
```

### Cách 2: Sử dụng Environment Variable để Enable Features

Tạo một script helper để enable features:

```typescript
// scripts/enable-dev-license.ts
import { Container } from '@n8n/di';
import { License } from '@/license';
import { LICENSE_FEATURES } from '@n8n/constants';

const enabledFeatures = process.env.N8N_DEV_FEATURES?.split(',') || [];

if (enabledFeatures.length > 0) {
  const license = Container.get(License);
  
  // Override license check methods
  const originalIsLicensed = license.isLicensed.bind(license);
  license.isLicensed = (feature: string) => {
    if (enabledFeatures.includes(feature)) {
      return true;
    }
    return originalIsLicensed(feature);
  };
  
  console.log(`✅ Enabled dev features: ${enabledFeatures.join(', ')}`);
}
```

## 📝 Script Helper để Enable Features

Tạo file `scripts/setup-dev-license.sh`:

```bash
#!/bin/bash

# Script để enable enterprise features trong development

FEATURES="${N8N_DEV_FEATURES:-sharing,ldap,saml,oidc,sourceControl,variables,externalSecrets}"

echo "🔧 Setting up dev license with features: $FEATURES"

# Export environment variables
export N8N_LICENSE_TENANT_ID=1
export N8N_LICENSE_AUTO_RENEW_ENABLED=false

# Create a simple dev license config
cat > .env.dev-license << EOF
# Dev License Configuration
N8N_LICENSE_TENANT_ID=1
N8N_LICENSE_AUTO_RENEW_ENABLED=false
N8N_DEV_FEATURES=$FEATURES
EOF

echo "✅ Dev license configuration created in .env.dev-license"
echo "📝 To use: source .env.dev-license && pnpm start"
```

## 🚀 Cách Sử Dụng

### Cách Nhanh Nhất: Sử dụng Script Helper

#### Bước 1: Tạo License Config

```bash
# Chạy script helper
./scripts/enable-dev-license.sh

# Hoặc chỉ định features cụ thể
./scripts/enable-dev-license.sh "sharing,ldap,saml,oidc,sourceControl"
```

#### Bước 2: Apply Patch để Enable Features

```bash
# Apply patch để bypass license check
./scripts/apply-dev-license-patch.sh
```

**⚠️ Lưu ý**: Patch này sẽ modify `packages/cli/src/license.ts`. Nhớ revert trước khi commit!

#### Bước 3: Start n8n

```bash
# Load environment
source .env.dev-license

# Start n8n
pnpm start
```

### Cách Manual: Modify License Service

Nếu không muốn dùng patch, có thể modify trực tiếp:

Thêm vào `packages/cli/src/license.ts` (method `isLicensed`):

```typescript
isLicensed(feature: BooleanLicenseFeature) {
  // DEV MODE: Enable features from N8N_DEV_FEATURES env var
  const devFeatures = process.env.N8N_DEV_FEATURES;
  if (devFeatures) {
    const enabledFeatures = devFeatures.split(',').map(f => f.trim());
    if (enabledFeatures.includes(feature)) {
      this.logger?.debug(`🔧 DEV MODE: Feature ${feature} enabled via N8N_DEV_FEATURES`);
      return true;
    }
  }
  
  // Original implementation
  return this.manager?.hasFeatureEnabled(feature) ?? false;
}
```

## 🧪 Test License với LicenseMocker (Cho Tests)

Nếu bạn đang viết tests, sử dụng `LicenseMocker`:

```typescript
import { LicenseMocker } from '@test-integration/license';
import { Container } from '@n8n/di';
import { License } from '@/license';
import { LicenseState } from '@n8n/backend-common';

const licenseMocker = new LicenseMocker();

// Enable features
licenseMocker.setDefaults({
  features: [
    'feat:sharing',
    'feat:ldap',
    'feat:saml',
    'feat:oidc',
    'feat:sourceControl',
    'feat:variables',
    'feat:externalSecrets',
  ],
  quotas: {
    'quota:maxVariables': 100,
    'quota:users': 50,
  },
});

// Mock license
licenseMocker.mock(Container.get(License));
licenseMocker.mockLicenseState(Container.get(LicenseState));
```

## 📋 Danh Sách Features để Enable

Tất cả features có sẵn:

```bash
# Authentication & SSO
feat:ldap
feat:saml
feat:oidc
feat:mfaEnforcement

# Collaboration
feat:sharing

# DevOps
feat:sourceControl
feat:variables
feat:externalSecrets
feat:logStreaming

# Security
feat:advancedPermissions
feat:apiKeyScopes
feat:customRoles

# Monitoring
feat:advancedExecutionFilters
feat:debugInEditor
feat:workerView

# AI
feat:aiAssistant
feat:askAi
feat:aiBuilder
feat:aiCredits

# Infrastructure
feat:binaryDataS3
feat:multipleMainInstances

# Organization
feat:folders

# Testing
feat:workflowDiffs

# Insights
feat:insights:viewSummary
feat:insights:viewDashboard
feat:insights:viewHourlyData
```

## 🎯 Quick Start - Enable Tất Cả Features

Tạo file `.env.dev`:

```bash
# Enable tất cả enterprise features trong dev mode
N8N_DEV_FEATURES=sharing,ldap,saml,oidc,mfaEnforcement,logStreaming,advancedExecutionFilters,variables,sourceControl,externalSecrets,debugInEditor,binaryDataS3,multipleMainInstances,workerView,advancedPermissions,apiKeyScopes,workflowDiffs,customRoles,aiBuilder,dynamicCredentials,folders,insights:viewSummary,insights:viewDashboard,insights:viewHourlyData

# License config
N8N_LICENSE_TENANT_ID=1
N8N_LICENSE_AUTO_RENEW_ENABLED=false
```

Sử dụng:

```bash
source .env.dev
pnpm start
```

## 🔍 Kiểm Tra License Đã Enable

### Backend

```bash
# Check license status
curl http://localhost:5678/rest/license

# Response sẽ có:
{
  "license": {
    "planName": "Enterprise Dev",
    "planId": "..."
  },
  "usage": {
    "activeWorkflowTriggers": {
      "value": 0,
      "limit": -1
    }
  }
}
```

### Frontend

Truy cập: http://localhost:5678/settings/usage

Hoặc check trong browser console:

```javascript
// Check enterprise features
const settings = await fetch('/rest/settings').then(r => r.json());
console.log('Enterprise Features:', settings.enterprise);
```

## ⚠️ Lưu Ý Quan Trọng

1. **Không commit code modify license** lên repository
2. **Chỉ sử dụng trong development local**
3. **Ephemeral license** chỉ hoạt động khi có license hợp lệ từ n8n
4. **Activation key** cần kết nối đến license server
5. **Bypass license check** chỉ nên dùng để test local

## 🔗 Tài Liệu Tham Khảo

- License Service: `packages/cli/src/license.ts`
- License Config: `packages/@n8n/config/src/configs/license.config.ts`
- License Constants: `packages/@n8n/constants/src/index.ts`
- Test License Mocker: `packages/cli/test/integration/shared/license.ts`

## 💡 Gợi Ý

Để dễ dàng hơn, bạn có thể:

1. **Tạo git hook** để tự động enable dev license khi checkout branch dev
2. **Tạo npm script** để start với dev license:
   ```json
   {
     "scripts": {
       "dev:enterprise": "N8N_DEV_FEATURES=sharing,ldap,saml pnpm start"
     }
   }
   ```
3. **Sử dụng .env.local** để không commit license config

---

**Lưu ý**: Cách đơn giản nhất là sử dụng **activation key** từ n8n hoặc request **trial license** từ n8n để có license hợp lệ cho development.

