# Hướng Dẫn Tạo Node n8n

## 📋 Tổng Quan

Có 2 cách chính để tạo node n8n:

1. **Tạo Community Node** (khuyến nghị) - Node độc lập, có thể publish lên npm
2. **Tạo Node trong n8n monorepo** - Node tích hợp vào codebase n8n chính

---

## 🚀 Cách 1: Tạo Community Node (Khuyến nghị)

### Bước 1: Tạo Project Mới

```bash
npm create @n8n/node@latest my-awesome-node
```

Hoặc chạy interactive mode:
```bash
npm create @n8n/node@latest
```

CLI sẽ hỏi bạn:
- Tên node
- Loại node (HTTP API, Database, etc.)
- Template muốn dùng
- Base URL (nếu là API)
- Loại authentication

### Bước 2: Chọn Template

Có 3 template có sẵn:

- **`declarative/custom`** - Node đơn giản với JSON config
- **`declarative/github-issues`** - Ví dụ tích hợp GitHub Issues
- **`programmatic/example`** - Node phức tạp với TypeScript đầy đủ

### Bước 3: Cấu Trúc Project

Sau khi tạo, project sẽ có cấu trúc:

```
my-awesome-node/
├── src/
│   ├── nodes/
│   │   └── MyNode/
│   │       ├── MyNode.node.ts    # Logic chính của node
│   │       └── MyNode.node.json  # Metadata của node
│   └── credentials/               # Credentials (nếu cần)
├── package.json
├── tsconfig.json
└── README.md
```

### Bước 4: Development

```bash
cd my-awesome-node
npm run dev
```

Lệnh này sẽ:
- Start n8n trên `http://localhost:5678`
- Enable hot reload cho node
- Tự động link node vào n8n
- Watch file changes và rebuild

### Bước 5: Test Node

1. Mở `http://localhost:5678`
2. Tạo workflow mới
3. Tìm node của bạn trong node panel
4. Test các parameters và functionality

---

## 🏗️ Cách 2: Tạo Node trong n8n Monorepo

Nếu bạn đang phát triển trong repo n8n chính:

### Bước 1: Tạo Thư Mục Node

```bash
cd packages/nodes-base/nodes
mkdir MyNode
cd MyNode
```

### Bước 2: Tạo File Node

Tạo file `MyNode.node.ts`:

```typescript
import type {
	IExecuteFunctions,
	INodeExecutionData,
	INodeType,
	INodeTypeDescription,
} from 'n8n-workflow';
import { NodeConnectionTypes } from 'n8n-workflow';

export class MyNode implements INodeType {
	description: INodeTypeDescription = {
		displayName: 'My Node',
		name: 'myNode',
		icon: 'fa:star',
		iconColor: '#1A82e2',
		group: ['transform'],
		version: 1,
		description: 'Mô tả node của bạn',
		defaults: {
			name: 'My Node',
			color: '#1A82e2',
		},
		inputs: [NodeConnectionTypes.Main],
		outputs: [NodeConnectionTypes.Main],
		properties: [
			{
				displayName: 'My String',
				name: 'myString',
				type: 'string',
				default: '',
				placeholder: 'Nhập giá trị',
				description: 'Mô tả field này',
				required: true,
			},
		],
	};

	async execute(this: IExecuteFunctions): Promise<INodeExecutionData[][]> {
		const items = this.getInputData();
		const returnItems: INodeExecutionData[] = [];

		for (let itemIndex = 0; itemIndex < items.length; itemIndex++) {
			const myString = this.getNodeParameter('myString', itemIndex, '') as string;
			
			returnItems.push({
				json: {
					...items[itemIndex].json,
					myString: myString,
				},
				pairedItem: {
					item: itemIndex,
				},
			});
		}

		return [returnItems];
	}
}
```

### Bước 3: Tạo File JSON Metadata

Tạo file `MyNode.node.json`:

```json
{
	"node": "n8n-nodes-base.myNode",
	"nodeVersion": "1.0",
	"codexVersion": "1.0",
	"categories": ["Custom"],
	"resources": {
		"primaryDocumentation": [
			{
				"url": "https://docs.n8n.io/integrations/builtin/custom-nodes/my-node/"
			}
		]
	}
}
```

### Bước 4: Đăng Ký Node

Thêm node vào `packages/nodes-base/nodes/index.ts` hoặc file index tương ứng.

### Bước 5: Build và Test

```bash
# Build từ thư mục package
cd packages/nodes-base
pnpm build

# Hoặc build toàn bộ
cd ../..
pnpm build

# Start n8n
pnpm start
```

---

## 📝 Cấu Trúc Node Chi Tiết

### 1. Node Description

Mỗi node phải có `description` object với các properties:

