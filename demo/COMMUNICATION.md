# harness-log-analyzer — 工序间通信协议

> 生成时间：2026-05-10 | Harness Factory Demo

---

## 核心原则：文件即协议

Agent 之间**不直接调用**，所有信息交换通过文件系统完成。

```
总控 Agent
    │
    ├── 读/写 → input/queue.md（任务状态）
    ├── 写 ──→ logs/pipeline_log.md（操作日志）
    │
    └── 分发 ──→ 01_standardize ──写──→ processing/01_standardize/output/
                                        │
                                        └──读──→ 02_report ──写──→ processing/02_report/output/
                                                                      │
                                                                      └──读──→ 03_quality ──写──→ processing/03_quality/output/
                                                                                            │
                                                                                            └──读──→ 04_review ──写──→ output/reports/
```

## 通信拓扑

| 关系 | 方向 | 介质 | 内容 |
|------|------|------|------|
| 总控 → 01_standardize | 下发任务 | queue.md | 标记 IN_PROGRESS |
| 01_standardize → 02_report | 传递数据 | 文件系统 | standardized.md |
| 02_report → 03_quality | 传递数据 | 文件系统 | report.md |
| 03_quality → 04_review | 传递数据 | 文件系统 | quality_report.md |
| 04_review → 总控 | 回报结果 | queue.md | 更新最终状态 |

## 通信规则

1. **格式用 Markdown**：所有通信文件使用 Markdown 表格，人可读可编辑
2. **append-only 日志**：`logs/pipeline_log.md` 只追加不删除
3. **最后一行生效**：同一任务状态多次写入，以最新行为准
4. **并发写保护**：写入前检查 `.lock` 文件，存在则等待
5. **零耦合**：任何 Agent 可以随时重启，不影响已完成的产物

## 人如何介入

1. **查看进度**：打开 `input/queue.md`
2. **审核报告**：打开 `review/review_queue.md`
3. **驳回报告**：状态改为 `REJECTED`，在 `review/rejected/` 写原因
4. **修改中间产物**：直接编辑 `processing/` 下的 .md 文件
5. **终止流水线**：在 `input/queue.md` 写入 `ABORT: true`
6. **跳过任务**：状态改为 `SKIP`
