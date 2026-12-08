# data2fig

[English](README.md) · [中文](README.zh-CN.md) · [Español](README.es.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Français](README.fr.md)

*英語版 [README.md](README.md) の翻訳です。内容に違いがある場合は英語版が優先されます。*

data2fig は、あなたのデータ、またはダイアグラムの説明を **1 本の R スクリプト** に変換する Claude スキルです。スクリプトを RStudio に貼り付けて *Source* を押すと、*Nature* の図の基準（幅 89 または 183 mm、5–7 pt の Arial、8 pt 太字のパネルラベル、色覚異常のある読者にも区別できる配色、編集可能な PDF と SVG）を満たす図を描き、その基準に照らして図をチェックし、**いずれかのルールに違反すると何も保存しません**。データ処理ステップは R で、または SQL モードでは DuckDB SQL で書かれ、どちらでも同じ図になります。ドキュメントモードでは、同じ図を課題、レポート、学位論文向けに大きく出力します。

> **編集するのはスクリプトの冒頭だけです。** どのスクリプトも短い設定ブロックで始まります：`MODE`（"r" または "sql"）、`DATA_FILE`（CSV または Excel ファイル）、列名、軸の見出し。そこに加えられる任意の行：`SHEET` と `SKIP`（Excel）、`WIDE_COLS`（群や時点ごとに 1 列ある表）、`COLOURS`（自分の配色）または `GROUP_COLOURS`（名前を付けた群に 1 色。チェックはそのまま働きます）、`TARGET <- "document"`（レポートや論文向けの大きな文字）。設定より下はそのままにしてください。Claude がスクリプトを書いたときは、返答の最後に変更すべき行を具体的に示します。

| データの図 | 生物学の図 | アルゴリズムの図 |
|---|---|---|
| ![当てはめ直線付きの散布図](gallery/scatter_regression.png) | ![生存曲線](gallery/survival.png) | ![グラフ彩色](gallery/graph_colouring.png) |

**[図メニュー：74 本のサンプルスクリプトで 77 種類の図。それぞれに画像とコピーできる依頼文付き →](docs/figure-menu.md)**

## 得られるもの

- **自己完結した 1 本のスクリプト：** パッケージのインストール、ルール、チェック、データ処理ステップ、描画が 1 つの `.R` ファイルに収まっています。
- コンソールに表示される **チェック表：** 各ルールについて PASS、WARN、FAIL のいずれかと測定値を示します。FAIL が 1 つでもあると、スクリプトは保存前に停止します。
- `nature_figures/` に保存される **4 つの図ファイル：** PDF（ベクター形式、Arial 埋め込み、編集可能なテキスト。投稿に使うファイル）、SVG、PNG（600 dpi のプレビュー）、TIFF（300 dpi、Extended Data 用）。
- **ソースデータ：** プロットした数値を CSV で出力します。
- 計算値から作成される **図の説明文（レジェンド）の下書き：** n、検定と正確な P 値、推定値を報告する場合は 95 % 信頼区間、欠損値のため除外した行。
- **R = SQL：** `MODE` を切り替えても、ソースデータはバイト単位で同一です。テストでは、すべてのデータ例についてこれを確認しています。

## 使い方

1. **スキルを追加する。** スキルはフォルダ [`skill/data2fig`](skill/data2fig) です。Claude Code では `~/.claude/skills/` にコピーします。Claude アプリでは、カスタムスキルとしてアップロードします（フォルダの `.zip`）。
2. **4 行で依頼する。** 何かが不足している場合や、単に「Nature の図を作って」と言った場合、スキルは図メニューを表示し、残りの情報を尋ねます：
   ```
   data2fig で Nature の図を作ってください。
   Data: tumours.csv（列: mouse, group, day, volume_mm3）
   Message: 処置群のマウスでは、対照群よりも腫瘍が小さく育つ。
   Mode: SQL。Width: シングルカラム（89 mm）。
   ```
   ファイルを読み込める場合、スキルはまずそれをチェックします（列、群ごとの n、欠損値）。どの図の種類を選んだのかとその理由を伝え、データを捏造することは決してありません。
