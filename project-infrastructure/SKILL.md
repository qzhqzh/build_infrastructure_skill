---
name: project-infrastructure
description: >
  初始化、脚手架化、审计和维护项目基础设施，以确保团队在技术栈、编码规范、
  设计模式和工程边界方面的一致性。当用户需要以下操作时使用此 skill：
  初始化新仓库、审计现有项目规范合规性、生成架构或入职文档、
  定义或更新团队工程标准、防止重复踩坑、搭建 CI/CD、
  配置 linter 和测试框架、以及任何基础设施脚手架任务。
license: MIT
---

# 项目基础设施

## 概述

本 skill 管理团队项目基础设施的完整生命周期：
- **初始化（Init）** — 用标准化脚手架引导一个新仓库
- **审计（Audit）** — 对照声明的标准分析现有项目的合规性
- **更新（Update）** — 标准演进后，将变更传播到各项目

所有配置集中在目标项目的 `.infrastructure/team.yml` 中，
此文件是团队工程标准的**单一事实来源**。

## 快速开始

```
/infrastructure init          # 引导新项目
/infrastructure audit         # 检查现有项目合规性
/infrastructure docs          # 生成文档套件
/infrastructure update         # 将标准变更传播到各项目
```

## 工作流

### 第一步 — 读取配置

始终先检查工作目录中是否存在 `.infrastructure/team.yml`。

- 如果存在 → 读取并按请求的操作执行
- 如果不存在 → 引导用户创建（参见下方"初始化"流程）

### 第二步 — 执行请求的操作

根据操作类型，读取对应的参考文件：

| 操作   | 参考文件                              | 说明                               |
|--------|---------------------------------------|------------------------------------|
| `init` | `./references/init-workflow.md`       | 交互式配置 + 脚手架生成             |
| `audit`| `./references/audit-workflow.md`      | 规范合规检查 + 差距报告             |
| `docs` | `./references/docs-generation.md`     | 生成架构、入职、规范等文档           |
| `update`| `./references/update-workflow.md`    | 跨项目标准变更传播                  |

执行操作前**先读取**对应的参考文件。

### 第三步 — 验证和确认

完成任何操作后：
1. 向用户展示创建或变更的摘要
2. 标注需要手动跟进的事项
3. 建议下一步（如"运行 `infrastructure audit` 验证"）

## 核心原则

1. **约定优于配置** — 合理的默认值，显式覆盖
2. **文档即基础设施** — 文档由配置生成，而非手动编写
3. **团队所有标准** — `.infrastructure/team.yml` 是契约
4. **迭代细化** — 标准通过 `update` 操作持续演进
5. **快速失败** — 审计在偏差形成习惯之前捕捉它们

## 配置结构

`.infrastructure/team.yml` 的结构如下：

```yaml
team:
  name: string                    # 团队名称
  lead: string                    # 技术负责人联系方式

tech_stack:
  languages: [string]             # 如 [go, typescript]
  frameworks: [string]            # 如 [gin, react, nextjs]
  database: [string]              # 如 [postgres, redis]
  infra: [string]                 # 如 [k8s, terraform, docker]
  testing: [string]               # 如 [go test, jest, playwright]

conventions:
  naming: string                  # 命名规范
  branching: string               # Git 工作流 (gitflow, trunk-based, github-flow)
  commit_style: string            # 约定式提交等
  code_style:                     # 各语言格式化工具/检查工具配置
    language:
      formatter: string
      linter: string
  directory_layout: string        # 标准项目目录结构

design_patterns:
  preferred: [string]             # 如 [repository, factory, observer]
  avoid: [string]                 # 如 [singleton, god-object]
  architecture: string            # 如 "整洁架构"、"六边形架构"

pitfalls:
  - rule: string                  # "不要做 X"
    reason: string                # 为什么这是坑
    alternative: string           # 应该怎么做
    severity: critical|warning    # 强制执行级别

ci_cd:
  pipeline_tool: string           # 如 github-actions, gitlab-ci
  required_checks: [string]       # 如 [lint, test, build]
  deployment: string              # 部署策略

onboarding:
  setup_steps: [string]           # 搭建开发环境的步骤
  key_docs: [string]              # 新人必读文档
```

完整字段说明见 `./references/config-schema.md`。

## 文件结构

```
project-infrastructure/
├── SKILL.md                          # 入口文件
├── scripts/
│   ├── scaffold.sh                   # 主脚手架脚本
│   ├── audit.sh                      # 规范合规检查
│   └── validate-config.sh            # YAML 格式校验
├── references/
│   ├── config-schema.md              # team.yml 完整结构 + 示例
│   ├── init-workflow.md              # 初始化分步指南
│   ├── audit-workflow.md             # 审计分步指南
│   ├── docs-generation.md            # 文档生成指南
│   └── update-workflow.md            # 跨项目更新传播
├── assets/
│   └── templates/
│       ├── team.yml.template         # 空白 team.yml 模板
│       ├── README.md.template        # 项目 README 模板
│       ├── ARCHITECTURE.md.template  # 架构文档模板
│       ├── ONBOARDING.md.template    # 新人入职指南模板
│       ├── CODING-STANDARDS.md.template  # 编码规范模板
│       ├── DECISION-LOG.md.template  # 架构决策日志
│       └── PITFALLS.md.template      # 已知坑参考
└── examples/
    └── team.yml.example              # 真实配置示例
```

## 何时主动建议使用此 Skill

当以下情况时，主动建议使用：
- 用户创建了新仓库或新项目
- 用户提到"搭建"、"脚手架"、"初始化"、"bootstrap"
- 用户抱怨各项目代码风格不一致
- 用户询问编码规范或团队标准
- 用户提到重复犯错或"我们应该记下来"
- 新成员加入需要入职材料
- 用户想审计或审查项目结构
