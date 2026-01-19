# Hướng Dẫn Tạo User Local trong n8n

## 🔍 Vấn Đề

Tính năng **invite user** (thêm user qua UI) trong n8n yêu cầu:
1. **Permission `user:create`** - Chỉ có trong **Enterprise Edition**
2. **User quota** - Phải còn trong giới hạn (community edition thường unlimited)
3. **SMTP setup** - Để gửi email invite (nếu dùng invite qua email)

Trong **Community Edition** (không có license), permission `user:create` không có sẵn, nên nút "Invite" sẽ bị ẩn hoặc disabled.

## ✅ Giải Pháp: Tạo User Qua CLI

Đã tạo CLI command để tạo user local trực tiếp mà không cần permission check:

### Cách Sử Dụng

```bash
# Tạo user member
pnpm start user-management:create \
  --email=user@example.com \
  --password=SecurePass123! \
  --firstName=John \
  --lastName=Doe

# Tạo user admin (cần advanced permissions license)
pnpm start user-management:create \
  --email=admin@example.com \
  --password=SecurePass123! \
  --firstName=Admin \
  --lastName=User \
  --role=admin
```

### Tham Số

- `--email` (required): Email của user
- `--password` (required): Mật khẩu (tối thiểu 8 ký tự)
- `--firstName` (optional): Tên
- `--lastName` (optional): Họ
- `--role` (optional): Role (`member` hoặc `admin`), mặc định là `member`

### Ví Dụ

```bash
# Tạo user đơn giản
pnpm start user-management:create --email=test@example.com --password=Test123456

# Tạo user đầy đủ thông tin
pnpm start user-management:create \
  --email=john.doe@example.com \
  --password=SecurePass123! \
  --firstName=John \
  --lastName=Doe \
  --role=member
```

## 📋 Chi Tiết Kỹ Thuật

### Permission `user:create`

- **File định nghĩa**: `packages/@n8n/permissions/src/roles/scopes/global-scopes.ee.ts`
- **Chỉ có trong**: Enterprise Edition (file `.ee.ts`)
- **Có trong roles**: `GLOBAL_OWNER_SCOPES`, `GLOBAL_ADMIN_SCOPES`
- **Community Edition**: Không có permission này

### User Quota

- **Community Edition**: Unlimited (`-1`)
- **Enterprise Edition**: Tùy theo license
- **Check**: `license.isWithinUsersLimit()`

### API Endpoint

- **Invite User**: `POST /rest/invitations`
- **Requires**: `@GlobalScope('user:create')`
- **Check**: User quota, SSO status, owner setup

### CLI Command

- **File**: `packages/cli/src/commands/user-management/create.ts`
- **Không cần permission check**: Tạo trực tiếp vào database
- **Tự động tạo**: Personal project cho user mới

## 🔧 So Sánh: Invite vs Create

| Tính Năng | Invite (UI/API) | Create (CLI) |
|-----------|----------------|--------------|
| **Permission** | Cần `user:create` (Enterprise) | Không cần |
| **Email** | Gửi email invite | Không gửi email |
| **User Shell** | Tạo user shell (pending) | Tạo user hoàn chỉnh |
| **Password** | User tự set khi accept | Set ngay khi tạo |
| **Use Case** | Production, Enterprise | Development, Local |

## 📝 Lưu Ý

1. **CLI command** chỉ nên dùng cho:
   - Development environment
   - Local setup
   - Testing

2. **Production** nên dùng:
   - Invite qua UI (nếu có Enterprise license)
   - Hoặc SSO/LDAP integration

3. **Admin role**:
   - Tạo admin user cần `feat:advancedPermissions` license
   - CLI command vẫn cho phép tạo nhưng có thể không hoạt động đầy đủ

## 🚀 Next Steps

Sau khi tạo user, user có thể:
1. Đăng nhập với email và password đã set
2. Truy cập personal project của họ
3. Tạo workflows và credentials

