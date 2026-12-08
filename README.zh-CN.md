# data2fig

[English](README.md) · [中文](README.zh-CN.md) · [Español](README.es.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Français](README.fr.md)

*本文是英文版 [README.md](README.md) 的翻译；如有出入，以英文版为准。*

data2fig 是一个 Claude 技能，可以把你的数据或对一张示意图的描述变成**一个 R 脚本**。把脚本粘贴到 RStudio 中并按 *Source*：它会画出一张符合 *Nature* 图表标准的图（宽 89 或 183 mm，5–7 pt Arial 字体，8 pt 粗体分图字母，色盲读者也能区分的颜色，可编辑的 PDF 和 SVG），按这些规则检查该图，并且**只要有任何一条规则不通过，就什么都不保存**。数据步骤用 R 编写，或在 SQL 模式下用 DuckDB SQL 编写；两者得到的图完全相同。文档模式会把同一张图放大输出，用于作业、报告和学位论文。

> **只需要改脚本最上面的设置。** 每个脚本开头都有一小段设置：`MODE`（"r" 或 "sql"）、`DATA_FILE`（你的 CSV 或 Excel 文件）、列名和坐标轴标题。可以在那里加的可选行：`SHEET` 和 `SKIP`（Excel）、`WIDE_COLS`（每列一组或一个时间点的表）、`COLOURS`（你自己的配色）或 `GROUP_COLOURS`（给某一组指定颜色；检查照样进行）和 `TARGET <- "document"`（报告和论文用的大字号）。设置下面的内容都不用动。Claude 写完脚本后，会在回复最后列出具体要改哪几行。

| 数据图 | 生物学图 | 算法示意图 |
|---|---|---|
| ![带拟合线的散点图](gallery/scatter_regression.png) | ![生存曲线](gallery/survival.png) | ![图着色](gallery/graph_colouring.png) |

**[图表菜单：74 个示例脚本中的 77 种图表类型，每种都附有一张图片和一段可复制的请求 →](docs/figure-menu.md)**

## 你会得到什么

- **一个自包含的脚本**：包安装、规则、检查、数据步骤和绘图全部在一个 `.R` 文件里。
- 控制台中的**检查表**：每条规则都标出 PASS、WARN 或 FAIL 以及测得的数值。任何一项 FAIL 都会让脚本在保存之前停止。
- `nature_figures/` 中的**四个图文件**：PDF（矢量图，嵌入 Arial，文字可编辑；这是用来投稿的文件）、SVG、PNG（600 dpi 预览）和 TIFF（300 dpi，用于 Extended Data）。
- **源数据**：所绘制的数值，保存为 CSV。
- 根据计算值生成的**图注草稿**：n、所用的检验和精确 P 值、报告估计值时的 95 % 置信区间，以及因缺失值而排除的行。
- **R = SQL**：切换 `MODE` 会得到逐字节相同的源数据；测试会对每个数据示例检查这一点。

## 使用方法

1. **添加技能**。该技能就是文件夹 [`skill/data2fig`](skill/data2fig)。在 Claude Code 中，把它复制到 `~/.claude/skills/`。在 Claude 应用中，把它作为自定义技能上传（该文件夹的 `.zip` 压缩包）。
2. **用四行提出请求**。如果缺少某些信息，或者你只说“帮我做一张 Nature 图”，技能会展示图表菜单并询问其余信息：
   ```
   用 data2fig 做一张 Nature 图。
   数据：tumours.csv（列：mouse, group, day, volume_mm3）
   要点：接受治疗的小鼠长出的肿瘤比对照组小。
   模式：SQL。宽度：单栏（89 mm）。
   ```
   当技能能读取你的文件时，它会先检查文件（列、每组的 n、缺失值）。它会说明自己选择了哪种图表类型以及原因，并且绝不编造数据。
3. **在 RStudio 中打开脚本并按 *Source***。技能会尽可能以一个 `.R` 文件的形式给出脚本，否则以一个可粘贴的代码块给出。文件会出现在 R 工作目录下的 `nature_figures/` 中；如果某条规则不通过，脚本会指出是哪一条，并且什么都不保存。

**不用 AI 也能重复使用**。脚本归你所有。把 `DATA_FILE` 指向另一个列相同的 CSV，或者修改 `MODE`，然后再按一次 *Source*。

## 两分钟试用，无需 AI

