# Tổng Hợp Các Tính Năng Enterprise trong n8n

## 📋 Tổng Quan

n8n có **rất nhiều tính năng Enterprise** được đánh dấu bằng đuôi `.ee` (Enterprise Edition) trong code. Tất cả các tính năng này đều **có sẵn trong source code**, nhưng cần **license Enterprise** để kích hoạt.

## 🎯 Cách Nhận Biết Tính Năng Enterprise

### 1. Đánh dấu trong Code

- **File/Module**: Có đuôi `.ee.ts`, `.ee.vue`, `.ee.json`
- **Thư mục**: Có đuôi `.ee` (ví dụ: `environments.ee/`, `sso.ee/`, `evaluation.ee/`)
- **Decorator**: `@Licensed('feat:featureName')` trên controllers/routes
- **License Check**: `license.isFeatureEnabled()` trong code

### 2. Ví dụ

```typescript
// File enterprise: workflow.service.ee.ts
@Licensed('feat:sharing')
async shareWorkflow() {
  if (!this.license.isSharingEnabled()) {
    throw new Error('Sharing not enabled');
  }
  // ...
}
```

## 📦 Danh Sách Đầy Đủ Các Tính Năng Enterprise

### 🔐 Authentication & SSO

1. **LDAP Authentication** (`feat:ldap`)
   - File: `packages/cli/src/ldap.ee/`
   - Controller: `ldap.controller.ee.ts`
   - Service: `ldap.service.ee.ts`
   - Cho phép đăng nhập qua LDAP/Active Directory

2. **SAML SSO** (`feat:saml`)
   - File: `packages/cli/src/sso.ee/saml/`
   - Controller: `saml.controller.ee.ts`
   - Service: `saml.service.ee.ts`
   - Single Sign-On với SAML 2.0

3. **OIDC SSO** (`feat:oidc`)
   - File: `packages/cli/src/sso.ee/oidc/`
   - Controller: `oidc.controller.ee.ts`
   - Service: `oidc.service.ee.ts`
   - Single Sign-On với OpenID Connect

4. **MFA Enforcement** (`feat:mfaEnforcement`)
   - Bắt buộc Multi-Factor Authentication cho tất cả users

### 👥 Collaboration & Sharing

5. **Workflow Sharing** (`feat:sharing`)
   - File: `packages/cli/src/workflows/workflow.service.ee.ts`
   - Component: `WorkflowShareModal.ee.vue`
   - Cho phép chia sẻ workflows giữa users/projects

6. **Credential Sharing** (`feat:sharing`)
   - File: `packages/cli/src/credentials/credentials.service.ee.ts`
   - Component: `CredentialSharing.ee.vue`
   - Chia sẻ credentials giữa users/projects

7. **Projects & Teams** (`feat:projects`)
   - File: `packages/cli/src/services/project.service.ee.ts`
   - Quản lý projects và teams
   - Role-based access control (Admin, Editor, Viewer)

### 🔒 Security & Permissions

8. **Advanced Permissions** (`feat:advancedPermissions`)
   - File: `packages/@n8n/permissions/src/`
   - Fine-grained permissions system
   - Custom roles và scopes

9. **API Key Scopes** (`feat:apiKeyScopes`)
   - Giới hạn quyền truy cập cho API keys
   - Scope-based authentication

10. **Custom Roles** (`feat:customRoles`)
    - Tạo custom roles với permissions tùy chỉnh

11. **Audit Logs** (`feat:auditLogs`)
    - File: `packages/cli/src/commands/audit.ts`
    - Ghi log tất cả các thao tác quan trọng

### 🔧 DevOps & Infrastructure

12. **Source Control** (`feat:sourceControl`)
    - File: `packages/cli/src/environments.ee/source-control/`
    - Git integration cho workflows
    - Export/Import workflows từ Git
    - Branch management
    - Push/Pull workflows

13. **Variables** (`feat:variables`)
    - File: `packages/cli/src/environments.ee/variables/`
    - Environment variables management
    - Encrypted variables

14. **External Secrets** (`feat:externalSecrets`)
    - File: `packages/cli/src/modules/external-secrets.ee/`
    - Component: `ExternalSecretsProvider*.ee.vue`
    - Tích hợp với external secret managers:
      - AWS Secrets Manager
      - HashiCorp Vault
      - Azure Key Vault
      - Google Secret Manager

15. **Log Streaming** (`feat:logStreaming`)
    - Stream logs đến external systems
    - Destinations: Webhook, Syslog, Sentry

16. **Worker View** (`feat:workerView`)
    - Monitor worker instances
    - File: `packages/cli/src/scaling/worker-status.service.ee.ts`

