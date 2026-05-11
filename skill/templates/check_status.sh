#!/bin/bash
# ============================================
# {{PROJECT_NAME}} — 流水线状态检查脚本
# 由 Harness Factory 自动生成 | {{TIMESTAMP}}
# ============================================

PROJECT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
QUEUE_FILE="$PROJECT_ROOT/input/queue.md"

echo "=========================================="
echo " {{PROJECT_NAME}} 流水线状态"
echo " 检查时间: $(date '+%Y-%m-%d %H:%M:%S')"
echo "=========================================="
echo ""

# 检查是否被终止
if grep -q "ABORT: true" "$QUEUE_FILE" 2>/dev/null; then
    echo "⚠️  流水线已收到终止信号 (ABORT: true)"
    echo ""
fi

# 统计各状态任务数
echo "━━━ 任务状态统计 ━━━"
echo ""
printf "  %-20s %s\n" "状态" "数量"
printf "  %-20s %s\n" "--------------------" "-----"

for status in PENDING IN_PROGRESS DONE IN_REVIEW APPROVED REJECTED QUALITY_FAILED ERROR PUBLISHED SKIP; do
    count=$(grep -c "|.*|.*|.*| $status |" "$QUEUE_FILE" 2>/dev/null || echo 0)
    if [ "$count" -gt 0 ] 2>/dev/null; then
        printf "  %-20s %d\n" "$status" "$count"
    fi
done

echo ""
echo "━━━ 任务详情 ━━━"
echo ""

# 打印队列
if [ -f "$QUEUE_FILE" ]; then
    grep "^|" "$QUEUE_FILE" | head -n 20
else
    echo "  队列文件不存在: $QUEUE_FILE"
fi

echo ""
echo "━━━ 各工序产物统计 ━━━"
echo ""

for stage_dir in processing/*/output/; do
    if [ -d "$stage_dir" ]; then
        stage_name=$(echo "$stage_dir" | sed 's|processing/||' | sed 's|/output/||')
        file_count=$(ls "$stage_dir" 2>/dev/null | wc -l | xargs)
        echo "  $stage_name: $file_count 个文件"
    fi
done

echo ""
echo "━━━ 审核队列 ━━━"
echo ""

if [ -f "$PROJECT_ROOT/review/review_queue.md" ]; then
    grep "^|" "$PROJECT_ROOT/review/review_queue.md" 2>/dev/null | head -n 10 || echo "  审核队列为空"
else
    echo "  审核队列文件不存在"
fi

echo ""
echo "=========================================="
echo " 详细日志: logs/pipeline_log.md"
echo "=========================================="
