---
name: docs-generation
description: 从 team.yml 配置生成架构、入职和标准文档的指南。
---

# 文档生成

## 目的

从 `.infrastructure/team.yml` 生成完整的文档套件 — 无需手动编写。

## 生成的文档

### 1. `docs/README.md`

**模板：** `./assets/templates/README.md.template`

**填充来源：**
- `team.name` → 项目标题
- `team.lead` → 维护者联系方式
- `tech_stack` → 技术栈章节
- `onboarding.setup_steps` → 快速开始
- `onboarding.key_docs` → 文档索引

**章节：**
```markdown
# <项目名称>

> 项目简要描述（用户提供）

## 快速开始
<来自 onboarding.setup_steps>

## 技术栈
<来自 tech_stack，含版本信息>

## 文档
<来自 onboarding.key_docs，带链接>

## 团队
维护者：<team.lead>
频道：<team.slack_channel>
```

### 2. `docs/ARCHITECTURE.md`

**模板：** `./assets/templates/ARCHITECTURE.md.template`

**填充来源：**
- `design_patterns.architecture` → 架构风格
- `design_patterns.preferred` → 模式说明
- `design_patterns.avoid` → 反模式章节
- `tech_stack` → 技术选型说明
- `conventions.directory_layout` → 目录结构说明

**章节：**
```markdown
# 架构

## 概述
架构风格：<design_patterns.architecture>

## 设计决策
<来自 design_patterns.preferred，含理由>

## 反模式（避免使用）
<来自 design_patterns.avoid，含替代方案>

## 技术栈
<来自 tech_stack，含"为什么选 X"说明>

## 目录结构
<来自 conventions.directory_layout>
```

### 3. `docs/ONBOARDING.md`

**模板：** `./assets/templates/ONBOARDING.md.template`

**填充来源：**
- `onboarding.setup_steps` → 搭建清单
- `onboarding.key_docs` → 阅读列表
- `onboarding.buddy_system` → 导师制
- `onboarding.first_task` → 首次贡献指南
- `team.slack_channel` → 提问渠道
- `pitfalls` → "常见错误"章节

**章节：**
```markdown
# 入职指南

## 前置条件
<来自 tech_stack languages，含版本要求>

## 搭建清单
<来自 onboarding.setup_steps 的交互式清单>

## 第一周
1. 第 1 天：<setup_steps>
2. 第 2-3 天：<first_task>
3. 第 4-5 天：<key_docs 阅读>

## 常见错误
<来自 critical 级别的 pitfall>

## 找谁帮忙
负责人：<team.lead>
频道：<team.slack_channel>
导师：<onboarding.buddy_system>
```

### 4. `docs/CODING-STANDARDS.md`

**模板：** `./assets/templates/CODING-STANDARDS.md.template`

**填充来源：**
- `conventions.naming` → 命名规范表
- `conventions.branching` → Git 工作流
- `conventions.commit_style` → 提交消息格式
- `conventions.code_style` → 各语言工具配置
- `design_patterns` → 设计模式指南

**章节：**
```markdown
# 编码规范

## 命名规范
<来自 conventions.naming 的参考表格>

## Git 工作流
<来自 conventions.branching>

## 提交消息
<来自 conventions.commit_style，含示例>

## 代码风格工具
<来自 conventions.code_style，按语言分类>

## 设计模式
<来自 design_patterns.preferred 和 avoid>
```

### 5. `docs/DECISION-LOG.md`

**模板：** `./assets/templates/DECISION-LOG.md.template`

**填充来源：**
- 初始条目来自 `tech_stack` 和 `design_patterns.architecture`
- 留空模板供后续添加 ADR（架构决策记录）

**格式：**
```markdown
# 决策日志

## [ADR-001] 采用 <技术/模式>
- **日期：** YYYY-MM-DD
- **状态：** 已采纳
- **背景：** 为什么需要这个决策
- **决策：** 我们决定了什么
- **后果：** 权衡和影响
```

### 6. `docs/PITFALLS.md`

**模板：** `./assets/templates/PITFALLS.md.template`

**填充来源：**
- `pitfalls` → 完整的坑点目录

**章节：**
```markdown
# 已知踩坑

## 严重（必须遵守）
<critical 级别坑点的表格>

## 警告（建议遵守）
<warning 级别坑点的表格>

## 如何添加新坑
1. 识别重复出现的错误
2. 添加到 .infrastructure/team.yml 的 pitfalls 下
3. 重新运行 `infrastructure docs` 重新生成此文件
```

## 生成顺序

始终按此顺序生成（后续文档可能引用前面的）：
1. README.md
2. ARCHITECTURE.md
3. CODING-STANDARDS.md
4. PITFALLS.md
5. ONBOARDING.md
6. DECISION-LOG.md

## 重新生成

`team.yml` 变更后，重新运行 `infrastructure docs` 重新生成所有文档。
文档是**完全重新生成**的 — 不要手动编辑生成的文档；应编辑 `team.yml`。
