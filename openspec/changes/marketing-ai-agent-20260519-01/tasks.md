---
name: marketing-ai-agent-20260519-01
status: planned
---

# 执行任务：marketing-ai-agent-20260519-01

## 任务列表

### Milestone 1: 项目骨架与核心类型定义

- [ ] Task 1.1: 创建 src 目录结构 (main/, renderer/, shared/)
- [ ] Task 1.2: 定义核心 TypeScript 类型 (Agent, Task, Result 等)
- [ ] Task 1.3: 配置 package.json 和 TypeScript 编译选项
- [ ] Task 1.4: 创建基础日志工具类

### Milestone 2: Main Agent 实现

- [ ] Task 2.1: 实现 MainAgent 类框架
- [ ] Task 2.2: 实现意图解析器 (IntentParser)
- [ ] Task 2.3: 实现任务分解器 (TaskDecomposer)
- [ ] Task 2.4: 实现子代理注册与路由机制

### Milestone 3: Sub-Agent 实现

- [ ] Task 3.1: 实现 SubAgent 基类 (上下文窗口管理)
- [ ] Task 3.2: 实现 ContentAgent (文案生成)
- [ ] Task 3.3: 实现 AnalyticsAgent (数据查询与 ROI 计算)
- [ ] Task 3.4: 实现 ToolRegistry (工具注册与调用)

### Milestone 4: 审批服务实现

- [ ] Task 4.1: 实现 ApprovalService (阈值判断)
- [ ] Task 4.2: 实现审批状态机 (Pending → Approved/Rejected)
- [ ] Task 4.3: 实现 IPC 审批通信处理器

### Milestone 5: 安全沙箱实现

- [ ] Task 5.1: 实现 PromptInjectionDetector
- [ ] Task 5.2: 实现数据脱敏工具 (手机号/身份证/邮箱)
- [ ] Task 5.3: 实现 ToolRegistry 参数/响应脱敏

### Milestone 6: IPC 通信与前端界面

- [ ] Task 6.1: 配置 Electron 主进程入口
- [ ] Task 6.2: 实现 IPC 处理器 (agent:invoke, approval:respond)
- [ ] Task 6.3: 创建 React 基础界面 (任务输入框、结果显示区)
- [ ] Task 6.4: 实现审批弹窗组件

### Milestone 7: 测试与验证

- [ ] Task 7.1: 编写 MainAgent 单元测试
- [ ] Task 7.2: 编写 ContentAgent 单元测试
- [ ] Task 7.3: 编写 AnalyticsAgent 单元测试
- [ ] Task 7.4: 编写 ApprovalService 单元测试
- [ ] Task 7.5: 编写 PromptInjectionDetector 单元测试
- [ ] Task 7.6: 编写 IPC 通信集成测试
- [ ] Task 7.7: 编写端到端测试 (Playwright)

---

## 验收检查点

### 代码规范
- [ ] 所有文件包含 Harness Suite 标识
- [ ] TypeScript 严格模式编译通过
- [ ] ESLint 检查通过

### 测试覆盖
- [ ] 单元测试通过率 100%
- [ ] 核心逻辑覆盖率 ≥ 80%
- [ ] 集成测试通过
- [ ] 至少 1 个 E2E 测试通过

### 功能验证
- [ ] Main Agent 能够正确分解任务
- [ ] Content Agent 能够生成文案
- [ ] Analytics Agent 能够计算 ROI
- [ ] 审批流程正常工作 (≥ ¥1000 触发审批)
- [ ] Prompt 注入检测能够识别攻击模式

---

## 下一步

执行 `/harness-apply marketing-ai-agent-20260519-01` 开始实现
