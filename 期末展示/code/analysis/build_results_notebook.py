from __future__ import annotations

import json
from pathlib import Path


PROJECT = Path(__file__).resolve().parents[2]
NOTEBOOK = PROJECT / "notebooks" / "05_results_explanation.ipynb"


def lines(text: str) -> list[str]:
    return text.strip().splitlines(keepends=True)


def markdown(text: str) -> dict:
    return {"cell_type": "markdown", "metadata": {}, "source": lines(text)}


def code(text: str) -> dict:
    return {
        "cell_type": "code",
        "execution_count": None,
        "metadata": {},
        "outputs": [],
        "source": lines(text),
    }


cells = [
    markdown(
        """
# 05 质疑驱动的复现与拓展结果

论文：Autor, Dorn and Hanson (2013, AER), *The China Syndrome*。

本 notebook 不再按“做了哪些方法”组织，而是按以下研究逻辑组织：

> 原文结论 -> 我的质疑 -> 可验证预测 -> 拓展检验 -> 质疑是否得到支持。

核心质疑：地区进口暴露由初始产业结构决定，而初始产业结构也可能决定原有衰退趋势和冲击后的调整能力。因此，原文平均 2SLS 效应可能同时反映外生贸易冲击与地区既有脆弱性。
"""
    ),
    markdown(
        """
## 1. 预先提出的四个判断

1. **行业来源集中**：如果少数行业主导识别，行业剔除会明显改变结果。
2. **既有衰退趋势**：如果进口暴露代理原有衰退，future exposure 应预测 1970-1990 年制造业就业下降。
3. **高维基期混杂**：如果传统控制不足，DML-IV 应明显改变与同口径 2SLS 相比的估计。
4. **地区韧性异质性**：制造业依赖更高、教育更低或任务更可外包的地区应受到更强冲击。

这些判断都允许被数据否定。拓展研究的目的不是保证得到“新显著结果”，而是诚实检验自己的质疑。
"""
    ),
    code(
        """
from pathlib import Path
import csv
import statistics

HERE = Path.cwd()
PROJECT = HERE.parent if HERE.name == 'notebooks' else (HERE / '期末展示' if (HERE / '期末展示').exists() else HERE)
TABLES = PROJECT / 'output' / 'tables'
CHECKS = PROJECT / 'output' / 'checks'

def read_csv(name):
    with (TABLES / name).open(encoding='utf-8-sig', newline='') as stream:
        return list(csv.DictReader(stream))

print('PROJECT:', PROJECT)
print('TABLES exists:', TABLES.exists())
print('CHECKS exists:', CHECKS.exists())
"""
    ),
    markdown(
        """
## 2. 原文核心结果复现

作者加权、完整控制、州级聚类的 2SLS 结果仍作为主基准。制造业就业份额系数约为 -0.596，失业约为 +0.221，退出劳动力市场约为 +0.553。
"""
    ),
    code(
        """
core = (TABLES / 'tab_ipw_empl.scsv').read_text(encoding='utf-8', errors='replace').splitlines()
for index, line in enumerate(core):
    if line.strip().startswith('d_t~eusch_pw'):
        print('Coefficient row:')
        print(line)
        print('Standard errors:')
        print(core[index + 1])
        break
"""
    ),
    markdown(
        """
**复现判断**：原文的方向可以复现。但复现只能说明作者代码和公开数据能够产生原结果，不能自动证明识别假设成立。
"""
    ),
    markdown(
        """
## 3. 质疑一：识别是否由少数行业驱动？

公开包提供行业贸易 shock，但没有 `commuting zone × industry` 初始就业 shares。作者附带构造脚本引用的 `CBP_1990adj.dta` 和县到通勤区 crosswalk 也没有随包提供。因此，本项目不能诚实地重建 Rotemberg 权重或逐行业重构地区 IV。

下面结果只回答“中国进口增长本身是否集中”，不等同于“哪些行业主导 2SLS 识别”。
"""
    ),
    code(
        """
shock = read_csv('extension_industry_shock_concentration_summary.csv')[0]
for key in ['top1_share', 'top5_share', 'top10_share', 'top25_share', 'hhi', 'effective_industries', 'industries_positive_growth', 'interpretation']:
    print(f'{key}: {shock[key]}')
"""
    ),
    markdown(
        """
**结果**：前10个行业贡献约39.2%的正向中国进口增长，HHI约0.0218，对应约45.9个“有效行业”。进口增长存在集中性，但并非只由一两个行业构成。

**对质疑的判断：证据不足。** 当前结果提示应关注行业来源，但缺少地区行业 shares，无法判断这些行业是否同样主导 IV 识别。这一限制必须在展示中主动披露。
"""
    ),
    markdown(
        """
## 4. 质疑二：高暴露地区是否本来就在衰退？

使用作者提供的 future exposure，对1970年代、1980年代及合并1970-1990时期进行正式处理前检验，并对两个处理前系数做联合检验。
"""
    ),
    code(
        """
pretrend = read_csv('extension_pretrend_tests.csv')
print('Period | Coef | SE | p-value | joint p-value | N')
for row in pretrend:
    print(f"{row['period']} | {float(row['coef']):.3f} | {float(row['se']):.3f} | {float(row['p_value']):.3f} | {row['joint_p_value']} | {row['n']}")
"""
    ),
    markdown(
        """
**结果**：1970年代系数约+0.431且显著；1980年代约-0.130且不显著；合并系数约+0.148。两个处理前系数联合为零的检验 `p=0.010`。

**对质疑的判断：部分支持，但不是“原有负向衰退”。** Future exposure 与处理前结果并非完全无关，说明地区结构存在可预测的历史动态；但1970年代符号为正，不是与1990年后相同的负向趋势。因此结果不能被讲成“原文只是捕捉长期衰退”，更可能涉及结构差异、均值回归或时期特定变化。
"""
    ),
    markdown(
        """
### 4.1 空间标签 placebo

由于缺少行业 shares，无法实施行业 shock 随机化。本项目改为在每个时期内随机重排 commuting zones 的 `(进口暴露, IV)` 配对500次，保持两者第一阶段关系但破坏其与当地结果的空间对应。

这只是空间标签 falsification，不是原始 shift-share 设计下的精确随机化推断。
"""
    ),
    code(
        """
placebo = read_csv('extension_cz_label_placebo.csv')
observed = next(row for row in placebo if row['result_type'] == 'observed')
simulated = [float(row['coef']) for row in placebo if row['result_type'] != 'observed']
ordered = sorted(simulated)
print('Observed coefficient:', round(float(observed['coef']), 3))
print('Placebo mean:', round(statistics.mean(simulated), 3))
print('Placebo 2.5%-97.5%:', round(ordered[12], 3), round(ordered[487], 3))
print('Finite-sample corrected p-value:', observed['randomization_p'])
"""
    ),
    markdown(
        """
**结果**：placebo分布中心接近0，约95%范围为[-0.112, 0.112]；观测系数-0.596远离该分布，有限样本修正后 `p≈0.002`。

**解释**：进口暴露与就业下降之间的空间对应并非一般的随机配对就能产生。但这不能替代对行业 shock 外生性的检验。
"""
    ),
    markdown(
        """
## 5. 质疑三：高维基期差异是否改变估计？

使用 Stata `xpoivregress` 实施 DML2/PLIV：5折交叉拟合、20次内部重抽样，并额外运行20个单独随机种子。高维控制包括六个基期特征的标准化值、平方项和两两交互项。

重要限制：Stata 16 的 `xpoivregress` 不支持分析权重和州级 cluster VCE。因此必须先比较同样非加权口径的2SLS和DML-IV；作者加权、州级聚类2SLS仍是主推断。
"""
    ),
    code(
        """
dml = read_csv('extension_dml_iv.csv')
for row in dml[:3]:
    print(f"{row['estimator']}: coef={float(row['coef']):.3f}, se={float(row['se']):.3f}, N={row['n']}, first-stage F={row['first_stage_f']}")
splits = [float(row['coef']) for row in dml if row['estimator'] == 'dml_iv_single_split']
ordered = sorted(splits)
print('20 split median:', round(statistics.median(splits), 3))
print('split range:', round(min(splits), 3), round(max(splits), 3))
print('approx. 5%-95%:', round(ordered[0], 3), round(ordered[-2], 3))
"""
    ),
    markdown(
        """
**结果**：作者加权2SLS为-0.596；相同样本的非加权完整控制2SLS为-0.303；DML-IV为-0.304。20个单独切分的中位数约-0.293。

**对质疑的判断：高维混杂解释未获支持，但权重/估计对象非常重要。** DML-IV几乎没有改变同口径非加权2SLS，说明灵活控制基期特征不是差异的主要来源；真正明显的是加权与非加权估计之间的差距。因此展示应强调“平均效应依赖研究者希望代表哪类地区”。
"""
    ),
    markdown(
        """
## 6. 质疑四：地区韧性是否产生异质性？

不再使用简单分组回归，而是对进口暴露及其与标准化基期特征的交互项同时进行工具变量估计。交互项对应的工具变量为原IV与基期特征的交互。
"""
    ),
    code(
        """
heterogeneity = read_csv('extension_formal_heterogeneity.csv')
print('Moderator | Main effect | Interaction | Interaction SE | p-value | First-stage F (interaction)')
for row in heterogeneity:
    print(f"{row['moderator']} | {float(row['main_coef']):.3f} | {float(row['interaction_coef']):.3f} | {float(row['interaction_se']):.3f} | {float(row['interaction_p']):.3f} | {float(row['first_stage_f_interaction']):.1f}")
"""
    ),
    markdown(
        """
**结果**：制造业占比、大学教育占比和任务可外包性三个交互项的 `p` 值分别约0.775、0.969和0.386，均不显著，交互项第一阶段并不弱。

**对质疑的判断：不支持。** 之前简单分组回归暗示的差异没有通过正式组间检验。不能再声称“低教育或高制造业地区显著更脆弱”。这项否定结果反而体现了从描述性分组到正式因果检验的进步。
"""
    ),
    markdown(
        """
## 7. 地方如何吸收贸易冲击？

虽然三个简单韧性指标没有解释异质性，但不同结果变量可以回答更重要的经济问题：就业损失通过再就业、失业、退出劳动力市场、迁移还是财政转移被吸收？
"""
    ),
    code(
        """
channels = read_csv('extension_adjustment_channels.csv')
print('Channel | Outcome | Coef | SE | p-value')
for row in channels:
    print(f"{row['channel']} | {row['outcome']} | {float(row['coef']):.3f} | {float(row['se']):.3f} | {float(row['p_value']):.3f}")
values = {row['channel']: float(row['coef']) for row in channels}
job_loss = -(values['manufacturing_employment'] + values['nonmanufacturing_employment'])
nonemployment = values['unemployment'] + values['labor_force_exit']
print('\\nEmployment decline (mfg + non-mfg):', round(job_loss, 3))
print('Unemployment + labor-force exit:', round(nonemployment, 3))
print('Difference:', round(nonemployment - job_loss, 3))
"""
    ),
    markdown(
        """
**结果**：制造业与非制造业就业合计下降约0.774个百分点；失业与退出劳动力市场合计上升也约0.774个百分点。工作年龄人口变化接近0且不显著。SSDI人数、残疾支付和总转移支付上升，工资收入下降。

**自己的经济学解释**：地方调整不是“大量人口迁走后迅速恢复均衡”，而是冲击留在当地，通过失业、退出劳动力市场和社会保障体系被长期吸收。财政转移缓冲了收入冲击，却没有消除就业损失。

这不是严格的因果中介分解，也不能把0.774的相等机械解释为精确比例；它是不同结局在同一2SLS规格下形成的调整图景。
"""
    ),
    markdown(
        """
## 8. 预先规定规格曲线

规格网格固定为：三个时期 × 三组控制变量 × 加权/非加权，共18个规格。所有规格均保存，不按显著性筛选。
"""
    ),
    code(
        """
specs = read_csv('extension_specification_curve.csv')
coefs = [float(row['coef']) for row in specs if row['return_code'] == '0']
print('Successful specifications:', len(coefs))
print('Negative coefficients:', sum(value < 0 for value in coefs))
print('Min / median / max:', round(min(coefs), 3), round(statistics.median(coefs), 3), round(max(coefs), 3))
print('\\nPeriod | controls | weighted | coef | SE | first-stage F')
for row in specs:
    print(f"{row['period']} | {row['control_set']} | {row['weighted']} | {float(row['coef']):.3f} | {float(row['se']):.3f} | {float(row['first_stage_f']):.1f}")
"""
    ),
    markdown(
        """
**结果**：18个系数全部为负，范围约[-0.888, -0.087]，中位数约-0.444。方向稳定，但控制变量、时期和人口权重显著影响幅度；部分1990年代完整控制规格接近0且不显著。

**判断**：原文“进口冲击降低制造业就业”的方向具有跨规格稳定性，但单一的-0.596不应被视为不依赖估计对象和规格选择的结构参数。
"""
    ),
    markdown(
        """
## 9. 证据总表

| 初始质疑 | 检验结果 | 当前判断 |
|---|---|---|
| 少数行业主导识别 | 进口shock有一定集中度，但缺CZ行业shares | 证据不足，不能重建精确权重 |
| 高暴露地区原本就在衰退 | pre-period联合检验显著，但1970年代为正 | 存在历史动态，不支持“同方向长期衰退” |
| 高维基期混杂导致原结果 | DML-IV≈同口径非加权2SLS | 不支持；权重比高维控制更重要 |
| 简单地区韧性产生异质性 | 三个正式交互项均不显著 | 不支持，撤回简单分组结论 |
| 冲击可通过迁移迅速调整 | 人口不变，就业损失转为失业/NILF | 不支持；地方冲击具有持续性 |

## 10. 可以进入 PPT 的最终结论

> 我原本质疑原文平均效应可能混入地区既有脆弱性。拓展结果并没有推翻原文：18个预设规格方向全部为负，DML-IV也没有改变同口径2SLS。但估计幅度对人口权重和控制设定敏感，处理前结果并非完全为零，且简单产业与教育特征无法解释异质性。更清楚的发现是，贸易冲击没有通过人口迁移快速消失，而是转化为当地失业、退出劳动力市场、收入下降和转移支付增加。

因此，本项目的贡献不是找到一个更显著的模型，而是说明：**原文方向稳健，但平均效应的大小、代表对象和地方调整机制需要比一张基准回归表更谨慎地解释。**

## 11. 方法边界

- 当前行业集中度不是Rotemberg权重。
- 空间标签placebo不是行业shock随机化推断。
- Stata 16 DML-IV没有人口权重与州级聚类，因此只作点估计敏感性。
- 调整渠道不是严格的因果中介分析。
- 这些限制均已写入审查表、工作日志和AI披露文件。
"""
    ),
]

notebook = {
    "cells": cells,
    "metadata": {
        "kernelspec": {
            "display_name": "Python 3",
            "language": "python",
            "name": "python3",
        },
        "language_info": {"name": "python", "version": "3"},
    },
    "nbformat": 4,
    "nbformat_minor": 5,
}

NOTEBOOK.write_text(json.dumps(notebook, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
print(f"wrote {NOTEBOOK} with {len(cells)} cells")
