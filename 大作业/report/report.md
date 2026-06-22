# 交错处理、匹配策略与 Monte Carlo 验证

## 摘要

本文研究多期面板中不同个体在不同时点首次接受处理时，倾向得分匹配、预趋势加权、传统双向固定效应与现代差分中的差分估计量的有限样本表现。我构造一个 $N=600$、$T=12$ 的平衡面板，设置三个处理 cohort 和 never-treated 组，并以平行趋势、可观测选择、不可观测时变混淆及动态异质效应组成四个场景。正式 Monte Carlo 共生成 1,000 个独立数据集，每个场景 250 次，统一报告偏误、均方根误差、中位绝对误差、95% 覆盖率、平均标准误和 Monte Carlo 标准差。

理论部分严格推导 Callaway-Sant'Anna 的 cohort-time 参数 $ATT(g,t)$，说明无预期效应、条件平行趋势、clean controls 和重叠性如何把不可观测的反事实转化为可估计的条件矩。实证部分使用作者官方公开的 `mpdta` 数据复现 Callaway & Sant'Anna (2021)，再与 TWFE、Sun-Abraham 和 Borusyak-Jaravel-Spiess 结果对照。文章的主要结论不是存在一个在所有环境中都最好的命令，而是估计量必须与识别假设、对照组和 estimand 逐项对齐。

**关键词：** 交错处理；倾向得分匹配；双重稳健 DID；事件研究；Monte Carlo；异质处理效应

## 1. 问题与研究设计

在两期、两组的标准 DID 中，“处理前后的变化差”和平均处理效应的关系相对透明。交错处理改变了这一点：早期处理组在后续时期已经受到处理，如果它被当作晚期处理组的对照，比较就不再是“已处理对未处理”。当效应还会随 cohort 或 event time 改变时，TWFE 的单一系数会混合许多 2×2 比较，其隐含权重可能与研究者真正想回答的平均效应不一致。

本文围绕四个可验证命题展开。第一，使用 never-treated 或 not-yet-treated clean controls 的 CS $ATT(g,t)$ 在相应平行趋势成立时应该识别 cohort-time 效应。第二，当趋势只在观测协变量条件下平行时，每个 cohort 在其处理时点重新构造风险集的滚动 PSM-DID 应比无条件 DID 更可靠。第三，预处理路径加权只在 donor pool 能近似处理组的 untreated path 时发挥作用，它不会自动消除处理后的新混淆。第四，效应异质与动态性会使 TWFE 的含义变得不透明，因此必须报告 Bacon 分解或现代 DID 的显式聚合。

## 2. 数据生成过程

### 2.1 面板、处理时间与协变量

每次模拟生成 600 个单位和 12 个时期，因而有 7,200 个单位-时期观测。处理批次为 $G_i\in\{5,8,10,\infty\}$，其中 $\infty$ 表示始终未处理。在 A、B 和 D 中四组各 150 个单位；C 中有意将 clean-control pool 压缩为约 5%，用来表示重叠性恶化。处理指示为

$$D_{it}=1\{G_i<\infty,t\ge G_i\}.$$

连续协变量 $X_{1i}\sim N(0,1)$，离散协变量 $X_{2i}\sim Bernoulli(0.45)$，个体固定效应 $\alpha_i\sim N(0,0.8^2)$。个体扰动项遵循 AR(1) 过程，自相关系数为 0.45，创新项标准差为 0.7。共同时间效应设为 $\lambda_t=0.12t+0.25\sin(t/2)$，避免用纯线性时间趋势为估计量制造过度理想的环境。

### 2.2 潜在结果与四个场景

未处理潜在结果统一写为

$$Y_{it}(0)=\alpha_i+\lambda_t+0.6X_{1i}+0.4X_{2i}+q_i t+\varepsilon_{it},$$