3. **RStudio でスクリプトを開き、*Source* を押す。** スキルは、可能な場合は 1 つの `.R` ファイルとして、そうでない場合は貼り付け用の 1 つのコードブロックとしてスクリプトを渡します。ファイルは R の作業ディレクトリ内の `nature_figures/` に出力されます。ルールに違反した場合、スクリプトはそのルールを示し、何も保存しません。

**AI なしで再利用する。** スクリプトはあなたのものです。`DATA_FILE` を同じ列を持つ別の CSV に向けるか、`MODE` を変更して、もう一度 *Source* を押してください。

## AI なしで 2 分で試す

R と RStudio が必要です。テストは R 4.5.2 で実行しました。手順 2–4 で使う penguins デモデータは R 4.5 以降に同梱されています。スクリプトは初回実行時に不足しているパッケージを CRAN からインストールするため、その分時間がかかります。[`setup.R`](setup.R) はすべてを一度にインストールし、Arial と PDF デバイスを確認します。

1. **ダイアグラム：** [`examples/logic_recursion_tree.R`](examples/logic_recursion_tree.R) を開いて *Source* を押します。
2. **データの図、R モード：** [`examples/data_scatter_regression_r_or_sql.R`](examples/data_scatter_regression_r_or_sql.R) を開いて *Source* を押します。`DATA_FILE <- NULL` で組み込みのデモデータを使います。
3. **同じ図、SQL モード：** 冒頭付近で `MODE <- "r"` を `MODE <- "sql"` に変更し、もう一度 *Source* を押します。今度は DuckDB がデータを準備します。図もソースデータも同一です。
4. **拒否される様子を見る：** [`examples/showcase_demo.R`](examples/showcase_demo.R) は正しい図を保存した後、その図を編集して赤–緑の配色と 4 pt の文字にし、グリッド線を加えます。キットは編集後の図をブロックし、違反した各ルールを示します。

## ドキュメントモード

11–12 pt で組まれる課題、レポート、学位論文の章には、依頼に「ドキュメントサイズ」と書き加えてください。するとスクリプトは `TARGET <- "document"` を設定し、同じデザインを大きく出力します。その他のチェックはすべてそのまま実行されます。

| | Nature（デフォルト） | ドキュメント |
|---|---|---|
| 長さ | 設計どおり：幅 89 または 183 mm | × 1.5：89 mm で設計した図は幅 133.5 mm で出力 |
| 文字 | 5–7 pt、パネルラベルは 8 pt 太字 | + 3 pt：8–10 pt、パネルラベルは 11 pt 太字 |
| 最大の図 | 183 × 170 mm | 出力サイズで 165 × 230 mm（A4 では `DOC_WIDTH_MM <- 160`、`DOC_HEIGHT_MM` はキャプション用の余白を残す） |
| ファイル | PDF、SVG、PNG、TIFF | 出力サイズの PDF、SVG、PNG：100 % で挿入 |

ページに対して大きすぎるデザインは、パネルを積み重ねるなどの助言とともに停止します。

## すべての図の種類

名前をクリックするとスクリプトが開きます（RStudio に貼り付けて *Source* を押す）。データテンプレート（`data_`、`bio_`、`byod_`）は R モードと SQL モードのどちらでも動きます。数学と図解のテンプレートは R のみです（SQL で処理するデータの段階がないため）。[図メニュー](docs/figure-menu.md)には各図の画像とコピーできる依頼文があります。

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

## 自分のデータを使う

ブロット、顕微鏡像、エンリッチメント解析の結果、回折パターンは架空のデータでは作れないため、これら 4 種類の図はデモデータのないテンプレートになっています。冒頭でファイルを設定するまで、テンプレートは描画前に停止し、必要なファイルを列挙して、何も書き出しません。

