# Troubleshooting Dev License

## 🔍 Vấn Đề

Enterprise features không được enable mặc dù đã:
1. ✅ Apply patch vào `packages/cli/src/license.ts`
2. ✅ Rebuild code
3. ✅ Set `N8N_DEV_FEATURES` env var

## 🧪 Test Logic

Logic trong code:

```typescript
isLicensed(feature: BooleanLicenseFeature) {
  const devFeatures = process.env.N8N_DEV_FEATURES;
  if (devFeatures) {
    const enabledFeatures = devFeatures.split(',').map((f) => f.trim());
    if (enabledFeatures.includes(feature)) {
      return true;
    }
  }
  return this.manager?.hasFeatureEnabled(feature) ?? false;
}
```

## 🔎 Debug Steps

### 1. Verify Code is Loaded

```bash
# Check if code was rebuilt
grep -n "DEV MODE" packages/cli/dist/license.js
```

### 2. Verify Env Var Format

Features cần có prefix `feat:`:
- ✅ Đúng: `feat:sharing,feat:ldap`
- ❌ Sai: `sharing,ldap`

### 3. Check License Service Init

License service có thể init trước khi env var được set. Cần đảm bảo:
- Env var được set trước khi start
- Process nhận được env var

### 4. Test Directly

Tạo test script để verify:

```javascript
// test-license.js
process.env.N8N_DEV_FEATURES = 'feat:sharing,feat:ldap';
const devFeatures = process.env.N8N_DEV_FEATURES;
const enabledFeatures = devFeatures.split(',').map(f => f.trim());
console.log('Enabled:', enabledFeatures);
console.log('Has sharing:', enabledFeatures.includes('feat:sharing'));
```

## 💡 Giải Pháp Khác

### Option 1: Modify FrontendService Directly

Thay vì modify License, có thể modify FrontendService để hardcode:

```typescript
// packages/cli/src/services/frontend.service.ts
Object.assign(this.settings.enterprise, {
  sharing: true, // Hardcode for dev
  ldap: true,
  // ...
});
```

### Option 2: Use LicenseState

LicenseState cũng cần được modify nếu FrontendService sử dụng nó.

### Option 3: Check Actual Feature Names

Verify feature names match exactly:
- `LICENSE_FEATURES.SHARING` = `'feat:sharing'`
- `LICENSE_FEATURES.LDAP` = `'feat:ldap'`

## 🎯 Next Steps

1. Verify code was rebuilt correctly
2. Check if env var is in correct format
3. Add console.log to debug
4. Test with direct license check