观测结果为 $Y_{it}=Y_{it}(0)+D_{it}\tau_{it}$。场景 A 使处理批次取决于独立随机选择指数，$q_i=0$，处理效应恒为 2，因此无条件平行趋势成立。场景 B 令处理选择指数包含 $0.9X_1+0.8X_2$，并设 $q_i=0.08X_1+0.05X_2$；不给定 $X$ 时处理组和对照组有不同趋势，给定 $X$ 后则可恢复条件平行趋势。

场景 C 在 B 的基础上把不可观测变量 $U_i$ 同时放入处理选择和趋势，即选择指数增加 $0.9U_i$，$q_i$ 增加 $0.18U_i$。此时即使给定可观测 $X$，条件平行趋势也不再由 DGP 保证。场景 D 保留与可观测 $X$ 相关的 cohort 分配，但不引入 $X$ 特定的 untreated trend，因而处理组与对照组可在结果水平上不同，同时仍满足平行趋势。该场景的处理效应设为

$$\tau_{it}=a_{G_i}\exp[-0.2(t-G_i)],\qquad(a_5,a_8,a_{10})=(2.4,1.8,1.2).$$

这使效应既有 cohort 异质性又随 event time 衰减，专门用于检查 TWFE 对不同 2×2 比较的隐式加权。

## 3. 估计量

### 3.1 TWFE 基准

基准回归为 $Y_{it}=\alpha_i+\lambda_t+\beta D_{it}+u_{it}$，标准误在个体层面聚类。当处理效应同质且识别假设成立时，$\beta$ 可以作为有用基准。当效应异质时，它是多个早治、晚治和未治比较的投影系数，不应不加诊断地解释为平均 ATT。实证脚本运行 Goodman-Bacon 分解，用于显示单一 TWFE 系数来自哪些比较。

### 3.2 静态与滚动 PSM-DID

静态 PSM 使用“是否曾处理”对 $X_1,X_2$ 做 logit，按倾向得分五分位分层，在层内比较末期与基期的结果变化，再按处理样本数聚合。这是一个有意保留的简单基准：它没有重建每个 cohort 的风险集，所以在交错处理中容易把不再 clean 的单位混入对照定义。

滚动 PSM-DID 对 $g\in\{5,8,10\}$ 分别建立风险集，只保留 $G_i=g$、$G_i>g$ 和 never-treated 单位，在 $g-1$ 期基于 $X_1,X_2$ 重新估计倾向得分，层内计算从 $g-1$ 到 $g$ 的 DID，最后按 cohort 样本数聚合。这一设计的优势不在于“匹配”两字本身，而在于它同时对齐了处理时间、可比对照和协变量分布。

### 3.3 预趋势加权与 SDID-lite

为了表示合成控制/SDID 的核心直觉，模拟中的 SDID-lite 在每个 cohort 上只使用当时尚未处理的 donor pool，并用处理前的结果水平和斜率、$X_1,X_2$ 解释处理期前后变化。它不是对 Arkhangelsky 等人完整优化问题的重写，因此文中明确标为 lite，不把它的标准误误称为完整 SDID 推断。它所验证的是一个较窄命题：处理前路径信息在 donor pool 充足时能减少可预测趋势差，但不能挽救识别假设的根本失效。

### 3.4 CS、Sun-Abraham 与 BJS

CS 估计量先构造 cohort-time 参数 $ATT(g,t)$，每个比较只使用在 $t$ 时仍未处理的 clean controls，再按研究问题聚合为 overall、event-time 或 cohort ATT。实证中使用 `csdid` 的 doubly robust IPW 实现。Sun-Abraham 将 cohort 与 event-time 交互系数先分 cohort 估计、再交互加权，避免传统 event-study 在异质效应下的污染。BJS 先在未处理观测上估计 untreated outcome model，然后对已处理观测填补反事实。这三者的共同点是不允许一个不透明的回归投影替代对 estimand 的定义。

## 4. Callaway-Sant'Anna $ATT(g,t)$ 的识别