你需要 R 和 RStudio。测试在 R 4.5.2 上运行；第 2–4 步中的 penguins 演示数据随 R 4.5 或更高版本提供。脚本首次运行时会从 CRAN 安装缺少的包，因此耗时更长；[`setup.R`](setup.R) 会一次装好所有包，并检查 Arial 和 PDF 设备。

1. **一张示意图**：打开 [`examples/logic_recursion_tree.R`](examples/logic_recursion_tree.R) 并按 *Source*。
2. **一张数据图，R 模式**：打开 [`examples/data_scatter_regression_r_or_sql.R`](examples/data_scatter_regression_r_or_sql.R) 并按 *Source*。`DATA_FILE <- NULL` 会使用内置的演示数据。
3. **同一张图，SQL 模式**：在靠近顶部的位置，把 `MODE <- "r"` 改为 `MODE <- "sql"`，然后再按一次 *Source*。现在由 DuckDB 准备数据；图和源数据完全相同。
4. **看它拒绝保存**：[`examples/showcase_demo.R`](examples/showcase_demo.R) 先保存一张正确的图，然后把它改成红–绿配色、4 pt 文字并加上网格线。工具包会拦下修改后的图，并逐条指出违反的规则。

## 文档模式

对于正文为 11–12 pt 的作业、报告和学位论文章节，在请求中加上“文档尺寸”。脚本随后会设置 `TARGET <- "document"`，把同样的设计放大输出；其余所有检查照常运行。

| | Nature（默认） | 文档 |
|---|---|---|
| 长度 | 按设计尺寸：宽 89 或 183 mm | × 1.5：89 mm 的设计打印出来宽 133.5 mm |
| 文字 | 5–7 pt；分图字母 8 pt 粗体 | + 3 pt：8–10 pt；分图字母 11 pt 粗体 |
| 最大图幅 | 183 × 170 mm | 打印尺寸 165 × 230 mm（A4 用 `DOC_WIDTH_MM <- 160`；`DOC_HEIGHT_MM` 为图题留出空间） |
| 文件 | PDF、SVG、PNG、TIFF | 按打印尺寸输出的 PDF、SVG、PNG：以 100 % 插入 |

如果设计太大、放不进页面，脚本会停止并给出建议，例如把分图堆叠排列。

## 全部图表类型

点击名称打开对应脚本（粘贴到 RStudio 后点 *Source*）。数据模板（`data_`、`bio_`、`byod_`）可用 R 模式或 SQL 模式；数学和示意图模板只有 R，因为它们没有需要 SQL 处理的数据步骤。[图表菜单](docs/figure-menu.md)为每一种附有图片和可复制的请求。

