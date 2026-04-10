# 安装方式

## 快速安装

```bash
# 方式 1：从 Git 仓库直接安装
claude plugin add git@your-company:team-skills/project-infrastructure.git

# 方式 2：手动克隆到全局 skills 目录
git clone git@your-company:team-skills/project-infrastructure.git \
  ~/.claude/skills/project-infrastructure

# 方式 3：手动复制到项目目录
cp -r project-infrastructure /path/to/project/.claude/skills/
```

## 发布方式

### 内部仓库分发（推荐团队使用）

1. 将此仓库推送到团队内部的 Git 服务器（GitLab/GitHub）
2. 团队成员通过 `git clone` 安装到 `~/.claude/skills/`
3. 更新时 `git pull` 即可

### 通过 /plugin marketplace 分发

1. 确保 `.claude-plugin/marketplace.json` 已配置
2. 推送仓库到公开或内部可访问的 Git URL
3. 团队成员运行：
   ```
   /plugin marketplace add <git-repo-url>
   ```

## 更新

```bash
# 全局安装的更新
cd ~/.claude/skills/project-infrastructure && git pull
```