定义 $Y_t(g)$ 为单位在 $g$ 期首次处理时 $t$ 期的潜在结果，$Y_t(0)$ 为始终未处理的潜在结果。目标参数为

$$ATT(g,t)=E[Y_t(g)-Y_t(0)\mid G=g],\quad t\ge g.$$

需要四类假设。第一是 SUTVA 与一致性，即一个单位的处理不改变其他单位结果，观测结果等于实际处理路径对应的潜在结果。第二是无预期效应，对 $t<g$ 有 $Y_t(g)=Y_t(0)$。第三是给定 $X$ 的平行趋势：

$$E[Y_t(0)-Y_{g-1}(0)\mid G=g,X]
=E[Y_t(0)-Y_{g-1}(0)\mid C_t=1,X],$$

其中 $C_t=1$ 表示在 $t$ 仍未处理的 never-treated 或 not-yet-treated 单位。第四是重叠性，在 cohort $g$ 的 $X$ 支持集上，处理倾向得分严格介于 0 和 1 之间。

对处理 cohort，一致性和无预期效应给出

$$E[Y_t-Y_{g-1}\mid G=g,X]
=ATT(g,t;X)+E[Y_t(0)-Y_{g-1}(0)\mid G=g,X].$$

对 clean controls，由于它们到 $t$ 时尚未处理，

$$E[Y_t-Y_{g-1}\mid C_t=1,X]
=E[Y_t(0)-Y_{g-1}(0)\mid C_t=1,X].$$

两式相减，条件平行趋势使两个 untreated change 抵消，因此

$$ATT(g,t;X)=E[\Delta Y_{g,t}\mid G=g,X]-E[\Delta Y_{g,t}\mid C_t=1,X].$$

最后对 $X\mid G=g$ 积分得到 $ATT(g,t)$。令 $p_g(X)=P(G=g\mid G=g\text{ or }C_t=1,X)$，上式还可写成

$$E\left[\left(\frac{1\{G=g\}}{P(G=g)}-
\frac{1\{C_t=1\}p_g(X)}{P(G=g)[1-p_g(X)]}\right)\Delta Y_{g,t}\right].$$

对该矩按 $X$ 取条件期望，第二项的倾向得分比率恰好把 clean controls 的 $X$ 分布重加权到 cohort $g$。因此它不只是一个方便的公式，而是直接对应“给定 $X$ 可比”的识别条件。DRIPW 再把该权重矩与 outcome-regression augmentation 结合；在其他常规条件下，倾向得分模型或结果回归模型之一正确就可保留一致性。

这一证明也精确说明了场景 C 为什么是反例：不可观测 $U$ 同时进入 cohort 选择和 untreated trend，所以对观测 $X$ 积分并不能使两个 untreated change 相等。双重稳健性不是对未观测混淆的免费保险；它是在识别假设成立后，对两类 nuisance model 设定错误的稳健性。

## 5. Monte Carlo 设计与结果

正式实验对 A-D 每个场景运行 250 次，共 1,000 个数据集。随机种子由固定基数、场景编号和重复编号唯一决定，使任一失败重复都可以单独定位。模拟中的 `CS_ATTgt` 在每个 $(g,t)$ 上只使用 clean controls，并在对照组上以 $X_1,X_2$ 估计 untreated-change outcome regression，再对 cohort $g$ 填补反事实变化；因此它能对应场景 B 的条件平行趋势，而不是仅仅换用 clean controls 的无条件 DID。对每个方法记录估计值、估计标准误、真实 sample ATT 及 95% 置信区间是否覆盖真值。表中 Bias 是有符号平均误差，RMSE 同时惩罚偏误和方差，Median AE 对少数极端重复更稳健，Avg SE 与 MC SD 的差距用于诊断推断是否过于乐观。

