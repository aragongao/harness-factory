#!/bin/bash
# ============================================
# Harness Factory Demo — 日志分析报告工厂
# 引导脚本（不实际调用 Claude Code）
# ============================================

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m'

echo ""
echo -e "${BOLD}============================================${NC}"
echo -e "${BOLD}  Harness Factory Demo — 日志分析报告工厂${NC}"
echo -e "${BOLD}============================================${NC}"
echo ""

# 检查 Claude Code
echo -e "${CYAN}[1/4]${NC} 检查环境..."
if command -v claude &> /dev/null; then
    echo -e "  ${GREEN}✓${NC} Claude Code 已安装: $(claude --version 2>/dev/null || echo 'OK')"
else
    echo -e "  ${YELLOW}⚠${NC}  Claude Code 未安装"
    echo "  安装方法: npm install -g @anthropic-ai/claude-code"
    echo ""
fi

# 展示目录结构
echo ""
echo -e "${CYAN}[2/4]${NC} Demo 目录结构:"
echo ""
tree -L 2 "$(dirname "$0")" 2>/dev/null || find "$(dirname "$0")" -maxdepth 2 -not -path '*/\.*' | sort | sed 's|[^/]*/|  |g'

# 展示任务队列
echo ""
echo -e "${CYAN}[3/4]${NC} 任务队列 (input/queue.md):"
echo ""
head -15 "$(dirname "$0")/input/queue.md"

# 使用指引
echo ""
echo -e "${CYAN}[4/4]${NC} 使用指引:"
echo ""
echo -e "  ${BOLD}方式一：直接查看预生成报告${NC}"
echo "    ls output/reports/"
echo "    cat output/reports/TASK-001_final.md"
echo ""
echo -e "  ${BOLD}方式二：用 Claude Code 跑单个任务${NC}"
echo "    cd $(dirname "$0")"
echo "    claude --print \"按 .claude/sub/01_standardize/CLAUDE.md 处理 input/raw/TASK-001.md\""
echo ""
echo -e "  ${BOLD}方式三：创建你自己的工厂${NC}"
echo "    cp -r ../skill/ ~/.claude/skills/harness-factory/"
echo "    claude"
echo "    > /harness-factory my-project"
echo ""
echo -e "  ${BOLD}方式四：直接编辑中间产物${NC}"
echo "    # 所有 processing/ 和 output/ 下的 .md 文件都可以直接编辑"
echo "    # Agent 只会读取最新版本，不会覆盖人工修改（遵循最后一行生效原则）"
echo ""

echo -e "${GREEN}============================================${NC}"
echo -e "${GREEN}  Demo 工厂就绪。开始探索吧！${NC}"
echo -e "${GREEN}============================================${NC}"
