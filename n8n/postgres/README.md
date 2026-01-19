# PostgreSQL với pgvector Support

Thư mục này chứa các file cấu hình để hỗ trợ pgvector extension cho PostgreSQL, cho phép sử dụng vector operations trong n8n (LLM/AI features).

## 📋 Tổng Quan

pgvector là PostgreSQL extension cho phép lưu trữ và tìm kiếm vector embeddings, rất hữu ích cho:
- **Vector Store** - Lưu trữ embeddings từ LLM
- **Similarity Search** - Tìm kiếm tương tự (RAG, semantic search)
- **AI/LLM Features** - Hỗ trợ các tính năng AI trong n8n

## 🚀 Setup

### Cách 1: Database Mới (Tự động)

Nếu bạn tạo database mới, extension sẽ tự động được enable thông qua init script:

```bash
# Xóa volume cũ (nếu có) để tạo database mới
docker-compose down -v

# Start lại với database mới
docker-compose up -d postgres
```

Init script (`init-pgvector.sql`) sẽ tự động chạy và enable extension.

### Cách 2: Database Đã Tồn Tại (Thủ công)

Nếu database đã tồn tại, chạy script helper:

```bash
./docker/postgres/enable-pgvector.sh
```

Hoặc enable thủ công:

```bash
docker exec -it n8n-dev-postgres psql -U n8n -d n8n -c "CREATE EXTENSION IF NOT EXISTS vector;"
```

## ✅ Verify Extension

Kiểm tra extension đã được enable:

```bash
docker exec -it n8n-dev-postgres psql -U n8n -d n8n -c "SELECT extname, extversion FROM pg_extension WHERE extname = 'vector';"
```

Kết quả mong đợi:
```
 extname | extversion 
---------+------------
 vector  | 0.5.0
```

## 🔧 Sử Dụng trong n8n

Sau khi enable extension, bạn có thể sử dụng:

1. **VectorStorePGVector Node** - Lưu trữ và tìm kiếm vectors
2. **LangChain Nodes** - Các node AI/LLM với vector support
3. **RAG (Retrieval Augmented Generation)** - Tích hợp vector search với LLM

### Ví dụ: Tạo Vector Store Table

```sql
-- Tạo table với vector column
CREATE TABLE documents (
  id BIGSERIAL PRIMARY KEY,
  content TEXT,
  embedding vector(1536),  -- 1536 dimensions cho OpenAI embeddings
  metadata JSONB
);

-- Tạo index cho similarity search
CREATE INDEX ON documents USING ivfflat (embedding vector_cosine_ops);
```

## 📝 Files

- `init-pgvector.sql` - Script tự động enable extension khi database được tạo
- `enable-pgvector.sh` - Script helper để enable extension cho database đã tồn tại
- `README.md` - File này

## 🔗 Tài Liệu Tham Khảo

- [pgvector GitHub](https://github.com/pgvector/pgvector)
- [n8n VectorStorePGVector Node](https://docs.n8n.io/integrations/builtin/cluster-nodes/root-nodes/n8n-nodes-langchain.vectorstorepgvector/)
- [LangChain PGVector](https://js.langchain.com/docs/integrations/vectorstores/pgvector)

## ⚠️ Lưu Ý

- Image `pgvector/pgvector:pg16` đã có sẵn pgvector extension
- Extension chỉ cần được enable trong database (không cần cài đặt)
- Nếu dùng image PostgreSQL khác, cần cài pgvector extension trước