```typescript
description: INodeTypeDescription = {
	// Tên hiển thị trong UI
	displayName: 'My Node',
	
	// Tên internal (camelCase)
	name: 'myNode',
	
	// Icon (FontAwesome hoặc file)
	icon: 'fa:star',
	iconColor: '#1A82e2',
	
	// Nhóm node
	group: ['transform'], // transform, trigger, action, etc.
	
	// Version
	version: 1,
	
	// Mô tả
	description: 'Mô tả node',
	
	// Defaults
	defaults: {
		name: 'My Node',
		color: '#1A82e2',
	},
	
	// Inputs/Outputs
	inputs: [NodeConnectionTypes.Main],
	outputs: [NodeConnectionTypes.Main],
	
	// Properties (fields trong UI)
	properties: [
		// ... properties
	],
};
```

### 2. Node Properties

Các loại properties phổ biến:

```typescript
properties: [
	// String
	{
		displayName: 'Name',
		name: 'name',
		type: 'string',
		default: '',
		required: true,
		description: 'Mô tả',
	},
	
	// Number
	{
		displayName: 'Count',
		name: 'count',
		type: 'number',
		default: 0,
		typeOptions: {
			minValue: 0,
			maxValue: 100,
		},
	},
	
	// Boolean
	{
		displayName: 'Enable',
		name: 'enable',
		type: 'boolean',
		default: true,
	},
	
	// Options (dropdown)
	{
		displayName: 'Operation',
		name: 'operation',
		type: 'options',
		options: [
			{
				name: 'Create',
				value: 'create',
			},
			{
				name: 'Update',
				value: 'update',
			},
		],
		default: 'create',
	},
	
	// Conditional display
	{
		displayName: 'Custom Field',
		name: 'customField',
		type: 'string',
		displayOptions: {
			show: {
				operation: ['create'],
			},
		},
	},
],
```

### 3. Execute Method

Method chính xử lý logic:

```typescript
async execute(this: IExecuteFunctions): Promise<INodeExecutionData[][]> {
	// Lấy input data
	const items = this.getInputData();
	
	// Khởi tạo return items
	const returnItems: INodeExecutionData[] = [];
	
	// Xử lý từng item
	for (let itemIndex = 0; itemIndex < items.length; itemIndex++) {
		// Lấy parameter
		const myParam = this.getNodeParameter('myString', itemIndex, '') as string;
		
		// Xử lý logic
		const result = {
			...items[itemIndex].json,
			processed: true,
			value: myParam,
		};
		
		// Thêm vào return items
		returnItems.push({
			json: result,
			pairedItem: {
				item: itemIndex,
			},
		});
	}
	
	// Return array of arrays (mỗi array là một output)
	return [returnItems];
}
```

### 4. Trigger Node

Nếu node là trigger (chạy workflow):

```typescript
async trigger(this: ITriggerFunctions): Promise<ITriggerResponse> {
	const webhookUrl = this.getNodeWebhookUrl('default');
	
	return {
		manualTriggerFunction: async () => {
			// Logic khi trigger manually
		},
	};
}
```

### 5. Webhook Node

Nếu node nhận webhook:

```typescript
async webhook(this: IWebhookFunctions): Promise<IWebhookResponse> {
	const req = this.getRequestObject();
	
	return {
		workflowData: [
			{
				json: req.body,
			},
		],
	};
}
```

---

## 🛠️ Các Lệnh Hữu Ích

### Development
```bash
npm run dev          # Start dev server với hot reload
npm run build        # Build production
npm run lint         # Check code quality
npm run lint:fix     # Fix linting issues
```

### Testing
```bash
# Chạy test trong package
cd packages/nodes-base
pnpm test MyNode

# Hoặc test toàn bộ
pnpm test
```

---

## 📚 Tài Liệu Tham Khảo

- [Official Node Development Guide](https://docs.n8n.io/integrations/creating-nodes/)
- [Node API Reference](https://docs.n8n.io/integrations/creating-nodes/build/reference/)
- [Community Forum](https://community.n8n.io)
- [Node Examples](https://github.com/n8n-io/n8n/tree/master/packages/nodes-base/nodes)

---

## 💡 Ví Dụ Node Đơn Giản

Xem file `packages/nodes-base/nodes/NoOp/NoOp.node.ts` để tham khảo node đơn giản nhất.

---

## ⚠️ Lưu Ý Quan Trọng

1. **Luôn dùng TypeScript** - Không dùng `any`, dùng proper types
2. **Error Handling** - Xử lý lỗi đúng cách với `NodeOperationError`
3. **i18n** - Nếu node trong monorepo, dùng i18n cho text
4. **Testing** - Viết test cho node
5. **Documentation** - Thêm documentation cho node

---

## 🎯 Next Steps

1. Tạo node đầu tiên với `npm create @n8n/node`
2. Test node trong dev mode
3. Thêm logic và properties
4. Publish lên npm (nếu là community node)
5. Share với community!

