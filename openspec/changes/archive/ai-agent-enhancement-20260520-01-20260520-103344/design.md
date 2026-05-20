---
name: ai-agent-enhancement-20260520-01
status: designed
---

# 技术方案：AI Agent 增强与工程化完善

## 方案概述

本方案聚焦于**匹配 JD 要求**，完善工程化能力和 Agent 功能，使项目能够充分展示候选人具备岗位所需的全部核心技能。

**MVP 范围（P0 优先级）：**
1. GitHub Actions CI/CD 配置
2. WebSocket 实时通信
3. Audience Agent 基础实现
4. Prompt 模板库系统化

---

## 详细设计

### 1. CI/CD 流水线设计

#### 1.1 GitHub Actions 工作流

```yaml
name: CI/CD Pipeline

on:
  push:
    branches: [main]
  pull_request:
    branches: [main]

jobs:
  build:
    runs-on: ${{ matrix.os }}
    strategy:
      matrix:
        os: [windows-latest, macos-latest, ubuntu-latest]
    
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
        with:
          node-version: '20'
          cache: 'npm'
      - run: npm ci
      - run: npm run build
      - run: npm run test:unit
      - run: npm run lint
      
  release:
    needs: build
    if: startsWith(github.ref, 'refs/tags/')
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
      - run: npm ci
      - run: npm run build
      - uses: softprops/action-gh-release@v1
```

#### 1.2 electron-builder 配置

```json
{
  "appId": "com.boostclaw.agent",
  "productName": "BoostClaw AI Agent",
  "directories": {
    "output": "release"
  },
  "files": [
    "dist/**/*",
    "package.json"
  ],
  "win": {
    "target": "nsis",
    "sign": "./scripts/sign-win.ps1"
  },
  "mac": {
    "target": "dmg",
    "identity": "BoostClaw"
  },
  "linux": {
    "target": "AppImage"
  }
}
```

---

### 2. WebSocket 通信设计

#### 2.1 架构设计

```
┌─────────────────┐         WebSocket         ┌─────────────────┐
│  Renderer       │ ←───────────────────────→ │  Main Process   │
│  (React UI)     │                           │  (Node.js)      │
└─────────────────┘                           └─────────────────┘
                                                       │
                                                       │ ws
                                                       ▼
                                            ┌─────────────────┐
                                            │  WebSocket      │
                                            │  Server         │
                                            │  (port: 8765)   │
                                            └─────────────────┘
```

#### 2.2 消息协议

```typescript
interface WSMessage {
  type: 'task:start' | 'task:progress' | 'task:complete' | 'task:error';
  payload: {
    taskId: string;
    data?: unknown;
    progress?: number;
    error?: string;
  };
  timestamp: number;
}
```

#### 2.3 心跳与重连

```typescript
class WebSocketClient {
  private heartbeatInterval: NodeJS.Timeout;
  private reconnectAttempts = 0;
  private maxReconnectAttempts = 5;

  connect() {
    this.ws = new WebSocket('ws://localhost:8765');
    
    this.ws.onopen = () => {
      this.startHeartbeat();
      this.reconnectAttempts = 0;
    };
    
    this.ws.onclose = () => {
      this.scheduleReconnect();
    };
  }

  private startHeartbeat() {
    this.heartbeatInterval = setInterval(() => {
      this.ws.send(JSON.stringify({ type: 'ping' }));
    }, 30000);
  }

  private scheduleReconnect() {
    if (this.reconnectAttempts < this.maxReconnectAttempts) {
      this.reconnectAttempts++;
      setTimeout(() => this.connect(), 2000 * this.reconnectAttempts);
    }
  }
}
```

---

### 3. Audience Agent 设计

#### 3.1 核心功能

```typescript
interface AudienceCriteria {
  ageRange?: { min: number; max: number };
  gender?: 'male' | 'female' | 'all';
  locations?: string[];
  interests?: string[];
  behaviors?: string[];
}

interface AudienceSegment {
  id: string;
  name: string;
  criteria: AudienceCriteria;
  estimatedSize: number;
  createdAt: Date;
  updatedAt: Date;
}

class AudienceAgent extends SubAgent {
  // 受众分析与圈选
  async analyze(criteria: AudienceCriteria): Promise<AudienceSegment>;
  
  // 受众包管理
  async saveSegment(segment: AudienceSegment): Promise<void>;
  async getSegment(id: string): Promise<AudienceSegment>;
  async listSegments(): Promise<AudienceSegment[]>;
  
  // 人数预估
  async estimateSize(criteria: AudienceCriteria): Promise<number>;
}
```

#### 3.2 Mock 数据源

```typescript
const MOCK_LOCATIONS = ['北京', '上海', '广州', '深圳', '杭州', '成都'];
const MOCK_INTERESTS = ['美妆', '服饰', '数码', '美食', '旅行', '健身'];
const MOCK_BEHAVIORS = ['高频购买', '浏览未购', '加购未结', '复购用户'];
```

---

### 4. Prompt 模板库设计

#### 4.1 模板结构

```typescript
interface PromptTemplate {
  id: string;
  name: string;
  category: 'content' | 'audience' | 'campaign' | 'analytics';
  systemPrompt: string;
  userTemplate: string;
  fewShotExamples: Array<{
    input: string;
    output: string;
  }>;
  variables: string[];
}

class PromptLibrary {
  private templates: Map<string, PromptTemplate>;
  
  getTemplate(id: string): PromptTemplate;
  render(id: string, variables: Record<string, string>): string;
  addFewShot(templateId: string, example: FewShotExample): void;
}
```

#### 4.2 示例模板

```typescript
const CONTENT_COPY_TEMPLATE: PromptTemplate = {
  id: 'content-copy',
  name: '营销文案生成',
  category: 'content',
  systemPrompt: '你是一位专业的营销文案写手，擅长创作吸引人的广告文案。',
  userTemplate: '请为{product}创作一篇{platform}平台的营销文案，风格：{style}。',
  fewShotExamples: [
    {
      input: '产品：新款口红，平台：小红书，风格：活泼',
      output: '✨姐妹们！这支口红真的绝了...'
    }
  ],
  variables: ['product', 'platform', 'style']
};
```

---

## 影响范围

### 受影响模块

| 模块 | 变更类型 |
|------|----------|
| `.github/workflows/` | 新增 CI/CD 配置 |
| `src/main/agent/` | 新增 AudienceAgent |
| `src/main/websocket/` | 新增 WebSocket 服务 |
| `src/main/prompt/` | 新增 Prompt 模板库 |
| `src/renderer/` | 更新 WebSocket 连接 |
| `package.json` | 新增依赖 |

### 新增依赖

```json
{
  "dependencies": {
    "ws": "^8.17.0",
    "electron-updater": "^6.1.0"
  },
  "devDependencies": {
    "@types/ws": "^8.5.0",
    "electron-builder": "^24.0.0"
  }
}
```

---

## 风险评估

| 风险 | 等级 | 缓解方案 |
|------|------|----------|
| WebSocket 端口冲突 | 低 | 使用动态端口或配置化 |
| Audience Agent Mock 数据过于简单 | 中 | 说明是演示，后续可接入真实 API |
| CI/CD 构建时间长 | 中 | 使用缓存、并行构建 |

---

## 测试策略

### 单元测试
- AudienceAgent 筛选逻辑
- PromptLibrary 模板渲染
- WebSocket 消息处理

### 集成测试
- WebSocket 连接与重连
- CI/CD 流水线执行

### 验证命令
```bash
npm run test:unit
npm run build
npm run lint
```

---

## 下一步

执行 `/harness-apply ai-agent-enhancement-20260520-01` 开始实现
