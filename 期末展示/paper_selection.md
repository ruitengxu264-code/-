# 期末展示论文选择备忘录

生成日期: 2026-06-17

课程: 经济与商务实证研究方法

项目状态: 已确定最终论文为 4.2 Autor, Dorn and Hanson (2013, AER), "The China Syndrome"。后续所有期末展示相关材料统一放在 `期末展示/` 文件夹中。

## 1. 展示任务理解

期末展示需要先复现一篇经济学顶刊论文, 最好有公开的原始数据包、代码和说明文件。复现之后, 需要基于原文研究设计和课程所学, 讨论该研究可能存在的缺陷, 提出自己的思考, 并尝试用课程中的方法对原研究做一个小幅完善。

本课程相关方法包括:

- 经典 DiD、事件研究、固定效应和聚类标准误
- 现代 DiD, 包括 Goodman-Bacon 分解、Callaway-Sant'Anna、Sun-Abraham、BJS 等
- 合成控制与 synthetic DiD
- 因果机器学习, 包括 LASSO、DML、因果森林和异质性处理效应
- 结构估计、需求估计、引力模型和政策反事实
- 可复现工作流和 AI 使用审计

因此, 论文选择不只看影响力, 还要看以下几点:

- 是否有公开 replication package
- 复现难度是否适合课程期末展示
- 原文识别策略是否能讲清楚
- 是否有明确的批判空间
- 是否能用课程方法做一个小扩展

## 2. 总体推荐结论

首选推荐: **Hornbeck (2012, AER), "The Enduring Impact of the American Dust Bowl"**

理由: 主题直观, 数据和代码公开, 面板和事件研究结构适合复现, 可以自然接上课程中的现代 DiD、合成控制、空间稳健性和气候冲击讨论。相较于 Autor, Dorn and Hanson (2013), 这篇的展示竞争压力可能更小, 也更容易在有限时间内做出自己的扩展。

强备选: **Autor, Dorn and Hanson (2013, AER), "The China Syndrome"**

理由: 影响力极高, 已有公开 replication package, 也与中国冲击、贸易和地方劳动力市场高度相关。但相关复现和评论很多, 如果选择这篇, 展示重点最好放在 shift-share IV 诊断、异质性处理效应或因果机器学习扩展上, 避免只做常规复现。

## 3. 候选论文排序

| 排名 | 论文 | 期刊 | 方法主线 | 推荐程度 |
|---|---|---|---|---|
| 1 | Hornbeck (2012), The Enduring Impact of the American Dust Bowl | AER | DiD, 事件研究, 历史冲击 | 最推荐 |
| 2 | Autor, Dorn and Hanson (2013), The China Syndrome | AER | shift-share IV, 地方劳动力市场 | 强推荐 |
| 3 | Juhasz (2018), Temporary Protection and Technology Adoption | AER | 自然实验, DiD, 产业发展 | 推荐 |
| 4 | Dell (2010), The Persistent Effects of Peru's Mining Mita | Econometrica | 地理 RD, 历史制度 | 推荐 |
| 5 | Donaldson (2018), Railroads of the Raj | AER | 结构贸易, 反事实 | 高质量但难度高 |
| 6 | Fajgelbaum et al. (2020), The Return to Protectionism | QJE | 贸易战, 结构贸易, 反事实 | 高质量但难度较高 |
| 7 | Valencia Caicedo (2019), The Mission | QJE | 历史人力资本, 长期发展 | 可选 |
| 8 | Nunn (2008), The Long-Term Effects of Africa's Slave Trades | QJE | IV, 历史发展 | 可选 |

## 4. 重点候选论文

### 4.1 Hornbeck (2012, AER)

**题目**: The Enduring Impact of the American Dust Bowl: Short- and Long-Run Adjustments to Environmental Catastrophe

**研究问题**: 1930 年代美国 Dust Bowl 土地侵蚀冲击是否对县域农业价值、农业收入、人口和产业调整产生长期影响。

**数据与代码**:

- AEA 页面: https://www.aeaweb.org/articles?id=10.1257/aer.102.4.1477
- openICPSR replication package: https://doi.org/10.3886/E112528V1

**适合复现的原因**:

