# 阶段一审查文件：交错处理 DGP

生成日期：2026-05-31  
审查范围：项目骨架、四场景数据生成过程、阶段一一键入口和自动自检。  
暂不审查：估计量实现、正式 Monte Carlo、理论推导全文、论文复现和最终 PDF 报告。

## 1. 请先确认的结论

当前阶段已经建立一个 `N=600`、`T=12` 的平衡面板生成器。每份数据包含 `7200` 行，处理批次为 `5`、`8`、`10`，并保留 never-treated 单位。四个场景共享同一接口：

```stata
sim_staggered_panel, scenario("A") seed(20260530) n(600) periods(12)
```

请重点判断：这四个场景能否支撑后续关于匹配、clean controls、动态效应和 TWFE 偏误的比较。

## 2. DGP 方程

令首次处理时期为：

```text
G_i in {0, 5, 8, 10}
```

其中 `G_i = 0` 表示 never-treated。处理状态为：

```text
D_it = 1{G_i > 0 and t >= G_i}
```

协变量和误差项：

```text
X_i1 ~ N(0, 1)
X_i2 ~ Bernoulli(0.45)
alpha_i ~ N(0, 0.8^2)
epsilon_it = 0.45 * epsilon_i,t-1 + nu_it
nu_it ~ N(0, 0.7^2)
lambda_t = 0.12 * t + 0.25 * sin(t / 2)
```

未处理潜在结果：

```text
Y_it(0) = alpha_i + lambda_t + 0.6 * X_i1 + 0.4 * X_i2
          + trend_component_it + epsilon_it
```

处理潜在结果和观测结果：

```text
Y_it(1) = Y_it(0) + tau_effect_it
Y_it    = Y_it(0) + D_it * tau_effect_it
```

## 3. 四个场景

| 场景 | 识别环境 | 处理分配和趋势 | 处理效应 |
| --- | --- | --- | --- |
| A | 基准情形 | 按随机分数四分位分批；`trend_component = 0` | 恒为 `2` |
| B | 匹配优势情形 | 分批分数依赖 `X_i1`、`X_i2`；趋势也依赖可观测协变量 | 恒为 `2` |
| C | 匹配局限情形 | 分批分数和趋势额外依赖不可观测 `u_confounder`；never-treated 压缩至 `5%` | 恒为 `2` |
| D | 动态异质性 | 分批分数沿用基于协变量的机制；趋势项为 `0` | 初始效应按 cohort 为 `2.4 / 1.8 / 1.2`，处理后按 `exp(-0.20 * event_time)` 衰减 |

## 4. 单次生成结果

随机种子固定为 `20260530`。当前摘要：

| 场景 | 观测数 | Never-treated | Cohort 5 | Cohort 8 | Cohort 10 | 已处理观测平均真实 ATT |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| A | 7200 | 150 | 150 | 150 | 150 | 2.0000 |
| B | 7200 | 150 | 150 | 150 | 150 | 2.0000 |
| C | 7200 | 30 | 210 | 210 | 150 | 2.0000 |
| D | 7200 | 150 | 150 | 150 | 150 | 1.2394 |

场景 D 的 `1.2394` 是对全部已处理观测求平均后的真实效应，不是单一事件时间或单一 cohort 的 ATT。正式 Monte Carlo 阶段需要把估计目标进一步拆分为总体 ATT、`ATT(g,t)` 和 event-time ATT。

## 5. 自动自检

已执行：

```stata
do "code/tests/test_dgp.do"
do "code/tests/test_run_all.do"
```

验证范围：

- [x] 四个场景均为 `600 x 12 = 7200` 行平衡面板。
- [x] `(unit, t)` 唯一。
- [x] 批次编码只允许 `0 / 5 / 8 / 10`。
- [x] 处理状态只进不退。
- [x] 观测结果满足 `Y = Y0 + tau`。
- [x] 场景 A、B、D 均有 `150` 个 never-treated 单位。
- [x] 场景 C 有 `30` 个 never-treated 单位。
- [x] 场景 B、C 的趋势项和场景 D 的动态效应均与设定一致。
- [x] `run_all.do` 能生成四份 `.dta` 数据和摘要表。

测试标记：

```text
DGP scenarios A-D passed.
Phase-one runner passed.
```

## 6. 文件地图

| 文件 | 用途 |
| --- | --- |
| `code/dgp.do` | 四场景生成器 |
| `code/run_all.do` | 阶段一一键入口 |
| `code/tests/test_dgp.do` | DGP 结构和场景断言 |
| `code/tests/test_run_all.do` | 输出文件断言 |
| `notebooks/01_dgp_design.ipynb` | 可阅读、可运行的 DGP 入口 |
| `report/report.md` | 最终报告骨架 |
| `ai-disclosure/ai_usage_log.md` | AI 使用记录 |

## 7. 我做了什么

这次实现严格限定在阶段一，没有提前编写估计器或运行正式 Monte Carlo。完成内容如下：

