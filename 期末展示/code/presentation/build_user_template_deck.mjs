import fs from "node:fs/promises";
import path from "node:path";
import { FileBlob, PresentationFile } from "@oai/artifact-tool";

const [sourcePptx, finalPptx, tmpDir] = process.argv.slice(2);
if (!sourcePptx || !finalPptx || !tmpDir) {
  throw new Error("Usage: node build_user_template_deck.mjs <source.pptx> <final.pptx> <tmp-dir>");
}

const mappings = [
  { source: 1, role: "title" },
  { source: 2, role: "section: question" },
  { source: 4, role: "own critique" },
  { source: 6, role: "paper and data" },
  { source: 7, role: "research workflow" },
  { source: 8, role: "identification" },
  { source: 5, role: "section: replication" },
  { source: 4, role: "core replication" },
  { source: 6, role: "robustness audit" },
  { source: 9, role: "section: critiques" },
  { source: 10, role: "three critiques" },
  { source: 11, role: "industry concentration" },
  { source: 12, role: "pretrend and placebo" },
  { source: 7, role: "adjustment channels" },
  { source: 4, role: "conclusion and AI audit" },
  { source: 18, role: "closing" },
];

const globalEditIds = {
  1: ["sh/54zidony", "sh/q1orytsv", "sh/1gvy90je"],
  2: ["sh/lwval87e", "sh/e9cvixcz", "sh/3q5o7qpg"],
  4: ["sh/xs72x4na", "sh/x4nap4r6", "sh/1w7mp0bi", "sh/uxc3ylc7", "sh/4vmtwra5", "sh/wval87ed", "sh/7adsji5s", "sh/z61032ls", "sh/oza1gvy9"],
  5: ["sh/6hcrmhk3", "sh/d8v6psfi", "sh/5wjudg7a"],
  6: ["sh/5o7qpg3e", "sh/36hcrmhk", "sh/eloj2t83", "sh/l0rqd4vm", "sh/wfyxobm5", "sh/7u54zido", "sh/ed8bat47", "sh/psfil0rq", "sh/w7mp0bi9", "sh/wb2hwfyx", "sh/lwval87e", "sh/e9cvixcz", "sh/3q5o7qpg"],
  7: ["sh/7qpg3ex0", "sh/0bi9s36h", "sh/pg3ex0nu", "sh/7mp0bi9s", "sh/e1w7mp0b", "sh/l0rqd4vm", "sh/sfil0rqd", "sh/h0fepkzu", "sh/al87ed8b", "sh/6xkf6dcb", "sh/zed8v6ps", "sh/jqh0fepk", "sh/j2t83itg"],
  8: ["sh/3q5o7qpg", "sh/byhgn29g", "sh/vixczed8", "sh/2x4nap4r", "sh/nih4byhg", "sh/yxobm58z", "sh/gr2p8nqx", "sh/r65wjudg", "sh/90je9cvi", "sh/orytsvu9"],
  9: ["sh/6hcrmhk3", "sh/d8v6psfi", "sh/5wjudg7a"],
  10: ["sh/xczed8v6", "sh/xobm58z2", "sh/94fu18jq", "sh/rqd4vmtw", "sh/25kb6xkf", "sh/x0nuxc3y", "sh/m94fu18j"],
  11: ["sh/hoza1gvy", "sh/s36hcrmh", "sh/d8v6psfi", "sh/xc3ylc7u", "sh/mlkjm1cf", "sh/x0nuxc3y", "sh/nuxc3ylc", "ch/loj2t83i"],
  12: ["sh/3ylc7u54", "sh/47y1kre1", "sh/8bat47y1", "sh/1w7mp0bi", "sh/jqh0fepk", "sh/9w3m94fu", "sh/r2p8nqxs"],
  14: ["sh/p8nqxs72", "sh/0nuxc3yl", "sh/ih4byhgn", "sh/p4r65wju", "sh/4r65wjud", "sh/xc3ylc7u", "sh/f6dcbulw", "sh/4zidonyd", "sh/ylc7u54z"],
  15: ["sh/vahoza1g", "sh/6tovahoz", "sh/zed8v6ps", "sh/oza1gvy9", "sh/al87ed8b", "sh/z61032ls", "sh/wra5gbq1", "sh/36hcrmhk", "sh/obm58z25"],
  16: ["sh/tovahoza", "sh/hk3q5o7q", "sh/e1w7mp0b", "sh/6hcrmhk3", "sh/oza1gvy9", "sh/zed8v6ps"],
  18: ["sh/u9knih4b", "sh/m58z25kb", "sh/h4byhgn2"],
};

