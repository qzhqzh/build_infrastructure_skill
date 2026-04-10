#!/usr/bin/env bash
# scaffold.sh — 项目基础设施脚手架脚本
# 读取 .infrastructure/team.yml 并生成标准项目结构。

set -euo pipefail

CONFIG_FILE=".infrastructure/team.yml"
TEMPLATE_DIR="$(cd "$(dirname "$0")" && pwd)/../assets/templates"

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log_info()  { echo -e "${GREEN}[信息]${NC} $1"; }
log_warn()  { echo -e "${YELLOW}[警告]${NC} $1"; }
log_error() { echo -e "${RED}[错误]${NC} $1"; }

# 检查 team.yml 是否存在
if [[ ! -f "$CONFIG_FILE" ]]; then
    log_error "未找到 $CONFIG_FILE。"
    log_info "请先运行 'infrastructure init' 创建它。"
    exit 1
fi

# 检查 yq 是否可用（用于 YAML 解析）
if ! command -v yq &> /dev/null; then
    log_warn "未找到 yq。安装命令：brew install yq"
    log_info "降级为手动解析..."
    USE_YQ=false
else
    USE_YQ=true
fi

log_info "正在从 $CONFIG_FILE 读取配置..."

# 从 team.yml 解析值
if [[ "$USE_YQ" == true ]]; then
    TEAM_NAME=$(yq '.team.name' "$CONFIG_FILE")
    TEAM_LEAD=$(yq '.team.lead' "$CONFIG_FILE")
    SLACK_CHANNEL=$(yq '.team.slack_channel' "$CONFIG_FILE")
    ARCHITECTURE=$(yq '.design_patterns.architecture' "$CONFIG_FILE")
else
    # 降级方案：基本 grep 解析
    TEAM_NAME=$(grep 'name:' "$CONFIG_FILE" | head -1 | cut -d'"' -f2)
    TEAM_LEAD=$(grep 'lead:' "$CONFIG_FILE" | head -1 | cut -d'"' -f2)
    SLACK_CHANNEL=""
    ARCHITECTURE=""
fi

# 创建目录结构
log_info "正在创建目录结构..."
mkdir -p docs
mkdir -p .infrastructure

# 根据技术栈创建 .gitignore
log_info "正在生成 .gitignore..."
cat > .gitignore << 'EOF'
# 环境
.env
.env.local
.env.*.local

# IDE
.idea/
.vscode/
*.swp
*.swo

# 操作系统
.DS_Store
Thumbs.db

# 构建输出
dist/
build/
bin/
*.exe

# 依赖
node_modules/
vendor/

# 测试覆盖率
coverage/
*.cover
coverage.out

# 基础设施
.terraform/
*.tfstate.backup
EOF

# 创建 .editorconfig
log_info "正在生成 .editorconfig..."
cat > .editorconfig << 'EOF'
root = true

[*]
indent_style = space
indent_size = 2
end_of_line = lf
charset = utf-8
trim_trailing_whitespace = true
insert_final_newline = true

[*.md]
trim_trailing_whitespace = false

[Makefile]
indent_style = tab
EOF

# 从模板生成文档
log_info "正在生成文档..."

generate_doc() {
    local template="$1"
    local output="$2"

    if [[ -f "$TEMPLATE_DIR/$template" ]]; then
        cp "$TEMPLATE_DIR/$template" "$output"
        log_info "  已生成 $output"
    else
        log_warn "  模板 $template 不存在，跳过 $output"
    fi
}

generate_doc "README.md.template" "docs/README.md"
generate_doc "ARCHITECTURE.md.template" "docs/ARCHITECTURE.md"
generate_doc "ONBOARDING.md.template" "docs/ONBOARDING.md"
generate_doc "CODING-STANDARDS.md.template" "docs/CODING-STANDARDS.md"
generate_doc "DECISION-LOG.md.template" "docs/DECISION-LOG.md"
generate_doc "PITFALLS.md.template" "docs/PITFALLS.md"

# 创建 Makefile
if [[ ! -f Makefile ]]; then
    log_info "正在生成 Makefile..."
    cat > Makefile << 'MAKEEOF'
.PHONY: setup dev test lint build clean

setup: ## 安装开发工具链
	@echo "正在安装开发工具..."

dev: ## 启动开发环境
	@echo "正在启动开发环境..."

test: ## 运行所有测试
	@echo "正在运行测试..."

lint: ## 运行代码检查
	@echo "正在运行代码检查..."

build: ## 构建项目
	@echo "正在构建项目..."

clean: ## 清理构建产物
	@echo "正在清理构建产物..."
	rm -rf dist/ build/ bin/

help: ## 显示帮助信息
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'
MAKEEOF
fi

log_info ""
log_info "脚手架生成完成！"
log_info ""
log_info "已生成的文件："
log_info "  .infrastructure/team.yml  - 团队配置（编辑此文件）"
log_info "  docs/README.md            - 项目概览"
log_info "  docs/ARCHITECTURE.md      - 架构文档"
log_info "  docs/ONBOARDING.md        - 新人入职指南"
log_info "  docs/CODING-STANDARDS.md  - 团队编码规范"
log_info "  docs/DECISION-LOG.md      - 架构决策日志"
log_info "  docs/PITFALLS.md          - 已知踩坑参考"
log_info "  .gitignore                - Git 忽略规则"
log_info "  .editorconfig             - 编辑器配置"
log_info "  Makefile                  - 常用开发者命令"
log_info ""
log_info "下一步："
log_info "  1. 编辑 .infrastructure/team.yml 填写团队标准"
log_info "  2. 用项目特有信息自定义 docs/README.md"
log_info "  3. 运行 'infrastructure audit' 验证合规性"
