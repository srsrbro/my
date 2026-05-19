# BoostClaw AI 应用开发工程师 - 面试项目

> **使用 Harness Suite 从零构建营销增长 AI Agent 系统**
> 
> ⚠️ 重要：本文档是操作指南，不是预写的需求文档。所有项目文档（proposal.md, design.md, tasks.md）必须由 Harness Suite 命令从头生成。

---

## 一、职位信息

| 维度 | 详情 |
|------|------|
| **职位** | AI 应用开发工程师 - BoostClaw |
| **薪资** | 16-25K |
| **地点** | 杭州·余杭区·仓前 |
| **经验** | 3-5 年 |
| **学历** | 本科 |
| **专业** | 计算机/软件工程相关专业 |
| **招聘方** | 小数汇智 - 刘灿 |

### 1.1 关于我们

我们正在打造下一代 **AI 驱动的桌面应用**——BoostClaw。它结合本地安全能力与 AI Agent 运行时，为企业与个人用户提供智能、可控、可扩展的生产力工具。你将参与从核心功能、安全增强到 **营销增长 AI 数字员工** 的完整构建，与产品、安全和增长团队深度协作。

### 1.2 岗位的核心

> **将 AI Agent 从演示级能力，转变为在真实营销增长任务中真正可靠、可量化提升效率的实用工具。**
> 
> 你不只写代码，更会通过**提示词、工具策略、评估闭环和系统改进**，直接提升营销任务的完成率、转化效果和用户经济价值。

---

## 二、完整职位描述（JD）

### 2.1 核心职责

#### BoostClaw 核心应用开发

| 序号 | 职责 | 关键能力 |
|------|------|----------|
| 1 | 负责 BoostClaw 应用服务的功能开发、维护与迭代，包括版本发布与线上问题响应 | 全栈开发、问题响应 |
| 2 | 负责跨平台（Windows / macOS）桌面应用构建、代码签名、自动更新及 CI/CD 流水线建设 | Electron、代码签名、CI/CD |
| 3 | 负责应用安全能力增强：权限模型、用户认证、数据脱敏、防 Prompt 注入等 | 安全架构、权限设计 |
| 4 | 营销增长 AI Agent 行为设计与优化 | Agent 设计、行为优化 |
| 5 | 在真实营销增长任务（受众圈选、内容生成、活动执行、线索跟进、数据报表分析）及长周期营销工作流中，设计并迭代 BoostClaw 内置营销 Agent 的行为 | 营销场景、工作流设计 |

### 2.2 任职要求

| 序号 | 要求 | 技术点 |
|------|------|--------|
| 1 | 3 年以上 TypeScript 开发经验，熟悉 Node.js 运行时 | TypeScript、Node.js |
| 2 | 1 年以上 Electron 开发经验，理解进程沙箱、能力模型（ContextBridge、IPC 通信） | Electron、沙箱、IPC |
| 3 | 熟悉 WebSocket 协议、子进程管理、进程监控与异常恢复 | WebSocket、子进程 |
| 4 | 熟悉 React 18+ 及至少一种状态管理库（Zustand、Redux Toolkit） | React、状态管理 |
| 5 | 有完整的桌面应用发布经验：代码签名（macOS/Windows）、自动更新机制、跨平台打包配置 | electron-builder |
| 6 | 能够独立完成从架构设计、开发、测试、发布至全流程 | 全链路能力 |

### 2.3 加分项

| 序号 | 加分项 | 面试展示点 |
|------|--------|------------|
| 1 | 有构建或交付 LLM / Agent 驱动产品的实际落地经验（营销自动化、数字员工、Copilot 等） | Sub-agent 架构、营销场景 |
| 2 | 有模型评估、微调、提示词设计的工作经历 | Prompt 工程、评估闭环 |
| 3 | 擅长从系统和用户结果的角度思考，而不仅关注模型指标；乐于调试真实世界的营销任务失败案例并转化为改进 | 结果导向、问题转化 |

---

## 三、Deep Agents 详细解析

### 3.1 什么是 Deep Agents

Deep Agents 是 LangChain 推出的 **Agent Harness 框架**，核心理念是将复杂任务分解为多个独立子代理（Sub-agents），每个子代理拥有隔离的上下文和执行环境，通过主代理（Main Agent）进行任务分发和结果汇总。

### 3.2 为什么需要 Deep Agents

