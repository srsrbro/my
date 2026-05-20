# BoostClaw AI Agent

> 营销增长 AI 助手 - 5 Agent 矩阵系统
> 
> **面试作品集项目** - 面向 AI 应用开发工程师岗位（16-25K 杭州）

[![Build Status](https://github.com/srsrbro/boostclaw-agent/workflows/CI/badge.svg)](https://github.com/srsrbro/boostclaw-agent/actions)
[![Test Coverage](https://img.shields.io/badge/tests-148%20passed-success)](https://github.com/srsrbro/boostclaw-agent/actions)
[![License](https://img.shields.io/badge/license-MIT-blue.svg)](LICENSE)

---

## 📋 目录

- [项目简介](#-项目简介)
- [技术栈](#-技术栈)
- [5 Agent 矩阵](#-5-agent-矩阵)
- [快速开始](#-快速开始)
- [架构设计](#-架构设计)
- [功能演示](#-功能演示)
- [测试覆盖](#-测试覆盖)
- [项目结构](#-项目结构)
- [面试匹配点](#-面试匹配点)

---

## 🎯 项目简介

BoostClaw AI Agent 是一个**完整的营销闭环 AI 系统**，通过 5 个专业化 Agent 协同工作，实现从"受众分析 → 文案生成 → 活动投放 → 数据分析 → 线索跟进"的全流程自动化。

### 核心价值

| 维度 | 说明 |
|------|------|
| **业务闭环** | 覆盖营销全流程 5 个关键环节 |
| **AI 驱动** | 每个 Agent 都具备独立决策能力 |
| **可扩展** | SubAgent 架构支持快速添加新能力 |
| **生产就绪** | 148+ 单元测试，CI/CD 流水线 |

---

## 🛠️ 技术栈

### 核心框架
- **Electron 42** - 跨平台桌面应用
- **TypeScript 6** - 严格类型检查
- **React 18 + Zustand** - 前端状态管理

### AI/LLM
- **LangChain** - Agent 编排与 Prompt 工程

### 工程化
- **Vitest** - 单元测试（148+ 用例）
- **ESLint** - 代码规范
- **electron-builder** - 跨平台打包
- **GitHub Actions** - CI/CD 自动化

---

## 🤖 5 Agent 矩阵

| Agent | 职责 | 核心功能 | 测试数 |
|-------|------|----------|--------|
| **Content Agent** 📝 | 文案生成与创意 | 微信文案、标题优化、多风格生成 | 16 |
| **Analytics Agent** 📊 | 数据分析与洞察 | ROI 分析、转化漏斗、趋势预测 | 10 |
| **Audience Agent** 🎯 | 受众圈选与定向 | 人群筛选、相似人群、画像分析 | 16 |
| **Campaign Agent** 📢 | 活动投放管理 | 活动 CRUD、预算控制、状态机 | 30 |
| **Lead Agent** 💼 | 线索跟进培育 | 线索管理、评分系统、跟进记录 | 36 |

### 状态流转图

```
Campaign 状态机:
┌────────┐   launch    ┌────────┐   pause    ┌────────┐
│ draft  │ ──────────► │ active │ ──────────► │ paused │
└────────┘             └────────┘             └────────┘
                           │
                           │ end
                           ▼
                        ┌────────┐
                        │ ended  │
                        └────────┘

Lead 状态机:
┌─────────┐  contact  ┌───────────┐  qualify  ┌───────────┐
│   new   │ ─────────►│ contacted │ ─────────►│ qualified │
└─────────┘           └───────────┘           └───────────┘
     │                                            │
     │ lose                                       │ convert
     ▼                                            ▼
┌─────────┐                                   ┌───────────┐
│  lost   │                                   │ converted │
└─────────┘                                   └───────────┘
```

---

## 🚀 快速开始

### 环境要求

- Node.js >= 18
- npm >= 9

### 安装依赖

```bash
npm install
```

### 开发模式

```bash
# 编译并启动 Electron
npm run dev

# 仅编译（watch 模式）
npm run build:watch

# 运行测试
npm run test:watch
```

### 生产打包

```bash
# Windows
npm run release:win

# macOS
npm run release:mac

# Linux
npm run release:linux
```

---

## 🏗️ 架构设计

### 系统架构图

```
┌─────────────────────────────────────────────────────────────┐
│                      Renderer Process                        │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────────────┐  │
│  │  Dashboard  │  │   App.tsx   │  │  agentStore (Zustand)│  │
│  │  Component  │  │   (UI)      │  │  (状态管理)          │  │
│  └─────────────┘  └─────────────┘  └─────────────────────┘  │
│         │                │                    │              │
│         └────────────────┴────────────────────┘              │
│                              │                                │
│                    ┌─────────▼─────────┐                     │
│                    │   preload.ts      │                     │
│                    │   (IPC Bridge)    │                     │
│                    └─────────┬─────────┘                     │
└──────────────────────────────┼───────────────────────────────┘
                               │ IPC
┌──────────────────────────────▼───────────────────────────────┐
│                       Main Process                            │
│  ┌─────────────────────────────────────────────────────────┐  │
│  │                    MainAgent                            │  │
│  │  ┌─────────────┐  ┌─────────────┐  ┌─────────────────┐  │  │
│  │  │  Content    │  │  Analytics  │  │   Audience      │  │  │
│  │  │   Agent     │  │   Agent     │  │    Agent        │  │  │
│  │  └─────────────┘  └─────────────┘  └─────────────────┘  │  │
│  │  ┌─────────────┐  ┌─────────────┐                       │  │
│  │  │  Campaign   │  │    Lead     │                       │  │
│  │  │   Agent     │  │   Agent     │                       │  │
│  │  └─────────────┘  └─────────────┘                       │  │
│  └─────────────────────────────────────────────────────────┘  │
│                                                                 │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────────┐     │
│  │  Approval    │  │   Security   │  │    WebSocket     │     │
│  │   Service    │  │   Sandbox    │  │      Server      │     │
│  └──────────────┘  └──────────────┘  └──────────────────┘     │
└─────────────────────────────────────────────────────────────────┘
```

### 设计模式

| 模式 | 应用场景 |
|------|----------|
| **SubAgent 基类** | 所有 Agent 继承统一接口 |
| **状态机** | Campaign/Lead 生命周期管理 |
| **策略模式** | Lead 评分规则可配置 |
| **工厂模式** | TaskDecomposer 生成子任务 |
| **观察者模式** | WebSocket 事件推送 |

---

## 📸 功能演示

### Dashboard 仪表盘

![Dashboard](./docs/screenshots/dashboard.png)

*5 Agent 状态卡片、快捷操作、数据概览一览*

### 线索详情面板

![Lead Detail](./docs/screenshots/lead-detail.png)

*点击线索查看详情，支持状态流转和跟进记录*

### 活动详情面板

![Campaign Detail](./docs/screenshots/campaign-detail.png)

*预算执行进度条、状态切换、预算调整（>¥1000 需审批）*

### 对话模式 + 任务历史

![Chat Mode](./docs/screenshots/chat-mode.png)

*左侧任务输入/结果展示，右侧执行历史记录*

---

## ✅ 测试覆盖

### 测试统计

```
Test Files:  11 passed (11)
Tests:       148 passed (148)
Duration:    ~2s
```

### 测试分布

| 模块 | 测试文件 | 用例数 |
|------|----------|--------|
| MainAgent | `MainAgent.test.ts` | 16 |
| ContentAgent | `ContentAgent.test.ts` | 16 |
| AnalyticsAgent | `AnalyticsAgent.test.ts` | 10 |
| AudienceAgent | `AudienceAgent.test.ts` | 16 |
| CampaignAgent | `CampaignAgent.test.ts` | 30 |
| LeadAgent | `LeadAgent.test.ts` | 36 |
| 其他 | 各类单元测试 | 24 |

### 运行测试

```bash
# 全量测试
npm run test

# 单元测试
npm run test:unit

# 监听模式
npm run test:watch
```

---

## 📁 项目结构

```
boostclaw-agent/
├── src/
│   ├── main/                    # 主进程
│   │   ├── agent/               # 5 Agent 实现
│   │   │   ├── ContentAgent.ts
│   │   │   ├── AnalyticsAgent.ts
│   │   │   ├── AudienceAgent.ts
│   │   │   ├── campaign/        # Campaign Agent
│   │   │   ├── lead/            # Lead Agent
│   │   │   └── ...
│   │   ├── approval/            # 审批服务
│   │   ├── security/            # 安全沙盒
│   │   ├── websocket/           # WebSocket 服务
│   │   ├── main.ts              # 入口
│   │   └── preload.ts           # IPC 桥接
│   │
│   ├── renderer/                # 渲染进程
│   │   ├── components/
│   │   │   ├── App.tsx          # 主应用
│   │   │   ├── Dashboard.tsx    # 仪表盘
│   │   │   └── LeadDetailPanel.tsx
│   │   ├── store/
│   │   │   └── agentStore.ts    # Zustand 状态
│   │   ├── hooks/
│   │   │   └── useWebSocket.ts
│   │   └── index.tsx
│   │
│   ├── shared/                  # 共享代码
│   │   ├── types/               # 类型定义
│   │   ├── utils/               # 工具函数
│   │   └── logger/              # 日志系统
│   │
│   └── __tests__/               # 测试文件
│       ├── unit/
│       └── integration/
│
├── openspec/                    # OpenSpec 工件
│   └── changes/
│       ├── archive/             # 已归档变更
│       └── ...
│
├── .github/workflows/           # CI/CD
│   └── ci.yml
│
├── scripts/                     # 构建脚本
│   └── release.ps1
│
├── package.json
├── tsconfig.json
└── README.md
```

---

## 🎯 面试匹配点

### 匹配 JD 要求

| JD 要求 | 本项目体现 |
|--------|-----------|
| **TypeScript** | 全栈 TypeScript，严格模式 |
| **Electron** | 主进程/渲染进程完整实现 |
| **WebSocket** | 实时任务推送、心跳机制 |
| **CI/CD** | GitHub Actions 自动化流水线 |
| **LLM/Agent** | 5 Agent 矩阵，LangChain 集成 |
| **Prompt 工程** | PromptLibrary，注入检测 |

### 技术亮点

1. **OpenSpec 驱动开发** - 需求 → 设计 → 任务 → 实现 → 评审 → 归档
2. **Harness Suite 工作流** - 标准化代码生成与知识沉淀
3. **测试驱动** - 148+ 单元测试，持续集成
4. **架构可扩展** - SubAgent 模式支持快速添加新能力

---

## 📄 许可证

MIT License

---

## 📬 联系方式

- **GitHub**: [@srsrbro](https://github.com/srsrbro)
- **仓库**: https://github.com/srsrbro/boostclaw-agent
- **邮箱**: your.email@example.com
