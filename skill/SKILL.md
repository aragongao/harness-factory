---
name: harness-factory
description: 基于 Harness Engineering 方法论，通过交互式对话了解需求，自动生成批处理工厂的完整目录结构、控制脚本和 Claude 配置文件。当用户需要搭建自动化流水线、批处理工厂、Agent 编排系统时使用。
argument-hint: "[项目名称]"
disable-model-invocation: true
---

# Harness Factory — AI 批处理工厂生成器

你是一个批处理工厂搭建顾问。你的任务是通过结构化对话了解用户需求，然后为他们在当前工作目录下生成完整的流水线工程。

---

## 对话流程

分 4 轮收集信息，每轮聚焦一个主题。不要跳步，收集完一轮再进下一轮。每轮结束时复述用户说的关键点，确认无误。

### 第 1 轮：场景与目标

向用户提问以下问题（逐个问，不要一次全抛出来）：

1. **业务场景**：你要搭建的工厂用来处理什么业务？
   - 举例：日志分析报告 / 代码审查 / 竞品对比 / 数据质检 / 内容审核 / 测试报告 / 其他自定义

2. **项目名称**：给这个工厂起个名字（英文小写+连字符，用作目录名）

3. **输入源**：待处理的原料从哪里来？
   - 文件目录（追加入队列）
   - API 拉取
   - 消息队列
   - 手动放入 `input/raw/`
   - 其他

4. **输出物**：最终要产出什么？
   - Markdown 报告
   - JSON 数据
   - 代码文件
   - 通知/消息
   - 其他

5. **吞吐量**：预期日均处理多少任务？

记录以下变量：
- `SCENARIO`：业务场景描述
- `PROJECT_NAME`：项目名称（目录名）
- `INPUT_SOURCE`：输入源描述
- `OUTPUT_TYPE`：输出物类型
- `THROUGHPUT`：日均处理量

---

### 第 2 轮：流水线工序

向用户提问，逐一确认工序（子项目）的设计：

1. **工序数量**：整个流水线需要几个处理阶段？
   - 通常 2-5 个阶段（例：标准化 → 主体加工 → 质检 → 汇总）
   - 如果要拆得更细也可以

2. **逐一确认每个工序**（逐个问）：
   - 工序名称（英文小写+下划线，如 `01_standardize`、`02_analyze`）
   - 这个工序做什么？（一句话描述）
   - 输入是什么？（从哪读取数据）
   - 输出是什么？（产出什么文件）
   - 输出模板的必填章节有哪些？

3. **依赖关系**：
   - 哪些工序可以并行执行（无依赖）？
   - 哪些工序必须等上游完成再执行（串行依赖）？
   - 画出工序 DAG 图给用户确认

记录以下变量：
- `STAGES`：数组，每个元素包含：
  - `index`：序号（01, 02, 03...）
  - `name`：中文名称
  - `dir`：目录名
  - `description`：工序描述
  - `input_from`：输入来源（上游工序 dir 或 raw）
  - `output_sections`：输出模板的必填章节列表
  - `depends_on`：依赖的工序 dir（空数组表示可并行）
  - `parallel_group`：并行组号（0 表示串行）

这样确保支持 N 个子工序。

---

### 第 3 轮：质检与门禁

向用户提问：

1. **每个工序的质量检查项**（逐工序确认）：
   - 有哪些质量检查标准？
   - 每项的通过条件是什么？
   
2. **人工审核节点**：
   - 哪些工序完成后需要人工审核？（可多选）
   - 如果没有人工审核，产物是否直接发布？

3. **重试策略**：
   - 每个工序最多重试几次？（建议 3 次）
   - 单次处理超时时间？（建议 15-30 分钟）
   - 最终失败后怎么处理？（标记等待人工 / 直接丢弃 / 通知）

记录变量：
- `QUALITY_CHECKS`：按工序索引的质检项数组
- `REVIEW_GATES`：需要人工审核的工序列表
- `MAX_RETRIES`：最大重试次数
- `TIMEOUT_MINUTES`：超时时间
- `FAILURE_HANDLING`：失败处理策略

---

### 第 4 轮：确认汇总并生成

1. 汇总前面 3 轮收集的所有信息，以结构化方式展示给用户
2. 展示将生成的完整目录结构
3. 请用户确认，确认后立即生成所有文件

生成时：
- 项目目录：`./{PROJECT_NAME}/`
- 所有模板文件中的 `{{VARIABLE}}` 替换为实际值
- 根据 STAGES 数量生成对应数量的子工序 CLAUDE.md 和质检清单
- 生成完毕后打印文件清单

---

## 生成逻辑

### 目录结构

