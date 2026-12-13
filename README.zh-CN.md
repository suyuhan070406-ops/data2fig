# data2fig

[English](README.md) · [中文](README.zh-CN.md) · [Español](README.es.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Français](README.fr.md)

*本文是英文版 [README.md](README.md) 的翻译；如有出入，以英文版为准。*

data2fig 是一个 Claude 技能，可以把你的数据或对示意图的描述变成**一个 R 脚本**。把脚本粘贴到 RStudio 中并按 *Source*：它会画出符合 *Nature* 图表标准的图（宽 89 或 183 mm，5–7 pt Arial 字体，8 pt 粗体分图字母，色盲读者也能区分的颜色，可编辑的 PDF 和 SVG），按这些规则检查该图，并且**只要有任何一条规则不通过，就什么都不保存**。
数据步骤用 R 编写，或在 SQL 模式下用 DuckDB SQL 编写；两者得到的图完全相同。文档模式会把同一张图放大输出，用于作业、报告和学位论文。

| 数据图 | 生物学图 | 算法示意图 |
|---|---|---|
| ![带拟合线的散点图](gallery/scatter_regression.png) | ![生存曲线](gallery/survival.png) | ![图着色](gallery/graph_colouring.png) |

**[图表菜单：74 个示例脚本中的 77 种图表类型，每种都附有一张图片和一段可复制的请求 →](docs/figure-menu.md)**

## 快速开始

