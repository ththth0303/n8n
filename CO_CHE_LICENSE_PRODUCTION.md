# Cơ Chế License trên Production và Cách Tạo License

## 🔍 Cơ Chế Check License trên Production

### 1. License SDK (`@n8n_io/license-sdk`)

n8n sử dụng **LicenseManager SDK** từ `@n8n_io/license-sdk` để quản lý license:

```typescript
// packages/cli/src/license.ts
import { LicenseManager } from '@n8n_io/license-sdk';

this.manager = new LicenseManager({
  server: 'https://license.n8n.io/v1',  // License server URL
  tenantId: 1,                          // Tenant ID (1 = production, khác = staging/sandbox)
  productIdentifier: `n8n-${N8N_VERSION}`, // Product version
  autoRenewEnabled: true,               // Tự động renew license
  deviceFingerprint: instanceId,         // Device fingerprint để track
  loadCertStr: async () => {...},       // Load license từ DB hoặc env
  saveCertStr: async (cert) => {...},   // Save license vào DB
  collectUsageMetrics: async () => {...}, // Collect usage để report
});
```

### 2. Quy Trình Check License

#### Bước 1: Initialize License Manager

```typescript
// Khi start n8n
await license.init();

// LicenseManager sẽ:
// 1. Load license từ:
//    - N8N_LICENSE_CERT (ephemeral license - ưu tiên)
//    - Database (nếu đã activate trước đó)
//    - Activation key (nếu có N8N_LICENSE_ACTIVATION_KEY)
// 2. Validate license với license server
// 3. Cache license trong memory
```

#### Bước 2: Check Feature

```typescript
// Khi check feature
license.isLicensed('feat:sharing');

// LicenseManager sẽ:
// 1. Check license certificate trong memory
// 2. Verify signature và expiration
// 3. Check feature có trong entitlements không
// 4. Return true/false
```

#### Bước 3: Auto Renewal

```typescript
// License tự động renew:
// - Mỗi 72 giờ (autoRenewOffset)
// - Trước khi expire (onExpirySoon callback)
// - Khi start n8n (renewOnInit)
```

### 3. License Server

- **URL**: `https://license.n8n.io/v1` (default)
- **Chức năng**:
  - Validate license certificates
  - Issue new licenses
  - Renew licenses
  - Track usage metrics
  - Manage floating entitlements

### 4. License Storage

License được lưu ở 2 nơi:

1. **Database** (`settings` table, key: `license.cert`):
   - Lưu license certificate sau khi activate
   - Persist qua restarts

2. **Environment Variable** (`N8N_LICENSE_CERT`):
   - Ephemeral license (tạm thời)
   - Không lưu vào database
   - Ưu tiên cao hơn database

### 5. License Validation

License được validate bằng:
- **Digital Signature**: License được ký bởi n8n license server
- **Expiration Check**: Kiểm tra license có hết hạn không
- **Feature Entitlements**: Check feature có trong license không
- **Device Fingerprint**: Track device để prevent abuse

## 🔑 Các Cách Tạo/Activate License

### Phương Pháp 1: Activation Key (Khuyến nghị cho Production)

#### Cách hoạt động

1. **Lấy Activation Key** từ n8n:
   - Mua license từ n8n
   - Nhận activation key qua email
   - Hoặc từ n8n Cloud dashboard

2. **Set Activation Key**:
   ```bash
   export N8N_LICENSE_ACTIVATION_KEY="your-activation-key-here"
   ```

3. **Start n8n**:
   ```bash
   pnpm start
   ```

4. **License tự động activate**:
   ```typescript
   // packages/cli/src/commands/base-command.ts
   if (activationKey) {
     await this.license.activate(activationKey);
     // License được download từ license server
     // Và lưu vào database
   }
   ```

#### API Endpoint

```bash
# Activate license qua API
POST /rest/license/activate
{
  "activationKey": "your-activation-key"
}
```

### Phương Pháp 2: Ephemeral License

#### Cách hoạt động

Ephemeral license là license tạm thời, không cần kết nối đến license server sau khi được issue.

#### Tạo Ephemeral License

**Option A: Từ License Server (Nếu có access)**

```bash
# Request ephemeral license từ license server
curl -X POST https://license.n8n.io/v1/ephemeral \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_TOKEN" \
  -d '{
    "tenantId": 1,
    "productIdentifier": "n8n-2.1.1",
    "features": [
      "feat:sharing",
      "feat:ldap",
      "feat:saml",
      "feat:logStreaming"
    ],
    "quotas": {
      "quota:users": -1,
      "quota:activeWorkflows": -1
    },
    "expiresAt": "2025-12-31T23:59:59Z"
  }'
```

**Response sẽ có:**
```json
{
  "cert": "eyJhbGciOiJSUzI1NiIsInR5cCI6IkpXVCJ9...",
  "expiresAt": "2025-12-31T23:59:59Z"
}
```

#### Sử dụng Ephemeral License