| テンプレート | 用意するファイル |
|---|---|
| [ゲルまたはウェスタンブロットとデンシトメトリー](examples/byod_gel_blot_r_or_sql.R) | トリミングしていない画像（PNG または TIFF）、レーン表、ピクセル単位のバンド枠、使用したラダー |
| [顕微鏡プレート（チャネルとマージ）](examples/byod_microscopy_plate_r_or_sql.R) | チャネルごとに 1 つの画像ファイルを列挙した CSV と、µm 単位のピクセルサイズ |
| [遺伝子セットエンリッチメントのドットプロット](examples/byod_enrichment_r_or_sql.R) | 使用したエンリッチメント解析ツールが出力した結果表（スクリプト自体は検定を行いません） |
| [参照スティック付き粉末 XRD](examples/byod_xrd_r_or_sql.R) | 測定したパターン（`.xy` または `.csv`）と、ピークリストまたは立方晶の格子定数 |

画像テンプレートは生画像のトリミング、レイアウト、ラベル付けを行い、画像全体に 1 つの線形表示範囲を適用します。それ以外のピクセル編集は一切行いません。

## 数学とモデル：方程式、グラフ理論、位相幾何、シミュレーション

9 つのテンプレートは、データではなく方程式または辺リストから図を描きます。スクリプト冒頭で設定するだけで、データファイルも SQL モードもありません。

| テンプレート | 描くもの |
|---|---|
| [相図（相平面図）](examples/math_phase_portrait.R) | dx/dt = f(x, y)、dy/dt = g(x, y) について：方向矢印、ヌルクライン、平衡点とその型（ヤコビ行列の固有値から判定した結節点・渦状点・鞍点・中心）、軌道、鞍点のセパラトリクス。オプション：リアプノフ関数 V の等高線と dV/dt の符号、1 本の軌道の強調、参照直線、時間の正方向だけの軌道 |
| [勾配場](examples/math_slope_field.R) | dy/dt = F(t, y) について：勾配場と、指定した初期値からの解曲線。自励系の方程式では平衡解と相線も描き、各平衡点が安定・不安定・半安定のどれかを示す |
| [分岐図](examples/math_bifurcation.R) | dx/dt = F(x, μ) について：パラメータに対する平衡点（安定は実線、不安定は破線）、求めて名前を付けた分岐点（サドル・ノード、トランスクリティカル、ピッチフォーク）、安定状態が 2 つあるパラメータ範囲（双安定性、ヒステリシス） |
| [ホップ分岐](examples/math_hopf.R) | dx/dt = f(x, y, μ)、dy/dt = g(x, y, μ) について：μ を変えたときに系が振動を始める点。μ に対する平衡点（安定は実線、不安定は破線）、安定なリミットサイクルの範囲、ホップ点とその振動数・型（超臨界または亜臨界）、リミットサイクルを含む相平面、時間変化 |
| [感染症モデル](examples/math_epidemic.R) | SIR または SEIR：速度定数付きのコンパートメント図と、各コンパートメントの人口割合の時間変化。R0、倍加時間、ピーク、最終規模、集団免疫閾値。決定論的モデルであり、予測ではない |
| [グラフの性質](examples/math_graph_properties.R) | u-v の辺で与えたグラフについて：最大マッチング（片側を覆えないときはホールの条件を破る集合）、順番に番号を付けたオイラー閉路またはオイラー路（ないときは奇数次の頂点）、ハミルトン閉路または路（ないことを示す全探索）、二部グラフの 2 つの側（または最短の奇閉路）、切断点と橋 |
| [グラフ同型](examples/math_isomorphism.R) | u-v の辺で与えた 2 つのグラフについて：同じグラフかどうか。VF2 探索で見つけた同型写像を、一方のグラフを他方の配置で描き直して示す。同型でなければ、違いを証明する不変量を示す |
| [単体複体](examples/math_simplicial.R) | 頂点名で与えた三角形・辺・頂点について：平面に描いた複体、オイラー標数 V − E + F、Z/2 上の境界行列から求めたベッチ数（連結成分、穴、空洞） |
| [検出力曲線](examples/math_power.R) | 研究計画用：t 検定（2 群または対応あり）または 2 つの割合の比較について、サンプルサイズに対する検出力を想定する効果量ごとに 1 本の曲線で示し、検出力 80% に必要なサンプルサイズを添える（正確な非心 t 分布） |
| [遺伝子発現ノイズ（Gillespie）](examples/math_gillespie.R) | 速度を与えた遺伝子 → mRNA → タンパク質（またはタンパク質の直接の合成と分解）について：厳密な確率シミュレーションによる細胞ごとのコピー数の時間変化、決定論的な平均、細胞間のばらつきと理論の比較（ファノ因子、負の二項分布またはポアソン分布） |