17. **Multiple Main Instances** (`feat:multipleMainInstances`)
    - File: `packages/cli/src/scaling/multi-main-setup.ee.ts`
    - High availability setup

18. **Binary Data S3** (`feat:binaryDataS3`)
    - File: `packages/core/src/binary-data/object-store/object-store.service.ee.ts`
    - Lưu binary data trên S3 thay vì database

### 📊 Monitoring & Analytics

19. **Advanced Execution Filters** (`feat:advancedExecutionFilters`)
    - Filter executions nâng cao
    - Advanced search và filtering

20. **Insights** (`feat:insights`)
    - `feat:insights:viewSummary` - Summary view
    - `feat:insights:viewDashboard` - Full dashboard
    - `feat:insights:viewHourlyData` - Hourly data
    - Analytics và reporting

21. **Debug in Editor** (`feat:debugInEditor`)
    - Debug workflows trực tiếp trong editor

### 🤖 AI Features

22. **AI Assistant** (`feat:aiAssistant`)
    - AI-powered assistance trong editor

23. **Ask AI** (`feat:askAi`)
    - Chat với AI để hỏi về workflows

24. **AI Builder** (`feat:aiBuilder`)
    - Build workflows bằng AI
    - File: `packages/@n8n/ai-workflow-builder.ee/`

25. **AI Credits** (`feat:aiCredits`)
    - Quota management cho AI features

### 🧪 Testing & Evaluation

26. **Workflow Evaluation** (`feat:evaluation`)
    - File: `packages/cli/src/evaluation.ee/`
    - Node: `Evaluation.node.ee.ts`, `EvaluationTrigger.node.ee.ts`
    - Test workflows với test datasets
    - Metrics và reporting

27. **Workflow Diffs** (`feat:workflowDiffs`)
    - So sánh sự khác biệt giữa các versions

### 📁 Organization

28. **Folders** (`feat:folders`)
    - Tổ chức workflows trong folders

29. **Annotation Tags** (`feat:annotationTags`)
    - Component: `AnnotationTagsManager.ee.vue`
    - Tag executions với annotations

### 🔄 Provisioning

30. **User Provisioning** (`feat:provisioning`)
    - File: `packages/cli/src/modules/provisioning.ee/`
    - SCIM-based user provisioning
    - Auto-provision users từ external systems

### 🔑 Dynamic Credentials

31. **Dynamic Credentials** (`feat:dynamicCredentials`)
    - Credentials được tạo động từ external systems

## 📂 Cấu Trúc Thư Mục Enterprise

```
packages/
├── cli/src/
│   ├── environments.ee/          # Source Control & Variables
│   │   ├── source-control/
│   │   └── variables/
│   ├── sso.ee/                   # SSO (SAML, OIDC)
│   │   ├── saml/
│   │   └── oidc/
│   ├── ldap.ee/                  # LDAP Authentication
│   ├── evaluation.ee/            # Workflow Evaluation
│   ├── modules/
│   │   ├── external-secrets.ee/   # External Secrets
│   │   └── provisioning.ee/      # User Provisioning
│   ├── scaling/                  # Multi-main, Worker View
│   └── workflows/
│       └── workflow.service.ee.ts # Workflow Sharing
│
├── frontend/editor-ui/src/
│   ├── features/
│   │   ├── integrations/
│   │   │   └── externalSecrets.ee/
│   │   └── shared/tags/
│   │       └── components/
│   │           └── AnnotationTagsManager.ee.vue
│   └── app/
│       ├── components/
│       │   ├── WorkflowShareModal.ee.vue
│       │   └── EnterpriseEdition.ee.vue
│       └── api/
│           └── workflows.ee.ts
│
├── @n8n/
│   ├── permissions/src/           # Advanced Permissions
│   └── ai-workflow-builder.ee/   # AI Builder
│
└── nodes-base/nodes/
    └── Evaluation/                # Evaluation Nodes
        ├── Evaluation.node.ee.ts
        └── EvaluationTrigger/
            └── EvaluationTrigger.node.ee.ts
```

## 🔍 Cách Kiểm Tra License

### Backend

```typescript
import { License } from '@/license';

// Check feature
if (license.isSharingEnabled()) {
  // Enable sharing feature
}

// Check quota
const maxVariables = license.getVariablesLimit();
```

### Frontend

```typescript
import { useSettingsStore } from '@/app/stores/settings.store';

const settingsStore = useSettingsStore();
if (settingsStore.settings.enterprise.sharing) {
  // Show sharing UI
}
```

### Decorator

