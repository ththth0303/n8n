#!/bin/bash

# Script để start n8n với FULL Enterprise License
# Usage: ./scripts/start-with-full-enterprise.sh

set -e

echo "🚀 Starting n8n with FULL Enterprise License..."
echo ""

# Load full enterprise config
if [ -f .env.full-enterprise ]; then
    echo "📋 Loading .env.full-enterprise..."
    source .env.full-enterprise
else
    echo "⚠️  .env.full-enterprise not found. Creating it..."
    ./scripts/enable-full-enterprise-license.sh
    source .env.full-enterprise
fi

echo ""
echo "✅ Environment variables loaded:"
echo "   N8N_DEV_FULL_LICENSE=$N8N_DEV_FULL_LICENSE"
echo "   N8N_DEV_FEATURES=$(echo $N8N_DEV_FEATURES | cut -c1-50)..."
echo ""
echo "🔧 Starting n8n..."
echo ""

# Start n8n
pnpm start

