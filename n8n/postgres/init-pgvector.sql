-- Enable pgvector extension for vector support (LLM/AI features)
-- This script runs automatically when PostgreSQL container is first initialized

-- Connect to the n8n database
\c n8n;

-- Create pgvector extension if it doesn't exist
CREATE EXTENSION IF NOT EXISTS vector;

-- Verify extension is installed
SELECT * FROM pg_extension WHERE extname = 'vector';

-- Optional: Show version info
SELECT extversion FROM pg_extension WHERE extname = 'vector';