| 主题 | 图表类型 |
|---|---|
| **组间比较** | [带全部数据点的箱线图](examples/data_box_points_r_or_sql.R) · [带数据点的分组柱状图](examples/data_grouped_bars_r_or_sql.R) · [配对前后对比](examples/data_paired_slopes_r_or_sql.R) · [SuperPlot（重复实验）](examples/data_superplot_r_or_sql.R) · [森林图](examples/data_forest_plot_r_or_sql.R) · [回归系数图](examples/data_coefficient_plot_r_or_sql.R) · [事件研究图](examples/data_event_study_r_or_sql.R) · [方法基准比较](examples/data_benchmark_dots_r_or_sql.R) · [qPCR 相对表达（ΔΔCt）](examples/data_qpcr_ddct_r_or_sql.R) · [火山图](examples/data_volcano_r_or_sql.R) · [曼哈顿图和 QQ 图（GWAS）](examples/data_manhattan_qq_r_or_sql.R) · [UpSet 图（集合交集）](examples/data_upset_r_or_sql.R) |
| **关系与拟合** | [带拟合线的散点图](examples/data_scatter_regression_r_or_sql.R) · [双对数幂律图](examples/data_loglog_powerlaw_r_or_sql.R) · [分箱散点图（超大样本）](examples/data_binned_scatter_r_or_sql.R) · [两轴都带误差棒的均值图](examples/data_xy_errorbars_r_or_sql.R) · [PCA 得分图](examples/data_pca_scores_r_or_sql.R) · [模型拟合与残差图](examples/data_fit_residuals_r_or_sql.R) · [线性化物理定律](examples/data_clausius_clapeyron_r_or_sql.R) · [相关矩阵](examples/data_corr_matrix_r_or_sql.R) |
| **生物与医学** | [带风险人数表的 Kaplan–Meier 生存曲线](examples/bio_survival_r_or_sql.R) · [药代动力学：血药浓度–时间曲线与 AUC](examples/data_pk_r_or_sql.R) · [分组剂量反应图](examples/data_dose_response_r_or_sql.R) · [带 EC50 的剂量反应曲线](examples/data_dose_response_4pl_r_or_sql.R) · [Michaelis–Menten 动力学](examples/data_michaelis_menten_r_or_sql.R) · [临床预测模型的校准曲线](examples/data_calibration_r_or_sql.R) · [功效曲线（样本量）](examples/math_power.R) · [单细胞降维图（t-SNE/UMAP）](examples/data_tsne_embedding_r_or_sql.R) · [标记基因点图](examples/data_marker_dotplot_r_or_sql.R) · [系统发育树](examples/data_phylo_tree_r_or_sql.R) · [功率谱与时频图（脑电）](examples/data_spectrum_r_or_sql.R) · [基因表达噪声（Gillespie）](examples/math_gillespie.R) · [传染病模型（SIR/SEIR）](examples/math_epidemic.R) · [Bland–Altman 一致性图](examples/data_bland_altman_r_or_sql.R) · [瀑布图和泳道图（肿瘤疗效）](examples/data_waterfall_swimmer_r_or_sql.R) |
| **时间、分布与光谱** | [时间进程（均值 ± 带）](examples/data_time_course_r_or_sql.R) · [带不确定性带的时间序列](examples/data_timeseries_band_r_or_sql.R) · [同一面板中的多条带状曲线](examples/data_band_overlay_r_or_sql.R) · [带密度曲线的直方图](examples/data_histogram_density_r_or_sql.R) · [云雨图或小提琴图](examples/data_raincloud_r_or_sql.R) · [堆叠（错开）光谱](examples/data_stacked_spectra_r_or_sql.R) |
| **地图、网格与空间** | [带等值线的彩色图](examples/data_field_map_r_or_sql.R) · [聚类热图](examples/data_clustered_heatmap_r_or_sql.R) · [全球距平图](examples/data_anomaly_map_r_or_sql.R) · [空间点格局（Voronoi、Ripley L）](examples/data_spatial_r_or_sql.R) |
| **模型评估** | [分类器评估（ROC、混淆矩阵）](examples/data_ml_evaluation_r_or_sql.R) · [学习曲线](examples/data_learning_curves_r_or_sql.R) · [MCMC 贝叶斯回归](examples/data_mcmc_r_or_sql.R) |
| **网络与数据形状** | [网络：模块、度分布、枢纽](examples/data_network_r_or_sql.R) · [持续同调](examples/data_tda_persistence_r_or_sql.R) · [Mapper 图](examples/data_mapper_r_or_sql.R) |
| **数学（无需数据）** | [相图](examples/math_phase_portrait.R) · [斜率场](examples/math_slope_field.R) · [分岔图](examples/math_bifurcation.R) · [Hopf 分岔](examples/math_hopf.R) · [图的性质（匹配、欧拉、哈密顿）](examples/math_graph_properties.R) · [图同构](examples/math_isomorphism.R) · [单纯复形](examples/math_simplicial.R) |
| **算法、逻辑与计数** | [递归树](examples/logic_recursion_tree.R) · [状态机](examples/logic_state_machine.R) · [动态规划表](examples/logic_dp_table.R) · [图算法](examples/logic_graph_algorithms.R) · [拓扑排序](examples/logic_topological_order.R) · [图着色](examples/logic_graph_colouring.R) · [二叉搜索树](examples/logic_binary_search_tree.R) · [哈斯图](examples/logic_hasse_diagram.R) · [带真值表的逻辑电路](examples/logic_logic_circuit.R) · [排序网络](examples/logic_sorting_network.R) · [最大流与最小割](examples/logic_max_flow.R) · [隔板法（星与杠）](examples/logic_stars_and_bars.R) · [集合划分（Stirling、Bell 数）](examples/logic_set_partitions.R) · [乘法原理计数](examples/logic_slot_counting.R) |
| **研究设计** | [样本流程图（CONSORT 式）](examples/data_exclusion_flowchart_r_or_sql.R) · [研究设计时间线](examples/logic_timeline.R) |
| **自带数据** | [凝胶或 Western blot 及灰度定量](examples/byod_gel_blot_r_or_sql.R) · [显微图版（各通道与合并）](examples/byod_microscopy_plate_r_or_sql.R) · [基因集富集点图](examples/byod_enrichment_r_or_sql.R) · [带参考峰的粉末 XRD](examples/byod_xrd_r_or_sql.R) |

