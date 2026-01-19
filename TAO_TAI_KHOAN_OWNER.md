# Hướng Dẫn Tạo Tài Khoản Owner cho n8n

Khi n8n chạy lần đầu, bạn cần tạo tài khoản owner (quản trị viên) để có thể đăng nhập và sử dụng hệ thống.

## 🔍 Kiểm Tra Trạng Thái

Khi truy cập http://localhost:5678, n8n sẽ tự động:
- **Nếu chưa có owner**: Hiển thị trang setup để tạo owner account
- **Nếu đã có owner**: Hiển thị trang đăng nhập

Nếu bạn không thấy trang setup, có thể:
1. Đã có owner được tạo trước đó
2. Cần truy cập trực tiếp URL setup
3. Tạo owner qua API

---

## 📝 Cách 1: Tạo Owner Qua Web UI (Khuyến nghị)

### Bước 1: Truy cập Setup Page

Mở trình duyệt và truy cập:
```
http://localhost:5678/setup
```

Hoặc nếu n8n tự động redirect, bạn sẽ thấy form setup.

### Bước 2: Điền Thông Tin

Form setup yêu cầu:
- **Email**: Email của bạn (dùng để đăng nhập)
- **First Name**: Tên
- **Last Name**: Họ
- **Password**: Mật khẩu (phải đáp ứng yêu cầu bảo mật)
- **Agree**: Đồng ý với điều khoản (tùy chọn)

### Bước 3: Submit

Click "Next" hoặc "Create Account" để tạo owner account.

Sau khi tạo thành công, bạn sẽ được tự động đăng nhập.

---

## 🔧 Cách 2: Tạo Owner Qua API

Nếu không thể truy cập web UI, bạn có thể tạo owner qua API:

### Sử dụng curl:

```bash
curl -X POST http://localhost:5678/rest/owner/setup \
  -H "Content-Type: application/json" \
  -d '{
    "email": "admin@example.com",
    "firstName": "Admin",
    "lastName": "User",
    "password": "YourSecurePassword123!"
  }'
```

**Lưu ý**: Endpoint đúng là `/rest/owner/setup` (không phải `/api/v1/owner/setup`)

**Lưu ý**: Thay thế:
- `admin@example.com` bằng email của bạn
- `Admin` và `User` bằng tên và họ của bạn
- `YourSecurePassword123!` bằng mật khẩu mạnh

### Sử dụng JavaScript/Node.js:

```javascript
const axios = require('axios');

async function setupOwner() {
  try {
    const response = await axios.post('http://localhost:5678/rest/owner/setup', {
      email: 'admin@example.com',
      firstName: 'Admin',
      lastName: 'User',
      password: 'YourSecurePassword123!'
    });
    
    console.log('Owner created successfully:', response.data);
  } catch (error) {
    if (error.response?.status === 400 && error.response?.data?.message === 'Instance owner already setup') {
      console.log('Owner already exists');
    } else {
      console.error('Error:', error.message);
    }
  }
}

setupOwner();
```

### Sử dụng Python:

```python
import requests

def setup_owner():
    url = "http://localhost:5678/rest/owner/setup"
    data = {
        "email": "admin@example.com",
        "firstName": "Admin",
        "lastName": "User",
        "password": "YourSecurePassword123!"
    }
    
    try:
        response = requests.post(url, json=data)
        if response.status_code == 200:
            print("Owner created successfully:", response.json())
        elif response.status_code == 400:
            if "already setup" in response.json().get("message", ""):
                print("Owner already exists")
            else:
                print("Error:", response.json())
        else:
            print("Error:", response.status_code, response.text)
    except Exception as e:
        print("Error:", str(e))

setup_owner()
```

---

## 🔄 Reset Owner Account (Nếu cần)

Nếu bạn muốn reset owner account về trạng thái ban đầu:

```bash
# Sử dụng CLI command
./packages/cli/bin/n8n user-management:reset
```

**Cảnh báo**: Lệnh này sẽ:
- Xóa tất cả users trừ owner
- Reset owner về trạng thái shell (chưa setup)
- Bạn sẽ cần setup lại owner

---

## ✅ Kiểm Tra Owner Đã Được Tạo

Sau khi tạo owner, bạn có thể:

1. **Đăng nhập qua Web UI**:
   - Truy cập: http://localhost:5678
   - Đăng nhập với email và password vừa tạo

2. **Kiểm tra qua API** (cần authentication):
   ```bash
   # Lấy cookie từ browser sau khi đăng nhập
   curl -X GET http://localhost:5678/api/v1/me \
     -H "Cookie: n8n-auth=<your-cookie>"
   ```

---

## 🐛 Troubleshooting

### Lỗi: "Instance owner already setup"

**Nguyên nhân**: Đã có owner được tạo trước đó.

**Giải pháp**:
1. Thử đăng nhập với email/password đã tạo
2. Hoặc reset owner account (xem phần trên)
3. Hoặc kiểm tra database để tìm owner hiện tại

### Lỗi: "not found" khi gọi API

**Nguyên nhân**: 
- Server chưa khởi động xong
- URL không đúng
- API endpoint chưa sẵn sàng

**Giải pháp**:
1. Đợi server khởi động hoàn toàn (xem terminal logs)
2. Kiểm tra server đang chạy: `curl http://localhost:5678/healthz`
3. Thử lại sau vài giây

### Không thấy Setup Page

**Nguyên nhân**: 
- Đã có owner được tạo
- Browser cache
- Routing issue

**Giải pháp**:
1. Thử truy cập trực tiếp: `http://localhost:5678/setup`
2. Clear browser cache
3. Thử browser khác hoặc incognito mode
4. Kiểm tra console logs trong terminal

### Password không đáp ứng yêu cầu

**Yêu cầu password** (thường):
- Tối thiểu 8 ký tự
- Có chữ hoa và chữ thường
- Có số
- Có ký tự đặc biệt (tùy config)

**Giải pháp**: Tạo password mạnh hơn theo yêu cầu.

---

## 📚 Thông Tin Thêm

### API Endpoint

- **URL**: `POST /rest/owner/setup` (⚠️ **Lưu ý**: Không phải `/api/v1/owner/setup`)
- **Auth**: Không cần (skipAuth: true)
- **Body**:
  ```json
  {
    "email": "string",
    "firstName": "string",
    "lastName": "string",
    "password": "string"
  }
  ```

### Response

**Success (200)**:
```json
{
  "id": "user-id",
  "email": "admin@example.com",
  "firstName": "Admin",
  "lastName": "User",
  ...
}
```

**Error (400)**: Owner already exists
```json
{
  "message": "Instance owner already setup"
}
```

---

## 🎯 Quick Start

```bash
# 1. Đảm bảo n8n đang chạy
pnpm start

# 2. Mở browser và truy cập
# http://localhost:5678/setup

# 3. Hoặc tạo owner qua API (endpoint đúng)
curl -X POST http://localhost:5678/rest/owner/setup \
  -H "Content-Type: application/json" \
  -d '{
    "email": "admin@example.com",
    "firstName": "Admin",
    "lastName": "User",
    "password": "SecurePass123!"
  }'

# 4. Đăng nhập tại
# http://localhost:5678
```

---

*Sau khi tạo owner thành công, bạn có thể đăng nhập và bắt đầu sử dụng n8n!*

