---
name: init-workflow
description: 在新仓库或已有仓库中初始化项目基础设施的分步工作流。
---

# 初始化工作流

## 目的

基于 `.infrastructure/team.yml` 用标准化脚手架引导一个项目。

## 步骤

### 第一步 — 检查现有状态

1. 检查 `.infrastructure/team.yml` 是否存在
2. 如果存在 → 读取并和用户确认是否最新，直接进入第三步
3. 如果不存在 → 进入第二步

### 第二步 — 创建 team.yml

引导用户创建 `.infrastructure/team.yml`：

1. 询问团队名称和负责人
2. 询问技术栈（语言、框架、数据库、基础设施、测试工具）
3. 询问编码规范（命名、分支策略、提交格式、代码风格）
4. 询问设计模式（推荐和禁用）
5. 询问已知踩坑经验（新团队建议至少 3 条）
6. 询问 CI/CD 配置
7. 生成 `.infrastructure/team.yml` 文件
8. 与用户确认后定稿

**提示：** 如果用户对某部分不确定，根据其声明的技术栈推荐合理默认值。参考 `./examples/team.yml.example`。

### 第三步 — 运行脚手架

执行 `./scripts/scaffold.sh` 或手动创建以下结构：

```
project/
├── .infrastructure/
│   └── team.yml              # ← 第二步创建
├── docs/
│   ├── README.md             # 从模板生成
│   ├── ARCHITECTURE.md       # 从模板生成
│   ├── ONBOARDING.md         # 从模板生成
│   ├── CODING-STANDARDS.md   # 从模板生成
│   ├── DECISION-LOG.md       # 从模板生成
│   └── PITFALLS.md           # 从 team.yml 生成
├── .gitignore                # 根据技术栈生成
├── .editorconfig             # 根据规范生成
├── Makefile                  # 常用开发者命令
└── (技术栈相关的工具配置文件)
```

### 第四步 — 生成文档

读取 `./assets/templates/` 中对应模板，用 `team.yml` 的值填充：

| 模板                              | 输出文件                  | 填充来源                           |
|-----------------------------------|---------------------------|------------------------------------|
| `README.md.template`              | `docs/README.md`          | team.name, tech_stack, onboarding  |
| `ARCHITECTURE.md.template`        | `docs/ARCHITECTURE.md`    | design_patterns, tech_stack        |
| `ONBOARDING.md.template`          | `docs/ONBOARDING.md`      | onboarding, tech_stack             |
| `CODING-STANDARDS.md.template`    | `docs/CODING-STANDARDS.md`| conventions                        |
| `DECISION-LOG.md.template`        | `docs/DECISION-LOG.md`    | （空白，待后续添加）               |
| `PITFALLS.md.template`            | `docs/PITFALLS.md`        | pitfalls 部分                      |

### 第五步 — 生成工具配置

根据 `team.yml` 中的 `conventions.code_style` 创建：

- `.eslintrc.json` + `.prettierrc`（TypeScript 项目）
- `.golangci.yml`（Go 项目）
- `.editorconfig`（通用）
- `.gitignore`（根据声明的语言生成）
- `Makefile`（常用目标：build, test, lint, dev, setup）

### 第六步 — 提交

创建初始提交：
- 提交信息：`chore(infrastructure): 初始化项目基础设施`
- 建议用户先审查再提交

## 初始化后检查清单

完成后提醒用户：

- [ ] 审查并个性化生成的文档（特别是 README）
- [ ] 补充模板中未包含的团队特有踩坑经验
- [ ] 按 `ci_cd.branch_protection` 设置分支保护
- [ ] 按 `ci_cd.pipeline_tool` 配置 CI 流水线
- [ ] 将 `docs/ONBOARDING.md` 分享给下一位新成员
