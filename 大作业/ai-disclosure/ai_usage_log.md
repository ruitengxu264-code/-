# AI 使用与人工修改日志

## 工具与用途

- OpenAI Codex：任务拆解、代码草拟、测试调试、报告结构、日志和审查材料。
- 浏览器/网页检索：阅读作业网页、官方 `did` 文档和论文元数据。
- Stata 16 SE：实际生成数据、估计、Monte Carlo 和实证复现。
- Python：转换官方 `.rda` 数据、验证 CSV、绘图和生成 PDF。

## 关键使用记录

### 2026-05-30：工作流与 DGP

**用户要求：** 根据课程作业网页生成整体工作流，所有产物放在 `大作业`；先完成项目骨架和 DGP，并生成审查文件。

**AI 建议：** 使用 $N=600,T=12$，三个处理 cohort 与 never-treated；设置 A-D 四场景；先单次运行后再扩展 Monte Carlo。

**采用与修改：** 采用样本规模和四场景框架。为了明确失效边界，C 不只减少 clean controls，还让同一个不可观测变量同时进入 cohort 选择和 untreated trend。

### 2026-06-10：主 notebook

**用户要求：** 在尚未确定复现论文时，先完成 DGP、单次估计、Monte Carlo 和理论推导，全部写入一个 `.ipynb`。

**AI 产出：** 生成一体化 Stata notebook，实现静态/滚动 PSM-DID、SDID-lite、TWFE、CS-style 和 BJS-style 程序，增加 quick Monte Carlo 与 CS 识别证明。

**人工审查点：** fallback 名称与官方方法不能混同；因此模拟中标为 `SDID_lite`，而论文复现改用真正的官方 Stata 命令。

### 2026-06-20：论文选择与完整交付

**用户要求：** 选 Callaway & Sant'Anna，完成整个作业。

**AI 执行过程：**

1. 重新对照作业网页的样本、方法、命题、模拟和提交要求。
2. 下载作者官方 `mpdta.rda`，用测试验证转换后的数据规模和字段。
3. 安装并实际运行 `csdid`, `eventstudyinteract`, `did_imputation`, `reghdfe`, `bacondecomp` 等命令。
4. 编写 `empirical_csa.do`，输出 overall/event/cohort ATT、方法对比表和事件研究图。
5. 修正 Monte Carlo 中的指标口径，启动四场景各 250 次的正式长跑。
6. 扩展理论证明到逆概率加权矩，并区分 overall ATT、event ATT 与 cohort ATT。
7. 撰写 Markdown 报告，从正式 CSV 自动生成结果表/图和 PDF，渲染为 PNG 做版式检查。

## 被拒绝或修正的 AI 建议

- **伪 `SA_event` 占位：** 早期 notebook 把 CS 数字重复记为 `SA_event`。这不是 Sun-Abraham 估计，正式运行前已删除。最终 SA 数字只来自 `eventstudyinteract` 的 `e(b_iw)`/`e(V_iw)`。
- **用平均绝对误差代替中位数：** quick 版使用 mean absolute error，与网页要求不同；正式版已改为 `collapse (median)`。
- **把不同 estimand 直接排名：** CS overall ATT 与 SA/BJS impact ATT 不可直接比较大小；最终表格单独列出 estimand，正文只做有限解释。
- **忽略 `avar` 依赖：** 首轮 SA 运行失败后没有降级跳过，而是安装依赖并重跑测试。
- **将 clean controls 误当作条件调整：** 第一次正式长跑中的 `CS_ATTgt` 虽然排除了已处理对照，但未对 $X$ 上的趋势差做 outcome-regression 调整。运行约 20 分钟后主动中止，修正并重启；没有因为已经消耗计算时间而保留错误结果。
- **用烟雾模拟写最终结论：** 报告结果区使用机器替换标记，正式 1,000 个数据集完成后才回填数字。

## 学生需人工确认的内容

- 课程对“至少 1,000 次”是指四场景总数还是每个场景的理解。本项目采用每场景 250、总计 1,000，并在正文透明报告。
- 姓名、学号、班级等个人信息尚未提供，PDF 封面未自行编造。
- 学生应阅读完整报告并确认对 DGP、假设、结果和局限的表述与自己的理解一致。