| 问题 | 传统 Agent | Deep Agents 方案 |
|------|------------|------------------|
| 上下文过载 | 单一 Agent 处理所有任务，上下文窗口快速耗尽 | 任务分解到多个子 Agent，每个独立管理上下文 |
| 信息干扰 | 不同任务的信息混合，导致注意力分散 | 隔离上下文，每个子 Agent 只关注自己的任务 |
| 并行执行 | 串行处理，效率低 | 子 Agents 可并行执行独立任务 |
| 可维护性 | 单一复杂逻辑，难以调试 | 模块化设计，每个子 Agent 独立测试 |
| 人机协作 | 难以在特定节点插入人工审核 | 可在子 Agent 调用关键工具时设置审批点 |

### 3.3 核心能力详解

#### 3.3.1 Sub-agents（子代理）

```
┌─────────────────────────────────────────────────────────┐
│                    Main Agent                           │
│  • 接收用户任务                                         │
│  • 任务分解与规划                                       │
│  • 分发到子代理                                         │
│  • 汇总子代理结果                                       │
│  • 返回最终响应                                         │
└─────────────────────────────────────────────────────────┘
                           │
         ┌─────────────────┼─────────────────┐
         │                 │                 │
         ▼                 ▼                 ▼
┌─────────────────┐ ┌─────────────────┐ ┌─────────────────┐
│ Sub-Agent A     │ │ Sub-Agent B     │ │ Sub-Agent C     │
│ • 独立上下文    │ │ • 独立上下文    │ │ • 独立上下文    │
│ • 专用工具集    │ │ • 专用工具集    │ │ • 专用工具集    │
│ • 任务队列      │ │ • 任务队列      │ │ • 任务队列      │
│ • 消息历史      │ │ • 消息历史      │ │ • 消息历史      │
└─────────────────┘ └─────────────────┘ └─────────────────┘
```

**技术实现要点：**
- 每个子代理有独立的 `AgentExecutor` 实例
- 使用消息队列进行任务分发和结果返回
- 支持子代理嵌套（子代理可以继续分解任务）
- 上下文窗口独立管理，互不干扰

#### 3.3.2 Filesystem（文件系统）

| 功能 | 说明 | BoostClaw 应用 |
|------|------|----------------|
| 本地沙箱 | 隔离的文件访问权限 | 营销数据本地缓存 |
| 远程数据源 | 连接外部 API 和数据服务 | 营销平台 API 集成 |
| 权限控制 | 基于能力的访问控制 | 敏感数据脱敏 |
| 可插拔 | 支持自定义存储后端 | 多数据源适配 |

#### 3.3.3 Context Management（上下文管理）

| 技术 | 说明 | 实现方式 |
|------|------|----------|
| 长对话摘要 | 压缩历史对话，保留关键信息 | 定期调用 LLM 生成摘要 |
| 输出卸载 | 将中间结果存储到外部 | 向量数据库、文件系统 |
| 上下文窗口管理 | 动态调整 token 分配 | 优先级队列、淘汰策略 |
| 向量检索 | 从历史中检索相关信息 | Embedding + 相似度搜索 |

#### 3.3.4 Human-in-the-loop（人机协作）

```
用户任务 → Main Agent → 分解任务 → Sub-Agent → 检测敏感操作
                                                        │
                                                        ▼
                                              ┌─────────────────┐
                                              │  需要审批？     │
                                              └─────────────────┘
                                                    │       │
                                                   是       否
                                                    │       │
                                                    ▼       ▼
                                           ┌───────────┐   执行
                                           │ 暂停执行  │
                                           │ 等待用户  │
                                           │ 审批/编辑 │
                                           └───────────┘
                                                    │
                                                    ▼
                                           用户确认 → 继续执行
```

**审批场景：**
- 涉及资金支出的操作（广告投放预算）
- 敏感数据访问（用户个人信息）
- 不可逆操作（批量删除、大规模推送）
- 高风险工具调用（外部 API 写入）

#### 3.3.5 Skills（技能）

| 类型 | 说明 | 示例 |
|------|------|------|
| 模板技能 | 可复用的行为模板 | 邮件模板、文案模板 |
| 工作流技能 | 多步骤任务编排 | 活动创建流程、线索培育流程 |
| 组合技能 | 多个技能组合使用 | 受众分析 + 内容生成 + 投放 |

#### 3.3.6 Tools（工具）

| 组件 | 说明 | 技术实现 |
|------|------|----------|
| 工具注册 | 注册可用工具到 Agent | 工具描述、参数 Schema |
| 参数验证 | 验证输入参数合法性 | JSON Schema 校验 |
| 结果格式化 | 统一工具返回格式 | 标准化响应结构 |
| 错误处理 | 工具调用失败处理 | 重试、降级、告警 |

