---
name: lead-agent-20260520-03
created: 2026-05-20
status: draft
---

# 需求提案：Lead Agent 线索跟进与培育

## 背景

**项目目标：** 构建完整的营销增长 AI Agent 系统，匹配 AI 应用开发工程师职位要求。

**当前状态：**
- ✅ Content Agent - 文案生成
- ✅ Analytics Agent - 数据分析
- ✅ Audience Agent - 受众圈选
- ✅ Campaign Agent - 活动投放
- ❌ Lead Agent - 线索跟进（缺失）

**业务场景：**
完成"受众分析 → 文案生成 → 活动投放 → 数据分析 → 线索跟进"的完整营销闭环。Lead Agent 负责管理营销线索、跟进记录、线索培育和转化追踪。

---

## 目标

### 核心功能

1. **LeadAgent 基类实现**
   - 继承 SubAgent 基类
   - 实现线索 CRUD 接口
   - 实现线索评分逻辑

2. **线索管理功能**
   - 创建/更新/删除线索
   - 线索状态流转（新建→跟进中→已转化/已流失）
   - 线索列表查询与筛选

3. **线索评分功能**
   - 基于行为打分（浏览、点击、咨询）
   - 基于属性打分（地域、行业、规模）
   - 评分阈值触发跟进提醒

4. **跟进记录管理**
   - 添加跟进记录
   - 查询跟进历史
   - 下次跟进时间提醒

5. **Mock 数据与联动**
   - 与 Campaign Agent 联动（线索来源活动）
   - 与 Audience Agent 联动（线索受众属性）
   - Mock 线索数据

6. **单元测试**
   - 核心逻辑测试覆盖
   - 新增测试用例 ≥ 15 个

---

## 非目标

### 本次不包含

1. **真实 CRM 对接** - 继续使用 Mock，真实对接在 V2.0
2. **公海池管理** - 线索分配机制在后续迭代
3. **智能培育策略** - 基础跟进提醒即可
4. **多渠道整合** - 单一渠道 Mock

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

- [ ] LeadAgent 继承 SubAgent 基类
- [ ] 实现线索 CRUD 接口
- [ ] 线索状态机流转正确
- [ ] 线索评分逻辑生效
- [ ] 跟进记录管理正常

### 代码质量

- [ ] 所有文件包含 Harness Suite 标识
- [ ] TypeScript 严格模式编译通过
- [ ] ESLint 检查通过
- [ ] 新增单元测试 ≥ 15 个
- [ ] 测试通过率 100%

### 集成验收

- [ ] MainAgent 可调用 LeadAgent
- [ ] 既有 112 个测试保持通过
- [ ] 编译无错误

---

## 技术方案摘要

### 架构设计

```
src/main/agent/lead/
├── types.ts           # 类型定义 (Lead, LeadScore, FollowUp)
├── LeadAgent.ts       # 核心实现
└── index.ts           # 导出

src/__tests__/unit/lead/
└── LeadAgent.test.ts
```

### 核心接口

```typescript
interface Lead {
  id: string;
  name: string;
  contact: { phone?: string; email?: string; wechat?: string };
  source?: string;          // 来源活动 ID
  audienceSegmentId?: string;
  score: number;
  status: LeadStatus;
  nextFollowUpAt?: Date;
  createdAt: Date;
  updatedAt: Date;
}

type LeadStatus = 'new' | 'contacted' | 'qualified' | 'converted' | 'lost';

class LeadAgent extends SubAgent {
  createLead(lead: Omit<Lead, 'id' | 'createdAt' | 'updatedAt'>): Promise<Lead>;
  updateLead(id: string, updates: Partial<Lead>): Promise<Lead>;
  getLead(id: string): Promise<Lead>;
  listLeads(): Promise<Lead[]>;
  deleteLead(id: string): Promise<boolean>;
  
  // 线索评分
  calculateScore(lead: Lead): Promise<number>;
  updateScore(id: string, score: number): Promise<Lead>;
  
  // 跟进记录
  addFollowUp(id: string, note: string): Promise<FollowUpRecord>;
  getFollowUps(id: string): Promise<FollowUpRecord[]>;
}
```

---

## 备注

**前置依赖：**
- campaign-agent-20260520-02（已完成）
- ai-agent-enhancement-20260520-01（已完成）

**后续迭代：**
- 真实 CRM API 对接
- 公海池与线索分配
- 智能培育策略
