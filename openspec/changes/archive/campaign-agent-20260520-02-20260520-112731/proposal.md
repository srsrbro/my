---
name: campaign-agent-20260520-02
created: 2026-05-20
status: draft
---

# 需求提案：Campaign Agent 活动投放与执行

## 背景

**项目目标：** 构建完整的营销增长 AI Agent 系统，匹配 AI 应用开发工程师职位要求。

**当前状态：**
- ✅ Content Agent - 文案生成
- ✅ Analytics Agent - 数据分析
- ✅ Audience Agent - 受众圈选
- ❌ Campaign Agent - 活动投放（缺失）
- ❌ Lead Agent - 线索跟进（后续迭代）

**业务场景：**
完成"受众分析 → 文案生成 → 活动投放 → 数据分析"的营销闭环，Campaign Agent 负责执行层面的活动创建、预算分配、投放执行。

---

## 目标

### 核心功能

1. **CampaignAgent 基类实现**
   - 继承 SubAgent 基类
   - 实现活动创建接口
   - 实现预算分配逻辑

2. **活动管理功能**
   - 创建营销活动
   - 更新活动状态
   - 查询活动列表
   - 删除/暂停活动

3. **预算与出价管理**
   - 设置日预算/总预算
   - 设置出价策略（CPC/CPM/oCPM）
   - 预算使用率监控

4. **Mock 投放执行**
   - 模拟广告创建
   - 模拟投放效果
   - 与 Analytics Agent 数据联动

5. **单元测试**
   - 核心逻辑测试覆盖
   - 新增测试用例 ≥ 10 个

---

## 非目标

### 本次不包含

1. **真实广告平台 API** - 继续使用 Mock，真实对接在 V2.0
2. **多平台投放** - 优先支持单一平台 Mock
3. **智能出价优化** - 基础出价策略即可
4. **A/B 测试功能** - 后续迭代

---

## 利益相关方

| 角色 | 关注点 |
|------|--------|
| 面试官（刘灿 - HR） | 技术能力与 JD 匹配度 |
| BoostClaw 技术团队 | 架构设计、代码质量 |
| 候选人 | 展示完整的营销 Agent 闭环能力 |

---

## 验收标准

### 功能验收

- [ ] CampaignAgent 继承 SubAgent 基类
- [ ] 实现活动 CRUD 接口
- [ ] 实现预算分配逻辑
- [ ] 实现 Mock 投放执行
- [ ] 与 Audience Agent 联动（使用受众包）

### 代码质量

- [ ] 所有文件包含 Harness Suite 标识
- [ ] TypeScript 严格模式编译通过
- [ ] ESLint 检查通过
- [ ] 新增单元测试 ≥ 10 个
- [ ] 测试通过率 100%

### 集成验收

- [ ] MainAgent 可调用 CampaignAgent
- [ ] 82 个既有测试保持通过
- [ ] 编译无错误

---

## 技术方案摘要

### 架构设计

```
src/main/agent/campaign/
├── types.ts           # 类型定义 (Campaign, Budget, BiddingStrategy)
├── CampaignAgent.ts   # 核心实现
└── index.ts           # 导出

src/__tests__/unit/campaign/
└── CampaignAgent.test.ts
```

### 核心接口

```typescript
interface Campaign {
  id: string;
  name: string;
  audienceSegmentId?: string;
  budget: Budget;
  bidding: BiddingStrategy;
  status: 'draft' | 'active' | 'paused' | 'ended';
  createdAt: Date;
}

class CampaignAgent extends SubAgent {
  createCampaign(campaign: Campaign): Promise<Campaign>;
  updateCampaign(id: string, updates: Partial<Campaign>): Promise<Campaign>;
  getCampaign(id: string): Promise<Campaign>;
  listCampaigns(): Promise<Campaign[]>;
  deleteCampaign(id: string): Promise<boolean>;
  pauseCampaign(id: string): Promise<void>;
  resumeCampaign(id: string): Promise<void>;
}
```

---

## 备注

**前置依赖：**
- ai-agent-enhancement-20260520-01（已完成）
  - Audience Agent 提供受众包
  - Prompt Library 提供活动模板

**后续迭代：**
- Lead Agent（线索跟进）
- 真实 API 对接
- 子进程管理
