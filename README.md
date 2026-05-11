# Harness Factory

> 不要优化模型的行为，设计让模型不容易出错的环境。
>
> 一键搭建 Claude Code 驱动的多 Agent 批处理流水线。

![License MIT](https://img.shields.io/badge/License-MIT-blue)
![Status Alpha](https://img.shields.io/badge/Status-Alpha-orange)

---

## 这解决什么问题？

你每天处理大量格式相同但内容不同的分析任务——服务日志、客服工单、数据报表、代码审查。传统方式一个个做，效率低、质量不稳定、经验留不下来。

Harness Factory 让你用 **4 轮对话** 搭建一条自动化流水线：AI Agent 按固定工序批量处理，文件协议传递数据，质量门禁保证输出，人工只在关键节点把关。

**核心方法：** 优化环境，不优化 Prompt。

## 5 分钟跑通 Demo

```bash
git clone https://github.com/aragongao/harness-factory.git
cd harness-factory/demo
chmod +x demo.sh
./demo.sh
```

Demo 是一个**日志分析报告工厂**，包含 3 份真实服务日志输入和 3 份预生成的完整诊断报告。跑完后查看：

```bash
cat output/reports/TASK-001_final.md
```

你会看到一份结构化的诊断报告——问题摘要、严重度评级（P1）、根因分析、改进建议、质检通过记录。

## 流水线架构

```
input/raw/    →  01_standardize  →  02_report  →  03_quality  →  04_review  →  output/
   原始数据        标准化            报告生成       自动质检       人工审核       终稿
```

三大设计模式：

1. **Agent 编排 Agent**：总控只做调度，不执行业务逻辑；子工序各自独立上下文，互不污染
2. **文件即协议**：Agent 之间不直接调用，通过 Markdown 文件交换数据——人可以随时打开编辑
3. **质量门禁流水线**：自检清单 → 不通过就退回重做 → 人在关键节点把关

## 用 Skill 创建你自己的工厂

```bash
# 1. 安装 skill（需要 Claude Code）
cp -r skill/ ~/.claude/skills/harness-factory/

# 2. 启动 Claude Code
claude

# 3. 运行 skill
> /harness-factory my-factory
```

Skill 会通过 4 轮对话收集信息：

| 轮次 | 收集内容 |
|------|----------|
| 1 | 业务场景、输入源、输出物、日均处理量 |
| 2 | 工序数量和每个工序的输入→输出契约（支持 N 个） |
| 3 | 每个工序的质检标准和人工审核节点 |
| 4 | 确认汇总 → 一键生成完整工程 |

生成物包含：目录结构、总控/子工序 Agent 配置、通信协议、质检清单、控制脚本、执行日志。

## Demo 工厂详情

场景：运维团队日志分析报告工厂。

| 工序 | 做什么 | 输入 | 输出 | 质检标准 |
|------|--------|------|------|----------|
| 01_standardize | 原始日志 → 结构化数据 | raw/*.md | 标准化字段表 | 行解析完整、级别正确 |
| 02_report | 结构化数据 → 诊断报告 | 标准化数据 | 报告草稿 | 摘要清晰、评级合理、无编造 |
| 03_quality | 逐项质检 | 报告草稿 | 质检评分 | 10 分制，≥ 8 分通过 |
| 04_review | 人工审核 + 发布 | 质检通过的报告 | 终稿 | 人工判断 |

## 加入社群

<!-- 扫码加群 -->

用了有问题？想定制自己的工厂？进群聊。

## License

MIT
