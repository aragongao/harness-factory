# {{PROJECT_NAME}} — 全局 Harness 行为约束

> 此文件由 Harness Factory 自动生成 | 生成时间：{{TIMESTAMP}}

---

## 核心心法

> **不要试图优化模型的行为，设计让模型不容易出错的环境。**

此文件定义流水线中所有 Agent 必须遵守的全局约束。各子工序的 CLAUDE.md 是对本文件的细化。

---

## 一、前置护栏（防止坏料进产线）

| 规则 | 说明 |
|------|------|
| 输入必须校验 | 每个工序开始前，校验输入文件是否包含所有必需字段 |
| 格式必须符合 | 不符合约定的输入不进下一工序 |
| 拒收必须记录 | 输入不合法时，写入 `_error.md` 说明原因 |

**输入校验清单：**

{{INPUT_VALIDATION_RULES}}

---

## 二、过程护栏（防止工序跑偏）

| 规则 | 说明 |
|------|------|
| 幂等执行 | 已完成的文件跳过不重做（检查产物是否已存在） |
| 重试上限 | 每个工序最多重试 **{{MAX_RETRIES}}** 次 |
| 超时控制 | 单次处理超过 **{{TIMEOUT_MINUTES}}** 分钟则终止并报警 |
| 并发控制 | 写文件前加锁（`.lock` 文件），避免并发写冲突 |
| 编造禁止 | 不确定的信息必须标注「**待确认**」，严禁编造数据 |

**并发控制实现：**
```bash
# 写文件前
while [ -f "target_file.md.lock" ]; do sleep 3; done
touch "target_file.md.lock"
# 写入操作...
rm "target_file.md.lock"
```

---

## 三、后置护栏（防止不良品出厂）

| 规则 | 说明 |
|------|------|
| 自动质检 | 每个工序完成后执行自检清单，逐项打分 |
| 质检闭环 | 不达标 → 退回重做（最多 {{MAX_RETRIES}} 次） → 仍不达标 → 标记 FAILED |
| 人工门禁 | {{REVIEW_GATES_DESC}} |
| 审计追溯 | 全链路日志 append-only，每条状态变更可追溯 |

---

## 四、文件命名规范

| 类型 | 路径 | 说明 |
|------|------|------|
| 任务队列 | `input/queue.md` | 流水线任务状态机 |
| 原始输入 | `input/raw/{task_id}.md` | 待加工的原始数据 |
| 工序产物 | `processing/{stage}/output/{task_id}_{stage}.md` | 各工序输出文件 |
| 质检报告 | `processing/{stage}/output/{task_id}_quality.md` | 自检清单执行结果 |
| 错误记录 | `processing/{stage}/output/{task_id}_error.md` | 失败原因 |
| 审核队列 | `review/review_queue.md` | 待人工审核的产物 |
| 驳回记录 | `review/rejected/{task_id}.md` | 驳回原因 |
| 已发布 | `output/reports/{task_id}_final.md` | 最终产出 |
| 流水线日志 | `logs/pipeline_log.md` | append-only 操作日志 |
| 通信日志 | `logs/communication_log.md` | 工序间数据传递日志 |

---

## 五、模板硬约束

所有 Agent 的输出必须使用约定的 markdown 模板（参考 `CLAUDE.md` 中的模板定义）。

**关键字段不可省略**：
{{REQUIRED_OUTPUT_FIELDS}}

**格式要求**：
- 表格字段与模板严格对齐
- 确值为空的字段填 `N/A`
- 不确定的信息标注「待确认」

---

## 六、经验积累

{{EXPERIENCE_RULES}}
