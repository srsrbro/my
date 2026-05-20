---
name: campaign-agent-20260520-02
status: planned
---

# 执行任务：campaign-agent-20260520-02

## 任务列表

### Milestone 1: 类型定义

- [ ] Task 1.1: 定义 Campaign 接口 (types.ts)
- [ ] Task 1.2: 定义 Budget 和 BiddingStrategy 接口
- [ ] Task 1.3: 定义 CampaignStatus 状态类型
- [ ] Task 1.4: 创建 Mock 活动数据

### Milestone 2: CampaignAgent 核心实现

- [ ] Task 2.1: 创建 CampaignAgent 类继承 SubAgent
- [ ] Task 2.2: 实现活动 CRUD 接口
- [ ] Task 2.3: 实现状态管理 (pause/resume/end)
- [ ] Task 2.4: 实现预算控制逻辑

### Milestone 3: 集成与联动

- [ ] Task 3.1: 注册 CampaignAgent 到 SubAgentRegistry
- [ ] Task 3.2: 实现与 Audience Agent 联动
- [ ] Task 3.3: 导出 index.ts

### Milestone 4: 单元测试

- [ ] Task 4.1: 编写 CRUD 测试
- [ ] Task 4.2: 编写状态变更测试
- [ ] Task 4.3: 编写预算控制测试
- [ ] Task 4.4: 编写联动测试

---

## 验收检查点

### 代码规范
- [ ] 所有文件包含 Harness Suite 标识
- [ ] TypeScript 严格模式编译通过
- [ ] ESLint 检查通过

### 测试覆盖
- [ ] 新增单元测试 ≥ 10 个
- [ ] 核心逻辑覆盖率 ≥ 80%
- [ ] 既有 82 个测试保持通过

### 功能验证
- [ ] 活动 CRUD 功能正常
- [ ] 状态机流转正确
- [ ] 预算控制生效
- [ ] Audience Agent 联动正常

---

## 下一步

执行 `/harness-apply campaign-agent-20260520-02` 开始实现