1. 阅读课程作业网页，提取 DGP 的最低要求：`N >= 500`、`T >= 10`、至少三个处理批次、至少两个协变量、动态效应、趋势异质性和四类场景。
2. 检查本地课程材料和上一份作业，确认你已经使用 Stata Jupyter Notebook，本机也已安装 Stata SE。因此沿用 Stata，避免额外切换语言。
3. 设计统一入口 `sim_staggered_panel`，使 A-D 四个场景只改变识别环境，不改变面板结构和调用方式。
4. 先写 `test_dgp.do`，运行后确认它因为 `code/dgp.do` 尚不存在而失败。
5. 编写 `code/dgp.do`，再次运行自检，确认四个场景均通过结构断言。
6. 先写 `test_run_all.do`，运行后确认它因为 `code/run_all.do` 尚不存在而失败。
7. 编写 `setup.do` 和 `run_all.do`，生成四份场景数据和摘要表，再运行自检确认通过。
8. 编写 `notebooks/01_dgp_design.ipynb`、`README.md` 和 AI 使用日志，提供人工复核入口。
9. 加强测试：除面板平衡和处理状态外，进一步断言场景 C 的 never-treated 数量，以及 B、C、D 的趋势和动态效应公式。
10. 为本次人工检查生成本审查文件和 PDF，并删除不属于阶段一审查范围的占位文件与可重建临时输出。

## 8. 为什么这样做

### 8.1 先锁定 DGP，不直接跑 1000 次模拟

正式 Monte Carlo 会消耗较长运行时间。一旦 DGP 的识别逻辑需要调整，已生成的大量结果都要作废。因此先用固定随机种子完成单次数据生成、自动断言和人工复核，返工成本最低。

### 8.2 使用统一生成器，而不是为四个场景复制四份代码

统一入口能够确保四个场景共享相同的样本规模、变量名和数据结构。后续估计器只需替换 `scenario()` 参数，避免因为复制代码产生难以发现的差异。

### 8.3 场景 A-D 分别承担不同识别任务

- A 是基准：现代 DID 应表现良好。
- B 让匹配方法有明确优势：无条件平行趋势不成立，但条件于可观测协变量后可以恢复。
- C 展示匹配局限：不可观测时变混淆无法依靠 PSM 修复，同时 clean controls 变少。
- D 隔离动态异质性：为 TWFE 偏误、事件研究图和 cohort 分析提供真值。

### 8.4 先写会失败的自检，再补实现

测试先于实现可以确认断言确实能发现缺失功能，而不是在代码完成后得到一个没有辨别力的“通过”。本轮记录了两个预期失败：

```text
file code/dgp.do not found
file code/run_all.do not found
```

实现后，两套自检均通过：

```text
DGP scenarios A-D passed.
Phase-one runner passed.
```

### 8.5 删除无关文件

为了让你只审查阶段一，本目录不保留阶段二到四的空 Notebook、空估计器占位文件、最终报告骨架、四份可重建 `.dta`、运行日志和测试标记。需要时可以通过以下命令重新生成：

```stata
do "code/run_all.do"
do "code/tests/test_dgp.do"
do "code/tests/test_run_all.do"
```

## 9. 请你拍板的设计点

请在每项后填写 `保留` 或 `调整`：

1. `[ ]` 场景 C 保留 `5%` never-treated，而不是完全移除 clean controls。  
   说明：当前设计用于展示 clean controls 稀缺时方差和有限样本表现恶化，同时仍允许 CS 等方法运行。

2. `[ ]` 场景 D 保留基于协变量的分批机制。  
   说明：这样 D 同时具有选择和动态异质性。如果希望更纯粹地隔离动态效应，可改为随机分批。

3. `[ ]` 场景 D 保留指数衰减 `exp(-0.20 * event_time)` 和 cohort 初始效应 `2.4 / 1.8 / 1.2`。  
   说明：早期 cohort 初始效应更大，且长期逐渐衰减，适合展示 TWFE 在异质动态效应下的偏误。

4. `[ ]` 后续正式 Monte Carlo 同时报告总体 ATT、`ATT(g,t)` 和 event-time ATT。  
   说明：总体 ATT 便于做 Bias / RMSE 表；分组和事件时间 ATT 用于解释异质性。

5. `[ ]` 阶段二按既定顺序实现：同期 PSM-DID、滚动 PSM-DID、Synthetic DID、TWFE、CS、SA、BJS。  
   说明：先跑单次估计和诊断，再进入 20 / 100 / 1000 次模拟。

## 10. 推荐审查顺序

1. 阅读本文件第 2-4 节，确认方程和参数。
2. 打开 `notebooks/01_dgp_design.ipynb`，运行场景 A 和 `run_all.do`。
3. 在 Stata 中分别加载 `data/scenario_B.dta`、`data/scenario_C.dta` 和 `data/scenario_D.dta`，查看 `trend_component`、`first_treat`、`event_time` 和 `tau_effect`。
4. 在第 7 节填写意见，再进入估计器实现。