### 3.4 Deep Agents 架构特点

1. **隔离性（Isolation）**：每个子代理有独立的上下文窗口，避免信息过载和相互干扰
2. **并行性（Parallelism）**：子代理可以并行执行独立任务，提升整体效率
3. **可组合性（Composability）**：技能和工具可以复用和组合，形成复杂工作流
4. **可观察性（Observability）**：每个子代理的执行过程可追踪、可调试
5. **人机协作（Human-in-the-loop）**：关键决策点支持人工介入和审批

### 3.5 Deep Agents 工作流示例

```
用户：帮我创建一个针对 25-35 岁女性的美妆产品营销活动

Main Agent 思考：
1. 需要分析目标受众特征 → 调用 Audience Agent
2. 需要生成营销文案 → 调用 Content Agent
3. 需要选择投放渠道 → 调用 Campaign Agent
4. 需要设置预算和排期 → 需要用户确认

执行流程：
┌─────────────┐    ┌─────────────┐    ┌─────────────┐
│ Audience    │ →  │ Content     │ →  │ Campaign    │
│ 受众分析    │    │ 文案生成    │    │ 渠道选择    │
└─────────────┘    └─────────────┘    └─────────────┘
                                              │
                                              ▼
                                     ┌─────────────┐
                                     │  用户审批   │
                                     │ 预算/排期   │
                                     └─────────────┘
                                              │
                                              ▼
                                     ┌─────────────┐
                                     │  执行投放   │
                                     └─────────────┘
```

---

## 四、Harness Suite 工作流

### 4.1 完整命令流程

```bash
# 步骤 1: 初始化项目
/harness-setup

# 步骤 2: 创建需求提案（输入你的需求）
/harness-propose 营销增长 AI Agent 系统

# 步骤 3: 方案设计和任务拆解（使用生成的 change-id）
/harness-plan <change-id>

# 步骤 4: 执行实现
/harness-apply <change-id>

# 步骤 5: 并行评审
/harness-review <change-id>

# 步骤 6: 归档变更
/harness-archive <change-id>
```

### 4.2 各阶段输出

| 阶段 | 命令 | 输出文件 | 用途 |
|------|------|----------|------|
| 初始化 | `/harness-setup` | `docs/architecture/`, `docs/standards/` | 项目基础文档 |
| 提案 | `/harness-propose` | `openspec/changes/<id>/proposal.md` | 需求定义 |
| 设计 | `/harness-plan` | `openspec/changes/<id>/design.md` | 技术方案 |
| 拆解 | `/harness-plan` | `openspec/changes/<id>/tasks.md` | 任务清单 |
| 实现 | `/harness-apply` | `src/` 代码文件 | 实际代码 |
| 评审 | `/harness-review` | 评审报告 | 风险识别 |
| 归档 | `/harness-archive` | `openspec/changes/archive/` | 变更记录 |

### 4.3 关键原则

1. **没有 OpenSpec change，不允许直接开始开发** - 所有变更必须有提案
2. **不允许超出 tasks.md 自行扩展需求** - 按任务清单执行
3. **每完成一个里程碑，必须运行相关检查** - 持续验证
4. **实现与评审分离** - 保证代码质量

---

## 五、执行步骤

### 步骤 1: 初始化项目

```bash
/harness-setup
```

**预期行为：**
- 自动探索项目背景（当前为空项目，会生成基础配置）
- 创建 `openspec/changes/` 和 `openspec/specs/` 目录
- 创建 `docs/architecture/`, `docs/product/`, `docs/standards/` 目录
- 生成项目基础文档

**你需要做：**
- 确认探索结果是否符合预期
- 如有需要，调整项目配置

---

### 步骤 2: 创建需求提案

```bash
/harness-propose 营销增长 AI Agent 系统
```

**输入上下文（在交互中提供）：**

