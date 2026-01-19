# MariaDB/MySQL Support trong n8n

## ❌ Kết Luận: KHÔNG HỖ TRỢ

**MariaDB và MySQL đã bị REMOVED hoàn toàn trong n8n v2.0.0**

## 🚨 Breaking Change

### Version 2.0.0

**MySQL và MariaDB database types đã bị loại bỏ hoàn toàn.**

### Error Message

Khi cố gắng sử dụng MySQL/MariaDB, n8n sẽ throw error:

```
MySqlMariaDbNotSupportedError: MySQL and MariaDB have been removed. 
Please migrate to PostgreSQL.
```

### Code Implementation

**File:** `packages/@n8n/config/src/configs/database.config.ts`

```typescript
class MySqlMariaDbNotSupportedError extends Error {
  constructor() {
    super('MySQL and MariaDB have been removed. Please migrate to PostgreSQL.');
  }
}

sanitize() {
  if (this.type === 'mariadb' || this.type === 'mysqldb') {
    throw new MySqlMariaDbNotSupportedError();
  }
}
```

**File:** `packages/cli/src/modules/breaking-changes/rules/v2/removed-database-types.rule.ts`

```typescript
// Breaking change detection
if (dbType === 'mysqldb' || dbType === 'mariadb') {
  result.isAffected = true;
  result.instanceIssues.push({
    title: `${dbType === 'mysqldb' ? 'MySQL' : 'MariaDB'} database type removed`,
    description: 'MySQL and MariaDB database types have been completely removed in v2. n8n will fail to start with this database configuration.',
    level: 'error',
  });
}
```

## 📊 So Sánh Support

| Database | n8n v1.x | n8n v2.0+ | Status |
|----------|----------|-----------|--------|
| **PostgreSQL** | ✅ Full Support | ✅ Full Support | **Recommended** |
| **SQLite** | ✅ Full Support | ✅ Full Support | Development only |
| **MySQL** | ✅ Supported | ❌ **REMOVED** | **Not Available** |
| **MariaDB** | ✅ Supported | ❌ **REMOVED** | **Not Available** |

## 🔄 Migration Path

### Nếu Đang Dùng MySQL/MariaDB

**BẮT BUỘC phải migrate trước khi upgrade lên n8n v2.0+**

### Options

#### 1. **Migrate to PostgreSQL** (Recommended)

**Lý do:**
- ✅ Full feature support
- ✅ Better performance
- ✅ Production-ready
- ✅ Cluster/HA support
- ✅ Multiple main instances support

**Steps:**

1. **Export data từ MySQL/MariaDB:**
   ```bash
   # Export workflows và credentials
   # Sử dụng n8n export feature hoặc direct database dump
   ```

2. **Setup PostgreSQL:**
   ```bash
   # Docker
   docker run -d \
     --name postgres \
     -e POSTGRES_DB=n8n \
     -e POSTGRES_USER=n8n \
     -e POSTGRES_PASSWORD=password \
     -p 5432:5432 \
     postgres:16
   ```

3. **Update n8n configuration:**
   ```bash
   DB_TYPE=postgresdb
   DB_POSTGRESDB_HOST=localhost
   DB_POSTGRESDB_PORT=5432
   DB_POSTGRESDB_DATABASE=n8n
   DB_POSTGRESDB_USER=n8n
   DB_POSTGRESDB_PASSWORD=password
   ```

4. **Import data vào PostgreSQL:**
   ```bash
   # Import workflows và credentials
   # Sử dụng n8n import feature
   ```

#### 2. **Migrate to SQLite** (Development only)

**Lưu ý:**
- ⚠️ Chỉ dùng cho development/testing
- ❌ Không support cluster/HA
- ❌ Không support multiple main instances
- ❌ Performance limitations

**Steps:**

1. **Export data:**
   ```bash
   # Export workflows và credentials
   ```

2. **Update configuration:**
   ```bash
   DB_TYPE=sqlite
   # SQLite sẽ tự động tạo database file
   ```

3. **Import data:**
   ```bash
   # Import workflows và credentials
   ```

## 🔍 Tại Sao Bị Remove?

### Technical Reasons

1. **TypeORM Compatibility**
   - TypeORM có better support cho PostgreSQL
   - PostgreSQL features (JSONB, arrays, etc.) được sử dụng nhiều

2. **Feature Parity**
   - Một số features chỉ work tốt với PostgreSQL
   - JSON operations, full-text search, etc.

3. **Maintenance Burden**
   - Giảm complexity trong codebase
   - Focus vào PostgreSQL và SQLite

