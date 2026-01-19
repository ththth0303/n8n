# Hướng Dẫn Sửa Translation và Áp Dụng Thay Đổi

## 📝 Đã Sửa

File: `packages/frontend/@n8n/i18n/src/locales/en.json`
- Dòng 3728: `"projects.menu.overview": "Overview"` → `"projects.menu.overview": "Trang chủ"`

## 🔄 Cách Áp Dụng Thay Đổi

### Cách 1: Development Mode (Hot Reload)

Nếu đang chạy **development mode**, translation files sẽ tự động reload:

1. **Kiểm tra dev server đang chạy:**
   ```bash
   # Terminal 1: Backend
   pnpm start
   
   # Terminal 2: Frontend dev server
   cd packages/frontend/editor-ui
   pnpm dev
   ```

2. **Sau khi sửa file translation:**
   - Vite sẽ tự động detect thay đổi
   - Browser sẽ tự động refresh (hoặc hard refresh: Cmd+Shift+R / Ctrl+Shift+R)
   - Nếu không tự động, thử:
     - Hard refresh browser (Cmd+Shift+R / Ctrl+Shift+R)
     - Clear browser cache
     - Restart dev server

### Cách 2: Production Mode (Cần Build)

Nếu đang chạy **production mode** (đã build sẵn), cần rebuild:

#### Option A: Build chỉ frontend
```bash
# Build frontend
pnpm build:frontend

# Restart n8n
pnpm start
```

#### Option B: Build tất cả
```bash
# Build tất cả packages
pnpm build

# Restart n8n
pnpm start
```

#### Option C: Build và dev cùng lúc
```bash
# Build frontend
cd packages/frontend/editor-ui
pnpm build

# Quay lại root và start
cd /Users/mac/Documents/CODE/n8n
pnpm start
```

### Cách 3: Development Mode với Hot Reload

**Khuyến nghị**: Chạy development mode để có hot reload:

```bash
# Terminal 1: Start backend
pnpm start

# Terminal 2: Start frontend dev server
cd packages/frontend/editor-ui
pnpm dev
```

Sau đó truy cập: **http://localhost:8080** (frontend dev server)

**Lưu ý**: 
- Frontend dev server chạy trên port 8080
- Backend API chạy trên port 5678
- Dev server sẽ proxy API requests đến backend

## 🐛 Troubleshooting

### Không thấy thay đổi sau khi sửa

1. **Kiểm tra file đã được save:**
   ```bash
   grep "Trang chủ" packages/frontend/@n8n/i18n/src/locales/en.json
   ```

2. **Hard refresh browser:**
   - Chrome/Edge: `Cmd+Shift+R` (Mac) hoặc `Ctrl+Shift+R` (Windows/Linux)
   - Firefox: `Cmd+Shift+R` (Mac) hoặc `Ctrl+F5` (Windows/Linux)

3. **Clear browser cache:**
   - Mở DevTools (F12)
   - Right-click vào refresh button
   - Chọn "Empty Cache and Hard Reload"

4. **Restart dev server:**
   ```bash
   # Stop dev server (Ctrl+C)
   # Restart
   cd packages/frontend/editor-ui
   pnpm dev
   ```

5. **Kiểm tra console errors:**
   - Mở browser DevTools (F12)
   - Xem tab Console và Network
   - Kiểm tra có lỗi nào không

6. **Rebuild i18n package:**
   ```bash
   cd packages/frontend/@n8n/i18n
   pnpm build
   ```

### Vẫn không thấy thay đổi

1. **Kiểm tra đúng key:**
   - Key phải đúng: `projects.menu.overview`
   - Kiểm tra trong `ProjectNavigation.vue` xem có dùng key này không

2. **Kiểm tra component đang render:**
   - Component: `packages/frontend/editor-ui/src/features/collaboration/projects/components/ProjectNavigation.vue`
   - Dòng 44: `locale.baseText('projects.menu.overview')`

3. **Force rebuild:**
   ```bash
   # Clean và rebuild
   pnpm clean
   pnpm build:frontend
   pnpm start
   ```

## ✅ Quick Check

Sau khi sửa, kiểm tra:

```bash
# 1. Verify file đã được sửa
grep "Trang chủ" packages/frontend/@n8n/i18n/src/locales/en.json

# 2. Nếu đang chạy dev mode, chỉ cần refresh browser
# 3. Nếu đang chạy production mode, rebuild:
pnpm build:frontend
pnpm start
```

## 📍 Vị Trí Code

- **Translation file**: `packages/frontend/@n8n/i18n/src/locales/en.json` (dòng 3728)
- **Component sử dụng**: `packages/frontend/editor-ui/src/features/collaboration/projects/components/ProjectNavigation.vue` (dòng 44)
- **HMR plugin**: `packages/frontend/editor-ui/vite.config.mts` (dòng 152-172)

## 🎯 Best Practice

Để development dễ dàng hơn:

1. **Luôn chạy dev mode khi develop:**
   ```bash
   # Terminal 1
   pnpm start
   
   # Terminal 2  
   cd packages/frontend/editor-ui
   pnpm dev
   ```

2. **Truy cập qua dev server:**
   - URL: http://localhost:8080
   - Dev server sẽ tự động hot reload khi sửa code

3. **Kiểm tra thay đổi ngay:**
   - Sửa file translation
   - Save file
   - Browser tự động refresh (hoặc hard refresh)

---

*Nếu vẫn không thấy thay đổi, hãy thử rebuild hoàn toàn: `pnpm clean && pnpm build:frontend && pnpm start`*

