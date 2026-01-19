#!/bin/bash

# Quick healthcheck - chỉ hiển thị số lượng và status
# Usage: ./scripts/quick-healthcheck.sh [docker-compose-file]

COMPOSE_FILE="${1:-docker-compose.dev-cluster.yml}"

echo "🔍 Quick Cluster Status"
echo "======================"
echo ""

# Count services
MAIN_COUNT=$(docker-compose -f "$COMPOSE_FILE" ps --services 2>/dev/null | grep -E "^n8n_main[0-9]*$" | wc -l | tr -d ' ')
WORKER_COUNT=$(docker-compose -f "$COMPOSE_FILE" ps --services 2>/dev/null | grep -E "^n8n_worker[0-9]*$" | wc -l | tr -d ' ')
RUNNER_COUNT=$(docker-compose -f "$COMPOSE_FILE" ps --services 2>/dev/null | grep "runners" | wc -l | tr -d ' ')

echo "📊 Components:"
echo "   Main Instances: $MAIN_COUNT"
echo "   Worker Instances: $WORKER_COUNT"
echo "   Runner Containers: $RUNNER_COUNT"
echo ""

# Quick health
HEALTHY=0
UNHEALTHY=0

# Check mains
for s in $(docker-compose -f "$COMPOSE_FILE" ps --services 2>/dev/null | grep -E "^n8n_main[0-9]*$"); do
    if docker-compose -f "$COMPOSE_FILE" exec -T "$s" wget -qO- http://localhost:5678/healthz > /dev/null 2>&1; then
        HEALTHY=$((HEALTHY + 1))
    else
        UNHEALTHY=$((UNHEALTHY + 1))
    fi
done

# Check workers
for s in $(docker-compose -f "$COMPOSE_FILE" ps --services 2>/dev/null | grep -E "^n8n_worker[0-9]*$"); do
    if docker-compose -f "$COMPOSE_FILE" exec -T "$s" wget -qO- http://localhost:5678/healthz/readiness > /dev/null 2>&1; then
        HEALTHY=$((HEALTHY + 1))
    else
        UNHEALTHY=$((UNHEALTHY + 1))
    fi
done

echo "🏥 Health:"
echo "   ✅ Healthy: $HEALTHY"
echo "   ❌ Unhealthy: $UNHEALTHY"
echo ""

# Access
if curl -s http://localhost:8080/healthz > /dev/null 2>&1; then
    echo "🌐 Access: http://localhost:8080 ✅"
else
    echo "🌐 Access: http://localhost:8080 ❌"
fi