```typescript
@Licensed('feat:sharing')
@Post('/share')
async shareWorkflow() {
  // This endpoint only works if sharing is licensed
}
```

## 📊 License Features List

Tất cả license features được định nghĩa trong:
- `packages/@n8n/constants/src/index.ts` - `LICENSE_FEATURES`
- `packages/frontend/editor-ui/src/app/constants/enterprise.ts` - `EnterpriseEditionFeature`

### License Features (42 features):

1. `feat:sharing` - Workflow & Credential Sharing
2. `feat:ldap` - LDAP Authentication
3. `feat:saml` - SAML SSO
4. `feat:oidc` - OIDC SSO
5. `feat:mfaEnforcement` - MFA Enforcement
6. `feat:logStreaming` - Log Streaming
7. `feat:advancedExecutionFilters` - Advanced Execution Filters
8. `feat:variables` - Environment Variables
9. `feat:sourceControl` - Source Control (Git)
10. `feat:externalSecrets` - External Secrets
11. `feat:debugInEditor` - Debug in Editor
12. `feat:binaryDataS3` - Binary Data S3
13. `feat:multipleMainInstances` - Multiple Main Instances
14. `feat:workerView` - Worker View
15. `feat:advancedPermissions` - Advanced Permissions
16. `feat:projectRole:admin` - Project Admin Role
17. `feat:projectRole:editor` - Project Editor Role
18. `feat:projectRole:viewer` - Project Viewer Role
19. `feat:aiAssistant` - AI Assistant
20. `feat:askAi` - Ask AI
21. `feat:aiCredits` - AI Credits
22. `feat:folders` - Folders
23. `feat:insights:viewSummary` - Insights Summary
24. `feat:insights:viewDashboard` - Insights Dashboard
25. `feat:insights:viewHourlyData` - Insights Hourly Data
26. `feat:apiKeyScopes` - API Key Scopes
27. `feat:workflowDiffs` - Workflow Diffs
28. `feat:customRoles` - Custom Roles
29. `feat:aiBuilder` - AI Builder
30. `feat:dynamicCredentials` - Dynamic Credentials
31. `feat:showNonProdBanner` - Show Non-Prod Banner
32. `feat:apiDisabled` - API Disabled
33. `feat:auditLogs` - Audit Logs (implied)
34. `feat:provisioning` - User Provisioning (implied)
35. `feat:communityNodes:customRegistry` - Custom Community Nodes Registry

## 💰 License Quotas

Các quotas được định nghĩa trong `LICENSE_QUOTAS`:

1. `quota:activeWorkflows` - Số workflows active
2. `quota:maxVariables` - Số variables tối đa
3. `quota:users` - Số users tối đa
4. `quota:workflowHistoryPrune` - Workflow history prune time
5. `quota:maxTeamProjects` - Số team projects tối đa
6. `quota:aiCredits` - AI credits
7. `quota:insights:maxHistoryDays` - Insights history days
8. `quota:insights:retention:maxAgeDays` - Insights retention max age
9. `quota:insights:retention:pruneIntervalDays` - Insights prune interval
10. `quota:evaluations:maxWorkflows` - Max workflows with evaluations

## 🚀 Kích Hoạt Tính Năng Enterprise

### Development Mode

Trong development, có thể enable các tính năng bằng cách:

1. **Environment Variables**:
   ```bash
   export N8N_LICENSE_FEATURES="sharing,ldap,saml"
   ```

2. **License File**:
   - Đặt license file tại: `~/.n8n/license`
   - Hoặc set `N8N_LICENSE_FILE` env var

3. **Test License**:
   - Có thể tạo test license cho development

### Production Mode

Cần license hợp lệ từ n8n để kích hoạt các tính năng enterprise.

## 📝 Lưu Ý

1. **Tất cả code enterprise đều có sẵn** trong repository
2. **Cần license** để kích hoạt và sử dụng
3. **Không có license** → các tính năng sẽ bị disable
4. **File `.ee`** được include trong build nhưng bị disable nếu không có license

## 🔗 Tài Liệu Tham Khảo

- License Service: `packages/cli/src/license/`
- License Constants: `packages/@n8n/constants/src/index.ts`
- Enterprise Settings: `packages/frontend/editor-ui/src/app/constants/enterprise.ts`
- Frontend Settings: `packages/@n8n/api-types/src/frontend-settings.ts`

---

**Tổng kết**: n8n có **hơn 30 tính năng Enterprise** được implement đầy đủ trong source code, bao gồm SSO, Source Control, External Secrets, AI Features, Advanced Permissions, và nhiều tính năng khác. Tất cả đều sẵn sàng sử dụng khi có license hợp lệ.

