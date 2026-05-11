#!/bin/bash
# ============================================
# {{PROJECT_NAME}} — 流水线总控脚本
# 由 Harness Factory 自动生成 | {{TIMESTAMP}}
# ============================================

set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
QUEUE_FILE="$PROJECT_ROOT/input/queue.md"
LOG_FILE="$PROJECT_ROOT/logs/pipeline_log.md"
BATCH_SIZE={{BATCH_SIZE}}
MAX_RETRIES={{MAX_RETRIES}}
TIMEOUT_MINUTES={{TIMEOUT_MINUTES}}

# 工序定义（按执行顺序）
# 格式："stage_dir:upstream_stage|dependency_type"
# dependency_type: serial（等上游完成）/ parallel（可与上游并行）
STAGES=(
{{STAGES_ARRAY}}
)

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# ============================================
# 工具函数
# ============================================

log() {
    local level="$1"
    local message="$2"
    local timestamp=$(date "+%Y-%m-%d %H:%M:%S")
    echo "| $timestamp | $$ | $level | $message |" >> "$LOG_FILE"
    case "$level" in
        INFO)  echo -e "${GREEN}[INFO]${NC} $message" ;;
        WARN)  echo -e "${YELLOW}[WARN]${NC} $message" ;;
        ERROR) echo -e "${RED}[ERROR]${NC} $message" ;;
    esac
}

check_abort() {
    if grep -q "ABORT: true" "$QUEUE_FILE"; then
        log "WARN" "收到终止信号，流水线退出"
        exit 0
    fi
}

get_pending_tasks() {
    grep "|.*|.*|.*| PENDING |" "$QUEUE_FILE" | head -n "$BATCH_SIZE" || true
}

update_task_status() {
    local task_id="$1"
    local old_status="$2"
    local new_status="$3"
    local note="${4:-}"

    sed -i '' "s/| $task_id |.*| $old_status |/| $task_id | TODO | $new_status |/" "$QUEUE_FILE" 2>/dev/null || true
    log "INFO" "任务 $task_id: $old_status → $new_status $note"
}

check_stage_done() {
    local task_id="$1"
    local stage_dir="$2"
    local output_dir="$PROJECT_ROOT/processing/$stage_dir/output"

    if ls "$output_dir/${task_id}_"*.md 2>/dev/null | grep -v "_error.md\|_quality.md" > /dev/null 2>&1; then
        return 0
    else
        return 1
    fi
}

check_stage_failed() {
    local task_id="$1"
    local stage_dir="$2"
    local output_dir="$PROJECT_ROOT/processing/$stage_dir/output"

    if [ -f "$output_dir/${task_id}_FAILED.md" ]; then
        return 0
    else
        return 1
    fi
}

# ============================================
# 主循环
# ============================================

main() {
    log "INFO" "===== 流水线启动 ====="
    log "INFO" "项目: {{PROJECT_NAME}}"
    log "INFO" "批量上限: $BATCH_SIZE"
    log "INFO" "重试上限: $MAX_RETRIES"

    while true; do
        check_abort

        local pending=$(get_pending_tasks)
        if [ -z "$pending" ]; then
            log "INFO" "无待处理任务，流水线空闲"
            sleep 10
            continue
        fi

        log "INFO" "发现待处理任务，开始处理批次"

        echo "$pending" | while IFS='|' read -r _ task_id priority input status stage retries created updated note; do
            task_id=$(echo "$task_id" | xargs)
            [ -z "$task_id" ] && continue

            log "INFO" "开始处理任务: $task_id"

            for stage_def in "${STAGES[@]}"; do
                check_abort

                IFS=':' read -r stage_dir upstream <<< "$stage_def"

                if check_stage_done "$task_id" "$stage_dir"; then
                    log "INFO" "  工序 $stage_dir 已完成，跳过"
                    continue
                fi

                if check_stage_failed "$task_id" "$stage_dir"; then
                    log "WARN" "  工序 $stage_dir 之前失败，检查重试次数"
                    # 重试逻辑由子工序的 CLAUDE.md 控制
                    continue
                fi

                log "INFO" "  执行工序: $stage_dir"

                # 调用 Claude Code 执行子工序
                # 实际执行方式取决于部署环境
                echo "  [TODO] 在此处调用 Claude Code 子工序: $stage_dir"
                echo "  输入: $PROJECT_ROOT/processing/${upstream:-input/raw}/output/"
                echo "  输出: $PROJECT_ROOT/processing/$stage_dir/output/"

            done

            log "INFO" "任务 $task_id 处理完成"
        done

        log "INFO" "批次处理完成，继续轮询"
        sleep 5
    done
}

main "$@"
