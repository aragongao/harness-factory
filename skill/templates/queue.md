# {{PROJECT_NAME}} — 任务队列

> 此文件由 Harness Factory 自动生成 | 生成时间：{{TIMESTAMP}}

---

## 控制指令

<!-- 
  需要终止流水线时，将 ABORT 改为 true
  正常运行时保持 false 
-->
`ABORT: false`

---

## 任务列表

| 任务ID | 优先级 | 输入文件 | 当前状态 | 当前工序 | 重试次数 | 创建时间 | 更新时间 | 备注 |
|--------|--------|----------|----------|----------|----------|----------|----------|------|
{{QUEUE_ITEMS}}

---

## 状态说明

| 状态 | 含义 | 谁设置 | 下一步 |
|------|------|--------|--------|
| PENDING | 等待处理 | 初始值/总控 | → IN_PROGRESS |
| IN_PROGRESS | 正在处理 | 总控 | → DONE / QUALITY_FAILED / ERROR |
| DONE | 处理完成 | 总控 | → IN_REVIEW（如有人审门禁）/ PUBLISHED |
| IN_REVIEW | 等待人工审核 | 总控 | → APPROVED / REJECTED |
| APPROVED | 审核通过 | 人工 | → PUBLISHED |
| REJECTED | 审核驳回 | 人工 | → PENDING（重置后重新处理） |
| QUALITY_FAILED | 质检不通过 | 总控 | → PENDING（人工介入后） |
| ERROR | 系统错误 | 总控 | → PENDING（人工介入后） |
| PUBLISHED | 已发布 | 总控 | 终态 |
| SKIP | 跳过 | 人工 | 终态 |

## 工序顺序

{{STAGE_ORDER}}

## 使用示例

### 添加新任务

在任务列表下方追加新行：

```
| TASK-004 | NORMAL | input/raw/004.md | PENDING | - | 0 | 2026-01-01 11:00 | 2026-01-01 11:00 | |
```

### 手动重置任务

将任务状态从 `ERROR` 或 `QUALITY_FAILED` 改为 `PENDING`，并重置重试次数为 0。

### 手动跳过任务

将任务状态改为 `SKIP`。