- AER 顶刊论文, 影响力高
- replication package 明确, 包含数据和代码
- 县级面板数据和历史冲击容易可视化
- 原文结果可以用表格和地图直观展示

**可以指出的不足**:

- 处理强度由土地侵蚀程度定义, 可能存在空间相关和相邻县溢出
- 长期调整可能受到同期新政、迁移网络、金融条件等因素影响
- 原文主要关注平均效应, 对异质性讨论仍有扩展空间

**可用课程方法做的完善**:

- 用事件研究图重新检查处理前趋势
- 尝试 modern DiD 或 synthetic DiD 检查结果稳健性
- 加入空间聚类或 Conley standard errors
- 用 causal forest 探索不同初始农业结构、人口密度、信贷条件下的异质性效应

**展示可行性**: 很高。适合做成完整的 "复现 + 方法诊断 + 小扩展" 项目。

### 4.2 Autor, Dorn and Hanson (2013, AER)

**题目**: The China Syndrome: Local Labor Market Effects of Import Competition in the United States

**研究问题**: 中国进口竞争是否导致美国地方劳动力市场失业上升、劳动参与率下降、工资下降和转移支付增加。

**数据与代码**:

- AEA 页面: https://www.aeaweb.org/articles?id=10.1257/aer.103.6.2121
- openICPSR replication package: https://doi.org/10.3886/E112670V1

**适合复现的原因**:

- 贸易冲击文献的核心论文
- 与中国经济高度相关, 展示吸引力强
- 数据和代码公开
- 可以联系 shift-share IV、地方劳动力市场和产业结构

**可以指出的不足**:

- shift-share 设计近年来有大量新诊断方法, 原文识别假设可以进一步讨论
- 进口竞争暴露可能与本地长期趋势相关
- 平均效应掩盖了地区、产业、技能结构和政策缓冲的异质性

**可用课程方法做的完善**:

- 做 shift-share IV 诊断, 检查 share 和 shock 的识别来源
- 用 LASSO/DML 控制高维地区初始特征
- 用 causal forest 估计异质性处理效应
- 比较不同聚类层级或空间相关稳健标准误

**展示可行性**: 高。缺点是相关研究太多, 需要找一个清楚的小切口。

### 4.3 Juhasz (2018, AER)

**题目**: Temporary Protection and Technology Adoption: Evidence from the Napoleonic Blockade

**研究问题**: 拿破仑封锁造成的临时贸易保护是否促进法国地区机械化棉纺技术采纳和长期产业发展。

**数据与代码**:

- AEA 页面: https://www.aeaweb.org/articles?id=10.1257/aer.20151730
- openICPSR replication package: https://doi.org/10.3886/E113114V1

**适合复现的原因**:

- 贸易保护和 infant industry 主题有政策含义
- 自然实验故事性强
- replication package 可得
- 可与课程中的 DiD、历史冲击和产业发展结合

**可以指出的不足**:

- 保护冲击的地理暴露可能与其他地区特征相关
- 技术采纳的机制可能不止贸易保护, 还包括市场规模、交通、制度和技术扩散网络
- 长期效应可能存在路径依赖和空间外溢

**可用课程方法做的完善**:

- 用 modern DiD 或 synthetic control 做稳健性对照
- 检查高保护地区和低保护地区的 pre-trends
- 用异质性分析区分初始工业基础强弱地区
- 做机制分解: 市场规模、交通连接、初始纺织基础

**展示可行性**: 较高。故事好, 但历史数据解释需要讲得谨慎。

### 4.4 Dell (2010, Econometrica)

**题目**: The Persistent Effects of Peru's Mining Mita

**研究问题**: 西班牙殖民时期的强制采矿劳役制度是否对秘鲁地区现代消费、儿童营养和公共品供给产生长期影响。

**数据与代码**:

- 作者项目页: https://dell-research-harvard.github.io/projects/498mita
- 页面提供 Article、Appendix 和 Data files 1/2/3

**适合复现的原因**:

- Econometrica 顶刊, 地理 RD 经典论文
- 研究设计清楚, 围绕 Mita 边界比较
- 长期制度影响主题很有讨论空间

**可以指出的不足**:

- RD 边界附近是否真的可比需要细致诊断
- 地理边界可能叠加生态、交通、族群和殖民治理差异
- 多个结果变量和机制变量容易引出 multiple testing 问题