## 使用你自己的数据

印迹、显微照片、富集分析结果或衍射图样都不能编造，因此这四种图表类型是不带演示数据的模板。在你于顶部设置好文件之前，模板会在绘图前停止，列出它需要的文件，并且不写入任何内容。

| 模板 | 你的文件 |
|---|---|
| [凝胶或 Western blot 图及光密度分析](examples/byod_gel_blot_r_or_sql.R) | 未裁剪的图像（PNG 或 TIFF）、泳道表、以像素为单位的条带框、你的分子量标准（ladder） |
| [显微图版（各通道及合并图）](examples/byod_microscopy_plate_r_or_sql.R) | 一个为每个通道列出一个图像文件的 CSV，以及以 µm 为单位的像素尺寸 |
| [基因集富集点图](examples/byod_enrichment_r_or_sql.R) | 你的富集分析工具输出的结果表（脚本本身不运行任何检验） |
| [带参考峰线的粉末 XRD 图](examples/byod_xrd_r_or_sql.R) | 你的衍射图谱（`.xy` 或 `.csv`），以及峰位列表或立方晶格常数 |

图像模板会对你的原始图像进行裁剪、排版和标注，并对整幅图像应用同一个线性显示范围；除此之外不做任何像素编辑。

## 数学与模型：方程、图论、拓扑与模拟

有九个模板从方程或边表而不是数据出图。在脚本顶部设置即可；不需要数据文件，也没有 SQL 模式。

| 模板 | 画出什么 |
|---|---|
| [相图](examples/math_phase_portrait.R) | 对 dx/dt = f(x, y)、dy/dt = g(x, y)：方向箭头、零斜线、平衡点及其类型（结点、螺旋点、鞍点、中心，由雅可比矩阵的特征值判断）、轨线和鞍点的分界线。可选：Lyapunov 函数 V 的等值线及 dV/dt 的符号、高亮一条轨线、参考直线、只沿时间正向画轨线 |
| [斜率场](examples/math_slope_field.R) | 对 dy/dt = F(t, y)：斜率场，以及从你给的初值出发的解曲线；若方程是自治的，还画出平衡解和相线，并标出每个平衡点是稳定、不稳定还是半稳定 |
| [分岔图](examples/math_bifurcation.R) | 对 dx/dt = F(x, μ)：平衡点随参数的变化，稳定的画实线、不稳定的画虚线，找出并标明分岔点（鞍结、跨临界、叉形），并给出有两个稳定状态的参数区间（双稳态、滞后） |
| [Hopf 分岔](examples/math_hopf.R) | 对 dx/dt = f(x, y, μ)、dy/dt = g(x, y, μ)：系统随 μ 变化何时开始振荡。平衡点随 μ 的变化（稳定的画实线、不稳定的画虚线）、稳定极限环的范围、Hopf 点及其频率和类型（超临界或亚临界）、含极限环的相平面，以及随时间的变化 |
| [传染病模型](examples/math_epidemic.R) | SIR 或 SEIR：标有速率的仓室示意图，以及各仓室人口占比随时间的变化；R0、倍增时间、峰值、最终规模和群体免疫阈值。这是确定性模型，不是预测 |
| [图的性质](examples/math_graph_properties.R) | 对用 u-v 边给出的图：最大匹配（不存在完美匹配时标出违反霍尔条件的集合）、按顺序编号的欧拉回路或欧拉路径（不存在时标出奇度顶点）、哈密顿圈或路径（或用穷举搜索说明不存在）、二部图的两部分（或一个最短奇圈）、割点和桥 |
| [图同构](examples/math_isomorphism.R) | 对用 u-v 边给出的两个图：它们是不是同一个图。用 VF2 搜索找到同构，并把一个图按另一个图的布局重画来展示；不同构时给出证明二者不同的不变量 |
| [单纯复形](examples/math_simplicial.R) | 对按顶点名给出的三角形、边和顶点：在平面上画出复形，给出欧拉示性数 V − E + F，以及由模 2 边界矩阵算出的 Betti 数（连通块、洞、空腔） |
| [功效曲线](examples/math_power.R) | 用于研究设计：t 检验（两组或配对）或两个比例比较的功效随样本量的变化，每个假设效应量一条曲线，并给出达到 80% 功效所需的样本量（精确的非中心 t 分布） |
| [基因表达噪声（Gillespie）](examples/math_gillespie.R) | 对给定速率的基因 → mRNA → 蛋白质（或直接合成和降解蛋白质）：用精确随机模拟得到单细胞拷贝数随时间的变化、确定性平均值，以及细胞间分布与理论的比较（Fano 因子；负二项分布或泊松分布） |

