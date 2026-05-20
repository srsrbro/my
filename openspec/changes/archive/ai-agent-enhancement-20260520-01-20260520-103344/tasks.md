---
name: ai-agent-enhancement-20260520-01
status: planned
---

# 执行任务：ai-agent-enhancement-20260520-01

## 任务列表

### Milestone 1: CI/CD 配置

- [ ] Task 1.1: 创建 .github/workflows/ci.yml
- [ ] Task 1.2: 配置 electron-builder (package.json)
- [ ] Task 1.3: 创建发布脚本 (scripts/release.ps1)
- [ ] Task 1.4: 添加 ESLint 配置

### Milestone 2: WebSocket 通信

- [ ] Task 2.1: 实现 WebSocket 服务端 (src/main/websocket/WSServer.ts)
- [ ] Task 2.2: 实现 WebSocket 客户端 Hook (src/renderer/hooks/useWebSocket.ts)
- [ ] Task 2.3: 实现心跳机制
- [ ] Task 2.4: 实现断线重连逻辑

### Milestone 3: Audience Agent

- [ ] Task 3.1: 实现 AudienceAgent 基类
- [ ] Task 3.2: 实现受众筛选逻辑
- [ ] Task 3.3: 实现受众包管理 (内存存储)
- [ ] Task 3.4: 实现人数预估功能
- [ ] Task 3.5: 编写 AudienceAgent 单元测试

### Milestone 4: Prompt 模板库

- [ ] Task 4.1: 定义 PromptTemplate 类型
- [ ] Task 4.2: 实现 PromptLibrary 类
- [ ] Task 4.3: 创建示例模板 (Content, Audience, Campaign)
- [ ] Task 4.4: 实现 Few-shot 示例管理
- [ ] Task 4.5: 编写 PromptLibrary 单元测试

### Milestone 5: 集成与测试

- [ ] Task 5.1: 集成 WebSocket 到 MainAgent
- [ ] Task 5.2: 更新前端界面显示实时状态
- [ ] Task 5.3: 编写集成测试
- [ ] Task 5.4: 更新 README.md

---

## 验收检查点

### 代码规范
- [ ] 所有文件包含 Harness Suite 标识
- [ ] TypeScript 严格模式编译通过
- [ ] ESLint 检查通过

### 测试覆盖
- [ ] 新增单元测试 ≥ 20 个
- [ ] 核心逻辑覆盖率 ≥ 80%
- [ ] WebSocket 集成测试通过

### 功能验证
- [ ] CI/CD 流水线执行成功
- [ ] WebSocket 连接与重连正常
- [ ] Audience Agent 筛选功能正常
- [ ] Prompt 模板渲染正常

---

## 下一步

执行 `/harness-apply ai-agent-enhancement-20260520-01` 开始实现
