#!/bin/bash
# Script to enable pgvector extension on existing PostgreSQL database
# Usage: ./enable-pgvector.sh

set -e

echo "Enabling pgvector extension on n8n database..."

# Connect to PostgreSQL and enable extension
docker exec -i n8n-dev-postgres psql -U n8n -d n8n <<EOF
-- Enable pgvector extension
CREATE EXTENSION IF NOT EXISTS vector;

-- Verify extension is installed
SELECT extname, extversion FROM pg_extension WHERE extname = 'vector';

-- Show some vector functions to confirm it's working
\df vector_*
EOF

echo ""
echo "✅ pgvector extension enabled successfully!"
echo ""
echo "You can now use VectorStorePGVector node in n8n for LLM/AI features."

