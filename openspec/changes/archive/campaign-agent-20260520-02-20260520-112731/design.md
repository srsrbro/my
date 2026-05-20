---
name: campaign-agent-20260520-02
status: designed
---

# 技术方案：Campaign Agent 活动投放与执行

## 方案概述

Campaign Agent 是营销闭环中的**执行层**，负责将受众圈选和内容生成的结果转化为实际的活动投放。

**设计原则：**
1. 继承 SubAgent 基类，保持架构一致性
2. 内存存储活动数据，与 Analytics Agent Mock 数据联动
3. 支持预算控制和状态管理
4. 与 Audience Agent 联动（使用受众包）

---

## 详细设计

### 1. 数据模型

#### 1.1 Campaign 接口

```typescript
interface Campaign {
  id: string;
  name: string;
  description?: string;
  audienceSegmentId?: string;  // 关联 Audience Agent 的受众包
  budget: Budget;
  bidding: BiddingStrategy;
  status: CampaignStatus;
  startDate?: Date;
  endDate?: Date;
  createdAt: Date;
  updatedAt: Date;
}

type CampaignStatus = 'draft' | 'active' | 'paused' | 'ended' | 'rejected';

interface Budget {
  total: number;        // 总预算
  daily: number;        // 日预算
  spent: number;        // 已花费
  currency: string;     // 币种 (CNY/USD)
}

interface BiddingStrategy {
  type: 'CPC' | 'CPM' | 'oCPM';
  bid: number;          // 出价
  targetRoi?: number;   // 目标 ROI (oCPM 用)
}
```

#### 1.2 Mock 活动数据

```typescript
const MOCK_CAMPAIGNS: Campaign[] = [
  {
    id: 'camp_001',
    name: '春季美妆大促',
    budget: { total: 50000, daily: 5000, spent: 12000, currency: 'CNY' },
    bidding: { type: 'oCPM', bid: 100, targetRoi: 2.5 },
    status: 'active',
    createdAt: new Date('2026-05-01'),
    updatedAt: new Date('2026-05-15'),
  },
  // ...更多 Mock 数据
];
```

---

### 2. CampaignAgent 类设计

```typescript
class CampaignAgent extends SubAgent {
  private campaigns: Map<string, Campaign>;

  // 活动 CRUD
  async createCampaign(campaign: Campaign): Promise<Campaign>;
  async updateCampaign(id: string, updates: Partial<Campaign>): Promise<Campaign>;
  async getCampaign(id: string): Promise<Campaign>;
  async listCampaigns(): Promise<Campaign[]>;
  async deleteCampaign(id: string): Promise<boolean>;

  // 状态管理
  async pauseCampaign(id: string): Promise<void>;
  async resumeCampaign(id: string): Promise<void>;
  async endCampaign(id: string): Promise<void>;

  // 预算管理
  async updateBudget(id: string, budget: Partial<Budget>): Promise<Campaign>;
  async getBudgetUtilization(id: string): Promise<number>;

  // 投放执行 (Mock)
  async launchCampaign(id: string): Promise<void>;
  async getPerformance(id: string): Promise<CampaignPerformance>;
}
```

---

### 3. 状态机设计

```
┌─────────┐    launch    ┌─────────┐    pause    ┌─────────┐
│  draft  │ ───────────► │ active  │ ───────────► │ paused  │
└─────────┘              └─────────┘             └─────────┘
    │                        │                       │
    │ end                    │ end                   │ end
    ▼                        ▼                       ▼
┌─────────┐              ┌─────────┐             ┌─────────┐
│ rejected│              │  ended  │             │  ended  │
└─────────┘              └─────────┘             └─────────┘
```

**状态变更规则：**
- `draft → active`: 调用 `launchCampaign()`，需预算 > 0
- `active → paused`: 调用 `pauseCampaign()`
- `paused → active`: 调用 `resumeCampaign()`
- `any → ended`: 调用 `endCampaign()`，终态
- `draft → rejected`: 审批拒绝

---

### 4. 预算控制逻辑

```typescript
async updateBudget(id: string, budget: Partial<Budget>): Promise<Campaign> {
  const campaign = this.campaigns.get(id);
  if (!campaign) {
    throw new Error(`Campaign not found: ${id}`);
  }

  // 预算变更需审批（如果超过阈值）
  const budgetChange = Math.abs((budget.total ?? campaign.budget.total) - campaign.budget.total);
  if (budgetChange >= 1000) {  // ¥1000 审批阈值
    const approved = await this.requestApproval({
      type: 'BUDGET_CHANGE',
      campaignId: id,
      change: budgetChange,
    });
    if (!approved) {
      throw new Error('Budget change rejected');
    }
  }

  // 更新预算
  campaign.budget = { ...campaign.budget, ...budget };
  campaign.updatedAt = new Date();
  return campaign;
}
```

---

### 5. 与 Audience Agent 联动

```typescript
async createCampaign(campaign: Campaign): Promise<Campaign> {
  // 验证受众包存在
  if (campaign.audienceSegmentId) {
    const audienceAgent = this.context.getAgent('audience');
    const segment = await audienceAgent.getSegment(campaign.audienceSegmentId);
    if (!segment) {
      throw new Error(`Audience segment not found: ${campaign.audienceSegmentId}`);
    }
    // 使用受众包的人数预估
    campaign.estimatedReach = segment.estimatedSize;
  }

  campaign.id = uuidv4();
  campaign.createdAt = new Date();
  campaign.updatedAt = new Date();
  campaign.status = 'draft';

  this.campaigns.set(campaign.id, campaign);
  return campaign;
}
```

---

## 影响范围

### 受影响模块

| 模块 | 变更类型 | 说明 |
|------|----------|------|
| `src/main/agent/campaign/` | 新增 | CampaignAgent 核心实现 |
| `src/main/agent/SubAgentRegistry.ts` | 更新 | 注册 CampaignAgent |
| `src/__tests__/unit/campaign/` | 新增 | 单元测试 |

### 新增依赖

无新增外部依赖，复用现有：
- `uuid` - ID 生成
- `vitest` - 单元测试

---

## 风险评估

| 风险 | 等级 | 缓解方案 |
|------|------|----------|
| Mock 数据与真实 API 差异大 | 低 | 明确是演示，V2.0 对接真实 API |
| 预算审批逻辑复杂 | 中 | 复用 ApprovalService 现有接口 |
| 与 Audience Agent 耦合 | 低 | 通过 AgentContext 松耦合调用 |

---

## 事务与数据

### 事务边界
- 活动 CRUD 操作在内存中执行，无需事务
- 预算变更审批需原子性（ApprovalService 已处理）

### 数据迁移
- 无数据库变更，纯内存存储
- 未来持久化时需添加 Campaign 表

### 回滚方案
- 内存操作天然支持回滚（不持久化即回滚）

---

## 测试策略

### 单元测试

| 测试场景 | 用例数 |
|----------|--------|
| 活动 CRUD | 6 |
| 状态变更 | 5 |
| 预算控制 | 4 |
| 受众包联动 | 2 |
| **总计** | **≥ 17** |

### 验证命令

```bash
npm run test:unit  # 运行所有单元测试
npm run build      # TypeScript 编译
```

---

## 下一步

执行 `/harness-apply campaign-agent-20260520-02` 开始实现。