すべて計算で求めます（ニュートン法、4 次のルンゲ＝クッタ法、格子上のゼロ等高線、増加路、ヒールホルツァーとタージャンのアルゴリズム、バックトラック探索）。方法と結果が成り立つ理由は凡例に書かれます。格子上での dV/dt の確認はリアプノフの議論の裏付けになりますが、証明の代わりにはなりません。

## ネットワーク、トポロジー、空間

群間の差ではなく構造についての問いに答える 4 つのデータテンプレート（R モードまたは SQL モード）：

| テンプレート | 示すもの |
|---|---|
| [ネットワーク](examples/data_network_r_or_sql.R) | 辺リストから、モジュール、次数分布、ハブ（例：酵母のタンパク質相互作用ネットワーク） |
| [パーシステントホモロジー](examples/data_tda_persistence_r_or_sql.R) | サンプルごとの多数の測定値（細胞、立体構造、患者）がループ、クラスター、空洞をなすか：点群、パーシステンスバーコード、パーシステンス図（Ripser で計算） |
| [Mapper グラフ](examples/data_mapper_r_or_sql.R) | 点群の全体の形：軌道が分岐するか、ループするか、別々の群に分かれるか |
| [空間点パターン](examples/data_spatial_r_or_sql.R) | 視野内の細胞の位置：ボロノイ領域、完全空間ランダムと比べたリプリーの L 関数、2 種類の細胞が独立に配置されているか（例：ウサギ網膜の on 型と off 型アマクリン細胞） |

凡例には何をどう計算したかが書かれます。パーシステンスと Mapper は形を記述するもので有意性の検定は行いません。空間テンプレートはモンテカルロ検定を示します。

## 各スクリプトが自らをチェックする仕組み

すべてのスクリプトは同じキット [`src/kit.R`](src/kit.R) を含み、3 段階でチェックします：

| 段階 | チェック内容 | 違反した場合 |
|---|---|---|
| 描画前 | デバイスが実際に使用するフォント：Arial または Helvetica | 停止し、Arial のインストール方法を示す |
| プロット、`nature_check()` | 幅と高さ。上付き・下付き文字を含めて文字は 5–7 pt。パネルラベルは 8 pt 太字の小文字。グリッド線なし。連続軸には軸線と目盛り。色付きの文字なし。色覚異常のある読者が区別できない赤–緑の組み合わせ（シミュレーション）。レインボースケール。プロットから除外された行。図の外にはみ出したラベル | FAIL：何も保存されない |
| | 線の太さ 0.25–1 pt。単位付きで先頭のみ大文字（sentence case）の軸タイトル。Okabe–Ito パレット。点のサイズ | WARN：報告されるが、ブロックはしない |
| レンダリングされた PDF、`save_nature()` | フォントは Arial または Helvetica で、TrueType として埋め込み。すべての単語が 5–7 pt（パネルラベルは 8 pt）。単語の重なりなし。端で切れているものなし。線、曲線、点、枠線が横切る単語なし。ハイフンではなく正しいマイナス記号 | 何も保存されない |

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

## Excel のデータを使う

データのスクリプトは CSV に加えて Excel のブック（.xlsx、.xlsm、.xls）も直接読めます。