```
需求背景：
- 目标职位：BoostClaw AI 应用开发工程师（16-25K，杭州）
- 核心场景：营销增长任务自动化

营销场景列表：
1. 受众圈选 - 根据用户画像和行为数据筛选目标受众
2. 内容生成 - AI 生成营销文案、图片、视频素材
3. 活动执行 - 跨渠道营销活动投放和管理
4. 线索跟进 - 销售线索自动培育和转化
5. 数据报表 - 营销效果分析和 ROI 计算

Deep Agents 借鉴：
- Sub-agents 架构：任务分解为独立子代理
- Human-in-the-loop：关键动作需要用户审批
- Context management：长周期工作流上下文管理
- Skills：可复用的营销模板和工作流
- Tools：营销 API 集成（微信广告、抖音广告、Google Ads）
- Filesystem：本地数据沙箱 + 远程 API 数据源

技术要求（来自 JD）：
- Electron 跨平台桌面应用（Windows/macOS）
- TypeScript + Node.js 全栈开发
- React 18 + Zustand 前端状态管理
- WebSocket 实时通信
- 安全沙箱和权限控制（防 Prompt 注入、数据脱敏）
- 代码签名和自动更新（electron-builder）

岗位核心能力展示：
- 提示词设计与优化
- 工具策略与评估闭环
- 系统改进与问题转化
- 从用户结果角度思考
```

**输出：** `openspec/changes/<change-id>/proposal.md`

---

### 步骤 3: 方案设计与任务拆解

```bash
/harness-plan <change-id>
```

**输入要求（在交互中提供）：**

```
设计要求：
1. 参考 LangChain Deep Agents 的 Sub-agent 架构
2. 每个营销 Agent 有独立上下文窗口
3. 实现人机协作审批流程（预算支出、敏感数据访问）
4. 安全沙箱隔离工具执行（防 Prompt 注入、权限控制）
5. Electron + TypeScript + React 技术栈
6. 符合 JD 要求的技术栈映射

架构约束：
- Controller 只负责参数接收和返回
- 业务逻辑在 Service/Domain 层
- 不允许 Controller 直接调用 Mapper/Repository
- 涉及数据库变更需考虑索引和性能
- 代码必须符合 Harness Suite 标识规范

子代理设计（参考 Deep Agents）：
- Audience Agent：受众分析与圈选
- Content Agent：营销内容生成
- Campaign Agent：活动投放执行
- Analytics Agent：数据报表分析
- Lead Agent：线索跟进与培育

技术架构：
- 主进程：Electron Main Process + Node.js
- 渲染进程：React 18 + Zustand
- 通信：IPC + WebSocket
- Agent 运行时：LangGraph/LangChain
```

**输出：**
- `openspec/changes/<change-id>/design.md` - 技术方案
- `openspec/changes/<change-id>/tasks.md` - 任务清单

---

### 步骤 4: 执行实现

```bash
/harness-apply <change-id>
```

**特点：**
- 按 tasks.md 中的任务清单执行
- 子代理并行执行独立任务
- 自动捕获隐性知识到知识库
- 不允许无边界扩展需求

**你需要做：**
- 监控执行进度
- 处理需要确认的问题
- 确保符合 Harness Suite 代码标识规范

---

### 步骤 5: 并行评审

```bash
/harness-review <change-id>
```

**并行调用：**
- 主评审（OpenSpec 对齐）
- 架构评审（分层/依赖方向）
- SQL 风险评审（全表更新、索引风险）

**你需要做：**
- 查看评审报告
- 根据评审意见修复问题

---

### 步骤 6: 归档变更

```bash
/harness-archive <change-id>
```

**作用：** 将已完成的变更归档到 `openspec/changes/archive/`

---

## 六、面试展示要点

### 6.1 项目介绍话术

> "这个 BoostClaw AI Agent 系统是我用 Harness Suite 构建的营销增长平台。
>
> 我先用 `/harness-propose` 创建需求提案，明确要做受众圈选、内容生成、活动执行、数据分析 4 个子 Agent。
>
> 然后用 `/harness-plan` 做技术方案，参考了 LangChain Deep Agents 的 Sub-agent 架构。
>
> 最后用 `/harness-apply` 启动子代理执行开发，整个过程自动捕获知识到知识库。"

### 6.2 Deep Agents 借鉴

> "Deep Agents 是 LangChain 最新的 Agent Harness，我借鉴了它的 Sub-agent 设计理念。
>
> 每个子 Agent 有独立的上下文窗口，可以并行执行任务，避免信息过载。
>
> 同时实现了 Human-in-the-loop，涉及预算支出的动作需要用户审批。"

### 6.3 技术能力展示

> "我使用 TypeScript 全栈开发，Electron 作为桌面框架，React 18 + Zustand 做状态管理。每个 Sub-agent 都有独立的上下文窗口，通过 WebSocket 与主进程通信。"

### 6.4 安全设计

