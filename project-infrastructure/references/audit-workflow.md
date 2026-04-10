---
name: audit-workflow
description: 对照已声明的工程标准审计现有项目的工作流。
---

# 审计工作流

## 目的

根据 `.infrastructure/team.yml` 中声明的标准，分析项目的合规情况并输出差距报告。

## 步骤

### 第一步 — 加载配置

1. 读取 `.infrastructure/team.yml`
2. 如果不存在 → 建议先运行 `init`
3. 根据声明的 section 确定审计范围

### 第二步 — 执行合规检查

逐项对照标准检查：

#### 2.1 技术栈合规

- [ ] 声明的语言均有使用（无未声明的语言混入）
- [ ] 框架版本与声明的版本一致（检查锁文件：`go.mod`、`package.json`、`yarn.lock` 等）
- [ ] 数据库驱动与声明的数据库技术匹配

#### 2.2 编码规范合规

- [ ] 文件命名匹配 `conventions.naming.files`
  - 扫描违规项：如要求 `kebab-case` 时标记 `camelCase.ts`、`snake_case.ts`
- [ ] 目录结构匹配 `conventions.directory_layout`
- [ ] 提交历史符合 `conventions.commit_style`
  - 抽样最近 20 次提交，检查格式
- [ ] 代码风格工具已配置
  - 检查是否存在 `.eslintrc`、`.golangci.yml`、`.prettierrc` 等（按 `conventions.code_style`）
  - 验证声明的格式化工具和 linter 已加入开发依赖

#### 2.3 设计模式合规

- [ ] 代码中无 `design_patterns.avoid` 模式的实例
  - 检查：单例模式的使用、god 对象（>500 行的文件）、全局可变状态
- [ ] 推荐模式在架构中可见
  - 检查：repository 接口、factory 函数、middleware 链

#### 2.4 踩坑规则合规

对 `team.yml` 中每条 pitfall：
- [ ] 在代码库中搜索违反规则的情况
- [ ] 标记匹配项，标注 file:line
- [ ] 按严重程度分类（critical 级别的违规必须修复）

#### 2.5 CI/CD 合规

- [ ] CI 流水线工具匹配 `ci_cd.pipeline_tool`
- [ ] `ci_cd.required_checks` 中的检查项均已配置
- [ ] 分支保护规则匹配 `ci_cd.branch_protection`
- [ ] 部署策略匹配 `ci_cd.deployment`

### 第三步 — 生成报告

输出结构化报告：

```
# 基础设施审计报告
**项目：** <仓库名称>
**日期：** <日期>
**标准来源：** .infrastructure/team.yml

## 摘要
- 总检查项：N
- 通过：X
- 警告：Y
- 严重违规：Z

## 严重违规（必须修复）
| # | 规则 | 位置 | 级别 | 修复建议 |
|---|------|------|------|----------|
| 1 | ...  | file:42 | critical | ... |

## 警告（建议修复）
| # | 规则 | 位置 | 级别 | 修复建议 |
|---|------|------|------|----------|

## 通过项
- [x] ...

## 建议
1. ...
2. ...
```

### 第四步 — 建议修复

对每个违规项：
1. 说明标准要求是什么
2. 展示代码的差异
3. 提出具体修复方案
4. 标注可能的破坏性变更或迁移成本

## 自动化

运行 `./scripts/audit.sh` 执行自动化检查（命名、文件结构、工具存在性）。
设计模式和踩坑规则仍需人工审查。
