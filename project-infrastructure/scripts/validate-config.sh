#!/usr/bin/env bash
# validate-config.sh — 验证 .infrastructure/team.yml 格式
# 检查所有必填 section 和字段是否存在。

set -euo pipefail

CONFIG_FILE="${1:-.infrastructure/team.yml}"

# 颜色
RED='\033[0;31m'
GREEN='\033[0;32m'
NC='\033[0m'

ERRORS=0

check() {
    local field="$1"
    local description="$2"
    if grep -q "$field" "$CONFIG_FILE" 2>/dev/null; then
        echo -e "  ${GREEN}✓${NC} $description"
    else
        echo -e "  ${RED}✗${NC} $description（缺少：$field）"
        ((ERRORS++))
    fi
}

if [[ ! -f "$CONFIG_FILE" ]]; then
    echo -e "${RED}错误：未找到 $CONFIG_FILE${NC}"
    echo "用法：validate-config.sh [team.yml 路径]"
    exit 1
fi

echo "正在验证 $CONFIG_FILE..."
echo ""

echo "必填部分："
check "^team:" "team 部分"
check "^tech_stack:" "tech_stack 部分"
check "^conventions:" "conventions 部分"
check "^design_patterns:" "design_patterns 部分"
check "^pitfalls:" "pitfalls 部分"
check "^ci_cd:" "ci_cd 部分"

echo ""
echo "必填字段："
check "name:" "团队名称"
check "lead:" "团队负责人"
check "languages:" "编程语言"
check "architecture:" "架构风格"
check "rule:" "踩坑规则"
check "severity:" "踩坑严重级别"
check "pipeline_tool:" "CI/CD 工具"
check "setup_steps:" "入职搭建步骤"

echo ""

# 检查 YAML 格式
if command -v python3 &> /dev/null; then
    if python3 -c "import yaml; yaml.safe_load(open('$CONFIG_FILE'))" 2>/dev/null; then
        echo -e "${GREEN}✓${NC} YAML 格式合法"
    else
        echo -e "${RED}✗${NC} YAML 格式不合法"
        ((ERRORS++))
    fi
elif command -v yq &> /dev/null; then
    if yq '.' "$CONFIG_FILE" > /dev/null 2>&1; then
        echo -e "${GREEN}✓${NC} YAML 格式合法"
    else
        echo -e "${RED}✗${NC} YAML 格式不合法"
        ((ERRORS++))
    fi
fi

echo ""

# 检查 pitfall 是否包含所有必填字段
PITFALL_COUNT=$(grep -c "^\s*- rule:" "$CONFIG_FILE" 2>/dev/null || echo "0")
echo "已定义踩坑数：$PITFALL_COUNT"
if [[ "$PITFALL_COUNT" -eq 0 ]]; then
    echo -e "${RED}✗${NC} 未定义任何踩坑（每个团队至少有一条经验教训）"
    ((ERRORS++))
fi

echo ""

if [[ $ERRORS -gt 0 ]]; then
    echo -e "${RED}验证失败，共 $ERRORS 个错误${NC}"
    exit 1
fi

echo -e "${GREEN}验证通过！${NC}"
exit 0