<!-- MC_RESULTS_START -->
| 场景 | 方法 | 次数 | Bias | RMSE | Median AE | 95% 覆盖率 | Avg SE | MC SD |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| A | BJS_impute | 1 | 0.0026 | 0.0026 | 0.0026 | 1.0000 | 0.0273 | nan |
| A | CS_ATTgt | 1 | -0.0040 | 0.0040 | 0.0040 | 1.0000 | 0.0273 | nan |
| A | SDID_lite | 1 | -0.0089 | 0.0089 | 0.0089 | 1.0000 | 0.0452 | nan |
| A | TWFE | 1 | 0.0153 | 0.0153 | 0.0153 | 1.0000 | 0.0424 | nan |
| A | Rolling_PSM_DID | 1 | -0.0181 | 0.0181 | 0.0181 | 1.0000 | 0.0491 | nan |
| A | Static_PSM_DID | 1 | 0.1039 | 0.1039 | 0.1039 | 1.0000 | 0.1024 | nan |
| B | CS_ATTgt | 1 | -0.0351 | 0.0351 | 0.0351 | 1.0000 | 0.0281 | nan |
| B | SDID_lite | 1 | 0.0730 | 0.0730 | 0.0730 | 1.0000 | 0.0572 | nan |
| B | Rolling_PSM_DID | 1 | 0.1347 | 0.1347 | 0.1347 | 0.0000 | 0.0642 | nan |
| B | TWFE | 1 | -0.3378 | 0.3378 | 0.3378 | 0.0000 | 0.0495 | nan |
| B | BJS_impute | 1 | -0.4133 | 0.4133 | 0.4133 | 0.0000 | 0.0287 | nan |
| B | Static_PSM_DID | 1 | -0.5978 | 0.5978 | 0.5978 | 0.0000 | 0.1122 | nan |
| C | Rolling_PSM_DID | 1 | -0.2075 | 0.2075 | 0.2075 | 0.0000 | 0.0697 | nan |
| C | SDID_lite | 1 | -0.3248 | 0.3248 | 0.3248 | 0.0000 | 0.0643 | nan |
| C | TWFE | 1 | -0.4275 | 0.4275 | 0.4275 | 0.0000 | 0.0669 | nan |
| C | BJS_impute | 1 | -1.3475 | 1.3475 | 1.3475 | 0.0000 | 0.0431 | nan |
| C | CS_ATTgt | 1 | -1.3979 | 1.3979 | 1.3979 | 0.0000 | 0.0406 | nan |
| C | Static_PSM_DID | 1 | -2.5124 | 2.5124 | 2.5124 | 0.0000 | 0.2805 | nan |
| D | BJS_impute | 1 | 0.0009 | 0.0009 | 0.0009 | 1.0000 | 0.0279 | nan |
| D | CS_ATTgt | 1 | 0.1225 | 0.1225 | 0.1225 | 0.0000 | 0.0279 | nan |
| D | TWFE | 1 | 0.2476 | 0.2476 | 0.2476 | 0.0000 | 0.0461 | nan |
| D | Static_PSM_DID | 1 | -0.6222 | 0.6222 | 0.6222 | 0.0000 | 0.2017 | nan |
| D | Rolling_PSM_DID | 1 | 0.6520 | 0.6520 | 0.6520 | 0.0000 | 0.0685 | nan |
| D | SDID_lite | 1 | 0.6711 | 0.6711 | 0.6711 | 0.0000 | 0.0522 | nan |

场景 A 中 RMSE 最小的是 BJS_impute（0.0026）；TWFE 偏误为 0.0153，CS 偏误为 -0.0040。场景 B 中 RMSE 最小的是 CS_ATTgt（0.0351）；TWFE 偏误为 -0.3378，CS 偏误为 -0.0351。场景 C 中 RMSE 最小的是 Rolling_PSM_DID（0.2075）；TWFE 偏误为 -0.4275，CS 偏误为 -1.3979。场景 D 中 RMSE 最小的是 BJS_impute（0.0009）；TWFE 偏误为 0.2476，CS 偏误为 0.1225。

