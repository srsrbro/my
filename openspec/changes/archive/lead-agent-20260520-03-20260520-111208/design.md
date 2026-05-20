---
name: lead-agent-20260520-03
status: designed
---

# 技术方案：Lead Agent 线索跟进与培育

## 方案概述

Lead Agent 是营销闭环中的**转化层**，负责将活动带来的潜在客户转化为实际成交客户。

**设计原则：**
1. 继承 SubAgent 基类，保持架构一致性
2. 内存存储线索数据，与 Campaign/Audience Agent 联动
3. 线索评分机制量化转化可能性
4. 跟进记录追踪销售过程

---

## 详细设计

### 1. 数据模型

#### 1.1 Lead 接口

```typescript
interface Lead {
  id: string;
  name: string;
  contact: ContactInfo;
  sourceCampaignId?: string;      // 来源活动 ID
  audienceSegmentId?: string;     // 关联受众包
  score: number;                  // 线索评分 (0-100)
  status: LeadStatus;
  nextFollowUpAt?: Date;          // 下次跟进时间
  createdAt: Date;
  updatedAt: Date;
}

interface ContactInfo {
  phone?: string;
  email?: string;
  wechat?: string;
  company?: string;
  position?: string;
}

type LeadStatus = 'new' | 'contacted' | 'qualified' | 'converted' | 'lost';
```

#### 1.2 跟进记录

```typescript
interface FollowUpRecord {
  id: string;
  leadId: string;
  note: string;
  followUpType: 'call' | 'message' | 'meeting' | 'email';
  createdAt: Date;
  nextFollowUpAt?: Date;
}
```

#### 1.3 线索评分规则

```typescript
interface ScoreRule {
  name: string;
  score: number;
  condition: (lead: Lead) => boolean;
}

// 示例规则
const SCORE_RULES: ScoreRule[] = [
  { name: '完善联系方式', score: 10, condition: (l) => l.contact.phone && l.contact.email },
  { name: '来自高价值活动', score: 20, condition: (l) => l.sourceCampaignId },
  { name: '高意向受众', score: 15, condition: (l) => l.audienceSegmentId },
  { name: '已联系状态', score: 10, condition: (l) => l.status === 'contacted' },
  { name: '已 qualificated', score: 25, condition: (l) => l.status === 'qualified' },
];
```

#### 1.4 Mock 线索数据

```typescript
const MOCK_LEADS: Lead[] = [
  {
    id: 'lead_001',
    name: '张先生',
    contact: { phone: '138****5678', wechat: 'zhang_xxx' },
    sourceCampaignId: 'camp_001',
    score: 65,
    status: 'contacted',
    createdAt: new Date('2026-05-10'),
    updatedAt: new Date('2026-05-15'),
  },
  // ...更多 Mock 数据
];
```

---

## 2. LeadAgent 类设计

```typescript
class LeadAgent extends SubAgent {
  readonly agentType: AgentType = AgentType.LEAD;

  private leads: Map<string, Lead>;
  private followUps: Map<string, FollowUpRecord[]>;

  // 线索 CRUD
  async createLead(lead: Omit<Lead, 'id' | 'createdAt' | 'updatedAt'>): Promise<Lead>;
  async updateLead(id: string, updates: Partial<Lead>): Promise<Lead>;
  async getLead(id: string): Promise<Lead>;
  async listLeads(): Promise<Lead[]>;
  async deleteLead(id: string): Promise<boolean>;

  // 线索评分
  async calculateScore(lead: Lead): Promise<number>;
  async updateScore(id: string, score: number): Promise<Lead>;

  // 跟进记录
  async addFollowUp(id: string, note: string, type?: FollowUpType): Promise<FollowUpRecord>;
  async getFollowUps(id: string): Promise<FollowUpRecord[]>;

  // 状态流转
  async contactLead(id: string): Promise<Lead>;        // new → contacted
  async qualifyLead(id: string): Promise<Lead>;        // contacted → qualified
  async convertLead(id: string): Promise<Lead>;        // qualified → converted
  async loseLead(id: string, reason: string): Promise<Lead>; // any → lost
}
```