function element(slide, id) {
  const found = slide.elements.items.find((item) => String(item.id) === String(id));
  if (!found) throw new Error(`Element ${id} not found on output slide ${slide.index + 1}`);
  return found;
}

function setText(slide, id, value) {
  element(slide, id).text = value;
}

function replaceChart(slide, categories, values) {
  const chart = slide.charts.items[0];
  if (!chart) throw new Error(`Chart not found on output slide ${slide.index + 1}`);
  chart.categories = categories;
  chart.series.clear();
  const series = chart.series.add("估计值");
  series.values = values;
  series.fill = "#B40000";
  chart.hasLegend = false;
  chart.dataLabels = { showValue: true, position: "outEnd" };
}

function applyContent(slides) {
  let s;

  s = slides[0];
  setText(s, 12, "中国冲击：复现与扩展");
  setText(s, 33, "汇报人：________");
  setText(s, 34, "2026-06-22");

  s = slides[1];
  setText(s, 11, "01");
  setText(s, 12, "研究问题与原文");
  setText(s, 13, "QUESTION & DESIGN");

  s = slides[2];
  setText(s, 5, "从质疑出发：三条可证伪预测");
  setText(s, 92, "核心质疑");
  setText(s, 91, "初始产业结构既决定暴露，也可能决定原有衰退与调整能力。");
  setText(s, 10, "预测 1");
  setText(s, 9, "若混入长期衰退，future exposure 应预测处理前负趋势。");
  setText(s, 28, "预测 2");
  setText(s, 27, "若控制不足，高维控制或正式交互项会明显改变估计。");
  setText(s, 130, "预测 3");
  setText(s, 129, "若冲击留在当地，就业下降应转为非就业、收入损失与财政缓冲。");

  s = slides[3];
  setText(s, 5, "原文研究对象与数据");
  [[52,53,"研究单位","722 个 commuting zones"],[54,55,"时期","1990-2007；处理前回看 1970-1990"],[56,57,"处理","美国 CZ 的中国进口暴露"],[58,59,"工具变量","其他高收入国家的中国进口增长"],[60,61,"核心结果","就业、失业、NILF 与工资"],[62,63,"复现包","openICPSR + 作者 Stata 代码"]].forEach(([a,b,t,d])=>{setText(s,a,t);setText(s,b,d);});

  s = slides[4];
  setText(s, 20, "从原文到自己的检验");
  [[26,75,76,"01","读论文","明确平均 2SLS 回答什么"],[32,27,28,"02","复现","锁定权重、控制和聚类口径"],[38,33,34,"03","质疑","把直觉写成可证伪预测"],[44,39,40,"04","扩展","用 placebo、DML、交互项和机制检验"]].forEach(([tag,title,body,n,t,d])=>{setText(s,tag,n);setText(s,title,t);setText(s,body,d);});

  s = slides[5];
  setText(s, 20, "识别策略：shift-share IV");
  setText(s, 52, "初始行业份额");
  setText(s, 45, "外部行业冲击");
  setText(s, 108, "预测暴露");
  setText(s, 78, "相关性");
  setText(s, 79, "产业结构将外部中国供给冲击映射到本地暴露。");
  setText(s, 102, "排除限制");
  setText(s, 103, "初始产业结构不能通过其他趋势直接影响结果。");
  setText(s, 105, "我的关注");
  setText(s, 106, "识别是否集中？处理前趋势是否为零？平均效应是否掩盖调整差异？");

  s = slides[6];
  setText(s, 4, "02");
  setText(s, 12, "复现与方法审计");
  setText(s, 7, "REPLICATION & AUDIT");

  s = slides[7];
  setText(s, 5, "核心结果：作者 2SLS 可以复现");
  setText(s, 92, "制造业就业"); setText(s, 91, "-0.596（SE 0.099），显著下降。");
  setText(s, 10, "失业"); setText(s, 9, "+0.221（SE 0.058），部分转为失业。");
  setText(s, 28, "退出劳动力"); setText(s, 27, "+0.553（SE 0.150），更多转为 NILF。");
  setText(s, 130, "复现口径"); setText(s, 129, "作者权重、完整控制、州级聚类；Stata log 无致命错误。");

  s = slides[8];
  setText(s, 5, "稳健性审计：方向稳定，幅度敏感");
  [[52,53,"作者口径","加权 2SLS = -0.596（SE 0.099）"],[54,55,"同样本非加权","2SLS = -0.303；估计对象改变"],[56,57,"DML-IV","-0.304；与同口径 2SLS 接近"],[58,59,"规格曲线","18/18 为负；范围 [-0.888, -0.087]"],[60,61,"正式异质性","三个交互项均不显著"],[62,63,"解释","方向稳健，幅度与政策含义敏感"]].forEach(([a,b,t,d])=>{setText(s,a,t);setText(s,b,d);});

  s = slides[9];
  setText(s, 4, "03");
  setText(s, 12, "质疑与拓展检验");
  setText(s, 7, "CRITIQUE & TESTS");

  s = slides[10];
  setText(s, 20, "三项质疑必须各有对应检验");
  setText(s, 6, "识别来源"); setText(s, 15, "行业 shock 是否高度集中？能否重建真正识别权重？");
  setText(s, 9, "反事实趋势"); setText(s, 8, "高暴露 CZ 在处理前是否已沿同方向衰退？");
  setText(s, 12, "地方韧性"); setText(s, 11, "冲击由迁移、非就业还是财政缓冲吸收？");

  s = slides[11];
  setText(s, 5, "检验 1：行业冲击集中度");
  setText(s, 18, "集中度"); setText(s, 19, "前 10 行业贡献 39.2%，HHI = 0.0218。");
  setText(s, 25, "数据边界"); setText(s, 26, "公开包缺少 CZ×industry 初始就业 shares。");
  setText(s, 29, "诚实结论"); setText(s, 30, "这是 shock 集中度，不是 Rotemberg 权重。");
  replaceChart(s, ["Top 1", "Top 5", "Top 10", "Top 25"], [7.9, 25.8, 39.2, 57.0]);

  s = slides[12];
  setText(s, 5, "检验 2：前趋势与 Placebo");
  setText(s, 35, "处理前趋势"); setText(s, 44, "1970s 为 +0.431；1980s 为 -0.130，并非持续同方向负趋势。");
  setText(s, 45, "联合检验"); setText(s, 47, "joint p = 0.010：处理前动态并非完全为零。");
  setText(s, 56, "空间 placebo"); setText(s, 58, "重排 CZ 标签 500 次，p = 0.002；观察系数远离随机分布。");

  s = slides[13];
  setText(s, 20, "检验 3：冲击主要在当地被吸收");
  [[26,75,76,"01","制造业就业","-0.596（SE 0.099）"],[32,27,28,"02","非制造业","-0.178（SE 0.137）"],[38,33,34,"03","失业","+0.221（SE 0.058）"],[44,39,40,"04","退出劳动力","+0.553（SE 0.150）"]].forEach(([tag,title,body,n,t,d])=>{setText(s,tag,n);setText(s,title,t);setText(s,body,d);});

  s = slides[14];
  setText(s, 5, "结论：数据迫使我修正最初的故事");
  setText(s, 92, "支持原文"); setText(s, 91, "18 个规格均为负；DML-IV 约等于同口径 2SLS。");
  setText(s, 10, "修正幅度"); setText(s, 9, "权重、控制与时期改变估计大小。");
  setText(s, 28, "政策含义"); setText(s, 27, "非就业、收入损失和转移支付共同吸收冲击。");
  setText(s, 130, "AI 审计"); setText(s, 129, "保留失败、修正与验证记录；未实现的权重检验主动披露。");

  s = slides[15];
  setText(s, 12, "谢谢");
  setText(s, 5, "Questions & Discussion");
  setText(s, 33, "汇报人：________");
}

