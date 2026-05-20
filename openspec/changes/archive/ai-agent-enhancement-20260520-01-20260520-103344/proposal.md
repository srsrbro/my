---
name: ai-agent-enhancement-20260520-01
created: 2026-05-20
status: draft
---

# 需求提案：AI Agent 增强与工程化完善

## 背景

**目标职位：** AI 应用开发工程师 - BoostClaw (16-25K, 杭州)

**岗位核心要求：**
将 AI Agent 从演示级能力，转变为在真实营销增长任务中真正可靠、可量化提升效率的实用工具。

**当前项目状态：**
- MVP 版本已完成（Main Agent + Content Agent + Analytics Agent）
- 基础审批流程和安全沙箱已实现
- 单元测试覆盖 35 个用例

**差距分析：**

| JD 要求 | 当前状态 | 差距 |
|---------|----------|------|
| Electron 跨平台构建 | 基础框架 | 缺少代码签名、自动更新 |
| CI/CD 流水线建设 | 无 | 需要完整配置 |
| WebSocket 协议 | 未实现 | 需要添加实时通信 |
| 子进程管理 | 未实现 | 需要 Agent 隔离运行 |
| 进程监控与异常恢复 | 无 | 需要健康检查和重启 |
| 完整 5 个营销 Agent | 2/5 完成 | 缺少 Audience/Campaign/Lead |
| 提示词设计 | 基础模板 | 需要系统化 Prompt 工程 |
| 模型评估 | 无 | 需要评估闭环 |

---

## 目标

### 核心目标

1. **工程化完善（匹配 JD 职责 1-2）**
   - 配置 GitHub Actions CI/CD 流水线
   - 实现 Electron 代码签名（模拟配置）
   - 配置自动更新机制（electron-updater）
   - 跨平台打包配置（Windows/macOS）

2. **Agent 能力增强（匹配 JD 职责 4-5）**
   - 添加 Audience Agent（受众分析与圈选）
   - 添加 Campaign Agent（活动投放与执行）
   - 完善 Prompt 工程（模板库 + Few-shot 示例）
   - 实现 Agent 行为评估闭环

3. **安全能力增强（匹配 JD 职责 3）**
   - 完善权限模型（基于角色的访问控制）
   - 添加用户认证（JWT）
   - 增强数据脱敏（支持更多数据类型）
   - 强化 Prompt 注入检测（机器学习分类器）

4. **通信与进程管理（匹配任职要求 2-3）**
   - 实现 WebSocket 实时通信
   - 添加子进程管理（Agent 隔离运行）
   - 实现进程监控与异常恢复
   - 添加健康检查端点

### MVP 范围（本次迭代）

**优先级 P0（必须实现）：**
- [ ] GitHub Actions CI/CD 配置
- [ ] WebSocket 实时通信
- [ ] Audience Agent 基础实现
- [ ] Prompt 模板库系统化

**优先级 P1（建议实现）：**
- [ ] Electron 自动更新配置
- [ ] 子进程管理框架
- [ ] Agent 健康检查

**优先级 P2（可选）：**
- [ ] 代码签名配置（模拟）
- [ ] 用户认证（JWT）
- [ ] Prompt 注入 ML 分类器

---

## 非目标

### 本次不包含

1. **真实广告平台 API 对接** - 继续使用 Mock，真实对接在 V1.0 版本
2. **完整 Lead Agent** - 在后续迭代实现
3. **高级数据分析** - 归因分析、LTV 等在 V2.0 版本
4. **多账户管理** - 单用户场景优先

---

## 利益相关方

| 角色 | 关注点 |
|------|--------|
| 面试官（刘灿 - 小数汇智 HR） | 技术能力与 JD 匹配度、项目完整性 |
| BoostClaw 技术团队 | 架构设计、代码质量、工程化能力 |
| 招聘团队 | 候选人是否具备岗位所需全部技能 |

---

## 验收标准

### 工程化验收

- [ ] **CI/CD 流水线**
  - [ ] GitHub Actions 配置完成
  - [ ] 自动构建（Windows/macOS/Linux）
  - [ ] 自动测试（单元测试 + 集成测试）
  - [ ] 自动发布（GitHub Release）

