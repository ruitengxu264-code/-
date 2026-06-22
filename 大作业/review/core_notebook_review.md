# 主体 Notebook 审查说明

生成日期：2026-06-10  
审查对象：`notebooks/integrated_assignment_DGP_estimators_MC_theory.ipynb`

## 1. 本次做了什么

根据“先不等论文，完成 DGP + 单次估计 + Monte Carlo + 理论推导”的要求，我新增了一个一体化 Stata Notebook：

```text
notebooks/integrated_assignment_DGP_estimators_MC_theory.ipynb
```

Notebook 包含四个主体部分：

1. DGP：保留 A-D 四个交错处理场景。
2. 单次估计：实现 TWFE、静态 PSM-DID、滚动 PSM-DID、SDID-lite、CS-style `ATT(g,t)`、SA-style event aggregation、BJS-style imputation。
3. Monte Carlo：提供 `run_mc` 程序，输出 Bias、RMSE、MAE、覆盖率、平均标准误和 Monte Carlo 标准差。
4. 理论推导：写入 Callaway-Sant'Anna `ATT(g,t)` 识别证明，并说明 A-D 场景与识别假设的关系。

## 2. 实现过程

### 2.1 先检查 Stata 命令

我先运行 `code/tests/check_stata_commands.do` 检查外部命令：

| 命令 | 状态 |
| --- | --- |
| `reghdfe` | 可用 |
| `bacondecomp` | 缺失 |
| `eventstudyinteract` | 缺失 |
| `csdid` | 缺失 |
| `did_imputation` | 缺失 |
| `sdid` | 缺失 |
| `psmatch2` | 缺失 |

因此 Notebook 没有直接依赖缺失包，而是先实现内置 Stata fallback。

### 2.2 写结构测试

新增：

```text
code/tests/test_integrated_notebook.py
```

它检查 Notebook 是否包含：

- `# 大作业主体`
- `## 1. DGP`
- `## 2. 单次估计`
- `## 3. Monte Carlo`
- `## 4. 理论推导`
- `sim_staggered_panel`
- `estimate_all_methods`
- `run_mc`

它还会把带 `EXPORT_TO_STATA_TEST` 标记的 Stata 代码单元导出为：

```text
output/tables/integrated_notebook_export.do
```

### 2.3 修复中文编码

第一次生成 Notebook 时，PowerShell 管道把 Markdown 中文写成问号。随后我修复了 Markdown 单元，保留 Stata 代码不变，并重新运行结构测试确认中文标题存在。

### 2.4 修复 BJS fallback

第一次 Stata quick check 中，`BJS_impute` 结果为空。原因是 `areg ... if D==0` 后的 `predict, xbd` 没有对已处理观测生成可用反事实预测。

我将 BJS fallback 改为：

1. 对每个 cohort-time 单元取处理前基期 `g-1`。
2. 使用 clean controls 的平均 untreated change 作为反事实变化。
3. 对 treated cohort 的观测变化减去该反事实变化。
4. 按 treated cell size 聚合。

复验后，`BJS_impute` 不再为空。

## 3. 为什么这样做

### 3.1 先做 fallback，而不是等待装包

当前环境缺少多数现代 DID 和匹配命令。如果直接写官方命令，Notebook 在当前机器上会中断。fallback 版本能保证主体逻辑先跑通，也便于后续替换为官方命令。

### 3.2 单次估计和 Monte Carlo 放在同一 Notebook

用户要求写到一个 `.ipynb` 文件中。把 DGP、估计器、Monte Carlo 和理论推导放在同一个 Notebook，可以让审查顺序清楚：先读 DGP，再看单次估计，再看 Monte Carlo，最后看理论解释。

### 3.3 quick check 不等于正式 Monte Carlo

自动验收只运行 `reps(2)`，目的是确认程序链条没有断。正式作业要求的 `reps(1000)` 已写入 Notebook 的正式入口，但尚未执行。这样可以避免每次测试都长时间运行，同时保留正式复现路径。

## 4. 当前验证证据

结构测试：

```text
exported 5 Stata cells to output/tables/integrated_notebook_export.do
```

Stata 批处理：

```text
stata_exit=0
```

单次估计输出：

```text
output/tables/single_run_methods_B.csv
```

Monte Carlo quick check 输出：

```text
output/tables/mc_raw_quick.csv
output/tables/mc_summary_quick.csv
```

## 5. 审查时需要注意

1. `CS_ATTgt`、`SA_event` 和 `BJS_impute` 是内置 fallback，不是官方外部包命令。
2. `SA_event` 当前和 `CS_ATTgt` 使用同一批 cohort-time ATT，只是解释为事件时间聚合入口；后续如果安装 `eventstudyinteract`，应替换为官方 Sun-Abraham 实现。
3. `SDID_lite` 是预趋势调整 DID，不是官方 `sdid` 的权重优化版本。
4. 当前 Monte Carlo 只做了 `reps(2)` quick check。正式提交前必须运行 `reps(1000)` 或明确说明未运行原因。
5. 由于论文复现尚未确定，Notebook 暂不包含论文数据部分。

## 6. 建议下一步

优先选择：

1. 如果接受 fallback：直接运行 Notebook 中正式 Monte Carlo 单元，将 `reps(1000)` 输出保存为 formal 文件。
2. 如果课程要求必须使用官方命令：先安装缺失包，再把 fallback 单元替换为官方命令版本。

