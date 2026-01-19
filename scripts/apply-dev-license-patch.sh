#!/bin/bash

# Script để apply patch cho dev license
# ⚠️ WARNING: Chỉ sử dụng cho development local!

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
PATCH_FILE="$SCRIPT_DIR/patch-dev-license.patch"
LICENSE_FILE="$ROOT_DIR/packages/cli/src/license.ts"

echo "🔧 Applying dev license patch..."
echo ""

# Check if patch file exists
if [ ! -f "$PATCH_FILE" ]; then
    echo "❌ Patch file not found: $PATCH_FILE"
    exit 1
fi

# Check if license file exists
if [ ! -f "$LICENSE_FILE" ]; then
    echo "❌ License file not found: $LICENSE_FILE"
    exit 1
fi

# Check if already patched
if grep -q "DEV MODE: Enable features" "$LICENSE_FILE"; then
    echo "⚠️  License file already patched. Skipping..."
    exit 0
fi

# Apply patch
cd "$ROOT_DIR"
if patch -p1 < "$PATCH_FILE"; then
    echo "✅ Patch applied successfully!"
    echo ""
    echo "📝 To enable features, set N8N_DEV_FEATURES environment variable:"
    echo "   export N8N_DEV_FEATURES='sharing,ldap,saml,oidc'"
    echo "   pnpm start"
    echo ""
    echo "⚠️  Remember to revert this patch before committing!"
else
    echo "❌ Failed to apply patch. You may need to apply it manually."
    echo "   See $PATCH_FILE for the patch content."
    exit 1
fi