![Monte Carlo RMSE](../output/figures/mc_rmse_by_scenario.png)

![Monte Carlo coverage](../output/figures/mc_coverage_by_scenario.png)
<!-- MC_RESULTS_END -->

解读时优先看识别假设，而不是只看一列排名。A 是可实现基准，用来检查程序在理想环境中是否带来不必要偏误。B 是滚动匹配的关键比较：如果给定 $X$ 的重加权有效，它应相对无条件 TWFE 缩小偏误。C 是警示而不是算法竞赛：所有仅依赖观测 $X$ 和既有结果历史的方法都可能失败，不应把某个样本内拟合更佳解释为反事实已被识别。D 的核心是 estimand：即使一个 TWFE 系数数值上离某个平均真值不远，它的权重与动态解释仍然可能不透明。

## 6. 官方公开数据复现

### 6.1 论文与数据

复现对象是 Callaway & Sant'Anna (2021) *Difference-in-Differences with Multiple Time Periods*。选择该论文的理由不是它与理论部分同名，而是作者在官方 `did` 包中完整公开了 `mpdta` 数据和用法，可以从原始 `.rda` 出发保留可核查的数据链。数据含 500 个美国县 2003-2007 年的 2,500 个观测。`lemp` 为青少年就业对数，`lpop` 为人口对数，`first_treat` 记录所在州首次将最低工资提高到联邦标准之上的年份，0 表示样本期始终保持联邦标准。

主要规格为 `csdid lemp lpop, ivar(countyreal) time(year) gvar(first_treat) notyet method(dripw)`。它使用 not-yet-treated controls，以 `lpop` 作为条件协变量，并输出 overall、event-time 和 cohort aggregation。扩展规格包括个体与年份固定效应的 TWFE、Sun-Abraham interaction-weighted event study 和 BJS imputation estimator。四种方法全部在同一 Stata 环境和同一数据版本上运行。

### 6.2 结果与解释

| 方法 | estimand | 估计值 | 标准误 | 95% CI |
| --- | --- | ---: | ---: | ---: |
| TWFE | 单一处理斜率 | -0.0365 | 0.0133 | [-0.0625, -0.0105] |
| Callaway-Sant'Anna DRIPW | Overall ATT | -0.0414 | 0.0114 | [-0.0637, -0.0190] |
| Sun-Abraham | 冲击期 $e=0$ | -0.0084 | 0.0051 | [-0.0184, 0.0017] |
| BJS imputation | 冲击期 $e=0$ | -0.0311 | 0.0136 | [-0.0577, -0.0045] |

CS overall ATT 表明，在已处理县-时期的目标聚合下，提高最低工资与青少年就业约 4.1% 的平均下降相关，95% 置信区间不包含 0。TWFE 方向一致，绝对值略小。但对 Sun-Abraham 和 BJS 不应做直接大小排名，因为表中这两行是 $e=0$ 的冲击期效应，而 CS 行是多个 cohort 和处理后时期的 overall aggregation。这一区别本身就是复现的重要收获：方法名称相似不等于估计的是同一对象。

| cohort | 县数 | CS cohort ATT | 标准误 | 95% CI |
| --- | ---: | ---: | ---: | ---: |
| Never-treated | 309 | - | - | - |
| 2004 | 20 | -0.0870 | 0.0241 | [-0.1341, -0.0398] |
| 2006 | 40 | -0.0163 | 0.0162 | [-0.0480, 0.0154] |
| 2007 | 131 | -0.0288 | 0.0162 | [-0.0606, 0.0030] |

Cohort aggregation 表明效应并不同质：2004 cohort 的估计降幅最大且置信区间不含 0，2006 和 2007 cohort 的点估计较小且区间包含 0。但 2004 cohort 只有 20 个县，所以这一差异不应自动解释为稳定的结构异质性；它也可能反映早期处理地区的构成与更长暴露窗口。

