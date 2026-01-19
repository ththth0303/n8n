#!/bin/bash

# Script to start n8n dev cluster with full enterprise license
# Usage: ./scripts/start-dev-cluster.sh

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

cd "$PROJECT_ROOT"

echo "🚀 Starting n8n Dev Cluster with Full Enterprise License..."
echo ""

# Check if docker-compose is available
if ! command -v docker-compose &> /dev/null; then
    echo "❌ docker-compose not found. Please install docker-compose."
    exit 1
fi

# Start services
echo "📦 Starting services..."
docker-compose -f docker-compose.dev-cluster.yml up -d

echo ""
echo "⏳ Waiting for services to be ready..."
sleep 10

# Check services status
echo ""
echo "📊 Services Status:"
docker-compose -f docker-compose.dev-cluster.yml ps

echo ""
echo "🔍 Checking health..."

# Check PostgreSQL
if docker-compose -f docker-compose.dev-cluster.yml exec -T postgres pg_isready -U n8n > /dev/null 2>&1; then
    echo "✅ PostgreSQL: Healthy"
else
    echo "⚠️  PostgreSQL: Starting..."
fi

# Check Redis
if docker-compose -f docker-compose.dev-cluster.yml exec -T redis redis-cli ping > /dev/null 2>&1; then
    echo "✅ Redis: Healthy"
else
    echo "⚠️  Redis: Starting..."
fi

# Check Main instances
for i in 1 2; do
    if docker-compose -f docker-compose.dev-cluster.yml exec -T n8n_main${i} wget -qO- http://localhost:5678/healthz > /dev/null 2>&1; then
        echo "✅ Main ${i}: Healthy"
    else
        echo "⚠️  Main ${i}: Starting..."
    fi
done

# Check Workers
for i in 1 2; do
    if docker-compose -f docker-compose.dev-cluster.yml exec -T n8n_worker${i} wget -qO- http://localhost:5678/healthz/readiness > /dev/null 2>&1; then
        echo "✅ Worker ${i}: Healthy"
    else
        echo "⚠️  Worker ${i}: Starting..."
    fi
done

echo ""
echo "🌐 n8n is available at: http://localhost:8080"
echo ""
echo "📋 Useful commands:"
echo "   View logs:     docker-compose -f docker-compose.dev-cluster.yml logs -f"
echo "   Stop cluster:  docker-compose -f docker-compose.dev-cluster.yml down"
echo "   Check status:  docker-compose -f docker-compose.dev-cluster.yml ps"
echo ""
echo "✨ Full Enterprise License is enabled (N8N_DEV_FULL_LICENSE=true)"
echo ""

