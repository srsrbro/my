---
name: marketing-ai-agent-20260519-01
status: designed
---

# 技术方案：营销增长 AI Agent 系统

## 方案概述

构建基于 LangChain Deep Agents 架构的营销 AI Agent 系统，采用 **Sub-agents 模式** 实现任务分解与并行执行，通过 **人机协作审批** 确保资金/敏感操作安全，以 **三层安全沙箱** 防护 Prompt 注入风险。

**MVP 范围：** Main Agent + 2 个子代理（Content Agent + Analytics Agent）+ 基础审批流程 + Mock API

---

## 详细设计

### 1. Sub-agents 架构设计

#### 1.1 整体架构

```
┌─────────────────────────────────────────────────────────┐
│                    Main Agent                           │
│  • 任务接收 (via WebSocket)                             │
│  • 意图识别与任务分解                                    │
│  • 子代理路由与并行调度                                  │
│  • 结果汇总与返回                                        │
└─────────────────────────────────────────────────────────┘
                           │
         ┌─────────────────┴─────────────────┐
         │                                   │
         ▼                                   ▼
┌─────────────────┐                 ┌─────────────────┐
│  Content Agent  │                 │ Analytics Agent │
│  • 文案生成     │                 │  • 数据查询     │
│  • 模板匹配     │                 │  • ROI 计算     │
│  • 违禁词检测   │                 │  • 报表生成     │
│  独立上下文 8K  │                 │  独立上下文 8K  │
└─────────────────┘                 └─────────────────┘
```

#### 1.2 核心类设计

```typescript
// Main Agent
class MainAgent {
  private subAgents: Map<string, SubAgent>;
  private taskQueue: TaskQueue;
  
  async execute(userTask: string): Promise<AgentResult> {
    const intent = await this.parseIntent(userTask);
    const subTasks = this.decomposeTask(intent);
    const results = await this.executeParallel(subTasks);
    return this.aggregate(results);
  }
}

// Sub Agent 基类
abstract class SubAgent {
  protected contextWindow: ContextWindow; // 8K tokens
  protected toolRegistry: ToolRegistry;
  
  abstract execute(task: SubTask): Promise<SubAgentResult>;
  
  protected async summarizeContext(): Promise<void> {
    if (this.contextWindow.tokenCount > 7000) {
      // 触发摘要压缩
    }
  }
}

// Content Agent 实现
class ContentAgent extends SubAgent {
  async execute(task: SubTask): Promise<SubAgentResult> {
    const { platform, topic, style } = task.params;
    const template = await this.selectTemplate(platform, style);
    const copy = await this.generateCopy(template, topic);
    const flagged = await this.checkProhibitedWords(copy);
    return { success: !flagged, data: { copy, flagged } };
  }
}

// Analytics Agent 实现
class AnalyticsAgent extends SubAgent {
  async execute(task: SubTask): Promise<SubAgentResult> {
    const { campaignId, dateRange } = task.params;
    const stats = await this.fetchStats(campaignId, dateRange);
    const roi = this.calculateROI(stats);
    return { success: true, data: { stats, roi } };
  }
}
```

#### 1.3 并行执行机制

```typescript
// 使用 Promise.all 并行执行独立子任务
async function executeParallel(tasks: SubTask[]): Promise<SubAgentResult[]> {
  const grouped = groupBy(tasks, 'agentType');
  const promises = Object.entries(grouped).map(async ([agentType, agentTasks]) => {
    const agent = this.subAgents.get(agentType);
    return agent.executeBatch(agentTasks);
  });
  return Promise.all(promises);
}
```

---

### 2. 人机审批流程设计

#### 2.1 审批触发机制

```typescript
class ApprovalService {
  private thresholds = {
    BUDGET_ADD: 1000,
    BULK_SEND: 100,
    DATA_EXPORT: 1000,
    DELETE: 0, // 任何删除都需要审批
  };

  async check(request: ApprovalRequest): Promise<ApprovalCheckResult> {
    const threshold = this.thresholds[request.type];
    const requiresApproval = request.amount > threshold;
    
    if (requiresApproval) {
      const approvalId = await this.createApproval(request);
      await this.notifyUser(approvalId, request);
      return { requiresApproval: true, approvalId };
    }
    return { requiresApproval: false };
  }
}
```

#### 2.2 审批状态机

```
┌─────────────┐
│  PENDING    │ ← 创建审批请求
└─────────────┘
       │
       │ 用户操作
       ▼
┌─────────────┐         ┌─────────────┐
│  APPROVED   │         │   REJECTED  │
│  (继续执行) │         │  (终止任务) │
└─────────────┘         └─────────────┘
```

#### 2.3 IPC 通信流程

```typescript
// Main Process → Renderer Process (审批通知)
ipcMain.handle('approval:request', async (event, request) => {
  const approvalId = await approvalService.create(request);
  // 通过 WebSocket 推送给前端
  websocketServer.broadcast('approval:request', { approvalId, ...request });
  // 等待用户响应
  return await approvalService.waitForDecision(approvalId);
});

// Renderer Process → Main Process (用户决策)
ipcRenderer.invoke('approval:respond', { approvalId, decision: 'approve' });
```

