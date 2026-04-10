---
name: config-schema
description: .infrastructure/team.yml 的完整字段定义、示例和校验规则。
---

# 配置结构参考

## `.infrastructure/team.yml`

此文件是团队工程标准的**单一事实来源**。
所有脚手架、审计和文档生成均从此文件派生。

---

## `team`（必填）

团队基本信息。

```yaml
team:
  name: "平台工程组"
  lead: "@技术负责人"
  slack_channel: "#platform-eng"
```

| 字段            | 必填 | 说明                  |
|----------------|------|----------------------|
| `name`         | 是   | 团队名称              |
| `lead`         | 是   | 技术负责人联系方式    |
| `slack_channel`| 否   | 团队沟通频道          |

---

## `tech_stack`（必填）

声明团队正在使用的所有技术。

```yaml
tech_stack:
  languages:
    - name: go
      version: "1.22"
      profile: backend
    - name: typescript
      version: "5.4"
      profile: frontend
  frameworks:
    - name: gin
      usage: "HTTP API 框架"
    - name: react
      usage: "Web 前端 UI"
    - name: nextjs
      usage: "SSR/SSG 页面"
  database:
    - name: postgres
      version: "16"
      usage: "主存储"
    - name: redis
      version: "7"
      usage: "缓存和 Session"
  infra:
    - name: docker
      usage: "容器化"
    - name: kubernetes
      usage: "编排调度"
    - name: terraform
      usage: "基础设施即代码"
  testing:
    - name: go test
      usage: "单元和集成测试"
    - name: jest
      usage: "前端单元测试"
    - name: playwright
      usage: "端到端测试"
```

**校验规则：**
- 至少声明一门语言
- 每个工具必须有 `name`；推荐填写 `version` 和 `usage`
- `profile` 取值：`backend`、`frontend`、`scripting`、`infra`

---

## `conventions`（必填）

编码和工作流规范。

```yaml
conventions:
  naming:
    variables: camelCase
    constants: UPPER_SNAKE_CASE
    types: PascalCase
    files: kebab-case
    packages: lowercase
  branching:
    strategy: trunk-based
    main_branch: main
    feature_prefix: feat/
    max_branch_age_days: 3
  commit_style:
    format: conventional-commits
    types: [feat, fix, docs, refactor, test, chore, perf]
    scope_required: true
    max_subject_length: 72
  code_style:
    go:
      formatter: gofmt
      linter: golangci-lint
      config: .golangci.yml
    typescript:
      formatter: prettier
      linter: eslint
      config: .eslintrc.json
  directory_layout: standard-go-layout
```

**支持的 `directory_layout` 取值：**
- `standard-go-layout` — 标准 Go 项目布局
- `node-monorepo` — Turborepo/Nx 风格，含 apps/packages/
- `node-simple` — 单包结构，含 src/dist/
- `python-package` — src/ 布局 + pyproject.toml
- `custom` — 自定义（需在参考文件中另行说明）

---

## `design_patterns`（必填）

推荐和禁用的设计模式。

```yaml
design_patterns:
  architecture: "整洁架构"
  preferred:
    - pattern: repository
      rationale: "将领域逻辑与数据访问层解耦"
      example: "internal/repository/user_repo.go"
    - pattern: factory
      rationale: "集中管理复杂对象创建"
    - pattern: middleware
      rationale: "横切关注点分离（认证、日志、限流）"
    - pattern: dependency-injection
      rationale: "依赖显式传递，便于单元测试"
  avoid:
    - pattern: singleton
      rationale: "隐式全局状态，难以测试"
      alternative: "通过依赖注入管理作用域生命周期"
    - pattern: god-object
      rationale: "违反单一职责，难以维护"
      alternative: "拆分为职责聚焦的领域服务"
    - pattern: global-mutable-state
      rationale: "竞态条件，测试顺序依赖，隐式耦合"
      alternative: "通过构造函数显式传递依赖"
```

---

## `pitfalls`（必填）

已知的团队特定陷阱。这是**最重要的**部分，用于防止重复踩坑。

```yaml
pitfalls:
  - rule: "禁止在 Handler 或 Service 中直接使用原生 SQL"
    reason: "绕过迁移追踪，容易 SQL 注入，与数据库 schema 紧耦合"
    alternative: "使用 Repository 模式 + 参数化查询"
    severity: critical
    category: security

  - rule: "禁止提交 .env 文件或任何含密钥的文件"
    reason: "密钥泄露到版本控制，即使私有仓库历史也持久存在"
    alternative: "使用 .env.example 模板，实际值存放在 Vault 或 CI/CD 密钥管理中"
    severity: critical
    category: security

  - rule: "禁止创建 goroutine 时不使用 context 取消或错误处理"
    reason: "超时/取消时 goroutine 泄漏，资源永不释放"
    alternative: "使用 errgroup.Group + context，或始终 defer 清理机制"
    severity: critical
    category: reliability

  - rule: "禁止对客户端校验错误返回 HTTP 500"
    reason: "混淆监控告警（500 = 服务端错误），误导客户端"
    alternative: "返回 400 + 结构化错误体，包含字段级错误信息"
    severity: warning
    category: api-design

  - rule: "禁止在多次写操作时跳过数据库事务"
    reason: "部分写入导致数据不一致状态，失败时无回滚"
    alternative: "将所有多次写操作包裹在事务中，遇错即回滚"
    severity: critical
    category: data-integrity
```

**严重程度：**
- `critical` — 审计必须失败；代码审查必须阻止
- `warning` — 应当避免，但不阻塞

**分类：** `security`（安全）、`reliability`（可靠性）、`performance`（性能）、`api-design`（API 设计）、`data-integrity`（数据完整性）、`testing`（测试）、`other`（其他）

---

## `ci_cd`（必填）

持续集成与部署。

```yaml
ci_cd:
  pipeline_tool: github-actions
  required_checks:
    - lint
    - test
    - build
    - security-scan
  branch_protection:
    main:
      require_reviews: 1
      require_status_checks: true
      require_linear_history: true
  deployment:
    strategy: blue-green
    environments:
      - staging
      - production
    auto_deploy_staging: true
    require_approval_production: true
```

---

## `onboarding`（推荐）

新成员入职指引。

```yaml
onboarding:
  setup_steps:
    - "安装 Go 1.22+ 和 Node 20+"
    - "克隆仓库"
    - "运行 `make setup` 安装工具链"
    - "复制 .env.example 为 .env 并填写本地值"
    - "运行 `make dev` 启动本地服务"
    - "运行 `make test` 验证一切正常"
  key_docs:
    - ARCHITECTURE.md
    - CODING-STANDARDS.md
    - PITFALLS.md
  buddy_system: true
  first_task: "挑选一个标有 good-first-issue 的工单"
```

---

## 校验清单

创建或修改 `team.yml` 后，确认：

- [ ] 所有必填 section 已存在（`team`、`tech_stack`、`conventions`、`design_patterns`、`pitfalls`、`ci_cd`）
- [ ] 至少声明了一门语言
- [ ] 至少定义了一个 pitfall（团队总有至少一次教训）
- [ ] 每个 pitfall 规则包含 `rule`、`reason`、`alternative`、`severity`
- [ ] 文件是合法 YAML（运行 `./scripts/validate-config.sh` 检查）
