# data2fig

[English](README.md) · [中文](README.zh-CN.md) · [Español](README.es.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Français](README.fr.md)

*英語版 [README.md](README.md) の翻訳です。内容に違いがある場合は英語版が優先されます。*

data2fig は、あなたのデータ、またはダイアグラムの説明を **1 本の R スクリプト** に変換する Claude スキルです。スクリプトを RStudio に貼り付けて *Source* を押すと、*Nature* の図の基準（幅 89 または 183 mm、5–7 pt の Arial、8 pt 太字のパネルラベル、色覚異常のある読者にも区別できる配色、編集可能な PDF と SVG）を満たす図を描き、その基準に照らして図をチェックし、**いずれかのルールに違反すると何も保存しません**。
データ処理ステップは R で、または SQL モードでは DuckDB SQL で書かれ、どちらでも同じ図になります。ドキュメントモードでは、同じ図を課題、レポート、学位論文向けに大きく出力します。

| データの図 | 生物学の図 | アルゴリズムの図 |
|---|---|---|
| ![当てはめ直線付きの散布図](gallery/scatter_regression.png) | ![生存曲線](gallery/survival.png) | ![グラフ彩色](gallery/graph_colouring.png) |

**[図メニュー：74 本のサンプルスクリプトで 77 種類の図。それぞれに画像とコピーできる依頼文付き →](docs/figure-menu.md)**

## クイックスタート