- [ ] **Electron 配置**
  - [ ] electron-builder 配置完成
  - [ ] 代码签名配置（模拟/测试证书）
  - [ ] electron-updater 自动更新配置
  - [ ] 跨平台打包验证

### Agent 能力验收

- [ ] **Audience Agent**
  - [ ] 多维度筛选（年龄、性别、地域、兴趣）
  - [ ] 受众包保存与管理
  - [ ] 人数预估功能
  - [ ] 单元测试覆盖

- [ ] **Prompt 工程**
  - [ ] Prompt 模板库（按营销场景分类）
  - [ ] Few-shot 示例库
  - [ ] 提示词评估指标

### 通信与进程管理验收

- [ ] **WebSocket 通信**
  - [ ] 服务端 WebSocket 配置
  - [ ] 客户端 WebSocket 连接
  - [ ] 心跳机制
  - [ ] 断线重连

- [ ] **子进程管理**
  - [ ] Agent 隔离运行
  - [ ] 进程监控
  - [ ] 异常重启
  - [ ] 健康检查端点

### 代码质量验收

- [ ] 所有文件包含 Harness Suite 标识
- [ ] TypeScript 严格模式编译通过
- [ ] 单元测试覆盖率 ≥ 80%
- [ ] ESLint 检查通过
- [ ] README.md 完善（项目说明、安装、使用）

---

## 技术栈映射（匹配 JD）

| JD 要求 | 项目对应技术 | 展示点 |
|---------|--------------|--------|
| TypeScript 3 年+ | 全栈 TypeScript | 类型系统、泛型、接口 |
| Node.js | Electron Main Process | 事件循环、模块系统 |
| Electron 1 年+ | 跨平台桌面应用 | 进程模型、IPC、沙箱 |
| React 18+ | Zustand 状态管理 | 组件状态、性能优化 |
| WebSocket | Agent 实时通信 | 心跳、重连、消息队列 |
| 子进程管理 | Agent 隔离运行 | spawn、fork、监控 |
| CI/CD | GitHub Actions | 自动构建、测试、发布 |
| 代码签名 | electron-builder | 证书配置、签名流程 |
| LLM/Agent | Sub-agent 架构 | 任务分解、上下文管理 |
| Prompt 工程 | 模板库 + Few-shot | 提示词设计、评估 |

---

## 面试展示策略

### 项目介绍（2 分钟）

> "这个 BoostClaw AI Agent 系统是我完全按照目标职位要求构建的。
>
> **技术栈方面**，我使用了 TypeScript 全栈开发，Electron 作为桌面框架，React 18 + Zustand 做前端，WebSocket 实现实时通信。
>
> **Agent 架构方面**，我参考了 LangChain Deep Agents 的 Sub-agent 设计，实现了 Main Agent 负责任务分解，5 个专业子代理负责具体营销场景。
>
> **工程化方面**，我配置了 GitHub Actions CI/CD，electron-builder 跨平台打包，还有完整的单元测试和 ESLint 检查。
>
> **安全方面**，我实现了三层防护：工具级沙箱、Prompt 注入检测、人机协作审批。"

### 核心技术展示（3 分钟）

1. **Sub-agent 架构** - 任务分解、上下文隔离、并行执行
2. **Prompt 工程** - 模板库、Few-shot 示例、评估闭环
3. **WebSocket 通信** - 心跳、重连、消息队列
4. **CI/CD 流程** - 自动构建、测试、发布

### 工程能力展示（2 分钟）

- Harness Suite 工作流（OpenSpec 驱动开发）
- 代码规范（ESLint、Prettier、Harness 标识）
- 测试覆盖（35+ 单元测试用例）
- 文档完整（README、API 文档、架构文档）

---

## 备注

- 参考文档：`BOOSTCLAW-INTERVIEW-PROJECT.md`
- 职位链接：BOSS 直聘 - BoostClaw AI 应用开发工程师
- 面试准备重点：技术匹配度 > 功能完整性
