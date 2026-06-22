# 输出文件说明

本目录保存复现、扩展和 PPT 输出:

- 复现得到的表格
- 复现得到的图形
- 课程方法扩展结果
- 展示用图片
- 最终展示草稿或导出文件

建议后续结构:

| 子目录 | 用途 |
|---|---|
| `tables/` | 复现表格和扩展表格 |
| `figures/` | 复现图形和扩展图形 |
| `slides/` | 展示材料 |
| `checks/` | 与原文结果核对的记录 |

当前已生成:

- `tables/tab_*.scsv`: 作者核心 Stata 脚本复现输出表
- `tables/extension_shift_share_industry_concentration.csv`: 行业层面中国进口增长集中度
- `tables/extension_baseline_balance.csv`: 高低暴露地区基期平衡
- `tables/extension_heterogeneity.csv`: 按基期制造业占比和教育结构分组的异质性估计
- `checks/*.log`: Stata 运行日志、依赖检查和变量审计