**可用课程方法做的完善**:

- 重做带宽敏感性分析和边界平衡检验
- 用更灵活的空间控制或 DML 辅助控制协变量
- 探索 treatment effect heterogeneity
- 做机制路径的可视化和稳健性诊断

**展示可行性**: 中高。方法漂亮, 但地理数据处理可能比普通面板更费时间。

## 5. 高质量但难度较高的候选

### 5.1 Donaldson (2018, AER)

**题目**: Railroads of the Raj: Estimating the Impact of Transportation Infrastructure

**数据与代码**:

- AEA 页面: https://www.aeaweb.org/articles?id=10.1257/aer.20101199
- openICPSR replication package: https://doi.org/10.3886/E231355V1

**优点**:

- 结构贸易和 reduced-form 结合, 非常贴合课程第 6 至第 7 周
- 可以讨论交通基础设施、市场整合、贸易成本和反事实福利

**风险**:

- 复现和理解成本较高
- 结构模型部分不适合在短期内完整展开

**适合的展示策略**:

- 不追求完整复现所有表
- 选一组 reduced-form 结果和一个简化反事实作为重点

### 5.2 Fajgelbaum et al. (2020, QJE)

**题目**: The Return to Protectionism

**数据与代码**:

- QJE 页面: https://academic.oup.com/qje/article-abstract/135/1/1/5626442
- Harvard Dataverse DOI: https://doi.org/10.7910/DVN/KSOVSE

**优点**:

- 研究 2018 年美国贸易战, 主题非常现实
- 可以连接贸易弹性、关税传导和政策反事实

**风险**:

- 数据和模型复杂
- 如果只做表格复现, 展示可能显得技术但不够清晰

**适合的展示策略**:

- 重点复现价格传导或进出口响应
- 做一个小型政策反事实或异质性分析

## 6. 可选但不作为首选的论文

### 6.1 Valencia Caicedo (2019, QJE)

**题目**: The Mission: Human Capital Transmission, Economic Persistence, and Culture in South America

**数据与代码**:

- QJE 页面: https://academic.oup.com/qje/article/134/1/507/5123742
- 文中说明 replication data 位于 Harvard Dataverse

**评价**:

主题有趣, 适合长期发展和历史人力资本方向。但历史地理数据处理较重, 复现难度可能高于期末展示所需。

### 6.2 Nunn (2008, QJE)

**题目**: The Long-Term Effects of Africa's Slave Trades

**数据与代码**:

- 作者数据页: https://nathannunn.arts.ubc.ca/data/

**评价**:

经典程度很高, 数据公开。缺点是主要是国家层面横截面 IV, 如果要结合课程中的现代 DiD、合成控制或因果机器学习, 扩展空间不如前几篇自然。

## 7. 最终建议

如果目标是稳妥完成一个高质量期末展示, 建议选择:

**Hornbeck (2012, AER)**

建议展示结构:

1. 介绍 Dust Bowl 冲击和研究问题
2. 复现原文核心表或核心图
3. 解释原文识别策略和主要结论
4. 批判: pre-trends、空间相关、冲击外溢、异质性不足
5. 扩展: modern DiD 或 synthetic DiD, 加一个 causal forest 异质性探索
6. 总结: 原结论是否稳健, 你的方法是否改变解释

如果希望主题更贴近中国和贸易, 可以选择:

**Autor, Dorn and Hanson (2013, AER)**

建议展示结构:

1. 介绍中国进口冲击和美国地方劳动力市场
2. 复现核心 IV 结果
3. 解释 shift-share 暴露变量和工具变量
4. 批判: shift-share 识别假设、地区趋势、异质性
5. 扩展: shift-share 诊断 + DML/causal forest 异质性分析
6. 总结: 哪些地区最受冲击, 原文平均效应是否掩盖重要差异

## 8. 下一步工作清单

- 确定最终论文
- 下载 replication package
- 建立项目目录: data, code, notebooks, output
- 先复现 1 至 2 个核心表格或图
- 写出识别策略说明
- 列出至少 2 个潜在缺陷
- 选择 1 个课程方法做扩展
- 记录 AI 使用和人工验证过程