```bash
# Set ephemeral license
export N8N_LICENSE_CERT="eyJhbGciOiJSUzI1NiIsInR5cCI6IkpXVCJ9..."

# Start n8n
pnpm start
```

**Lưu ý:**
- Ephemeral license **không được lưu vào database**
- Chỉ tồn tại trong memory khi process chạy
- Cần set lại mỗi lần restart

### Phương Pháp 3: License từ Database (Sau khi activate)

Sau khi activate bằng activation key, license được lưu vào database:

```sql
-- License được lưu trong settings table
SELECT * FROM settings WHERE key = 'license.cert';
```

License này sẽ được load tự động khi start n8n.

## 📋 Cấu Trúc License Certificate

License certificate là một **JWT token** được ký bởi license server:

```json
{
  "header": {
    "alg": "RS256",
    "typ": "JWT"
  },
  "payload": {
    "planName": "Enterprise",
    "planId": "ent-xxx",
    "features": [
      "feat:sharing",
      "feat:ldap",
      "feat:saml"
    ],
    "quotas": {
      "quota:users": 50,
      "quota:activeWorkflows": -1
    },
    "expiresAt": "2025-12-31T23:59:59Z",
    "issuedAt": "2024-01-01T00:00:00Z",
    "consumerId": "xxx-xxx-xxx"
  },
  "signature": "..."
}
```

## 🔐 Security & Validation

### 1. Digital Signature

- License được ký bằng **RSA-256**
- Public key được embed trong n8n code
- License server giữ private key

### 2. Device Fingerprinting

- Mỗi instance có unique `instanceId`
- License có thể bind với device cụ thể
- Prevent license sharing

### 3. Usage Tracking

- License SDK collect usage metrics
- Report về license server
- Track quotas (users, workflows, etc.)

### 4. Expiration Check

- License có expiration date
- Auto-renewal trước khi expire
- Grace period nếu renewal fail

## 🛠️ Cách Tạo License (Thực Tế)

### 1. Mua License từ n8n

**Cách chính thức:**
- Truy cập: https://n8n.io/pricing
- Chọn plan phù hợp
- Thanh toán và nhận activation key

### 2. Request Trial License

**Trial license:**
- Có thể request trial từ n8n
- Thường 14-30 ngày
- Đầy đủ enterprise features

### 3. Development License

**Nếu là developer:**
- Liên hệ n8n để xin development license
- Hoặc sử dụng dev mode (như đã setup)

### 4. Self-Hosted License

**Cho self-hosted:**
- Mua license self-hosted từ n8n
- Nhận activation key
- Activate trên instance của bạn

## 📊 License Types

### 1. Production License
- **Tenant ID**: 1
- **Environment**: production
- **Auto-renewal**: Enabled
- **Validation**: Strict

### 2. Staging License
- **Tenant ID**: 2
- **Environment**: staging
- **Banner**: Show non-production banner
- **Validation**: Less strict

### 3. Sandbox License
- **Tenant ID**: 3
- **Environment**: sandbox
- **Banner**: Show non-production banner
- **Validation**: Very lenient

### 4. Development License
- **Tenant ID**: Custom
- **Environment**: development
- **Banner**: Optional
- **Validation**: Bypass (dev mode)

## 🔄 License Lifecycle

```
1. Request License
   ↓
2. Receive Activation Key / Ephemeral License
   ↓
3. Activate License
   ↓
4. License Validated by SDK
   ↓
5. License Cached in Memory
   ↓
6. Features Enabled
   ↓
7. Auto-renewal (every 72h)
   ↓
8. License Expires / Renewed
```

## ⚠️ Lưu Ý Quan Trọng

### Production

1. **Không bypass license check** trong production
2. **Sử dụng activation key** từ n8n
3. **Enable auto-renewal** để tránh license expire
4. **Monitor license status** thường xuyên

### Development

1. **Có thể bypass** bằng dev mode (như đã setup)
2. **Không commit** code bypass lên repo
3. **Sử dụng ephemeral license** nếu có
4. **Test với real license** trước khi deploy

## 🔗 Tài Liệu Tham Khảo

- **License SDK**: `@n8n_io/license-sdk` (v2.24.1)
- **License Server**: https://license.n8n.io/v1
- **License Config**: `packages/@n8n/config/src/configs/license.config.ts`
- **License Service**: `packages/cli/src/license.ts`
- **License Controller**: `packages/cli/src/license/license.controller.ts`

## 💡 Tóm Tắt

### Cơ chế check license:
1. **LicenseManager SDK** validate license
2. **License server** (license.n8n.io) issue và validate
3. **Digital signature** đảm bảo license authentic
4. **Auto-renewal** giữ license luôn valid

### Cách tạo license:
1. **Mua từ n8n** → Nhận activation key → Activate
2. **Request ephemeral** → Nhận cert → Set N8N_LICENSE_CERT
3. **Development mode** → Bypass check (chỉ dev)

### Production:
- **Bắt buộc** có license hợp lệ từ n8n
- **Không thể** bypass validation
- **Cần** activation key hoặc ephemeral license từ n8n

