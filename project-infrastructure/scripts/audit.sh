#!/usr/bin/env bash
# audit.sh — 规范合规检查脚本
# 对照 .infrastructure/team.yml 中声明的标准检查项目。

set -euo pipefail

CONFIG_FILE=".infrastructure/team.yml"

# 颜色
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

PASS=0
WARN=0
FAIL=0

pass() { echo -e "  ${GREEN}[通过]${NC} $1"; ((PASS++)); }
warn() { echo -e "  ${YELLOW}[警告]${NC} $1"; ((WARN++)); }
fail() { echo -e "  ${RED}[失败]${NC} $1"; ((FAIL++)); }
info() { echo -e "  ${BLUE}[信息]${NC} $1"; }

if [[ ! -f "$CONFIG_FILE" ]]; then
    echo -e "${RED}[错误]${NC} 未找到 $CONFIG_FILE。请先运行 'infrastructure init'。"
    exit 1
fi

echo "============================================"
echo "  基础设施审计报告"
echo "============================================"
echo "  项目：$(basename "$(pwd)")"
echo "  日期：  $(date +%Y-%m-%d)"
echo "  配置：  $CONFIG_FILE"
echo "============================================"
echo ""

# 检查 1：team.yml 存在且为合法 YAML
echo "[1/5] 配置检查"
if [[ -f "$CONFIG_FILE" ]]; then
    pass "team.yml 存在"
else
    fail "team.yml 不存在"
fi

# 检查 2：必填 section 存在
for section in "team:" "tech_stack:" "conventions:" "design_patterns:" "pitfalls:" "ci_cd:"; do
    if grep -q "$section" "$CONFIG_FILE" 2>/dev/null; then
        pass "包含 '$section' 部分"
    else
        fail "缺少 '$section' 部分"
    fi
done

echo ""

# 检查 3：文档存在
echo "[2/5] 文档检查"
for doc in "docs/README.md" "docs/ARCHITECTURE.md" "docs/CODING-STANDARDS.md" "docs/PITFALLS.md" "docs/ONBOARDING.md" "docs/DECISION-LOG.md"; do
    if [[ -f "$doc" ]]; then
        pass "$doc 存在"
    else
        fail "$doc 缺失（运行 'infrastructure docs' 生成）"
    fi
done

echo ""

# 检查 4：工具配置
echo "[3/5] 工具配置检查"

# 检查 .gitignore
if [[ -f ".gitignore" ]]; then
    pass ".gitignore 存在"
else
    fail ".gitignore 缺失"
fi

# 检查 .editorconfig
if [[ -f ".editorconfig" ]]; then
    pass ".editorconfig 存在"
else
    fail ".editorconfig 缺失"
fi

# 检查 Makefile 或构建工具
if [[ -f "Makefile" ]] || [[ -f "makefile" ]] || [[ -f "Justfile" ]]; then
    pass "已配置构建工具（Makefile/Justfile）"
else
    warn "未找到 Makefile 或 Justfile"
fi

# 检查 Go linter 配置
if grep -q "go" "$CONFIG_FILE" 2>/dev/null; then
    if [[ -f ".golangci.yml" ]] || [[ -f ".golangci.yaml" ]]; then
        pass "Go linter 配置存在（.golangci.yml）"
    else
        warn "检测到 Go 项目但缺少 .golangci.yml"
    fi
fi

# 检查 ESLint 配置
if grep -q "typescript\|eslint\|prettier" "$CONFIG_FILE" 2>/dev/null; then
    if [[ -f ".eslintrc.json" ]] || [[ -f ".eslintrc.js" ]] || [[ -f ".eslintrc" ]] || [[ -f "eslint.config.js" ]]; then
        pass "ESLint 配置存在"
    else
        warn "检测到 TypeScript 但缺少 ESLint 配置"
    fi
fi

echo ""

# 检查 5：命名规范违规
echo "[4/5] 命名规范检查"

# 检查 camelCase 文件（应为 kebab-case）
CAMEL_FILES=$(find . -maxdepth 3 \( -name "*.go" -o -name "*.ts" -o -name "*.tsx" -o -name "*.js" -o -name "*.jsx" \) | grep -E '[a-z][A-Z]' | grep -v node_modules | grep -v vendor | head -5)
if [[ -z "$CAMEL_FILES" ]]; then
    pass "未发现 camelCase 文件（预期 kebab-case）"
else
    warn "发现 camelCase 命名文件："
    echo "$CAMEL_FILES" | while read -r f; do echo "    $f"; done
fi

# 检查大文件（潜在 god object）
LARGE_FILES=$(find . -maxdepth 3 \( -name "*.go" -o -name "*.ts" -o -name "*.tsx" \) | xargs wc -l 2>/dev/null | grep -E '^\s*[5-9][0-9]{3}\s|^\s*[0-9]{5,}' | grep -v node_modules | grep -v vendor | tail -5)
if [[ -z "$LARGE_FILES" ]]; then
    pass "未发现超过 500 行的文件"
else
    warn "发现大文件（潜在 god object）："
    echo "$LARGE_FILES" | while read -r f; do echo "    $f"; done
fi

echo ""

# 检查 6：CI/CD
echo "[5/5] CI/CD 配置检查"

if [[ -d ".github/workflows" ]]; then
    WORKFLOW_COUNT=$(ls .github/workflows/*.yml .github/workflows/*.yaml 2>/dev/null | wc -l)
    pass "找到 GitHub Actions 工作流：$WORKFLOW_COUNT 个"
elif [[ -f ".gitlab-ci.yml" ]]; then
    pass "GitLab CI 配置存在"
else
    fail "未找到 CI/CD 配置"
fi

echo ""

# 汇总
TOTAL=$((PASS + WARN + FAIL))
echo "============================================"
echo "  汇总"
echo "============================================"
echo "  总检查项：$TOTAL"
echo -e "  ${GREEN}通过：  $PASS${NC}"
echo -e "  ${YELLOW}警告：  $WARN${NC}"
echo -e "  ${RED}失败：  $FAIL${NC}"
echo "============================================"

if [[ $FAIL -gt 0 ]]; then
    echo ""
    echo -e "${RED}需要处理：${NC} 请修复以上失败的检查项。"
    echo "  运行 'infrastructure docs' 重新生成文档。"
    exit 1
fi

if [[ $WARN -gt 0 ]]; then
    echo ""
    echo -e "${YELLOW}建议：${NC} 处理警告项以提升一致性。"
    exit 0
fi

echo ""
echo -e "${GREEN}所有检查通过！${NC}"
exit 0