**用 Claude。** 先添加一次技能：把文件夹 [`skill/data2fig`](skill/data2fig) 复制到 `~/.claude/skills/`（Claude Code），或把它作为自定义技能上传（该文件夹的 `.zip` 压缩包，Claude 应用）。 现成的压缩包是[最新版本](https://github.com/suyuhan070406-ops/data2fig/releases/latest)里的 `data2fig-skill.zip`。各版本的改动见 [CHANGELOG.md](CHANGELOG.md)。

1. **发送请求**，例如：
   ```
   用 data2fig 做一张 Nature 图。
   数据：tumours.csv（列：mouse, group, day, volume_mm3）
   要点：接受治疗的小鼠长出的肿瘤比对照组小。
   模式：SQL。宽度：单栏（89 mm）。
   ```
   如果缺少某些信息，或者你只说“帮我做一张 Nature 图”，技能会展示图表菜单并询问其余信息。当技能能读取你的文件时，它会先检查文件（列、每组的 n、缺失值），说明自己选择了哪种图表类型以及原因，并且绝不编造数据。
2. **你会得到**一个 `.R` 脚本（尽可能以文件形式给出，否则是一个可粘贴的代码块），回复的最后会列出顶部要改的具体几行。
3. **在 RStudio 中打开脚本并按 *Source***。文件会出现在 R 工作目录下的 `nature_figures/` 中；如果某条规则不通过，脚本会指出是哪一条，并且什么都不保存。

**不用 AI。** 脚本归你所有，可以反复使用。你需要 R 和 RStudio。测试在 R 4.5.2 上运行；第 2–4 步中的 penguins 演示数据随 R 4.5 或更高版本提供。脚本首次运行时会从 CRAN 安装缺少的包，因此耗时更长；[`setup.R`](setup.R) 会一次装好所有包，并检查 Arial 和 PDF 设备。

1. **一张示意图**：打开 [`examples/logic_recursion_tree.R`](examples/logic_recursion_tree.R) 并按 *Source*。
2. **一张数据图，R 模式**：打开 [`examples/data_scatter_regression_r_or_sql.R`](examples/data_scatter_regression_r_or_sql.R) 并按 *Source*。`DATA_FILE <- NULL` 会使用内置的演示数据；把 `DATA_FILE` 指向另一个列相同的 CSV，就能用你自己的数据。
3. **同一张图，SQL 模式**：在靠近顶部的位置，把 `MODE <- "r"` 改为 `MODE <- "sql"`，然后再按一次 *Source*。现在由 DuckDB 准备数据；图和源数据完全相同（逐字节相同；测试会对每个数据示例检查这一点）。
4. **看它拒绝保存**：[`examples/showcase_demo.R`](examples/showcase_demo.R) 先保存一张正确的图，然后把它改成红–绿配色、4 pt 文字并加上网格线。工具包会拦下修改后的图，并逐条指出违反的规则。

## 能画什么

74 个示例脚本中的 77 种图表类型。点击名称打开对应脚本（粘贴到 RStudio 后按 *Source*）；[图表菜单](docs/figure-menu.md)为每一种附有图片和可复制的请求。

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

- **有数据与无数据。** 数据模板（`data_`、`bio_`、`byod_`）可用 R 模式或 SQL 模式。`math_` 和 `logic_` 模板只有 R、不需要数据：方程、边表或示意图的内容在脚本顶部设置，因为没有需要 SQL 处理的数据步骤。
- **全部由计算得出。** 所有结果都是计算出来的（牛顿法、四阶 Runge–Kutta 法、网格上的零等值线、增广路、Hierholzer 算法和 Tarjan 算法、回溯搜索），图注会写明方法和结论成立的原因。在网格上检查 dV/dt 可以辅助 Lyapunov 论证，但不能代替证明；传染病模型是确定性模型，不是预测。
- **自带数据。** 印迹、显微照片、富集分析结果或衍射图样都不能编造，因此四个 `byod_` 模板不带演示数据：在你于顶部设置好文件之前，它们会在绘图前停止，列出所需文件，并且不写入任何内容。所需文件：凝胶或 Western blot，未裁剪的图像（PNG 或 TIFF）、泳道表、以像素为单位的条带框和你的分子量标准（ladder）；显微图版，一个为每个通道列出一个图像文件的 CSV 以及以 µm 为单位的像素尺寸；富集点图，你的工具输出的结果表（脚本本身不运行任何检验）；XRD，你的图谱（`.xy` 或 `.csv`）以及峰位列表或立方晶格常数。图像模板会对原始图像进行裁剪、排版和标注，并对整幅图像应用同一个线性显示范围；除此之外不做任何像素编辑。
- **结构，而不是组间差异。** 网络、持续同调、Mapper 和空间点模式模板回答的是关于结构的问题（示例：酵母蛋白质相互作用网络；兔视网膜中的 on 和 off 无长突细胞；持续同调用 Ripser 计算）。持续同调和 Mapper 描述的是形状，不做显著性检验；空间模板给出蒙特卡罗检验。图注会写明计算了什么。

## 你的数据与设置

每个脚本开头都有一小段设置。只改这里，并在这里填好列名和坐标轴标题。可以改动的设置：

| 设置 | 作用 |
|---|---|
| `MODE` | `"r"` 或 `"sql"`：数据步骤用 R 还是用 DuckDB SQL 编写（图相同） |
| `DATA_FILE` | 你的 CSV 或 Excel（.xlsx、.xlsm、.xls）文件；`NULL` 使用内置的演示数据 |
| `SHEET`、`SKIP` | 仅 Excel：工作表（名称如 `"Tumours"`，或编号；默认第一个）和表头上方的标题行数（`SKIP <- 1`） |
| `WIDE_COLS` | 用于每列一组或一个时间点的表：`WIDE_COLS <- c("Control", "Treated")` 把它叠成 `group` 和 `value` 两列，再在设置里填这两个列名 |
| `COLOURS` | 按顺序替换配色，`c("#1B9E77", "#D95F02", "#7570B3")`，或按名称，`c(blue = "#1B9E77")`；红绿搭配或彩虹色标照样会被拒绝 |
| `GROUP_COLOURS` | 给指定名称的组单独配色，`c(Control = "grey50", Treated = "#D55E00")`，图例、曲线或点以及该组的示意图方框都会一起改；检查照样进行；名称不是图里的组时，脚本会停下并列出现有的组 |
| `UNIT_COL` | 箱线点图、云雨图、剂量反应图、散点回归图、x–y 误差棒图、分组柱状图、米氏方程曲线：当多行来自同一个实验单位时（每只鼠测 100 个细胞），指定标识单位的列（`"mouse_id"`）：每个单位的行先取平均，检验和 n 按单位计，而不是按行计；`"none"` 表示确认每一行都是独立单位。如果没设置、又有像 ID 的列在组内重复，脚本会停下来询问（D2F-E3003） |
| `TARGET <- "document"` | 报告和论文用的大字号（见下面的文档模式） |

- **设置下面的内容都不用动。** Claude 写完脚本后，会在回复最后列出具体要改哪几行。
- **整理表格。** 最上面一行是表头（列名简短，不要合并单元格），下面每行是一个观测（一只小鼠、一位患者、一个样本），每列是一个变量；不要合计行或备注行；数值列里只放数字（写 `0.05`，不要写 `<0.05` 或 `5%`）。对 Excel 工作表，脚本会把它写成临时 CSV，删掉空行和空列，把日期写成 `2026-12-07`；如果工作表或表头看起来不对，会停下并给出建议；之后 R 模式和 SQL 模式读的是同一张表。
- **自动识别 CSV 格式。** 欧洲版 Excel 存的 CSV（分号分隔、逗号作小数点、Windows 编码）、Excel 的“CSV UTF-8”、带字节顺序标记（BOM）的 CSV 和制表符分隔的文件，都无需任何设置即可正确读取。压缩文件（`.csv.gz`、`.tsv.gz`）也可以。
- **Windows 路径。** R 路径中的普通反斜杠会让脚本在任何检查运行之前就停止。请使用正斜杠，如 `"C:/data/my_file.csv"`，或者把路径放在 `r"( )"` 之中，如 `r"(C:\data\my_file.csv)"`。每个数据脚本都会在文件头中重复这一说明。

### 文档模式

对于正文为 11–12 pt 的作业、报告和学位论文章节，在请求中加上“文档尺寸”。脚本随后会设置 `TARGET <- "document"`，把同样的设计放大输出；其余所有检查照常运行。

| | Nature（默认） | 文档 |
|---|---|---|
| 长度 | 按设计尺寸：宽 89 或 183 mm | × 1.5：89 mm 的设计打印出来宽 133.5 mm |
| 文字 | 5–7 pt；分图字母 8 pt 粗体 | + 3 pt：8–10 pt；分图字母 11 pt 粗体 |
| 最大图幅 | 183 × 170 mm | 打印尺寸 165 × 230 mm（A4 用 `DOC_WIDTH_MM <- 160`；`DOC_HEIGHT_MM` 为图题留出空间） |
| 文件 | PDF、SVG、PNG、TIFF | 按打印尺寸输出的 PDF、SVG、PNG：以 100 % 插入 |

如果设计太大、放不进页面，脚本会停止并给出建议，例如把分图堆叠排列。

## 工具

| 文件 | 作用 |
|---|---|
| [`tools/excel_to_csv.R`](tools/excel_to_csv.R) | 把 Excel 工作簿的每个工作表转成 CSV，并检查表格结构（作图脚本本身也能直接读 .xlsx） |
| [`tools/adapt_existing_ggplot.R`](tools/adapt_existing_ggplot.R) | 把你自己的 ggplot2 图改成符合 Nature 标准 |
| [`tools/combine_panels.R`](tools/combine_panels.R) | 把多个脚本画的图合成一张多面板图 |
| [`tools/run_tests.R`](tools/run_tests.R)、[`tools/audit_pdf.R`](tools/audit_pdf.R)、[`tools/make_gallery.sh`](tools/make_gallery.sh) | 维护者用：测试套件、PDF 审核和图库 |

如果想留一份工作簿的 CSV 副本，或者先检查一下工作簿，可以打开 [`tools/excel_to_csv.R`](tools/excel_to_csv.R)，设置 `EXCEL_FILE` 后按 *Source*：它会在工作簿旁边为每个工作表写一个 CSV，并提示重复的列名和数值列里的文字。使用技能时也可以直接把工作簿交给 Claude。

### 修改已有的图

- **ggplot2 代码**：粘贴到 [`tools/adapt_existing_ggplot.R`](tools/adapt_existing_ggplot.R) 中标出的位置，设置尺寸后按 *Source*。脚本会把标题移到图注里，套用 Nature 主题，调细线条，缩小点和文字标签，把最多七种分类颜色换成色盲友好的配色，并运行全部检查。
- **Python（matplotlib 或 seaborn）**：把代码交给 Claude；技能会先翻译成 ggplot2（保留你的数据读取和统计），再按同样的方法修改，并说明哪些部分无法照搬。
- **只有图片（PNG、JPG、截图）**：无法可靠地修改，期刊也不允许。请用原始数据和对应的模板重画。

### 把几张图合成一张

1. 先在同一个文件夹里分别运行各个作图脚本：每个脚本都会另外把图保存为 `nature_figures/<名称>.rds`。
2. 打开 [`tools/combine_panels.R`](tools/combine_panels.R)，在 `PANELS` 里列出这些文件，用 `LAYOUT` 排版（每张图一个字母，每行一行，例如 `"AB\nCC"`；`#` 表示留空），然后按 *Source*。

面板会重新编号为 a、b、c……（本来就有 a–c 小图的图，每个小图各得一个字母），合成后的图和其他图一样要通过检查，图注草稿由各图自己的图注拼成。某个面板分到的空间太小时会被拒绝，而不是硬挤进去。在图里面自己画字母的示意图（传染病模型、Gillespie、图同构）会保留原来的字母：请把它们放在最前面，或者手动改字母。

### 命令行、Docker 与错误码

[`skill/data2fig/scripts/data2fig.R`](skill/data2fig/scripts/data2fig.R) 可以在 macOS、Linux 和 Windows 的终端里运行（`Rscript skill/data2fig/scripts/data2fig.R <命令>`）：

| 命令 | 作用 |
|---|---|
| `doctor` | 检查这台电脑：R 版本、各个包、Arial、能嵌入字体的 PDF 设备 |
| `verify 脚本.R` | 脚本里的 kit 被改过，或有哪一行重新定义了 kit 的函数或规则，就拒绝这个脚本 |
| `audit 图.pdf` | 在生成它的脚本之外，用可信的 kit 检查做好的 PDF（尺寸、字体、字号、重叠、负号），并核对文件自生成记录以来没有被改动 |
| `render 脚本.R [数据]` | 先检查 kit，再在空的临时文件夹里运行脚本、审查它的 PDF，全部通过后才把文件复制到 `nature_figures/`；报告里统计方法单独列为一项，交给人来判断 |
| `reproduce 脚本.R 生成记录.json [数据]` | 重新运行脚本，把 SVG 和源数据与保存的文件逐字节比较 |

[`Dockerfile`](Dockerfile) 把同样的工具装进一个隔离环境：断网、数据只读、只有一个可写文件夹、不用 root，并限制 CPU、内存和运行时间（[docs/docker.md](docs/docker.md)）。每条停止信息都以一个错误码开头，例如 `D2F-E2001`（缺少某一列）；[错误码表](skill/data2fig/references/error-codes.md)写明每个码的含义和处理办法。

已发布的镜像 `ghcr.io/suyuhan070406-ops/data2fig` 不用自己构建；镜像里没有 Arial（它的许可不允许再分发），所以要把你自己的字体文件夹以只读方式挂载进去（[docs/docker.md](docs/docker.md)）。不用 Docker 时，[`renv.lock`](renv.lock) 记录了测试时用的每个包的确切版本（R 4.5.2）：`renv::restore()` 会把它们装进项目自己的库。

## 每个脚本如何自我检查

每个脚本都带有同一个工具包 [`src/kit.R`](src/kit.R)，并分五个阶段进行检查：

| 阶段 | 检查内容 | 不通过时 |
|---|---|---|
| 绘图之前 | 图形设备实际会使用的字体：Arial 或 Helvetica | 停止并说明如何安装 Arial |
| 图本身，`nature_check()` | 宽度和高度；文字 5–7 pt，包括上标和下标；分图字母为 8 pt 粗体小写；无网格线；连续坐标轴上有轴线和刻度线；无彩色文字；色盲读者无法区分的红–绿配对（模拟）；彩虹色标；从图中丢弃的行；落在图外的标签 | FAIL：什么都不保存 |
| | 线宽 0.25–1 pt；句首大写且带单位的坐标轴标题；Okabe–Ito 配色；点的大小 | WARN：会报告，但不阻止保存 |
| 渲染后的 PDF，`save_nature()` | 字体为 Arial 或 Helvetica，并以 TrueType 嵌入；每个词都在 5–7 pt（分图字母 8 pt）；词与词不重叠；边缘没有内容被裁掉；没有词被线、曲线、点或边框穿过；使用真正的减号而非连字符 | 什么都不保存 |
| 源数据，`write_source()` | 每张逐行的表（一行一个观测）都由 kit 自己和你的文件比对：没有改动或编造的数值；完整的行一行都不能少，除非脚本用 `exclude_rows(n, "原因")` 说明了原因；结果写进生成记录 | D2F-E4006：删除这张图的文件 |
| 统计，`check_assumptions()`、`p_family()` | t 检验、方差分析或回归之后：残差是否正态（Shapiro–Wilk）、方差是否齐（Brown–Forsythe）；同一个问题的多个 P 值做校正（默认 Holm） | 写进图注和生成记录；不拦截，由人判断 |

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

## 输出文件

所有文件都写入 R 工作目录下的 `nature_figures/`：

- **图**：`<名称>.pdf`（矢量图，嵌入 Arial，文字可编辑；这是用来投稿的文件）、`.svg`、`.png`（600 dpi 预览）和 `.tiff`（300 dpi，用于 Extended Data）。
- **`<名称>_legend.txt`**：根据计算值生成的图注草稿：n、所用的检验和精确 P 值、报告估计值时的 95 % 置信区间，以及因缺失值而排除的行。
- **`<名称>_alt_text.txt`**：对图的简短描述，供屏幕阅读器和期刊投稿系统使用。
- **`<名称>_source_data.csv`**：所绘制的数值（R 模式和 SQL 模式得到逐字节相同的文件）。
- **`<名称>.rds`**：图对象，用于把几张图合成一张。
- **`<名称>_provenance.json`**：生成记录：数据文件名及其 SHA-256 哈希（R 4.5 之前用 MD5）、每个图文件的哈希、R 和各包的版本、kit 版本和生成时间。只有所有检查都通过后才会写出。

控制台中会显示一张检查表：每条规则都标出 PASS、WARN 或 FAIL 以及测得的数值。任何一项 FAIL 都会让脚本在保存之前停止。

## 测试与现状

在仓库根目录下，`Rscript tools/run_tests.R` 会用 `Rscript --vanilla` 在一个空文件夹中运行每个用例：每个示例（凡有两种模式的都在两种模式下运行，要求 R 和 SQL 的源数据完全相同，并且必须生成 SVG）；故意做坏的图（必须全部被拦下）以及棘手但正确的图（必须全部通过）；模板（在没有输入时必须干净地停止，并在标注为“not data”的合成输入上通过）；以及文档模式的图（按文档模式的尺寸上限检查）。最近一次运行：[results/results.md](results/results.md)，464 项检查中 464 项通过。

- **macOS**：测试套件通过，464 项检查中 464 项通过（R 4.6.2，Apple silicon）。作者也于 2026-12-07（美国中部时间）在 RStudio 中亲手测试过：新示例的 R 模式和 SQL 模式、文档模式、一张必须被拒绝的图，以及在 Claude 中使用本技能。
- **Windows**：测试套件在 [GitHub Actions](.github/workflows/tests.yml) 上通过，464 项检查中 464 项通过（Windows Server，当前 R 正式版）。另有一位用户按步骤手动操作并保存了一张图。
- **Linux**：测试套件在 [GitHub Actions](.github/workflows/tests.yml) 上通过，464 项检查中 464 项通过（Ubuntu，当前 R 正式版，已安装 Arial）。许多 Linux 系统没有 Arial；此时工具包会在绘图前停止，并说明如何安装。
- **Docker**：[另一个工作流](.github/workflows/docker.yml)构建镜像，在断网、数据只读、非 root 的条件下检查环境、出图、审查并复现一张图，并确认放宽规则的脚本会被拒绝。全部通过。
- **真实数据基准测试**：8 个基于公开数据集的需求，分别让带 skill 和不带 skill 的 Claude 各做三次（[benchmark/](benchmark/README.md)）。在 macOS 上 48 个脚本全部跑通；独立的 PDF 审查中，带 skill 的图 24 张全过，不带的 0 张通过（如果不要求嵌入字体则为 19 张）。在 Linux 上有一个带 skill 的脚本停了下来，因为 AI 自己手写的一个标签没有用 Arial；kit 2.5.1 已修复。两组每次都正确处理了重复测量；只有带 skill 的一组在图注里报告了排除的行。带 skill 每张图大约多花 50 % 的 token。结果：[macOS](results/benchmark.md)、[Linux](results/benchmark_linux.md)。
- **独立用户**：还没有。测试流程、标准和反馈表在 [docs/user-trial.md](docs/user-trial.md)；收到的报告会列在 [results/user-trials.md](results/user-trials.md)。
- **变异测试**：[`tools/mutation_test.R`](tools/mutation_test.R) 依次关掉 kit 的 27 条规则，再跑故意做坏的图；每张图必须被[为它指定的规则](tests/broken/expected_rules.csv)拦下，所以任何一条规则失效都会被发现。27 个变异全部被发现（[results/mutation.md](results/mutation.md)）。第一次只发现了 24 个中的 12 个：两层检查互相掩盖，另有 8 条规则没有测试；新增的测试用例补上了这些缺口。
- **不支持**：交互式或网页图表、其他绘图语言、AI 生成的图像。氨基酸序列需要等宽字体，而 PDF 审核会拒绝这种字体。
- **其他图表类型**：[docs/figure-catalogue.md](docs/figure-catalogue.md) 列出了 119 种，其中许多尚未加入菜单。照样可以提出请求：技能会说出它能画的最接近的类型。

## 数据说明

脚本在你的电脑上运行。它们只读取你指定的数据文件（或内置的演示数据集），不读取其他文件；把输出写入 R 工作目录下的 `nature_figures/`；不会把你的数据发送到任何地方。首次运行时，它们会从 CRAN（R 里设置的软件源，没有设置则为 `cloud.r-project.org`）下载缺少的 R 包，CRAN 能看到这些下载请求，但看不到你的数据。SQL 模式在 R 进程内部运行 DuckDB。当你在 Claude 中使用该技能时，你提供给它的任何内容（数据、列名、消息）都会按照你的 Claude 账户条款发送给 Anthropic；超出 Anthropic 已公布政策的数据保留细节，本项目并不知晓。

**脚本就是代码。** 作图脚本是普通的 R 代码，以你的用户权限运行；和任何 AI 写的代码一样，运行前请先看一遍。要确认脚本里的 kit（规则和检查）没有被改动、也没有哪一行重新定义规则，运行 `Rscript skill/data2fig/scripts/data2fig.R verify 你的脚本.R`。生成记录里只写数据文件名，不写所在文件夹。想让脚本与电脑隔离运行，可以用 Docker 镜像（[docs/docker.md](docs/docker.md)）。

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
| [`Dockerfile`](Dockerfile)、[`docs/docker.md`](docs/docker.md) | 隔离运行环境（断网、数据只读） |
| [`renv.lock`](renv.lock)、[`tools/mutation_test.R`](tools/mutation_test.R) | 确切的包版本；检查规则的变异测试 |
| [`benchmark/`](benchmark/README.md) | 和不带 skill 的 Claude 对比的真实数据基准测试：任务、脚本、评分程序 |

## 致谢

- 图表规则：*Nature* 的图表指南。颜色：Okabe 和 Ito 配色方案，色觉模拟参照 Machado、Oliveira 和 Fernandes（2009）。演示数据集：每个示例在其文件头中注明的 R 包。
- 由 Yuhan Su 设计、制定规格并测试；代码借助 Claude Code 编写。
- 引用 data2fig：在 GitHub 页面上点 **Cite this repository**（来自 [CITATION.cff](CITATION.cff)）。

## 许可证

MIT：见 [LICENSE](LICENSE)。
