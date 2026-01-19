#!/bin/bash
export N8N_DEV_FEATURES="feat:sharing,feat:ldap,feat:saml,feat:oidc,feat:sourceControl,feat:variables,feat:externalSecrets,feat:advancedPermissions,feat:apiKeyScopes,feat:workflowDiffs,feat:customRoles,feat:folders,feat:insights:viewSummary,feat:insights:viewDashboard,feat:insights:viewHourlyData"
echo "🚀 Starting n8n with dev license..."
echo "📋 Features: $N8N_DEV_FEATURES"
cd packages/cli/bin && ./n8n