**Claude を使う場合。** スキルを一度だけ追加します。フォルダ [`skill/data2fig`](skill/data2fig) を `~/.claude/skills/` にコピーするか（Claude Code）、カスタムスキルとしてアップロードします（フォルダの `.zip`、Claude アプリ）。 用意済みの zip は[最新リリース](https://github.com/suyuhan070406-ops/data2fig/releases/latest)の `data2fig-skill.zip` です。各バージョンの変更点は [CHANGELOG.md](CHANGELOG.md) にあります。

1. **依頼を送ります。** 例：
   ```
   data2fig で Nature の図を作ってください。
   Data: tumours.csv（列: mouse, group, day, volume_mm3）
   Message: 処置群のマウスでは、対照群よりも腫瘍が小さく育つ。
   Mode: SQL。Width: シングルカラム（89 mm）。
   ```
   足りない情報がある場合や、単に「Nature の図を作って」と言った場合は、スキルが図メニューを表示して残りを尋ねます。ファイルを読めるときは、最初にファイルを確認し（列、群ごとの n、欠損値）、どの図の種類を選んだか、その理由を伝え、データを捏造することはありません。
2. **受け取るもの：** `.R` スクリプト 1 本（可能ならファイルで、そうでなければ貼り付け用のコードブロック 1 つ）と、冒頭で変更すべき行を具体的に示して終わる返答。
3. **RStudio でスクリプトを開き、*Source* を押します。** ファイルは R の作業ディレクトリ内の `nature_figures/` に出力されます。ルールに違反した場合、スクリプトはそのルールを示し、何も保存しません。

**AI なしで。** スクリプトはあなたのものなので、そのまま再利用できます。R と RStudio が必要です。テストは R 4.5.2 で実行しました。手順 2–4 で使う penguins デモデータは R 4.5 以降に同梱されています。スクリプトは初回実行時に不足しているパッケージを CRAN からインストールするため、その分時間がかかります。[`setup.R`](setup.R) はすべてを一度にインストールし、Arial と PDF デバイスを確認します。

1. **ダイアグラム：** [`examples/logic_recursion_tree.R`](examples/logic_recursion_tree.R) を開いて *Source* を押します。
2. **データの図、R モード：** [`examples/data_scatter_regression_r_or_sql.R`](examples/data_scatter_regression_r_or_sql.R) を開いて *Source* を押します。`DATA_FILE <- NULL` で組み込みのデモデータを使います。自分のデータを使うには、`DATA_FILE` を同じ列を持つ別の CSV に向けます。
3. **同じ図、SQL モード：** 冒頭付近で `MODE <- "r"` を `MODE <- "sql"` に変更し、もう一度 *Source* を押します。今度は DuckDB がデータを準備します。図もソースデータも同一です（バイト単位で一致。テストがすべてのデータ例で確認します）。
4. **拒否される様子を見る：** [`examples/showcase_demo.R`](examples/showcase_demo.R) は正しい図を保存した後、その図を編集して赤–緑の配色と 4 pt の文字にし、グリッド線を加えます。キットは編集後の図をブロックし、違反した各ルールを示します。

## 描ける図

74 本のサンプルスクリプトで 77 種類の図。名前をクリックするとスクリプトが開きます（RStudio に貼り付けて *Source* を押します）。[図メニュー](docs/figure-menu.md)には、それぞれに画像とコピーできる依頼文が付いています。

| 分野 | 図の種類 |
|---|---|
| **群の比較** | [全データ点付き箱ひげ図](examples/data_box_points_r_or_sql.R) · [データ点付きグループ棒グラフ](examples/data_grouped_bars_r_or_sql.R) · [対応のある前後比較](examples/data_paired_slopes_r_or_sql.R) · [SuperPlot（反復実験）](examples/data_superplot_r_or_sql.R) · [フォレストプロット](examples/data_forest_plot_r_or_sql.R) · [回帰係数プロット](examples/data_coefficient_plot_r_or_sql.R) · [イベントスタディ](examples/data_event_study_r_or_sql.R) · [手法のベンチマーク](examples/data_benchmark_dots_r_or_sql.R) · [qPCR 相対発現（ΔΔCt）](examples/data_qpcr_ddct_r_or_sql.R) · [ボルケーノプロット](examples/data_volcano_r_or_sql.R) · [マンハッタンプロットと QQ プロット（GWAS）](examples/data_manhattan_qq_r_or_sql.R) · [UpSet プロット（集合の重なり）](examples/data_upset_r_or_sql.R) |
| **関係と当てはめ** | [回帰直線付き散布図](examples/data_scatter_regression_r_or_sql.R) · [両対数のべき乗則](examples/data_loglog_powerlaw_r_or_sql.R) · [ビン分け散布図（大規模データ）](examples/data_binned_scatter_r_or_sql.R) · [両軸に誤差棒を付けた平均](examples/data_xy_errorbars_r_or_sql.R) · [PCA スコアプロット](examples/data_pca_scores_r_or_sql.R) · [残差付きモデル当てはめ](examples/data_fit_residuals_r_or_sql.R) · [線形化した物理法則](examples/data_clausius_clapeyron_r_or_sql.R) · [相関行列](examples/data_corr_matrix_r_or_sql.R) |
| **生物学と医学** | [リスク集合人数付き Kaplan–Meier 生存曲線](examples/bio_survival_r_or_sql.R) · [薬物動態：濃度–時間曲線と AUC](examples/data_pk_r_or_sql.R) · [群別の用量反応](examples/data_dose_response_r_or_sql.R) · [EC50 付き用量反応曲線](examples/data_dose_response_4pl_r_or_sql.R) · [ミカエリス・メンテン速度論](examples/data_michaelis_menten_r_or_sql.R) · [臨床予測モデルの較正曲線](examples/data_calibration_r_or_sql.R) · [検出力曲線（サンプルサイズ）](examples/math_power.R) · [シングルセル埋め込み（t-SNE/UMAP）](examples/data_tsne_embedding_r_or_sql.R) · [マーカー遺伝子ドットプロット](examples/data_marker_dotplot_r_or_sql.R) · [系統樹](examples/data_phylo_tree_r_or_sql.R) · [パワースペクトルとスペクトログラム（脳波）](examples/data_spectrum_r_or_sql.R) · [遺伝子発現ノイズ（Gillespie）](examples/math_gillespie.R) · [感染症モデル（SIR/SEIR）](examples/math_epidemic.R) · [Bland–Altman 一致性プロット](examples/data_bland_altman_r_or_sql.R) · [ウォーターフォール図とスイマープロット（腫瘍効果）](examples/data_waterfall_swimmer_r_or_sql.R) |
| **時間・分布・スペクトル** | [時間経過（平均 ± 帯）](examples/data_time_course_r_or_sql.R) · [不確かさの帯付き時系列](examples/data_timeseries_band_r_or_sql.R) · [1 枚に複数の帯付き曲線](examples/data_band_overlay_r_or_sql.R) · [密度曲線付きヒストグラム](examples/data_histogram_density_r_or_sql.R) · [レインクラウドプロットまたはバイオリンプロット](examples/data_raincloud_r_or_sql.R) · [積み重ね（オフセット）スペクトル](examples/data_stacked_spectra_r_or_sql.R) |
| **地図・格子・空間** | [等高線付きカラーマップ](examples/data_field_map_r_or_sql.R) · [クラスタリング付きヒートマップ](examples/data_clustered_heatmap_r_or_sql.R) · [全球偏差マップ](examples/data_anomaly_map_r_or_sql.R) · [空間点パターン（ボロノイ、Ripley の L）](examples/data_spatial_r_or_sql.R) |
| **モデルの評価** | [分類器の評価（ROC、混同行列）](examples/data_ml_evaluation_r_or_sql.R) · [学習曲線](examples/data_learning_curves_r_or_sql.R) · [MCMC によるベイズ回帰](examples/data_mcmc_r_or_sql.R) |
| **ネットワークとデータの形** | [ネットワーク：モジュール、次数、ハブ](examples/data_network_r_or_sql.R) · [パーシステントホモロジー](examples/data_tda_persistence_r_or_sql.R) · [Mapper グラフ](examples/data_mapper_r_or_sql.R) |
| **数学（データ不要）** | [相図](examples/math_phase_portrait.R) · [方向場](examples/math_slope_field.R) · [分岐図](examples/math_bifurcation.R) · [ホップ分岐](examples/math_hopf.R) · [グラフの性質（マッチング、オイラー、ハミルトン）](examples/math_graph_properties.R) · [グラフ同型](examples/math_isomorphism.R) · [単体複体](examples/math_simplicial.R) |
| **アルゴリズム・論理・数え上げ** | [再帰木](examples/logic_recursion_tree.R) · [状態機械](examples/logic_state_machine.R) · [動的計画法の表](examples/logic_dp_table.R) · [グラフアルゴリズム](examples/logic_graph_algorithms.R) · [トポロジカル順序](examples/logic_topological_order.R) · [グラフ彩色](examples/logic_graph_colouring.R) · [二分探索木](examples/logic_binary_search_tree.R) · [ハッセ図](examples/logic_hasse_diagram.R) · [真理値表付き論理回路](examples/logic_logic_circuit.R) · [ソーティングネットワーク](examples/logic_sorting_network.R) · [最大流と最小カット](examples/logic_max_flow.R) · [星と棒](examples/logic_stars_and_bars.R) · [集合の分割（スターリング数、ベル数）](examples/logic_set_partitions.R) · [積の法則による数え上げ](examples/logic_slot_counting.R) |
| **研究デザイン** | [サンプルフロー図（CONSORT 形式）](examples/data_exclusion_flowchart_r_or_sql.R) · [研究デザインのタイムライン](examples/logic_timeline.R) |
| **データ持ち込み** | [ゲル・ウェスタンブロットと濃度定量](examples/byod_gel_blot_r_or_sql.R) · [顕微鏡プレート（各チャネルとマージ）](examples/byod_microscopy_plate_r_or_sql.R) · [遺伝子セット濃縮ドットプロット](examples/byod_enrichment_r_or_sql.R) · [参照線付き粉末 X 線回折](examples/byod_xrd_r_or_sql.R) |

- **データありとデータなし。** データテンプレート（`data_`、`bio_`、`byod_`）は R モードでも SQL モードでも動きます。`math_` と `logic_` のテンプレートは R のみで、データは不要です。SQL が担当するデータ処理ステップがないため、方程式、辺リスト、ダイアグラムの内容をスクリプトの冒頭で設定します。
- **すべて計算で求めます。** すべて計算で求めており（ニュートン法、4 次のルンゲ・クッタ法、格子上のゼロ等高線、増加道、Hierholzer と Tarjan のアルゴリズム、バックトラック探索）、凡例には方法と結果が成り立つ理由が書かれます。格子上での dV/dt の確認はリアプノフ関数による議論の裏付けにはなりますが、証明の代わりにはなりません。感染症モデルは決定論的モデルであり、予測ではありません。
- **自分のデータを使う。** ブロット、顕微鏡写真、エンリッチメント解析の結果、回折パターンは作り出せないため、4 つの `byod_` テンプレートにはデモデータがありません。冒頭でファイルを設定するまで、これらは描画前に停止し、必要なファイルを列挙して、何も書き出しません。必要なもの：ゲルまたはブロットは、トリミングしていない画像（PNG または TIFF）、レーン表、ピクセル単位のバンドの枠、ラダー。顕微鏡プレートは、チャンネルごとに画像ファイルを 1 つ列挙した CSV と、µm 単位のピクセルサイズ。エンリッチメントは、解析ツールが出力した結果表（スクリプト自体は検定を行いません）。XRD は、パターン（`.xy` または `.csv`）と、ピークリストまたは立方格子定数。画像テンプレートは、元の画像のトリミング、レイアウト、ラベル付けを行い、画像全体に 1 つの線形表示レンジを適用します。それ以外のピクセル編集は行いません。
- **群間の差ではなく構造。** ネットワーク、パーシステントホモロジー、Mapper、空間点パターンのテンプレートは、構造に関する問いに答えます（デモ：酵母のタンパク質相互作用ネットワーク、ウサギ網膜の on 型と off 型アマクリン細胞。パーシステンスは Ripser で計算）。パーシステンスと Mapper は形を記述するもので、有意性検定は行いません。空間テンプレートはモンテカルロ検定を行います。凡例には、何をどのように計算したかが書かれます。

## あなたのデータと設定

どのスクリプトも短い設定ブロックで始まります。変更するのはそこだけで、列名と軸の見出しもそこに書きます。変更できる設定：

| 設定 | 内容 |
|---|---|
| `MODE` | `"r"` または `"sql"`：データ処理ステップを R で書くか DuckDB SQL で書くか（図は同じ） |
| `DATA_FILE` | CSV または Excel（.xlsx、.xlsm、.xls）ファイル。`NULL` なら組み込みのデモデータを使う |
| `SHEET`、`SKIP` | Excel のみ：シート（`"Tumours"` のような名前または番号。既定は最初のシート）と、見出し行の上にあるタイトル行の数（`SKIP <- 1`） |
| `WIDE_COLS` | 群や時点ごとに 1 列ある表用：`WIDE_COLS <- c("Control", "Treated")` で `group` と `value` の 2 列に積み直し、その列名を設定に書く |
| `COLOURS` | 系列の順に自分の配色を指定、`c("#1B9E77", "#D95F02", "#7570B3")`、または名前で指定、`c(blue = "#1B9E77")`。赤–緑の組み合わせやレインボーのスケールは引き続き拒否される |
| `GROUP_COLOURS` | 名前を付けた群に 1 色、`c(Control = "grey50", Treated = "#D55E00")`。その群の凡例、曲線や点、ダイアグラムのボックスに反映される。チェックはそのまま働く。群にない名前を指定するとスクリプトは停止し、群の一覧を示す |
| `UNIT_COL` | ボックス＋点、レインクラウド、用量反応、散布図＋回帰、x–y エラーバー、グループ棒グラフ、ミカエリス・メンテン：複数の行が 1 つの実験単位から来る場合（マウス 1 匹あたり 100 細胞）に単位を示す列（`"mouse_id"`）。単位ごとに行を平均するので、検定と n は行ではなく単位を数えます。`"none"` は各行が独立であることの確認です。未設定で、ID のような名前の列がグループ内で重複していると、スクリプトは停止して確認を求めます（D2F-E3003） |
| `TARGET <- "document"` | レポートや論文向けの大きな文字（下のドキュメントモード） |

- **設定より下はそのままにしてください。** Claude がスクリプトを書いたときは、返答の最後に変更すべき行を具体的に示します。
- **表を整える。** 先頭に見出し行を 1 行（短い名前、セルの結合なし）、その下に観測 1 件（マウス 1 匹、患者 1 人、試料 1 つ）につき 1 行、変数 1 つにつき 1 列。合計行や注記行は置かず、数値列には数値だけを入れます（`<0.05` や `5%` ではなく `0.05`）。Excel のシートは、スクリプトが一時的な CSV に書き出し、空の行と列を取り除き、日付を `2026-12-07` の形式で書き、シートや見出しがおかしいときは助言を出して停止します。その後は R モードも SQL モードも同じ表を読みます。
- **CSV の形式は自動判別されます。** ヨーロッパ版 Excel が保存した CSV（セミコロン区切り、小数のコンマ、Windows のテキスト）、Excel の「CSV UTF-8」、バイトオーダーマーク付きの CSV、タブ区切りのファイルは、設定なしで正しく読み込まれます。圧縮ファイル（`.csv.gz`、`.tsv.gz`）も読めます。
- **Windows のパス。** R のパスにバックスラッシュをそのまま書くと、チェックが走る前にスクリプトが停止します。スラッシュ `"C:/data/my_file.csv"` を使うか、パスを `r"( )"` の中に書いてください（例：`r"(C:\data\my_file.csv)"`）。どのデータスクリプトも、ヘッダーでこの説明を繰り返しています。

### ドキュメントモード

11–12 pt で組まれる課題、レポート、学位論文の章には、依頼に「ドキュメントサイズ」と書き加えてください。するとスクリプトは `TARGET <- "document"` を設定し、同じデザインを大きく出力します。その他のチェックはすべてそのまま実行されます。

| | Nature（デフォルト） | ドキュメント |
|---|---|---|
| 長さ | 設計どおり：幅 89 または 183 mm | × 1.5：89 mm で設計した図は幅 133.5 mm で出力 |
| 文字 | 5–7 pt、パネルラベルは 8 pt 太字 | + 3 pt：8–10 pt、パネルラベルは 11 pt 太字 |
| 最大の図 | 183 × 170 mm | 出力サイズで 165 × 230 mm（A4 では `DOC_WIDTH_MM <- 160`、`DOC_HEIGHT_MM` はキャプション用の余白を残す） |
| ファイル | PDF、SVG、PNG、TIFF | 出力サイズの PDF、SVG、PNG：100 % で挿入 |

ページに対して大きすぎるデザインは、パネルを積み重ねるなどの助言とともに停止します。

## ツール

| ファイル | 役割 |
|---|---|
| [`tools/excel_to_csv.R`](tools/excel_to_csv.R) | Excel ブックの各シートを CSV にし、表の構成を確認（図のスクリプトも .xlsx を直接読めます） |
| [`tools/adapt_existing_ggplot.R`](tools/adapt_existing_ggplot.R) | 手持ちの ggplot2 の図を Nature 基準に直す |
| [`tools/combine_panels.R`](tools/combine_panels.R) | 複数のスクリプトで作った図を 1 枚の多パネル図にまとめる |
| [`tools/run_tests.R`](tools/run_tests.R)、[`tools/audit_pdf.R`](tools/audit_pdf.R)、[`tools/make_gallery.sh`](tools/make_gallery.sh) | 保守用：テスト、PDF の監査、ギャラリー |

ワークブックの CSV コピーを残したい場合や、先に確認したい場合は、[`tools/excel_to_csv.R`](tools/excel_to_csv.R) を開いて `EXCEL_FILE` を設定し、*Source* を押します。ワークブックと同じ場所にシートごとに 1 つの CSV を書き出し、重複した列名や数値列の中の文字を報告します。スキルを使うなら、ワークブックそのものを Claude に渡すこともできます。

### 既存の図を直す

- **ggplot2 のコード：** [`tools/adapt_existing_ggplot.R`](tools/adapt_existing_ggplot.R) の指定されたブロックに貼り付け、サイズを設定して *Source* を押します。スクリプトはタイトルを凡例に移し、Nature のテーマを適用し、線を細くし、点とラベルを小さくし、最大 7 色までの離散色を色覚異常に配慮した色に置き換え、すべてのチェックを実行します。
- **Python（matplotlib または seaborn）：** コードを Claude に渡します。スキルがそれを ggplot2 に変換し（データの読み込みと統計は維持）、同じ方法で調整し、引き継げなかった部分を伝えます。
- **画像だけ（PNG、JPG、スクリーンショット）：** 確実に編集することはできず、ジャーナルも認めていません。対応するテンプレートで、元のデータから描き直してください。

### 複数の図を 1 枚にまとめる

1. 先に各図のスクリプトを同じフォルダーで実行します。どのスクリプトも、図を `nature_figures/<名前>.rds` としても保存します。
2. [`tools/combine_panels.R`](tools/combine_panels.R) を開き、それらのファイルを `PANELS` に列挙し、`LAYOUT` で配置して（図ごとに 1 文字、行ごとに 1 行、例：`"AB\nCC"`。`#` は空白）、*Source* を押します。

パネルは a、b、c … と付け直されます（すでにパネル a–c を持つ図は、パネルごとに 1 文字ずつ付きます）。結合した図もほかの図と同じようにチェックされ、凡例の下書きは各パネル自身の凡例から組み立てられます。割り当てられた場所が小さすぎるパネルは、押し込まれずに拒否されます。図の中に自分で文字を描くダイアグラム（感染症モデル、Gillespie、グラフ同型）は、その文字を保持します。そうした図を先頭に置くか、文字を編集してください。

### コマンドライン、Docker、エラーコード

[`skill/data2fig/scripts/data2fig.R`](skill/data2fig/scripts/data2fig.R) は macOS・Linux・Windows のターミナルで動きます（`Rscript skill/data2fig/scripts/data2fig.R <コマンド>`）。

| コマンド | 内容 |
|---|---|
| `doctor` | このコンピューターを確認します：R のバージョン、パッケージ、Arial、フォントを埋め込める PDF デバイス |
| `verify SCRIPT.R` | kit が変更されたスクリプトや、kit の関数・ルールを再定義するスクリプトを拒否します |
| `audit FIGURE.pdf` | 完成した PDF を、それを作ったスクリプトの外から信頼できる kit で確認します（サイズ、フォント、文字サイズ、重なり、マイナス記号）。作成記録の後にファイルが変更されていないかも確認します |
| `render SCRIPT.R [DATA]` | kit を確認し、空の一時フォルダーでスクリプトを実行して PDF を監査し、すべて通ったときだけファイルを `nature_figures/` にコピーします。統計は人が確認する別項目として報告します |
| `reproduce SCRIPT.R PROVENANCE.json [DATA]` | スクリプトを再実行し、SVG とソースデータを保存済みのものとバイト単位で比較します |

[`Dockerfile`](Dockerfile) は同じツールを隔離環境に入れます：ネットワークなし、データは読み取り専用、書き込めるフォルダーは一つ、root なし、CPU・メモリ・時間の上限つき（[docs/docker.md](docs/docker.md)）。停止メッセージはすべて `D2F-E2001`（列がない）のようなコードで始まり、[コード表](skill/data2fig/references/error-codes.md)に意味と対処法があります。

公開イメージ `ghcr.io/suyuhan070406-ops/data2fig` はビルド不要です。Arial は含まれていない（ライセンスが再配布を禁じている）ため、自分のフォントフォルダを読み取り専用でマウントします（[docs/docker.md](docs/docker.md)）。Docker を使わない場合は、[`renv.lock`](renv.lock) にテストで使った各パッケージの正確なバージョン（R 4.5.2）が記録されており、`renv::restore()` でプロジェクト用ライブラリにインストールできます。

## 各スクリプトが自らをチェックする仕組み

すべてのスクリプトは同じキット [`src/kit.R`](src/kit.R) を含み、5 段階でチェックします：

| 段階 | チェック内容 | 違反した場合 |
|---|---|---|
| 描画前 | デバイスが実際に使用するフォント：Arial または Helvetica | 停止し、Arial のインストール方法を示す |
| プロット、`nature_check()` | 幅と高さ。上付き・下付き文字を含めて文字は 5–7 pt。パネルラベルは 8 pt 太字の小文字。グリッド線なし。連続軸には軸線と目盛り。色付きの文字なし。色覚異常のある読者が区別できない赤–緑の組み合わせ（シミュレーション）。レインボースケール。プロットから除外された行。図の外にはみ出したラベル | FAIL：何も保存されない |
| | 線の太さ 0.25–1 pt。単位付きで先頭のみ大文字（sentence case）の軸タイトル。Okabe–Ito パレット。点のサイズ | WARN：報告されるが、ブロックはしない |
| レンダリングされた PDF、`save_nature()` | フォントは Arial または Helvetica で、TrueType として埋め込み。すべての単語が 5–7 pt（パネルラベルは 8 pt）。単語の重なりなし。端で切れているものなし。線、曲線、点、枠線が横切る単語なし。ハイフンではなく正しいマイナス記号 | 何も保存されない |
| ソースデータ、`write_source()` | 1 行 1 観測の表はすべて、キット自身があなたのファイルと照合します。値の変更や捏造がないこと、そして完全な行が 1 行も欠けていないこと（スクリプトが `exclude_rows(n, "理由")` で理由を示した場合を除く）。結果は由来記録に書き込まれます | D2F-E4006：図のファイルを削除 |
| 統計、`check_assumptions()`、`p_family()` | t 検定、分散分析、回帰の後：残差の正規性（Shapiro–Wilk）と等分散性（Brown–Forsythe）。1 つの問いに対する複数の P 値を補正（既定は Holm） | 図の説明と由来記録に報告。止めはせず、人が判断する |

不適切な編集を加えた後の `showcase_demo.R` の抜粋（他の 12 行は合格）：

```
Nature check: bad  (89 x 60 mm)
 check           status  detail
 Text floor      FAIL    smallest glyph 4.0 pt (min 5; plotmath scripts count at 70%)
 Axes and grid   FAIL    gridlines drawn: panel.grid.major.x, panel.grid.major.y
 Palette         WARN    outside Okabe-Ito and its tints: #E41A1C, #2CA02C
 Red-green pair  FAIL    red/orange and green not distinguishable for colour-blind readers: #E41A1C/#2CA02C (colour-blind distance 5)
BLOCKED: Figure fails the Nature spec: fix the FAIL rows above before saving.
```

チェックは測定可能なルールを検査します。統計が正しいかどうか、図があなたの問いに答えているかどうか、見た目が良いかどうかは判断できないため、PNG プレビューを確認してください。ルールと出典：[docs/nature-rules.md](docs/nature-rules.md)。

## 出力ファイル

すべて R の作業ディレクトリ内の `nature_figures/` に書き出されます。

- **図：** `<名前>.pdf`（ベクター、Arial 埋め込み、編集可能なテキスト。投稿用のファイル）、`.svg`、`.png`（600 dpi のプレビュー）、`.tiff`（300 dpi、Extended Data 用）。
- **`<名前>_legend.txt`：** 計算された値から作った図の説明（凡例）の下書き。n、検定と正確な P 値、推定値を報告する場合は 95 % 信頼区間、欠損値のために除外した行。
- **`<名前>_alt_text.txt`：** スクリーンリーダーやジャーナルの投稿システム向けの、図の短い説明。
- **`<名前>_source_data.csv`：** 描画された数値（R モードと SQL モードでバイト単位で同一のファイルになります）。
- **`<名前>.rds`：** 図のオブジェクト。複数の図をまとめるときに使います。
- **`<名前>_provenance.json`：** ファイルの作成記録。データファイルの名前と SHA-256 ハッシュ（R 4.5 より前は MD5）、各図ファイルのハッシュ、R とパッケージのバージョン、kit のバージョン、作成時刻。すべてのチェックに通った後にだけ書き出されます。

コンソールにはチェック表が表示されます。各ルールに PASS、WARN、FAIL と測定値が付きます。FAIL が 1 つでもあれば、スクリプトは保存する前に停止します。

## テストと現状

リポジトリのルートで `Rscript tools/run_tests.R` を実行すると、各ケースを空のフォルダーで `Rscript --vanilla` により実行します。対象は、すべてのサンプル（2 つのモードがあるものは両方で実行し、R と SQL のソースデータが同一で、SVG が生成されることを要求）、わざと壊した図（すべてブロックされなければならない）と、紛らわしいが正しい図（すべて合格しなければならない）、テンプレート（入力がなければきれいに停止し、「not data」と表示された合成入力では合格しなければならない）、ドキュメントモードの図（ドキュメントモードのサイズ上限に照らして確認）です。最新の実行結果：[results/results.md](results/results.md)、464 件中 464 件のチェックに合格。

- **macOS：** テストスイートは 464 件中 464 件のチェックに合格（R 4.6.2、Apple silicon）。作者も 2026-12-07（米国中部時間）に RStudio で手作業でテストしました：新しいサンプルの R モードと SQL モード、文書モード、拒否されるべき図、Claude でのスキルの利用。
- **Windows：** [GitHub Actions](.github/workflows/tests.yml) 上でテストスイートは 464 件中 464 件のチェックに合格（Windows Server、現行の R）。さらに 1 人のユーザーが手順どおりに手作業で操作し、図を保存しました。
- **Linux：** [GitHub Actions](.github/workflows/tests.yml) 上でテストスイートは 464 件中 464 件のチェックに合格（Ubuntu、現行の R、Arial をインストール済み）。多くの Linux システムには Arial がありません。その場合、キットは描画前に停止し、インストール方法を示します。
- **Docker：** [別のワークフロー](.github/workflows/docker.yml)がイメージをビルドし、ネットワークなし・データ読み取り専用・root なしの条件で環境チェック、作図、監査、1 枚の図の再現を行い、ルールを弱めるスクリプトが拒否されることを確認します。すべて合格です。
- **実データでのベンチマーク：** 公開データセットに基づく 8 件の依頼を、skill ありとなしの Claude にそれぞれ 3 回ずつ処理させました（[benchmark/](benchmark/README.md)）。macOS では 48 本のスクリプトがすべて動作し、独立した PDF 監査では skill ありの図が 24 枚中 24 枚、なしの図が 24 枚中 0 枚合格しました（フォント埋め込みを求めなければ 19 枚）。Linux では、エージェントが手で加えたラベルが Arial でなくなったため skill ありのスクリプトが 1 本止まり、kit 2.5.1 で修正しました。反復測定はどちらの群も毎回正しく扱い、除外した行を報告したのは skill ありの群だけでした。skill を使うと図 1 枚あたりのトークンが約 50 % 増えます。結果：[macOS](results/benchmark.md)、[Linux](results/benchmark_linux.md)。
- **独立したユーザー：** まだいません。手順、基準、報告フォームは [docs/user-trial.md](docs/user-trial.md) にあり、届いた報告は [results/user-trials.md](results/user-trials.md) に載せます。
- **変異テスト：** [`tools/mutation_test.R`](tools/mutation_test.R) は kit の 27 個のルールを 1 つずつ無効にし、わざと壊した図を実行します。各図は[その図に指定したルール](tests/broken/expected_rules.csv)で止められなければならないので、働かなくなったルールは検出されます。27 個の変異はすべて検出されました（[results/mutation.md](results/mutation.md)）。最初の実行では 24 個中 12 個しか検出できませんでした。2 層のチェックが互いを隠し、8 個のルールにテストがなかったためで、新しいテストケースでその穴を埋めました。
- **対象外：** インタラクティブなグラフや Web 用のグラフ、他のプロット言語、AI 生成画像。アミノ酸配列には等幅フォントが必要ですが、PDF 監査はこれを拒否します。
- **その他の図の種類：** [docs/figure-catalogue.md](docs/figure-catalogue.md) には 119 種類が掲載されており、その多くはまだメニューにありません。それでも依頼してみてください。スキルは描ける最も近い種類を提示します。

## データに関する注意

スクリプトはあなたのコンピューター上で実行されます。指定したデータファイル（または組み込みのデモデータセット）だけを読み込んでそれ以外は読まず、出力は R の作業ディレクトリ内の `nature_figures/` に書き出し、あなたのデータをどこにも送信しません。初回実行時には不足している R パッケージを CRAN（R で設定したリポジトリ、設定がなければ `cloud.r-project.org`）からダウンロードします。CRAN に見えるのはこれらのダウンロードリクエストであり、あなたのデータではありません。SQL モードでは DuckDB が R プロセス内で動作します。Claude でスキルを使う場合、スキルに渡したもの（データ、列名、メッセージ）は、あなたの Claude アカウントの規約に基づいて Anthropic に送信されます。Anthropic が公開しているポリシーを超える保持の詳細については、本プロジェクトでは把握していません。

**スクリプトはコードです。** 図のスクリプトは、あなたのユーザー権限で動く普通の R コードです。AI が書いたコードと同じく、実行する前に目を通してください。スクリプトの kit（ルールとチェック）が変更されておらず、ルールを再定義する行もないことは、`Rscript skill/data2fig/scripts/data2fig.R verify your_script.R` で確認できます。作成記録にはデータファイルの名前だけを書き、フォルダーは書きません。スクリプトをコンピューターから隔離して実行するには、Docker イメージを使ってください（[docs/docker.md](docs/docker.md)）。

## リポジトリ構成

| パス | 内容 |
|---|---|
| [`skill/data2fig/`](skill/data2fig) | Claude スキル：`SKILL.md`、キット、テンプレート |
| [`docs/`](docs) | 図メニュー、ルールと出典、図カタログ |
| [`examples/`](examples) | 図ごとに 1 本の、RStudio に貼り付けて使うスクリプト。[`build.sh`](build.sh) で生成 |
| [`src/`](src) | キットと図のソース（これらを編集してから `./build.sh` を実行） |
| [`gallery/`](gallery) | レンダリングされた図：PNG プレビューと PDF |
| [`tests/`](tests)、[`tools/`](tools)、[`results/`](results) | テストケース、ランナー、最新の結果 |
| [`setup.R`](setup.R)、[`CLAUDE.md`](CLAUDE.md) | 初回のパッケージセットアップ。Claude Code でコードを変更するためのメモ |
| [`Dockerfile`](Dockerfile)、[`docs/docker.md`](docs/docker.md) | 隔離された実行環境（ネットワークなし、データは読み取り専用） |
| [`renv.lock`](renv.lock)、[`tools/mutation_test.R`](tools/mutation_test.R) | パッケージの正確なバージョン、チェックの変異テスト |
| [`benchmark/`](benchmark/README.md) | skill なしの Claude と比べる実データのベンチマーク：課題、スクリプト、採点プログラム |

## クレジット

- 図のルール：*Nature* の図ガイド。色：Okabe と Ito のパレット。色覚シミュレーションは Machado、Oliveira、Fernandes（2009）に基づく。デモデータセット：各例のヘッダーに記載された R パッケージ。
- 設計・仕様策定・テスト：Yuhan Su。コードは Claude Code を使って書かれました。
- data2fig を引用するときは、GitHub のページの **Cite this repository** を使ってください（[CITATION.cff](CITATION.cff) から生成）。

## ライセンス

MIT：[LICENSE](LICENSE) を参照してください。