所有结果都是计算出来的（牛顿法、四阶 Runge–Kutta 法、网格上的零等值线、增广路、Hierholzer 算法和 Tarjan 算法、回溯搜索），图注会写明方法和结论成立的原因。在网格上检查 dV/dt 可以辅助 Lyapunov 论证，但不能代替证明。

## 网络、拓扑与空间

四个数据模板（R 或 SQL 模式），回答的是关于结构的问题，而不是组间差异：

| 模板 | 展示什么 |
|---|---|
| [网络](examples/data_network_r_or_sql.R) | 由边表得到模块、度分布和枢纽节点（示例：酵母蛋白质相互作用网络） |
| [持续同调](examples/data_tda_persistence_r_or_sql.R) | 每个样本的多项测量（细胞、构象、病人）是否形成环、簇或空洞：点云、持续条形码和持续图，用 Ripser 计算 |
| [Mapper 图](examples/data_mapper_r_or_sql.R) | 点云的整体形状：轨迹是否分叉、绕回形成环，或分成几个独立的群体 |
| [空间点模式](examples/data_spatial_r_or_sql.R) | 视野中细胞的位置：Voronoi 分割、与完全空间随机比较的 Ripley L 函数，以及两类细胞是否相互独立地排布（示例：兔视网膜中的 on 和 off 无长突细胞） |

图注会写明计算了什么、怎么算的。持续同调和 Mapper 描述的是形状，不做显著性检验；空间模板给出蒙特卡罗检验。

## 每个脚本如何自我检查

每个脚本都带有同一个工具包 [`src/kit.R`](src/kit.R)，并分三个阶段进行检查：

| 阶段 | 检查内容 | 不通过时 |
|---|---|---|
| 绘图之前 | 图形设备实际会使用的字体：Arial 或 Helvetica | 停止并说明如何安装 Arial |
| 图本身，`nature_check()` | 宽度和高度；文字 5–7 pt，包括上标和下标；分图字母为 8 pt 粗体小写；无网格线；连续坐标轴上有轴线和刻度线；无彩色文字；色盲读者无法区分的红–绿配对（模拟）；彩虹色标；从图中丢弃的行；落在图外的标签 | FAIL：什么都不保存 |
| | 线宽 0.25–1 pt；句首大写且带单位的坐标轴标题；Okabe–Ito 配色；点的大小 | WARN：会报告，但不阻止保存 |
| 渲染后的 PDF，`save_nature()` | 字体为 Arial 或 Helvetica，并以 TrueType 嵌入；每个词都在 5–7 pt（分图字母 8 pt）；词与词不重叠；边缘没有内容被裁掉；没有词被线、曲线、点或边框穿过；使用真正的减号而非连字符 | 什么都不保存 |

`showcase_demo.R` 在错误修改之后的输出摘录（其余 12 行均通过）：

```
Nature check: bad  (89 x 60 mm)
 check           status  detail
 Text floor      FAIL    smallest glyph 4.0 pt (min 5; plotmath scripts count at 70%)
 Axes and grid   FAIL    gridlines drawn: panel.grid.major.x, panel.grid.major.y
 Palette         WARN    outside Okabe-Ito and its tints: #E41A1C, #2CA02C
 Red-green pair  FAIL    red/orange and green not distinguishable for colour-blind readers: #E41A1C/#2CA02C (colour-blind distance 5)
BLOCKED: Figure fails the Nature spec: fix the FAIL rows above before saving.
```

这些检查测试的是可测量的规则。它们无法判断统计是否正确、图是否回答了你的问题、图是否好看，所以请查看 PNG 预览。规则及其来源：[docs/nature-rules.md](docs/nature-rules.md)。

