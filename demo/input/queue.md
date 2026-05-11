# harness-log-analyzer — 任务队列

> 生成时间：2026-05-10 | Harness Factory Demo

---

## 控制指令

`ABORT: false`

---

## 任务列表

| 任务ID | 优先级 | 输入文件 | 当前状态 | 当前工序 | 重试次数 | 创建时间 | 更新时间 | 备注 |
|--------|--------|----------|----------|----------|----------|----------|----------|------|
| TASK-001 | NORMAL | input/raw/TASK-001.md | PENDING | - | 0 | 2026-05-10 10:00 | 2026-05-10 10:00 | API超时日志 |
| TASK-002 | HIGH | input/raw/TASK-002.md | PENDING | - | 0 | 2026-05-10 10:05 | 2026-05-10 10:05 | 错误率波动 |
| TASK-003 | NORMAL | input/raw/TASK-003.md | PENDING | - | 0 | 2026-05-10 10:10 | 2026-05-10 10:10 | 部署故障 |

---

## 状态说明

| 状态 | 含义 | 下一步 |
|------|------|--------|
| PENDING | 等待处理 | → IN_PROGRESS |
| IN_PROGRESS | 正在处理 | → DONE / QUALITY_FAILED / ERROR |
| DONE | 处理完成 | → IN_REVIEW |
| IN_REVIEW | 等待人工审核 | → APPROVED / REJECTED |
| APPROVED | 审核通过 | → PUBLISHED |
| REJECTED | 审核驳回 | → PENDING |
| QUALITY_FAILED | 质检不通过 | → PENDING（人工介入后） |
| ERROR | 系统错误 | → PENDING（人工介入后） |
| PUBLISHED | 已发布 | 终态 |
| SKIP | 跳过 | 终态 |

## 工序顺序

01_standardize → 02_report → 03_quality → 04_review