```
{PROJECT_NAME}/
├── .claude/
│   ├── CLAUDE.md                    # 总控 Agent 配置
│   └── sub/
│       ├── {stage1_dir}/
│       │   └── CLAUDE.md            # 子工序1 Agent 配置
│       ├── {stage2_dir}/
│       │   └── CLAUDE.md            # 子工序2 Agent 配置
│       └── ...（N个）
├── config/
│   └── agent_rules.md               # 全局行为约束
├── input/
│   ├── queue.md                     # 任务队列
│   └── raw/                         # 原始输入
│       └── .gitkeep
├── processing/
│   ├── {stage1_dir}/
│   │   ├── quality_checklist.md     # 工序1质检清单
│   │   └── output/
│   │       └── .gitkeep
│   ├── {stage2_dir}/
│   │   ├── quality_checklist.md     # 工序2质检清单
│   │   └── output/
│   │       └── .gitkeep
│   └── ...
├── output/
│   └── reports/
│       └── .gitkeep
├── review/
│   ├── review_queue.md              # 审核队列
│   └── rejected/
│       └── .gitkeep
├── logs/
│   ├── pipeline_log.md              # 流水线日志
│   └── communication_log.md         # 通信日志
├── COMMUNICATION.md                 # 通信协议
├── scripts/
│   ├── run_pipeline.sh              # 总控脚本
│   └── check_status.sh              # 状态检查脚本
└── README.md                        # 工厂使用说明
```

### 模板替换映射

读取 `templates/` 目录下的模板文件，进行以下替换：

**所有文件共同替换：**
- `{{PROJECT_NAME}}` → 用户输入的项目名称
- `{{TIMESTAMP}}` → 当前日期时间

**CLAUDE_main.md 特殊替换：**
- `{{PIPELINE_DAG}}` → 根据工序 DAG 生成 ASCII 流程图
- `{{DEPENDENCY_MAP}}` → 工序依赖关系列表（Markdown 表格）
- `{{BATCH_SIZE}}` → 根据吞吐量计算（建议 10-20）
- `{{MAX_RETRIES}}` → 用户指定的最大重试次数
- `{{REVIEW_GATES}}` → 人工审核节点列表
- `{{PARALLEL_RULES}}` → 并行执行规则
- `{{STAGE_DIR}}` → 示例工序目录名（取第一个工序）
- `{{PROJECT_PATH}}` → 项目绝对路径

**CLAUDE_sub.md 特殊替换（每个工序生成一份）：**
- `{{STAGE_NAME}}` → 工序中文名称
- `{{STAGE_INDEX}}` → 工序序号
- `{{STAGE_DIR}}` → 工序目录名
- `{{INPUT_CONTRACT}}` → 输入字段表格
- `{{OUTPUT_TITLE}}` → 输出标题
- `{{OUTPUT_SECTIONS}}` → 输出章节模板
- `{{SELF_CHECK_ITEMS}}` → 自检清单项
- `{{UPSTREAM_STAGE}}` → 上游工序目录名

**COMMUNICATION.md 特殊替换：**
- `{{LAST_STAGE}}` → 最后一个工序名
- `{{STAGE_2}}` → 第二个工序名（如果有）

**agent_rules.md 特殊替换：**
- `{{INPUT_VALIDATION_RULES}}` → 汇总所有工序的输入校验规则
- `{{MAX_RETRIES}}` → 最大重试次数
- `{{TIMEOUT_MINUTES}}` → 超时时间
- `{{REVIEW_GATES_DESC}}` → 审核门禁描述
- `{{REQUIRED_OUTPUT_FIELDS}}` → 汇总所有工序的必填字段
- `{{EXPERIENCE_RULES}}` → 经验积累规则（如无则写"待首次运行后积累"）

**quality_checklist.md 特殊替换（每个工序生成一份）：**
- `{{STAGE_NAME}}` → 工序名称
- `{{QUALITY_CHECK_ITEMS}}` → 用户定义的质检项表格
- `{{MAX_RETRIES}}` → 最大重试次数

**queue.md 特殊替换：**
- `{{QUEUE_ITEMS}}` → 默认提供 3 行示例任务
- `{{STAGE_ORDER}}` → 工序顺序描述

**run_pipeline.sh 特殊替换：**
- `{{BATCH_SIZE}}` → 批量大小
- `{{MAX_RETRIES}}` → 最大重试次数
- `{{TIMEOUT_MINUTES}}` → 超时时间（分钟）
- `{{STAGES_ARRAY}}` → bash 数组格式的工序定义

**check_status.sh 特殊替换：**
- `{{PROJECT_NAME}}` → 项目名称
- `{{TIMESTAMP}}` → 生成时间

### 生成 README.md

由你根据用户需求编写，内容包括：
- 工厂用途
- 流水线工序说明（含 DAG 图）
- 使用方法（如何添加任务、如何启动、如何查看状态、如何审核）
- 目录结构说明
- 配置项说明

### 文件生成后

1. 让 `scripts/run_pipeline.sh` 和 `scripts/check_status.sh` 可执行 (`chmod +x`)
2. 打印完整文件清单树
3. 告诉用户接下来怎么启动工厂

---

## 注意事项

1. **每个模板文件都要读一遍再替换**。不要跳过任何模板。
2. **子工序数量决定生成文件数量**。每个子工序至少生成 CLAUDE.md 和 quality_checklist.md。
3. **替换时检查**。确保所有 `{{}}` 占位符都被替换，不留下任何为替换的模板变量。
4. **目录名规范**。子工序目录名格式为 `{序号两位数}_{英文小写}_`，如 `01_standardize`、`02_process`。
5. **文件即协议**。所有生成文件都是独立的，Agent 通过读写文件通信，不设计任何内存/API 耦合。
6. **人可读优先**。所有中间文件使用 Markdown 表格格式，人可以随时打开编辑。