## 用 Excel 里的数据

数据脚本既能读 CSV，也能直接读 Excel 工作簿（.xlsx、.xlsm、.xls）。

1. **整理工作表**：最上面一行是表头（列名简短，不要合并单元格），下面每行是一个观测（一只小鼠、一位患者、一个样本），每列是一个变量；不要合计行或备注行；数值列里只放数字（写 `0.05`，不要写 `<0.05` 或 `5%`）。
2. **让脚本直接读工作簿**：`DATA_FILE <- "~/Desktop/results.xlsx"`。默认读第一个工作表；要读别的工作表就加 `SHEET <- "Tumours"`（或写编号），表头上面有标题行就加 `SKIP <- 1`。脚本会把这个工作表写成一个临时 CSV，删掉空行和空列，把日期写成 `2026-12-07`；如果工作表或表头看起来不对，会停下并给出建议。之后 R 模式和 SQL 模式读的是同一张表。
3. **在脚本顶部填好列名，点 *Source***。

如果想留一份 CSV，或者先检查一下工作簿，可以打开 [`tools/excel_to_csv.R`](tools/excel_to_csv.R)，设置 `EXCEL_FILE` 后点 *Source*：它会在工作簿旁边为每个工作表写一个 CSV，并提示重复的列名和数值列里的文字。使用 skill 时也可以直接把工作簿交给 Claude。
**其他表格。** 欧洲版 Excel 存的 CSV（分号分隔、逗号作小数点、Windows 编码）和 Excel 的"CSV UTF-8"都能直接正确读取，不用设置。每列一组或一个时间点的表（`Control`、`Treated`……）用 `WIDE_COLS <- c("Control", "Treated")` 叠成两列 `group` 和 `value`，再在设置里填这两个列名。`COLOURS <- c("#1B9E77", "#D95F02", "#7570B3")` 按顺序替换配色（也可以按名称：`COLOURS <- c(blue = "#1B9E77")`）；红绿搭配或彩虹色标照样会被拒绝。`GROUP_COLOURS <- c(Control = "grey50", Treated = "#D55E00")` 给指定名称的组单独配色，图例、曲线或点以及该组的示意图方框都会一起改；名称不是图里的组时，脚本会停下并列出现有的组。

## 修改已有的图

- **ggplot2 代码**：粘贴到 [`tools/adapt_existing_ggplot.R`](tools/adapt_existing_ggplot.R) 中标出的位置，设置尺寸后点 *Source*。脚本会把标题移到图注里，套用 Nature 主题，调细线条，缩小点和文字标签，把最多七种分类颜色换成色盲友好的配色，并运行全部检查。
- **Python（matplotlib 或 seaborn）**：把代码交给 Claude；skill 会先翻译成 ggplot2（保留你的数据读取和统计），再按同样的方法修改，并说明哪些部分无法照搬。
- **只有图片（PNG、JPG、截图）**：无法可靠地修改，期刊也不允许。请用原始数据和对应的模板重画。

## 把几张图合成一张

1. 先在同一个文件夹里分别运行各个作图脚本：每个脚本都会另外把图保存为 `nature_figures/<名称>.rds`。
2. 打开 [`tools/combine_panels.R`](tools/combine_panels.R)，在 `PANELS` 里列出这些文件，用 `LAYOUT` 排版（每张图一个字母，每行一行，例如 `"AB\nCC"`；`#` 表示留空），然后点 *Source*。

面板会重新编号为 a、b、c……（本来就有 a–c 小图的图，每个小图各得一个字母），合成后的图和其他图一样要通过检查，图注草稿由各图自己的图注拼成。某个面板分到的空间太小时会被拒绝，而不是硬挤进去。在图里面自己画字母的示意图（传染病模型、Gillespie、图同构）会保留原来的字母：请把它们放在最前面，或者手动改字母。

## 工具

| 文件 | 作用 |
|---|---|
| [`tools/excel_to_csv.R`](tools/excel_to_csv.R) | 把 Excel 工作簿的每个工作表转成 CSV，并检查表格结构（作图脚本本身也能直接读 .xlsx） |
| [`tools/adapt_existing_ggplot.R`](tools/adapt_existing_ggplot.R) | 把你自己的 ggplot2 图改成符合 Nature 标准 |
| [`tools/combine_panels.R`](tools/combine_panels.R) | 把多个脚本画的图合成一张多面板图 |
| [`tools/run_tests.R`](tools/run_tests.R)、[`tools/audit_pdf.R`](tools/audit_pdf.R)、[`tools/make_gallery.sh`](tools/make_gallery.sh) | 维护者用：测试套件、PDF 审核和图库 |