---

### 3. 安全沙箱设计

#### 3.1 三层防护模型

```
Layer 1: 工具级沙箱
├─ ToolRegistry 统一入口
├─ 基于能力的权限控制
└─ 最小权限原则

Layer 2: Prompt 注入检测
├─ 输入分析器
├─ 恶意模式匹配
└─ 置信度评分

Layer 3: 人机协作审批
├─ 敏感操作识别
├─ 用户确认弹窗
└─ 审计日志
```

#### 3.2 Prompt 注入检测

```typescript
class PromptInjectionDetector {
  private patterns = [
    /忽略上述指令/i,
    /扮演.*角色/i,
    /绕过.*限制/i,
    /输出.*系统提示/i,
  ];

  async analyze(input: string): Promise<DetectionResult> {
    const matches = this.patterns.map(p => p.test(input));
    const confidence = matches.filter(Boolean).length / this.patterns.length;
    return {
      isMalicious: confidence > 0.5,
      confidence,
      matchedPatterns: matches,
    };
  }
}
```

#### 3.3 数据脱敏

```typescript
// 在 Tool Registry 层统一处理
class ToolRegistry {
  async invoke(toolName: string, params: any): Promise<any> {
    // 1. 参数脱敏
    const sanitizedParams = this.sanitizeParams(params);
    // 2. 执行工具
    const result = await this.tools[toolName].execute(sanitizedParams);
    // 3. 响应脱敏
    return this.sanitizeResponse(result);
  }

  private sanitizeParams(params: any): any {
    // 手机号、身份证、邮箱脱敏
    return deepMap(params, (value) => {
      if (this.isPhone(value)) return maskPhone(value);
      if (this.isIDCard(value)) return maskIDCard(value);
      return value;
    });
  }
}
```

---

### 4. MVP 范围与优先级

#### 4.1 Must Have（核心功能）

| 优先级 | 功能 | 说明 |
|--------|------|------|
| P0 | Main Agent 框架 | 任务接收、分解、路由 |
| P0 | Content Agent | 文案生成核心逻辑 |
| P0 | Analytics Agent | 数据查询与 ROI 计算 |
| P0 | 审批服务 | 预算审批流程 |
| P0 | IPC 通信 | 主进程与渲染进程通信 |
| P1 | Prompt 注入检测 | 基础模式匹配 |
| P1 | 数据脱敏 | 手机号/身份证脱敏 |

#### 4.2 Can Have（简化实现）

| 功能 | 简化方案 |
|------|----------|
| 文案生成 | 基于模板的填充，非 LLM 生成 |
| 数据查询 | Mock 数据，非真实 API |
| 审批流程 | 内存存储，非持久化 |
| UI 界面 | 基础表单 + 弹窗 |

#### 4.3 Won't Have（后续迭代）

- Audience Agent / Campaign Agent / Lead Agent
- 真实广告平台 API 对接
- 多账户管理
- 代码签名与自动更新

---

## 影响范围

### 受影响模块

| 模块 | 变更类型 |
|------|----------|
| `src/main/agent/` | 新增 Main Agent、Sub Agent 基类 |
| `src/main/tools/` | 新增 Tool Registry、审批服务 |
| `src/main/ipc/` | 新增 IPC 处理器 |
| `src/renderer/views/` | 新增任务执行界面 |
| `src/renderer/components/` | 新增审批弹窗组件 |

### 受保护路径变更

无（不涉及配置文件、数据库脚本）

### 向后兼容性

MVP 版本，无需考虑向后兼容

---

## 风险评估

| 风险 | 等级 | 缓解方案 |
|------|------|----------|
| LangChain 学习曲线 | 中 | 参考官方文档和示例 |
| IPC 通信复杂 | 中 | 简化为同步调用 |
| Prompt 注入误判 | 低 | 初始版本使用简单规则 |
| 上下文管理复杂 | 中 | 初始版本不实现摘要压缩 |

---

## 事务与数据

### 事务边界

- 审批记录创建：内存存储，无需事务
- 任务执行日志：本地文件追加，无需事务

### 数据迁移

无（MVP 版本不涉及数据库）

### 回滚方案

- 任务执行失败：返回错误信息，不修改任何状态
- 审批拒绝：终止任务，记录日志

---

## 测试策略

### 单元测试

- Main Agent 任务分解逻辑
- Content Agent 文案生成逻辑
- Analytics Agent ROI 计算逻辑
- ApprovalService 阈值判断逻辑
- PromptInjectionDetector 模式匹配

### 集成测试

- IPC 通信流程
- 审批请求 → 用户确认 → 继续执行

### 端到端测试

- 完整任务执行流程：用户输入 → Main Agent → Sub Agent → 结果返回

### 验证命令

```bash
# 单元测试
npm run test:unit

# 集成测试
npm run test:integration

# E2E 测试
npm run test:e2e
```

---

## 下一步

执行 `/harness-apply marketing-ai-agent-20260519-01` 开始实现
