# 数据来源记录

当前阶段已确定最终论文并下载作者公开数据镜像。本文件记录候选论文的数据来源和状态。

| 论文 | 数据来源 | 当前状态 |
|---|---|---|
| Hornbeck (2012), The Enduring Impact of the American Dust Bowl | https://doi.org/10.3886/E112528V1 | 未下载 |
| Autor, Dorn and Hanson (2013), The China Syndrome | https://doi.org/10.3886/E112670V1; 作者镜像: https://www.ddorn.net/data/Autor-Dorn-Hanson-ChinaSyndrome-FileArchive.zip | 已下载作者镜像 |
| Juhasz (2018), Temporary Protection and Technology Adoption | https://doi.org/10.3886/E113114V1 | 未下载 |
| Dell (2010), The Persistent Effects of Peru's Mining Mita | https://dell-research-harvard.github.io/projects/498mita | 未下载 |
| Donaldson (2018), Railroads of the Raj | https://doi.org/10.3886/E231355V1 | 未下载 |
| Fajgelbaum et al. (2020), The Return to Protectionism | https://doi.org/10.7910/DVN/KSOVSE | 未下载 |
| Valencia Caicedo (2019), The Mission | https://academic.oup.com/qje/article/134/1/507/5123742 | 未下载 |
| Nunn (2008), The Long-Term Effects of Africa's Slave Trades | https://nathannunn.arts.ubc.ca/data/ | 未下载 |

## The China Syndrome 数据记录

- openICPSR 页面: https://www.openicpsr.org/openicpsr/project/112670/version/V1/view
- 命令行访问 openICPSR 时遇到 Cloudflare/JavaScript challenge, 未能直接用 `Invoke-WebRequest` 下载。
- 替代下载来源: https://www.ddorn.net/data/Autor-Dorn-Hanson-ChinaSyndrome-FileArchive.zip
- 原始压缩包保存位置: `data/raw/china_syndrome/Autor-Dorn-Hanson-ChinaSyndrome-FileArchive.zip`
- 原始解压目录: `data/raw/china_syndrome/extracted/Autor-Dorn-Hanson-ChinaSyndrome-FileArchive/`
- 可运行工作副本: `data/working/china_syndrome/Autor-Dorn-Hanson-ChinaSyndrome-FileArchive/`
- 文件清单: `data/raw/china_syndrome/relative_file_inventory.txt`

解压包包含:

- `do/`: 作者 Stata 复现脚本
- `dta/`: 核心 Stata 数据
- `log/`: 作者原始日志和表格输出
- `tab-fig/`: 原始论文表格和图形 Excel 输出
- `other/`: 行业代码和中间构造代码
- `Readme.pdf`: 数据包说明

后续继续记录:

- 原始下载链接
- 下载日期
- 文件清单
- 是否有 README
- 原始代码语言
- 是否能直接运行
- 与原文核心结果的核对情况