1. **シートを整える：** 一番上に見出し行を 1 行（短い列名、セルの結合なし）、その下に 1 行 1 観測（マウス 1 匹、患者 1 人、試料 1 つ）、1 列 1 変数。合計行・メモ行は入れない。数値の列には数字だけ（`0.05` と書き、`<0.05` や `5%` は不可）。
2. **スクリプトにブックを指定する：** `DATA_FILE <- "~/Desktop/results.xlsx"`。最初のシートが使われます。別のシートは `SHEET <- "Tumours"`（または番号）、見出しの上にタイトル行があれば `SKIP <- 1` を加えます。スクリプトはそのシートを一時的な CSV に書き出し、空の行と列を除き、日付を `2026-12-07` の形で書き、シートや見出しがおかしければ助言とともに止まります。R モードと SQL モードは同じ表を読みます。
3. **冒頭で列名を設定して *Source* を押す。**

CSV のコピーを残したい、または先にブックを確認したいときは [`tools/excel_to_csv.R`](tools/excel_to_csv.R) を開いて `EXCEL_FILE` を設定し *Source* を押します。ブックの隣にシートごとの CSV を書き、重複した列名や数値列の中の文字を知らせます。スキルを使う場合はブックをそのまま Claude に渡せます。
**その他の表。** ヨーロッパ版 Excel が保存した CSV（セミコロン区切り、小数点がコンマ、Windows の文字コード）や Excel の「CSV UTF-8」は、設定なしで正しく読めます。群や時点ごとに 1 列ある表（`Control`、`Treated` …）は `WIDE_COLS <- c("Control", "Treated")` で積み重ねられ、`group` と `value` の 2 列になるので、設定でその列名を指定します。`COLOURS <- c("#1B9E77", "#D95F02", "#7570B3")` は系列の順に色を置き換えます（名前でも指定可：`COLOURS <- c(blue = "#1B9E77")`）。赤と緑の組や虹色のスケールは引き続き拒否されます。`GROUP_COLOURS <- c(Control = "grey50", Treated = "#D55E00")` は名前を付けた群に専用の色を与え、凡例・曲線や点・その群の図解の箱がそろって変わります。群にない名前を書くとスクリプトは止まり、ある群を一覧で示します。

## 既存の図を直す

- **ggplot2 のコード：** [`tools/adapt_existing_ggplot.R`](tools/adapt_existing_ggplot.R) の印のあるブロックに貼り付け、サイズを設定して *Source* を押します。タイトルを図の説明文に移し、Nature のテーマを当て、線を細くし、点やラベルを小さくし、最大 7 つのカテゴリ色を色覚に配慮した色に替え、すべてのチェックを行います。
- **Python（matplotlib や seaborn）：** コードを Claude に渡してください。スキルが ggplot2 に翻訳し（データの読み込みと統計はそのまま）、同じ方法で直し、移せなかった部分を伝えます。
- **画像だけ（PNG、JPG、スクリーンショット）：** 確実に編集することはできず、学術誌でも認められていません。データから該当するテンプレートで描き直してください。

## 複数の図を 1 枚にまとめる

1. まず同じフォルダで各図のスクリプトを実行します。どのスクリプトも図を `nature_figures/<名前>.rds` としても保存します。
2. [`tools/combine_panels.R`](tools/combine_panels.R) を開き、`PANELS` にそのファイルを並べ、`LAYOUT` で配置し（図ごとに 1 文字、1 行ずつ。例 `"AB\nCC"`。`#` は空白）、*Source* を押します。

パネルは a、b、c … と付け直されます（もともと a–c のパネルがある図は、パネルごとに 1 文字ずつ）。まとめた図も他の図と同じくチェックされ、各図の説明文から説明文の下書きが作られます。場所が狭すぎるパネルは押し込まずに拒否されます。図の中に文字を描き込む図解（感染症モデル、Gillespie、グラフ同型）は元の文字が残るので、先頭に置くか文字を直してください。

## ツール