## Windows 路径

R 路径中的普通反斜杠会让脚本在任何检查运行之前就停止。请使用正斜杠，如 `"C:/data/my_file.csv"`，或者把路径粘贴在 `r"( )"` 之中，如 `r"(C:\data\my_file.csv)"`。每个数据脚本都会在文件头中重复这一说明。

## 测试

在仓库根目录下，`Rscript tools/run_tests.R` 会用 `Rscript --vanilla` 在一个空文件夹中运行每个用例：

- 每个示例，凡有两种模式的都在两种模式下运行，要求 R 和 SQL 的源数据完全相同，并且必须生成 SVG；
- 故意做坏的图（必须全部被拦下），以及棘手但正确的图（必须全部通过）；
- 模板，在没有输入时必须干净地停止，并在标注为“not data”的合成输入上通过；
- 文档模式的图，按文档模式的尺寸上限进行检查。

最近一次运行：[results/results.md](results/results.md)，386 项检查中 386 项通过。

## 数据说明

脚本在你的电脑上运行。它们只读取你指定的数据文件（或内置的演示数据集），不读取其他文件；把输出写入 R 工作目录下的 `nature_figures/`；不会把你的数据发送到任何地方。首次运行时，它们会从 CRAN（`cloud.r-project.org`）下载缺少的 R 包，CRAN 能看到这些下载请求，但看不到你的数据。SQL 模式在 R 进程内部运行 DuckDB。当你在 Claude 中使用该技能时，你提供给它的任何内容（数据、列名、消息）都会按照你的 Claude 账户条款发送给 Anthropic；超出 Anthropic 已公布政策的数据保留细节，本项目并不知晓。

## 状态与局限

- **macOS**：测试套件通过，386 项检查中 386 项通过（R 4.5.2，Apple silicon）。作者也于 2026-12-07（美国中部时间）在 RStudio 中亲手测试过：新示例的 R 模式和 SQL 模式、文档模式、一张必须被拒绝的图，以及在 Claude 中使用本 skill。
- **Windows**：一位用户按步骤操作并保存了一张图；测试套件尚未在 Windows 上运行。
- **Linux**：未测试。许多 Linux 系统没有 Arial；此时工具包会在绘图前停止，并说明如何安装。
- **不支持**：交互式或网页图表、其他绘图语言、AI 生成的图像。氨基酸序列需要等宽字体，而 PDF 审核会拒绝这种字体。
- **其他图表类型**：[docs/figure-catalogue.md](docs/figure-catalogue.md) 列出了 119 种，其中许多尚未加入菜单。照样可以提出请求：技能会说出它能画的最接近的类型。

## 仓库结构

| 路径 | 内容 |
|---|---|
| [`skill/data2fig/`](skill/data2fig) | Claude 技能：`SKILL.md`、工具包和模板 |
| [`docs/`](docs) | 图表菜单、规则与来源、图表目录 |
| [`examples/`](examples) | 每种图一个可直接粘贴到 RStudio 的脚本，由 [`build.sh`](build.sh) 生成 |
| [`src/`](src) | 工具包和各图的源文件（修改这些文件，然后运行 `./build.sh`） |
| [`gallery/`](gallery) | 渲染好的图：PNG 预览和 PDF |
| [`tests/`](tests)、[`tools/`](tools)、[`results/`](results) | 测试用例、运行器和最新结果 |
| [`setup.R`](setup.R)、[`CLAUDE.md`](CLAUDE.md) | 一次性的包安装；用 Claude Code 修改代码时的说明 |

## 致谢

- 图表规则：*Nature* 的图表指南。颜色：Okabe 和 Ito 配色方案，色觉模拟参照 Machado、Oliveira 和 Fernandes（2009）。演示数据集：每个示例在其文件头中注明的 R 包。
- 由 Yuhan Su 设计、制定规格并测试；代码借助 Claude Code 编写。

## 许可证

MIT：见 [LICENSE](LICENSE)。
