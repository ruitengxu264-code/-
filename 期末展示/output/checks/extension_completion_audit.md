# 拓展研究完成审计

更新日期: 2026-06-22

## H1 行业识别来源集中

- 状态: `Limited by data`
- 已完成: 385个正增长行业的shock集中度；前10行业39.2%，HHI 0.0218，有效行业数45.9。
- 缺失证据: 公开包无 `CZ × industry` 初始就业shares，不能重建Rotemberg权重或真正leave-one-industry-out IV。
- 结论: 只能说明进口shock有一定集中度，不能说明2SLS识别由少数行业主导。

## H2 既有衰退趋势

- 状态: `Verified`
- 证据: `extension_pretrend_tests.csv`, `extension_cz_label_placebo.csv`。
- 结果: pre-period联合检验p=0.010，但1970年代系数为正；空间标签placebo有限样本修正p约0.002。
- 结论: 存在处理前历史动态，但不支持“同方向长期负向衰退”；当地暴露与结果的空间对应不是随机配对可复制。

## H3 高维基期混杂

- 状态: `Verified with inference limitation`
- 证据: `extension_dml_iv.csv`, `dml_iv.log`。
- 结果: 非加权完整控制2SLS=-0.303，DML-IV=-0.304；20个切分中位数=-0.293。作者加权2SLS=-0.596。
- 结论: 高维非线性控制未改变同口径估计；人口权重/估计对象比DML控制更重要。
- 限制: Stata16 DML不支持分析权重和州级cluster VCE。

## H4 地区韧性异质性

- 状态: `Verified`
- 证据: `extension_formal_heterogeneity.csv`。
- 结果: 制造业占比、大学教育和任务可外包性交互项p值约0.775、0.969和0.386。
- 结论: 三个简单韧性维度均未通过正式异质性检验；原简单分组结论已撤回。

## 调整渠道

- 状态: `Verified`
- 证据: `extension_adjustment_channels.csv`。
- 结果: 制造业与非制造业就业合计下降约0.774个百分点，失业与退出劳动力市场合计上升约0.774个百分点；人口变化不显著，转移支付增加，工资收入下降。
- 结论: 冲击主要在当地通过非就业和财政缓冲被吸收，而非人口快速迁移。

## 规格审计

- 状态: `Verified`
- 证据: `extension_specification_curve.csv`，18/18规格成功。
- 结果: 全部系数为负，范围[-0.888,-0.087]，中位数约-0.444。
- 结论: 方向稳定，幅度对时期、控制和人口权重敏感。

## 汇总材料

- `notebooks/05_results_explanation.ipynb`: 已重写并执行，28个单元、9个代码输出。
- `review_master_table.md/.csv`: 已更新。
- `logs/worklog.md`: 已追加模板迁移、兼容性问题、修正与 QA 记录。
- `output/slides/china_syndrome_presentation_final.pptx`: 已使用用户模板生成 16 页最终汇报。
- PPT QA: 模板映射验证、template fidelity、16 页 layout JSON、逐页 PDF/PNG 渲染和空占位符 XML 检查均通过。
