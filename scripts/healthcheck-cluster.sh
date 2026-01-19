#!/bin/bash

# Healthcheck script for n8n cluster
# Usage: ./scripts/healthcheck-cluster.sh [docker-compose-file]

set -e

COMPOSE_FILE="${1:-docker-compose.dev-cluster.yml}"

echo "🔍 n8n Cluster Health Check"
echo "================================"
echo ""

# Check if docker-compose file exists
if [ ! -f "$COMPOSE_FILE" ]; then
    echo "❌ File not found: $COMPOSE_FILE"
    exit 1
fi

echo "📋 Using: $COMPOSE_FILE"
echo ""

# Get all services
echo "📊 Services Status:"
echo "-------------------"
docker-compose -f "$COMPOSE_FILE" ps --format "table {{.Name}}\t{{.Status}}\t{{.Image}}" 2>/dev/null | grep -E "NAME|n8n|postgres|redis|nginx" || echo "No services found"
echo ""

# Count services by type
echo "📈 Service Counts:"
echo "------------------"

# Count Main instances (exclude runners)
MAIN_COUNT=$(docker-compose -f "$COMPOSE_FILE" ps --services 2>/dev/null | grep "^n8n_main[0-9]*$" | wc -l | tr -d ' ' || echo "0")
echo "   Main Instances: $MAIN_COUNT"

# Count Workers (exclude runners)
WORKER_COUNT=$(docker-compose -f "$COMPOSE_FILE" ps --services 2>/dev/null | grep "^n8n_worker[0-9]*$" | wc -l | tr -d ' ' || echo "0")
echo "   Worker Instances: $WORKER_COUNT"

# Count Runners
RUNNER_COUNT=$(docker-compose -f "$COMPOSE_FILE" ps --services 2>/dev/null | grep "runners" | wc -l | tr -d ' ' || echo "0")
echo "   Runner Containers: $RUNNER_COUNT"

# Count Infrastructure
POSTGRES_COUNT=$(docker-compose -f "$COMPOSE_FILE" ps --services 2>/dev/null | grep -c "postgres" || echo "0")
REDIS_COUNT=$(docker-compose -f "$COMPOSE_FILE" ps --services 2>/dev/null | grep -c "redis" || echo "0")
NGINX_COUNT=$(docker-compose -f "$COMPOSE_FILE" ps --services 2>/dev/null | grep -c "nginx" || echo "0")

echo "   PostgreSQL: $POSTGRES_COUNT"
echo "   Redis: $REDIS_COUNT"
echo "   NGINX: $NGINX_COUNT"
echo ""

# Health checks
echo "🏥 Health Checks:"
echo "-----------------"

# Check PostgreSQL
if [ "$POSTGRES_COUNT" -gt 0 ]; then
    POSTGRES_SERVICE=$(docker-compose -f "$COMPOSE_FILE" ps --services 2>/dev/null | grep "postgres" | head -1)
    if docker-compose -f "$COMPOSE_FILE" exec -T "$POSTGRES_SERVICE" pg_isready -U n8n > /dev/null 2>&1; then
        echo "   ✅ PostgreSQL: Healthy"
    else
        echo "   ❌ PostgreSQL: Unhealthy"
    fi
fi

# Check Redis
if [ "$REDIS_COUNT" -gt 0 ]; then
    REDIS_SERVICE=$(docker-compose -f "$COMPOSE_FILE" ps --services 2>/dev/null | grep "redis" | head -1)
    if docker-compose -f "$COMPOSE_FILE" exec -T "$REDIS_SERVICE" redis-cli ping > /dev/null 2>&1; then
        echo "   ✅ Redis: Healthy"
    else
        echo "   ❌ Redis: Unhealthy"
    fi
fi

# Check Main instances
if [ "$MAIN_COUNT" -gt 0 ]; then
    echo "   Main Instances:"
    for service in $(docker-compose -f "$COMPOSE_FILE" ps --services 2>/dev/null | grep "^n8n_main[0-9]*$"); do
        if docker-compose -f "$COMPOSE_FILE" exec -T "$service" wget -qO- http://localhost:5678/healthz > /dev/null 2>&1; then
            echo "      ✅ $service: Healthy"
        else
            echo "      ❌ $service: Unhealthy"
        fi
    done
fi

# Check Workers
if [ "$WORKER_COUNT" -gt 0 ]; then
    echo "   Worker Instances:"
    for service in $(docker-compose -f "$COMPOSE_FILE" ps --services 2>/dev/null | grep "^n8n_worker[0-9]*$"); do
        if docker-compose -f "$COMPOSE_FILE" exec -T "$service" wget -qO- http://localhost:5678/healthz/readiness > /dev/null 2>&1; then
            echo "      ✅ $service: Ready"
        else
            echo "      ❌ $service: Not Ready"
        fi
    done