async function writeText(file, text) {
  await fs.writeFile(file, text, "utf8");
}

async function main() {
  await fs.mkdir(tmpDir, { recursive: true });
  await fs.mkdir(path.dirname(finalPptx), { recursive: true });
  const deck = await PresentationFile.importPptx(await FileBlob.load(sourcePptx));
  const sourceSlides = [...deck.slides.items];
  const outputSlides = mappings.map((mapping) => sourceSlides[mapping.source - 1].duplicate());
  const outputSet = new Set(outputSlides);
  for (const slide of [...deck.slides.items]) if (!outputSet.has(slide)) slide.delete();
  outputSlides.forEach((slide, index) => slide.moveTo(index));

  const starter = await PresentationFile.exportPptx(deck);
  await starter.save(path.join(tmpDir, "template-starter.pptx"));
  const starterLayoutDir = path.join(tmpDir, "template-starter-layout");
  await fs.mkdir(starterLayoutDir, { recursive: true });
  for (let i = 0; i < outputSlides.length; i += 1) {
    const layout = await outputSlides[i].export({ format: "layout" });
    await writeText(path.join(starterLayoutDir, `slide-${String(i + 1).padStart(2, "0")}.layout.json`), await layout.text());
  }

  applyContent(outputSlides);
  const frameMap = {
    outputSlides: mappings.map((mapping, index) => ({
      outputSlide: index + 1,
      sourceSlide: mapping.source,
      narrativeRole: mapping.role,
      reuseMode: "duplicate-slide",
      editTargets: globalEditIds[mapping.source].map((shapeId) => ({ shapeId, action: "rewrite" })),
    })),
    omittedSourceSlides: [
      { sourceSlide: 3, reason: "Most sample copy is outside accessible inherited text slots." },
      { sourceSlide: 13, reason: "A fourth section divider is unnecessary." },
      { sourceSlide: 14, reason: "Complex process graphics do not survive artifact-tool export faithfully." },
      { sourceSlide: 15, reason: "Complex arrow graphics do not survive artifact-tool export faithfully." },
      { sourceSlide: 16, reason: "Donut graphics do not survive artifact-tool export faithfully." },
      { sourceSlide: 17, reason: "Radial diagram is too dense and does not export faithfully." },
    ],
  };
  await writeText(path.join(tmpDir, "template-frame-map.json"), JSON.stringify(frameMap, null, 2));
  await writeText(path.join(tmpDir, "template-audit.txt"), "18-slide Renmin University template; preserve Microsoft YaHei typography, red/white palette, campus images, logos, page chrome, spacing, and all inherited geometry. Output uses 16 duplicated source slides and adds no new visual primitives. artifact-tool imports, inspects, edits, and exports the deck, but its Canvas renderer fails on complex source objects; visual QA uses LibreOffice PDF rendering.\n");
  await writeText(path.join(tmpDir, "deviation-log.txt"), "Source slides 3 and 17 omitted. Source slide 11 reused for two native charts. Source slide 16 metrics rewritten from percentages to empirical audit values. No images, logos, page furniture, or layout elements replaced.\n");
  await writeText(path.join(tmpDir, "source-notes.txt"), "Empirical content: verified CSV outputs and executed notebook under C:\\Users\\26566\\Desktop\\kejian\\期末展示. Paper: Autor, Dorn, and Hanson (2013), The China Syndrome. Visual assets: user-provided template only.\n");

  const inspect = await deck.inspect({ type: "presentation", include: "slides,shapes,text,charts", maxChars: 120000 });
  await writeText(path.join(tmpDir, "final-inspect.ndjson"), inspect.ndjson);
  const layoutDir = path.join(tmpDir, "layout", "final");
  await fs.mkdir(layoutDir, { recursive: true });
  for (let i = 0; i < outputSlides.length; i += 1) {
    const layout = await outputSlides[i].export({ format: "layout" });
    await writeText(path.join(layoutDir, `slide-${String(i + 1).padStart(2, "0")}.layout.json`), await layout.text());
  }
  const final = await PresentationFile.exportPptx(deck);
  await final.save(finalPptx);
  console.log(JSON.stringify({ finalPptx, slides: outputSlides.length }));
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