> "我实现了三层防护：
> 1. 工具级沙箱 - 所有 API 调用在隔离环境执行
> 2. Prompt 注入检测 - 执行前分析输入
> 3. 人机协作审批 - 敏感动作必须用户确认
>
> 核心原则是'trust the LLM, enforce at tool level'，这是 Deep Agents 的安全理念。"

### 6.5 工程方法论

> "我使用 Harness Suite 进行规范驱动开发：
> 1. `/harness-setup` 初始化项目
> 2. `/harness-propose` 创建需求提案
> 3. `/harness-plan` 做方案设计和任务拆解
> 4. `/harness-apply` 启动子代理执行
> 5. `/harness-review` 并行评审
> 6. `/harness-archive` 归档变更
>
> 这个流程确保代码有规范、可追溯、可评审。"

### 6.6 岗位核心能力展示

> "通过这个项目，我展示了岗位要求的 core competency：
> - **提示词工程**：为每个子 Agent 设计专用 prompt template
> - **工具策略**：根据任务类型动态选择工具组合
> - **评估闭环**：每次营销任务执行后收集反馈，优化 Agent 行为
> - **系统改进**：从失败的营销案例中提取模式，转化为改进点
> - **结果导向**：不仅关注模型指标，更关注营销任务完成率和转化效果"

---

## 七、技术栈映射

| JD 要求 | 项目对应 | 面试展示点 |
|---------|----------|------------|
| TypeScript 3 年+ | 全栈 TypeScript | 类型系统设计、泛型应用、接口定义、泛型约束 |
| Electron 1 年+ | 跨平台桌面应用 | 进程沙箱、IPC 通信、ContextBridge、preload 脚本 |
| React 18+ | Zustand 状态管理 | 组件状态流、性能优化、订阅模式、并发渲染 |
| WebSocket | Agent 通信协议 | 实时通信、断线重连、心跳机制、消息队列 |
| 代码签名/自动更新 | CI/CD 流程 | electron-builder 配置、更新服务器、差分更新 |
| AI Agent 经验 | Sub-agent 系统 | 任务分解、上下文隔离、任务队列、人机协作 |
| 提示词设计 | Prompt 模板库 | 模板设计、变量注入、few-shot 示例 |
| 模型评估 | 评估闭环 | 任务完成率、用户满意度、A/B 测试 |

---

## 八、参考资源

| 资源 | 链接 |
|------|------|
| Deep Agents | https://github.com/langchain-ai/deepagents |
| Deep Agents JS | https://github.com/langchain-ai/deepagentsjs |
| Superpowers | https://github.com/obra/superpowers |
| OpenSpec | https://github.com/Fission-AI/OpenSpec |
| Harness Suite | https://github.com/windchargerKang/harness-suite |
| LangGraph | https://github.com/langchain-ai/langgraph |
| Electron | https://www.electronjs.org/ |

---

## 九、快速开始

```bash
# 确保你在 boostclaw-agent 目录
cd D:\project\boostclaw-agent

# 1. 初始化项目
/harness-setup

# 2. 创建需求提案
/harness-propose 营销增长 AI Agent 系统

# 3. 等待 proposal.md 生成后，查看 change-id
# 然后执行方案设计
/harness-plan <change-id>

# 4. 执行实现
/harness-apply <change-id>

# 5. 评审
/harness-review <change-id>

# 6. 归档
/harness-archive <change-id>
```

---

## 十、面试准备清单

### 10.1 技术准备

- [ ] 理解 Electron 进程模型（Main Process、Renderer Process、Preload）
- [ ] 理解 IPC 通信机制（ipcMain、ipcRenderer、contextBridge）
- [ ] 理解 WebSocket 协议和实现
- [ ] 理解 React 18 并发特性
- [ ] 理解 Zustand 状态管理原理
- [ ] 理解 Deep Agents Sub-agent 架构

### 10.2 项目准备

- [ ] 完成 Harness Suite 全流程
- [ ] 理解生成的 proposal.md、design.md、tasks.md
- [ ] 理解代码架构和关键实现
- [ ] 准备面试话术和演示

### 10.3 面试话术

- [ ] 项目介绍（1 分钟）
- [ ] Deep Agents 借鉴（1 分钟）
- [ ] 技术能力展示（1 分钟）
- [ ] 安全设计（1 分钟）
- [ ] 工程方法论（1 分钟）

---

**文档版本**: v3.0  
**创建时间**: 2026-05-19  
**最后更新**: 2026-05-19  
**说明**: 本文档是操作指南，具体项目文档由 Harness Suite 生成到 `openspec/changes/` 目录