fi

# Check Runners
if [ "$RUNNER_COUNT" -gt 0 ]; then
    echo "   Runner Containers:"
    for service in $(docker-compose -f "$COMPOSE_FILE" ps --services 2>/dev/null | grep "runners"); do
        STATUS=$(docker-compose -f "$COMPOSE_FILE" ps "$service" --format "{{.Status}}" 2>/dev/null | grep -q "Up" && echo "Running" || echo "Stopped")
        if [ "$STATUS" = "Running" ]; then
            echo "      ✅ $service: Running"
        else
            echo "      ❌ $service: Stopped"
        fi
    done
fi

# Check NGINX
if [ "$NGINX_COUNT" -gt 0 ]; then
    NGINX_SERVICE=$(docker-compose -f "$COMPOSE_FILE" ps --services 2>/dev/null | grep "nginx" | head -1)
    if docker-compose -f "$COMPOSE_FILE" exec -T "$NGINX_SERVICE" nginx -t > /dev/null 2>&1; then
        echo "   ✅ NGINX: Config OK"
        # Check if accessible
        if curl -s http://localhost:8080/healthz > /dev/null 2>&1; then
            echo "   ✅ NGINX: Accessible on port 8080"
        else
            echo "   ⚠️  NGINX: Not accessible on port 8080"
        fi
    else
        echo "   ❌ NGINX: Config Error"
    fi
fi

echo ""
echo "📊 Summary:"
echo "-----------"
TOTAL_SERVICES=$(docker-compose -f "$COMPOSE_FILE" ps --services 2>/dev/null | wc -l | tr -d ' ')

# Count healthy mains
HEALTHY_MAINS=0
if [ "$MAIN_COUNT" -gt 0 ]; then
    for service in $(docker-compose -f "$COMPOSE_FILE" ps --services 2>/dev/null | grep "^n8n_main[0-9]*$"); do
        if docker-compose -f "$COMPOSE_FILE" exec -T "$service" wget -qO- http://localhost:5678/healthz > /dev/null 2>&1; then
            HEALTHY_MAINS=$((HEALTHY_MAINS + 1))
        fi
    done
fi

# Count ready workers
HEALTHY_WORKERS=0
if [ "$WORKER_COUNT" -gt 0 ]; then
    for service in $(docker-compose -f "$COMPOSE_FILE" ps --services 2>/dev/null | grep "^n8n_worker[0-9]*$"); do
        if docker-compose -f "$COMPOSE_FILE" exec -T "$service" wget -qO- http://localhost:5678/healthz/readiness > /dev/null 2>&1; then
            HEALTHY_WORKERS=$((HEALTHY_WORKERS + 1))
        fi
    done
fi

# Count running runners
RUNNING_RUNNERS=0
if [ "$RUNNER_COUNT" -gt 0 ]; then
    for service in $(docker-compose -f "$COMPOSE_FILE" ps --services 2>/dev/null | grep "runners"); do
        STATUS=$(docker-compose -f "$COMPOSE_FILE" ps "$service" --format "{{.Status}}" 2>/dev/null | grep -q "Up" && echo "Running" || echo "Stopped")
        if [ "$STATUS" = "Running" ]; then
            RUNNING_RUNNERS=$((RUNNING_RUNNERS + 1))
        fi
    done
fi

echo "   Total Services: $TOTAL_SERVICES"
echo "   Healthy Mains: $HEALTHY_MAINS / $MAIN_COUNT"
echo "   Ready Workers: $HEALTHY_WORKERS / $WORKER_COUNT"
echo "   Running Runners: $RUNNING_RUNNERS / $RUNNER_COUNT"
echo ""

# Access info
if [ "$NGINX_COUNT" -gt 0 ]; then
    echo "🌐 Access:"
    echo "   http://localhost:8080"
elif [ "$MAIN_COUNT" -gt 0 ]; then
    MAIN_SERVICE=$(docker-compose -f "$COMPOSE_FILE" ps --services 2>/dev/null | grep "^n8n_main[0-9]*$" | head -1)
    MAIN_PORT=$(docker-compose -f "$COMPOSE_FILE" ps "$MAIN_SERVICE" --format "{{.Ports}}" 2>/dev/null | grep -oP '\d+(?=->5678)' | head -1 || echo "5678")
    echo "🌐 Access:"
    echo "   http://localhost:${MAIN_PORT:-5678}"
fi

echo ""

