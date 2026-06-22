# 期末展示项目

本文件夹用于集中保存经济与商务实证研究方法课程的期末展示材料。

当前阶段: 已确定论文并进入复现与扩展阶段。

最终论文: Autor, Dorn and Hanson (2013, AER), "The China Syndrome: Local Labor Market Effects of Import Competition in the United States"。

## 目录结构

| 路径 | 用途 |
|---|---|
| `paper_selection.md` | 候选顶刊论文选择备忘录 |
| `notebooks/00_project_review.ipynb` | 审查项目工作流和候选论文的 Jupyter notebook |
| `notebooks/01_research_memo.ipynb` | 复现前的研究判断、怀疑和展示主线 |
| `notebooks/02_data_inventory.ipynb` | 数据包结构、代码入口和变量审计 |
| `notebooks/03_replication_audit.ipynb` | Stata 复现日志和核心输出表审计 |
| `notebooks/04_extensions.ipynb` | shift-share、基期平衡和异质性扩展审查 |
| `logs/worklog.md` | 操作日志, 记录检索、文件创建、代码运行和验证 |
| `ai_disclosure/ai_workflow_appendix.md` | AI 使用披露与审计附录草稿 |
| `data/README.md` | 数据来源与 replication package 状态记录 |
| `output/README.md` | 后续表格、图片和展示材料的输出说明 |

## 课程要求摘要

课程网页强调: 期末项目需要同时评估研究问题、方法实现与 AI 工作流透明度。使用 AI 时, 需要保留审计轨迹, 并说明使用了哪些工具、用于哪些任务、采纳和修正了哪些输出, 以及最终如何验证。

相关课程页面:

- 课程首页: https://zhiyuanryanchen.github.io/empirical-methods/
- 课程大纲: https://zhiyuanryanchen.github.io/empirical-methods/syllabus.html
- 课程资源页: https://zhiyuanryanchen.github.io/empirical-methods/resources.html

## 当前工作流

1. 用 `01_research_memo.ipynb` 先写自己的研究判断和怀疑。
2. 用 `02_data_inventory.ipynb` 审计 replication package。
3. 用 Stata 16 SE 运行作者核心 `.do` 文件, 输出到 `output/tables/` 和 `output/checks/`。
4. 用 `04_extensions.ipynb` 审查三个自有扩展: 行业集中度、基期平衡、异质性。
5. 将最终 PPT 和展示材料保存到 `output/slides/`。
6. 持续更新 `logs/worklog.md` 和 `ai_disclosure/ai_workflow_appendix.md`。

## 下一步

建议按顺序打开 `notebooks/01_research_memo.ipynb`, `02_data_inventory.ipynb`, `03_replication_audit.ipynb`, `04_extensions.ipynb`。PPT 草稿位于 `output/slides/`。