4. **Production Best Practices**
   - PostgreSQL là standard cho production
   - Better support cho clustering và HA

### Business Reasons

- **Focus**: Tập trung vào PostgreSQL cho production
- **Quality**: Đảm bảo quality tốt hơn với ít database types
- **Support**: Dễ support và maintain hơn

## 📋 Supported Databases

### PostgreSQL (Recommended for Production)

**Configuration:**
```bash
DB_TYPE=postgresdb
DB_POSTGRESDB_HOST=localhost
DB_POSTGRESDB_PORT=5432
DB_POSTGRESDB_DATABASE=n8n
DB_POSTGRESDB_USER=n8n
DB_POSTGRESDB_PASSWORD=password

# Optional: SSL
DB_POSTGRESDB_SSL_ENABLED=true
DB_POSTGRESDB_SSL_CA=/path/to/ca.crt
DB_POSTGRESDB_SSL_CERT=/path/to/cert.crt
DB_POSTGRESDB_SSL_KEY=/path/to/key.key

# Optional: Connection Pool
DB_POSTGRESDB_POOL_SIZE=10
DB_POSTGRESDB_CONNECTION_TIMEOUT=20000
DB_POSTGRESDB_IDLE_CONNECTION_TIMEOUT=30000
```

**Features:**
- ✅ Full feature support
- ✅ Cluster/HA support
- ✅ Multiple main instances
- ✅ Queue mode
- ✅ Production-ready
- ✅ SSL/TLS support
- ✅ Connection pooling

### SQLite (Development Only)

**Configuration:**
```bash
DB_TYPE=sqlite
# Database file sẽ được tạo tự động
```

**Features:**
- ✅ Simple setup
- ✅ No server required
- ❌ No cluster/HA
- ❌ No multiple main instances
- ❌ Performance limitations
- ⚠️ Development/testing only

## 🚀 Migration Guide

### Step-by-Step Migration từ MySQL/MariaDB

#### 1. Backup Current Database

```bash
# MySQL/MariaDB dump
mysqldump -u root -p n8n > n8n_backup.sql

# Hoặc export từ n8n UI
# Settings > Export Data
```

#### 2. Setup PostgreSQL

```yaml
# docker-compose.yml
version: '3.8'

services:
  postgres:
    image: postgres:16
    environment:
      POSTGRES_DB: n8n
      POSTGRES_USER: n8n
      POSTGRES_PASSWORD: password
    volumes:
      - postgres_data:/var/lib/postgresql/data
    ports:
      - "5432:5432"

volumes:
  postgres_data:
```

#### 3. Update n8n Configuration

```bash
# .env file
DB_TYPE=postgresdb
DB_POSTGRESDB_HOST=postgres
DB_POSTGRESDB_PORT=5432
DB_POSTGRESDB_DATABASE=n8n
DB_POSTGRESDB_USER=n8n
DB_POSTGRESDB_PASSWORD=password
```

#### 4. Start n8n

```bash
# n8n sẽ tự động:
# - Connect to PostgreSQL
# - Run migrations
# - Create tables
pnpm start
```

#### 5. Import Data (nếu cần)

```bash
# Nếu có export file từ n8n UI
# Settings > Import Data

# Hoặc restore từ backup (nếu có migration tool)
```

## ⚠️ Important Notes

### Nếu Đang Dùng MySQL/MariaDB

1. **KHÔNG upgrade lên n8n v2.0+** mà không migrate
2. **n8n sẽ FAIL to start** với MySQL/MariaDB config
3. **Phải migrate** trước khi upgrade

### Migration Checklist

- [ ] Backup current database
- [ ] Export workflows và credentials
- [ ] Setup PostgreSQL instance
- [ ] Update n8n configuration
- [ ] Test connection
- [ ] Start n8n và verify
- [ ] Import data (nếu cần)
- [ ] Verify workflows và credentials

## 📚 References

- [Breaking Changes v2.0.0](https://docs.n8n.io/2-0-breaking-changes/#drop-mysqlmariadb-support)
- [Database Configuration](https://docs.n8n.io/hosting/configuration/database/)
- [PostgreSQL Setup](https://docs.n8n.io/hosting/configuration/database/postgresql/)

## 🎯 Recommendation

**Sử dụng PostgreSQL cho production:**

- ✅ Full feature support
- ✅ Production-ready
- ✅ Cluster/HA support
- ✅ Better performance
- ✅ Active development và support

**Chỉ dùng SQLite cho:**
- Development
- Testing
- Small personal projects
- Single-user scenarios

