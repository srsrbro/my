---
name: lead-agent-20260520-03
status: planned
---

# 执行任务：lead-agent-20260520-03

## 任务列表

### Milestone 1: 类型定义

- [ ] Task 1.1: 定义 Lead 接口和 ContactInfo (types.ts)
- [ ] Task 1.2: 定义 LeadStatus 状态类型
- [ ] Task 1.3: 定义 FollowUpRecord 跟进记录
- [ ] Task 1.4: 定义评分规则 ScoreRule
- [ ] Task 1.5: 创建 Mock 线索数据

### Milestone 2: LeadAgent 核心实现

- [ ] Task 2.1: 创建 LeadAgent 类继承 SubAgent
- [ ] Task 2.2: 实现线索 CRUD 接口
- [ ] Task 2.3: 实现状态流转 (contact/qualify/convert/lose)
- [ ] Task 2.4: 实现线索评分逻辑
- [ ] Task 2.5: 实现跟进记录管理

### Milestone 3: 集成与联动

- [ ] Task 3.1: 注册 LeadAgent 到 MainAgent
- [ ] Task 3.2: 实现与 Campaign Agent 联动
- [ ] Task 3.3: 实现与 Audience Agent 联动
- [ ] Task 3.4: 导出 index.ts

### Milestone 4: 单元测试

- [ ] Task 4.1: 编写 CRUD 测试
- [ ] Task 4.2: 编写状态流转测试
- [ ] Task 4.3: 编写线索评分测试
- [ ] Task 4.4: 编写跟进记录测试

---

## 验收检查点

### 代码规范
- [ ] 所有文件包含 Harness Suite 标识
- [ ] TypeScript 严格模式编译通过
- [ ] ESLint 检查通过

### 测试覆盖
- [ ] 新增单元测试 ≥ 15 个
- [ ] 既有 112 个测试保持通过
- [ ] 编译无错误

### 功能验证
- [ ] 线索 CRUD 功能正常
- [ ] 状态机流转正确
- [ ] 线索评分生效
- [ ] 跟进记录管理正常
- [ ] Agent 联动正常

---

## 下一步

执行 `/harness-apply lead-agent-20260520-03` 开始实现