| ファイル | 役割 |
|---|---|
| [`tools/excel_to_csv.R`](tools/excel_to_csv.R) | Excel ブックの各シートを CSV にし、表の構成を確認（図のスクリプトも .xlsx を直接読めます） |
| [`tools/adapt_existing_ggplot.R`](tools/adapt_existing_ggplot.R) | 手持ちの ggplot2 の図を Nature 基準に直す |
| [`tools/combine_panels.R`](tools/combine_panels.R) | 複数のスクリプトで作った図を 1 枚の多パネル図にまとめる |
| [`tools/run_tests.R`](tools/run_tests.R)、[`tools/audit_pdf.R`](tools/audit_pdf.R)、[`tools/make_gallery.sh`](tools/make_gallery.sh) | 保守用：テスト、PDF の監査、ギャラリー |

## Windows のパス

R のパスにそのままのバックスラッシュが含まれていると、チェックが実行される前にスクリプトが停止します。スラッシュを使って `"C:/data/my_file.csv"` と書くか、`r"(C:\data\my_file.csv)"` のように `r"( )"` の中にパスを貼り付けてください。すべてのデータスクリプトのヘッダーにも同じ説明があります。

## テスト

リポジトリのルートで `Rscript tools/run_tests.R` を実行すると、各ケースを空のフォルダ内で `Rscript --vanilla` により実行します：

- すべての例。両方のモードがある例は両方のモードで実行し、R と SQL のソースデータが同一であることと SVG の出力を必須とする。
- わざと壊した図（すべてブロックされなければならない）と、紛らわしいが正しい図（すべて合格しなければならない）。
- テンプレート。入力なしでは正常に停止し、「not data」とラベル付けされた合成入力では合格しなければならない。
- ドキュメントモードの図。ドキュメント用の上限に照らしてチェックする。

最新の実行結果：[results/results.md](results/results.md)、436 件中 436 件のチェックに合格。

## データに関する注意

スクリプトはあなたのコンピューター上で実行されます。指定したデータファイル（または組み込みのデモデータセット）だけを読み込んでそれ以外は読まず、出力は R の作業ディレクトリ内の `nature_figures/` に書き出し、あなたのデータをどこにも送信しません。初回実行時には不足している R パッケージを CRAN（`cloud.r-project.org`）からダウンロードします。CRAN に見えるのはこれらのダウンロードリクエストであり、あなたのデータではありません。SQL モードでは DuckDB が R プロセス内で動作します。Claude でスキルを使う場合、スキルに渡したもの（データ、列名、メッセージ）は、あなたの Claude アカウントの規約に基づいて Anthropic に送信されます。Anthropic が公開しているポリシーを超える保持の詳細については、本プロジェクトでは把握していません。

## 現状と制限

- **macOS：** テストスイートは 436 件中 436 件のチェックに合格（R 4.5.2、Apple silicon）。作者も 2026-12-07（米国中部時間）に RStudio で手作業でテストしました：新しいサンプルの R モードと SQL モード、文書モード、拒否されるべき図、Claude でのスキルの利用。
- **Windows：** 1 人のユーザーが手順どおりに操作して図を保存しました。テストスイートは Windows では実行していません。
- **Linux：** 未テスト。多くの Linux システムには Arial がありません。その場合、キットは描画前に停止し、インストール方法を示します。
- **対象外：** インタラクティブなグラフや Web 用のグラフ、他のプロット言語、AI 生成画像。アミノ酸配列には等幅フォントが必要ですが、PDF 監査はこれを拒否します。
- **その他の図の種類：** [docs/figure-catalogue.md](docs/figure-catalogue.md) には 119 種類が掲載されており、その多くはまだメニューにありません。それでも依頼してみてください。スキルは描ける最も近い種類を提示します。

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

## クレジット

- 図のルール：*Nature* の図ガイド。色：Okabe と Ito のパレット。色覚シミュレーションは Machado、Oliveira、Fernandes（2009）に基づく。デモデータセット：各例のヘッダーに記載された R パッケージ。
- 設計・仕様策定・テスト：Yuhan Su。コードは Claude Code を使って書かれました。

## ライセンス

MIT：[LICENSE](LICENSE) を参照してください。