---

## 3. 状态机设计

```
┌─────────┐   contact   ┌───────────┐   qualify   ┌───────────┐
│   new   │ ──────────► │ contacted │ ──────────► │ qualified │
└─────────┘             └───────────┘             └───────────┘
    │                                               │
    │ lose                                          │ convert
    ▼                                               ▼
┌─────────┐                                    ┌───────────┐
│  lost   │                                    │ converted │
└─────────┘                                    └───────────┘
```

**状态变更规则：**
- `new → contacted`: 首次联系后
- `contacted → qualified`: 确认需求匹配
- `qualified → converted`: 成交
- `any → lost`: 流失（需记录原因）

---

## 4. 线索评分逻辑

```typescript
async calculateScore(lead: Lead): Promise<number> {
  let score = 0;

  for (const rule of SCORE_RULES) {
    if (rule.condition(lead)) {
      score += rule.score;
    }
  }

  // 分数上限 100
  return Math.min(score, 100);
}
```

---

## 5. 与 Campaign/Audience Agent 联动

```typescript
async createLead(lead: Omit<Lead, 'id' | 'createdAt' | 'updatedAt'>): Promise<Lead> {
  // 验证来源活动存在
  if (lead.sourceCampaignId) {
    const campaignAgent = this.context.getAgent('campaign');
    const campaign = await campaignAgent.getCampaign(lead.sourceCampaignId);
    if (!campaign) {
      throw new Error(`Campaign not found: ${lead.sourceCampaignId}`);
    }
  }

  // 验证受众包存在
  if (lead.audienceSegmentId) {
    const audienceAgent = this.context.getAgent('audience');
    const segment = await audienceAgent.getSegment(lead.audienceSegmentId);
    if (!segment) {
      throw new Error(`Audience segment not found: ${lead.audienceSegmentId}`);
    }
  }

  // 计算初始评分
  const newLead: Lead = {
    ...lead,
    id: uuidv4(),
    score: await this.calculateScore(lead as Lead),
    createdAt: new Date(),
    updatedAt: new Date(),
    status: lead.status || 'new',
  };

  this.leads.set(newLead.id, newLead);
  return newLead;
}
```

---

## 影响范围

### 受影响模块

| 模块 | 变更类型 | 说明 |
|------|----------|------|
| `src/main/agent/lead/` | 新增 | LeadAgent 核心实现 |
| `src/main/main.ts` | 更新 | 注册 LeadAgent |
| `src/main/agent/index.ts` | 更新 | 导出 LeadAgent |
| `src/__tests__/unit/lead/` | 新增 | 单元测试 |

### 新增依赖

无新增外部依赖，复用现有：
- `uuid` - ID 生成
- `vitest` - 单元测试

---

## 风险评估

| 风险 | 等级 | 缓解方案 |
|------|------|----------|
| Mock 数据与真实 CRM 差异大 | 低 | 明确是演示，V2.0 对接真实 API |
| 线索评分规则主观性强 | 中 | 使用可配置的评分规则 |
| 与 Campaign/Audience 耦合 | 低 | 通过 AgentContext 松耦合调用 |

---

## 事务与数据

### 事务边界
- 线索 CRUD 操作在内存中执行，无需事务
- 跟进记录与线索关联更新需原子性

### 数据迁移
- 无数据库变更，纯内存存储
- 未来持久化时需添加 Lead 表和 FollowUp 表

### 回滚方案
- 内存操作天然支持回滚（不持久化即回滚）

---

## 测试策略

### 单元测试

| 测试场景 | 用例数 |
|----------|--------|
| 线索 CRUD | 6 |
| 状态流转 | 5 |
| 线索评分 | 4 |
| 跟进记录 | 3 |
| **总计** | **≥ 18** |

### 验证命令

```bash
npm run test:unit  # 运行所有单元测试
npm run build      # TypeScript 编译
```

---

## 下一步

执行 `/harness-apply lead-agent-20260520-03` 开始实现。
