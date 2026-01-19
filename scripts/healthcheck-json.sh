#!/bin/bash

# Healthcheck script với JSON output
# Usage: ./scripts/healthcheck-json.sh [docker-compose-file]

COMPOSE_FILE="${1:-docker-compose.dev-cluster.yml}"

# Count services
MAIN_COUNT=$(docker-compose -f "$COMPOSE_FILE" ps --services 2>/dev/null | grep -E "^n8n_main[0-9]*$" | wc -l | tr -d ' ')
WORKER_COUNT=$(docker-compose -f "$COMPOSE_FILE" ps --services 2>/dev/null | grep -E "^n8n_worker[0-9]*$" | wc -l | tr -d ' ')
RUNNER_COUNT=$(docker-compose -f "$COMPOSE_FILE" ps --services 2>/dev/null | grep "runners" | wc -l | tr -d ' ')

# Count healthy
HEALTHY_MAINS=0
HEALTHY_WORKERS=0
RUNNING_RUNNERS=0

for s in $(docker-compose -f "$COMPOSE_FILE" ps --services 2>/dev/null | grep -E "^n8n_main[0-9]*$"); do
    docker-compose -f "$COMPOSE_FILE" exec -T "$s" wget -qO- http://localhost:5678/healthz > /dev/null 2>&1 && HEALTHY_MAINS=$((HEALTHY_MAINS + 1))
done

for s in $(docker-compose -f "$COMPOSE_FILE" ps --services 2>/dev/null | grep -E "^n8n_worker[0-9]*$"); do
    docker-compose -f "$COMPOSE_FILE" exec -T "$s" wget -qO- http://localhost:5678/healthz/readiness > /dev/null 2>&1 && HEALTHY_WORKERS=$((HEALTHY_WORKERS + 1))
done

for s in $(docker-compose -f "$COMPOSE_FILE" ps --services 2>/dev/null | grep "runners"); do
    docker-compose -f "$COMPOSE_FILE" ps "$s" --format "{{.Status}}" 2>/dev/null | grep -q "Up" && RUNNING_RUNNERS=$((RUNNING_RUNNERS + 1))
done

# JSON output
cat <<EOF
{
  "cluster": {
    "components": {
      "main_instances": {
        "total": $MAIN_COUNT,
        "healthy": $HEALTHY_MAINS,
        "unhealthy": $((MAIN_COUNT - HEALTHY_MAINS))
      },
      "worker_instances": {
        "total": $WORKER_COUNT,
        "ready": $HEALTHY_WORKERS,
        "not_ready": $((WORKER_COUNT - HEALTHY_WORKERS))
      },
      "runner_containers": {
        "total": $RUNNER_COUNT,
        "running": $RUNNING_RUNNERS,
        "stopped": $((RUNNER_COUNT - RUNNING_RUNNERS))
      }
    },
    "status": "$([ $HEALTHY_MAINS -eq $MAIN_COUNT ] && [ $HEALTHY_WORKERS -eq $WORKER_COUNT ] && echo "healthy" || echo "degraded")",
    "access": "http://localhost:8080"
  }
}
EOF