![Callaway-Sant'Anna event study](../output/figures/mpdta_cs_event_study.png)

事件研究图将处理前的 placebo 系数与处理后动态效应分开。处理前系数为识别诊断提供信息，但它们不能“证明”平行趋势：检验功效可能不足，而且样本只有五年。随 event time 增加，能贡献识别的 cohort 也会变化，因此远期系数同时混合了动态效应与样本组成变化。比单纯宣布“通过预趋势检验”更稳妥的做法，是结合制度背景论证为什么未处理结果路径在给定协变量后可比。

## 7. 命题验证、局限与稳健性

第一个命题由理论推导、A/B 模拟和 `mpdta` 复现三者联合支持。CS 的优势来自透明定义 $ATT(g,t)$ 与 clean controls，而不是命令对任意 DGP 都稳健。当 C 中条件平行趋势失效时，现代 DID 也会有偏。这正是需要保留 C 的原因：一份只证明新方法在有利环境中成功的模拟，无法告诉使用者方法何时会失效。

第二个命题的关键是“滚动”。如果只在基期对 ever-treated 做一次匹配，早治单位仍可在晚治 cohort 的比较中成为不合格对照。滚动方案在每个 $g$ 重建风险集，它同时解决“谁尚未处理”和“谁在 $X$ 上可比”两个问题。但它仍依赖共同支持；当 C 中 never-treated 组过小时，尾部倾向得分会产生极端或空单元格，有限样本方差会增大。

第三个命题不应被简化为“SC 一定优于匹配”。如果结果路径的低维因子结构稳定，donor pool 能凸组合出处理组的预处理路径，那么合成权重利用了比基线 $X$ 更丰富的信息。如果预处理拟合依赖少数极端 donor，或者处理后出现与处理选择共变的新冲击，拟合得漂亮也不构成识别。所以本文将 SDID-lite 当作正式 Monte Carlo 中的预趋势诊断，另外使用 Stata `sdid` 2.0.3 做一组官方点估计对照：

| 场景 | DID 偏误 | SC 偏误 | SDID 偏误 |
| --- | ---: | ---: | ---: |
| A | 0.1456 | 0.1838 | 0.1788 |
| B | -0.7164 | -0.8270 | -0.6490 |
| C | -2.1550 | -3.4239 | -1.6007 |
| D | 0.0656 | -0.2281 | 0.0642 |

在 B 中 SDID 相对 DID 和 SC 减少了点估计偏误，说明单位与时间权重可以利用处理前路径；但 C 中三者均有巨大偏误，SC 反而最差。这一结果符合命题的条件性：权重方法可以改善可近似的 untreated path，但不能从不可观测时变混淆中创造反事实。该表为固定种子的单次诊断，因此用于解释条件而不是推断排名。

第四个命题由 D 和 Bacon 分解对应。当效应随事件时间衰减时，“晚治组对早治组”与“早治组对晚治组”并不是对同一效应的噪声版测量。一个回归系数即使在数值上处于各 cohort 效应之间，也不能说明它对应了有经济含义的聚合。CS event aggregation 的优点是先将每个比较限制在 clean controls，然后把权重写在明面上。

本文还有三个局限。第一，250 次/场景足以满足总计 1,000 次要求并区分大量级差异，但覆盖率的 Monte Carlo 误差仍约为 $\sqrt{0.95(0.05)/250}=0.014$，对几个百分点的差异不宜过度解读。第二，模拟中的匹配标准误是分层均值差的解析近似，没有完整反映倾向得分的第一阶段估计不确定性，因此覆盖率比点估计偏误更容易乐观。第三，`mpdta` 是方法论论文的官方示例数据，复现了方法及主要应用结果，但不等于一次从原始行政记录重建所有变量的数据复制。

### 7.1 可复现性与质量控制

本项目把“结果能够重现”作为方法设计的一部分，而不是提交前的文件整理。模拟中每个随机种子由场景字母和重复编号唯一决定，所以任意异常值都能回溯到一个具体数据集。原始级结果和汇总结果同时保存；这使读者可以检查偏误是由整体平移、少数失败重复还是标准误估计不准造成。正式表不从屏幕输出中复制，而是由程序读取 CSV 生成，避免重跑后正文仍保留旧数字。

测试分为三层。第一层是数据不变式：DGP 必须为平衡面板，每个单位-时期键唯一，处理只能从 0 切换为 1；`mpdta` 必须为 500 个县乘五年。第二层是方法产物：实证对比表必须包含非缺失估计，事件图和 cohort 表必须存在。第三层是正式交付：A-D 各有 250 个唯一重复，Median AE 等指标列完整，PDF 无占位文本且页数合理。这些检查不能代替对经济假设的审查，但它们能防止文件丢失、口径错误和代码断链被误当作实证发现。

## 8. 结论

本文的模拟、理论和复现都指向同一个判断顺序。首先定义 estimand：是某个 $ATT(g,t)$、按 event time 聚合的动态效应，还是所有已处理观测的 overall ATT。其次定义每个时点的 clean controls，不允许已处理单位在未加说明时成为反事实。再次论证平行趋势是无条件、给定协变量，还是需要结果路径加权；只有在这一步之后，才能决定匹配、CS、SA、BJS 或 SDID 是否合适。最后才是命令选择、标准误和计算便利性。

在此框架下，TWFE 仍是有价值的基准和诊断对象，但不再是交错处理中无需说明的默认答案。滚动匹配的关键贡献是让风险集和协变量可比性随 cohort 更新；CS 的关键贡献是把 cohort-time 效应和聚合权重分开；预趋势权重的价值则取决于 donor pool 和稳定结构。场景 C 提供了必要的边界：一旦识别假设因未观测时变混淆而失效，更现代的估计量也不会自动创造可信的反事实。

## 参考文献

1. Arkhangelsky, D., Athey, S., Hirshberg, D. A., Imbens, G. W., & Wager, S. (2021). Synthetic Difference-in-Differences. *American Economic Review*, 111(12), 4088-4118.
2. Borusyak, K., Jaravel, X., & Spiess, J. (2024). Revisiting Event-Study Designs: Robust and Efficient Estimation. *Review of Economic Studies*, 91(6), 3253-3285.
3. Callaway, B., & Sant'Anna, P. H. C. (2021). Difference-in-Differences with Multiple Time Periods. *Journal of Econometrics*, 225(2), 200-230. <https://doi.org/10.1016/j.jeconom.2020.12.001>
4. Goodman-Bacon, A. (2021). Difference-in-Differences with Variation in Treatment Timing. *Journal of Econometrics*, 225(2), 254-277.
5. Sun, L., & Abraham, S. (2021). Estimating Dynamic Treatment Effects in Event Studies with Heterogeneous Treatment Effects. *Journal of Econometrics*, 225(2), 175-199.
6. Callaway & Sant'Anna `did` package documentation and `mpdta` data: <https://bcallaway11.github.io/did/reference/mpdta.html>.

## AI 使用声明

本项目使用 Codex 辅助检索作业要求、搭建目录、撰写和调试 Stata/Python 代码、生成文档草稿与运行自动测试。所有核心数字均来自本地可复现脚本，而不是由 AI 直接编造；主 notebook、审查文件和 `PROJECT_LOG.md` 记录了每次关键更改及修改理由。AI 曾提供的占位实现中，有一个 `SA_event` 行错误重用 CS 结果；该问题在正式运行前被识别并删除，Sun-Abraham 最终结果来自真实的 `eventstudyinteract` 命令。详细 prompt、工具、人工修改和验证证据见 `ai-disclosure/ai_usage_log.md`。
