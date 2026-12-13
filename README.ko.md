# data2fig

[English](README.md) · [中文](README.zh-CN.md) · [Español](README.es.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Français](README.fr.md)

*영어판 [README.md](README.md)의 번역입니다. 내용이 다르면 영어판을 따릅니다.*

data2fig는 데이터나 다이어그램 설명을 **하나의 R 스크립트**로 바꿔 주는 Claude 스킬입니다. 스크립트를 RStudio에 붙여넣고 *Source*를 누르면, *Nature*의 그림 기준(너비 89 또는 183 mm, 5–7 pt Arial, 8 pt 굵은 패널 문자, 색각 이상이 있는 독자도 구별할 수 있는 색, 편집 가능한 PDF와 SVG)을 충족하는 그림을 그리고, 그 규칙에 따라 그림을 검사하며, **규칙이 하나라도 실패하면 아무것도 저장하지 않습니다**.
데이터 단계는 R로, 또는 SQL 모드에서는 DuckDB SQL로 작성되며, 둘 다 같은 그림을 만듭니다. 문서 모드는 과제, 보고서, 학위 논문용으로 같은 그림을 더 크게 출력합니다.

| 데이터 그림 | 생물학 그림 | 알고리즘 다이어그램 |
|---|---|---|
| ![적합선이 있는 산점도](gallery/scatter_regression.png) | ![생존 곡선](gallery/survival.png) | ![그래프 색칠](gallery/graph_colouring.png) |

**[그림 메뉴: 74개 예제 스크립트에 담긴 77가지 그림 유형, 각각 그림과 복사할 요청 포함 →](docs/figure-menu.md)**

## 빠른 시작

**Claude로 사용하기.** 스킬을 한 번만 추가합니다. 폴더 [`skill/data2fig`](skill/data2fig)를 `~/.claude/skills/`에 복사하거나(Claude Code), 사용자 지정 스킬로 업로드합니다(폴더의 `.zip`, Claude 앱). 바로 쓸 수 있는 zip은 [최신 릴리스](https://github.com/suyuhan070406-ops/data2fig/releases/latest)의 `data2fig-skill.zip`입니다. 버전별 변경 사항은 [CHANGELOG.md](CHANGELOG.md)에 있습니다.

1. **요청을 보냅니다.** 예:
   ```
   data2fig로 Nature 그림을 만들어 줘.
   데이터: tumours.csv (열: mouse, group, day, volume_mm3)
   메시지: 처리군 생쥐는 대조군보다 종양이 더 작게 자란다.
   모드: SQL. 너비: 1단 (89 mm).
   ```
   빠진 것이 있거나 그냥 "Nature 그림 만들어 줘"라고만 말하면, 스킬이 그림 메뉴를 보여 주고 나머지를 묻습니다. 파일을 읽을 수 있으면 먼저 파일을 확인하고(열, 집단별 n, 결측값), 어떤 그림 유형을 골랐는지와 그 이유를 알려 주며, 데이터를 지어내지 않습니다.
2. **받는 것:** `.R` 스크립트 하나(가능하면 파일로, 아니면 붙여넣을 코드 블록 하나)와, 맨 위에서 바꿀 줄을 정확히 알려 주며 끝나는 답변.
3. **RStudio에서 스크립트를 열고 *Source*를 누릅니다.** 파일은 R 작업 디렉터리의 `nature_figures/`에 생깁니다. 규칙이 실패하면 스크립트가 그 규칙을 알려 주고 아무것도 저장하지 않습니다.

**AI 없이 사용하기.** 스크립트는 여러분의 것이므로 그대로 다시 쓸 수 있습니다. R과 RStudio가 필요합니다. 테스트는 R 4.5.2에서 실행했고, 2–4단계의 penguins 데모 데이터는 R 4.5 이상에 포함되어 있습니다. 스크립트는 처음 실행할 때 없는 패키지를 CRAN에서 설치하므로 시간이 더 걸립니다. [`setup.R`](setup.R)는 모든 것을 한 번에 설치하고 Arial과 PDF 장치를 확인합니다.

1. **다이어그램:** [`examples/logic_recursion_tree.R`](examples/logic_recursion_tree.R)을 열고 *Source*를 누릅니다.
2. **데이터 그림, R 모드:** [`examples/data_scatter_regression_r_or_sql.R`](examples/data_scatter_regression_r_or_sql.R)을 열고 *Source*를 누릅니다. `DATA_FILE <- NULL`은 내장 데모 데이터를 사용합니다. 자신의 데이터를 쓰려면 `DATA_FILE`이 열이 같은 다른 CSV를 가리키게 하세요.
3. **같은 그림, SQL 모드:** 맨 위 근처에서 `MODE <- "r"`을 `MODE <- "sql"`로 바꾸고 *Source*를 다시 누릅니다. 이제 DuckDB가 데이터를 준비하며, 그림과 소스 데이터는 동일합니다(바이트 단위로 같음; 테스트가 모든 데이터 예제에서 이를 확인합니다).
4. **거부되는 모습 보기:** [`examples/showcase_demo.R`](examples/showcase_demo.R)는 올바른 그림을 저장한 다음, 그 그림을 빨강–초록 색, 4 pt 글자, 격자선으로 고칩니다. 키트는 고친 그림을 차단하고 어긴 규칙을 하나씩 알려 줍니다.

## 그릴 수 있는 것

74개 예제 스크립트에 담긴 77가지 그림 유형. 이름을 누르면 해당 스크립트가 열립니다(RStudio에 붙여넣고 *Source*를 누릅니다). [그림 메뉴](docs/figure-menu.md)에는 각 유형의 그림과 복사할 요청이 더해져 있습니다.

| 분야 | 그림 유형 |
|---|---|
| **집단 비교** | [모든 점을 표시한 상자 그림](examples/data_box_points_r_or_sql.R) · [점을 표시한 묶은 막대그래프](examples/data_grouped_bars_r_or_sql.R) · [대응 전후 비교](examples/data_paired_slopes_r_or_sql.R) · [SuperPlot(반복 실험)](examples/data_superplot_r_or_sql.R) · [숲 그림(forest plot)](examples/data_forest_plot_r_or_sql.R) · [회귀 계수 그림](examples/data_coefficient_plot_r_or_sql.R) · [사건 연구 그림](examples/data_event_study_r_or_sql.R) · [방법 벤치마크](examples/data_benchmark_dots_r_or_sql.R) · [qPCR 상대 발현(ΔΔCt)](examples/data_qpcr_ddct_r_or_sql.R) · [화산 그림(volcano plot)](examples/data_volcano_r_or_sql.R) · [맨해튼 그림과 QQ 그림(GWAS)](examples/data_manhattan_qq_r_or_sql.R) · [UpSet 그림(집합의 겹침)](examples/data_upset_r_or_sql.R) |
| **관계와 적합** | [적합선을 그린 산점도](examples/data_scatter_regression_r_or_sql.R) · [로그–로그 거듭제곱 법칙](examples/data_loglog_powerlaw_r_or_sql.R) · [구간 산점도(매우 큰 n)](examples/data_binned_scatter_r_or_sql.R) · [두 축 모두 오차 막대를 단 평균](examples/data_xy_errorbars_r_or_sql.R) · [PCA 점수 그림](examples/data_pca_scores_r_or_sql.R) · [잔차를 붙인 모형 적합](examples/data_fit_residuals_r_or_sql.R) · [선형화한 물리 법칙](examples/data_clausius_clapeyron_r_or_sql.R) · [상관 행렬](examples/data_corr_matrix_r_or_sql.R) |
| **생물학과 의학** | [위험 대상 수를 붙인 Kaplan–Meier 생존 곡선](examples/bio_survival_r_or_sql.R) · [약동학: 농도–시간 곡선과 AUC](examples/data_pk_r_or_sql.R) · [집단별 용량–반응](examples/data_dose_response_r_or_sql.R) · [EC50을 표시한 용량–반응 곡선](examples/data_dose_response_4pl_r_or_sql.R) · [미카엘리스–멘텐 반응 속도](examples/data_michaelis_menten_r_or_sql.R) · [임상 예측 모형의 보정 곡선](examples/data_calibration_r_or_sql.R) · [검정력 곡선(표본 크기)](examples/math_power.R) · [단일세포 임베딩(t-SNE/UMAP)](examples/data_tsne_embedding_r_or_sql.R) · [표지 유전자 점 그림](examples/data_marker_dotplot_r_or_sql.R) · [계통수](examples/data_phylo_tree_r_or_sql.R) · [파워 스펙트럼과 스펙트로그램(뇌파)](examples/data_spectrum_r_or_sql.R) · [유전자 발현 잡음(Gillespie)](examples/math_gillespie.R) · [감염병 모형(SIR/SEIR)](examples/math_epidemic.R) · [Bland–Altman 일치도 그림](examples/data_bland_altman_r_or_sql.R) · [워터폴 그림과 스위머 그림(종양 반응)](examples/data_waterfall_swimmer_r_or_sql.R) |
| **시간, 분포, 스펙트럼** | [시간 경과(평균 ± 띠)](examples/data_time_course_r_or_sql.R) · [불확실성 띠를 붙인 시계열](examples/data_timeseries_band_r_or_sql.R) · [한 패널에 띠가 있는 여러 곡선](examples/data_band_overlay_r_or_sql.R) · [밀도 곡선을 붙인 히스토그램](examples/data_histogram_density_r_or_sql.R) · [레인클라우드 또는 바이올린 그림](examples/data_raincloud_r_or_sql.R) · [겹쳐 쌓은(오프셋) 스펙트럼](examples/data_stacked_spectra_r_or_sql.R) |
| **지도, 격자, 공간** | [등고선을 그린 색 지도](examples/data_field_map_r_or_sql.R) · [군집 히트맵](examples/data_clustered_heatmap_r_or_sql.R) · [전 지구 편차 지도](examples/data_anomaly_map_r_or_sql.R) · [공간 점 패턴(보로노이, Ripley L)](examples/data_spatial_r_or_sql.R) |
| **모형 평가** | [분류기 평가(ROC, 혼동 행렬)](examples/data_ml_evaluation_r_or_sql.R) · [학습 곡선](examples/data_learning_curves_r_or_sql.R) · [MCMC 베이즈 회귀](examples/data_mcmc_r_or_sql.R) |
| **네트워크와 데이터의 모양** | [네트워크: 모듈, 차수, 허브](examples/data_network_r_or_sql.R) · [지속 호몰로지](examples/data_tda_persistence_r_or_sql.R) · [Mapper 그래프](examples/data_mapper_r_or_sql.R) |
| **수학(데이터 불필요)** | [위상 초상](examples/math_phase_portrait.R) · [기울기장](examples/math_slope_field.R) · [분기 도표](examples/math_bifurcation.R) · [호프 분기](examples/math_hopf.R) · [그래프의 성질(매칭, 오일러, 해밀턴)](examples/math_graph_properties.R) · [그래프 동형](examples/math_isomorphism.R) · [단체 복합체](examples/math_simplicial.R) |
| **알고리즘, 논리, 세기** | [재귀 트리](examples/logic_recursion_tree.R) · [상태 기계](examples/logic_state_machine.R) · [동적 계획법 표](examples/logic_dp_table.R) · [그래프 알고리즘](examples/logic_graph_algorithms.R) · [위상 정렬](examples/logic_topological_order.R) · [그래프 색칠](examples/logic_graph_colouring.R) · [이진 탐색 트리](examples/logic_binary_search_tree.R) · [하세 도표](examples/logic_hasse_diagram.R) · [진리표를 붙인 논리 회로](examples/logic_logic_circuit.R) · [정렬 네트워크](examples/logic_sorting_network.R) · [최대 흐름과 최소 절단](examples/logic_max_flow.R) · [별과 막대](examples/logic_stars_and_bars.R) · [집합 분할(스털링, 벨 수)](examples/logic_set_partitions.R) · [곱의 법칙 세기](examples/logic_slot_counting.R) |
| **연구 설계** | [표본 흐름도(CONSORT 형식)](examples/data_exclusion_flowchart_r_or_sql.R) · [연구 설계 타임라인](examples/logic_timeline.R) |
| **데이터 직접 제공** | [젤 또는 웨스턴 블롯과 농도 측정](examples/byod_gel_blot_r_or_sql.R) · [현미경 플레이트(채널과 병합)](examples/byod_microscopy_plate_r_or_sql.R) · [유전자 집합 농축 점 그림](examples/byod_enrichment_r_or_sql.R) · [기준선을 붙인 분말 XRD](examples/byod_xrd_r_or_sql.R) |

- **데이터가 있는 것과 없는 것.** 데이터 템플릿(`data_`, `bio_`, `byod_`)은 R 모드와 SQL 모드에서 실행됩니다. `math_`와 `logic_` 템플릿은 R 전용이며 데이터가 필요 없습니다. SQL이 할 데이터 단계가 없으므로, 방정식, 간선 목록, 다이어그램의 내용을 스크립트 맨 위에서 설정합니다.
- **모두 계산해서 얻습니다.** 모든 것을 계산으로 구하며(뉴턴 방법, 4차 룽게–쿠타 방법, 격자 위의 영 등고선, 증가 경로, Hierholzer와 Tarjan 알고리즘, 백트래킹 탐색), 범례에 방법과 결과가 성립하는 이유가 적힙니다. 격자 위에서 dV/dt를 확인하는 것은 리아푸노프 논증을 뒷받침하지만 증명을 대신하지는 않습니다. 감염병 모형은 결정론적 모형이며 예측이 아닙니다.
- **자신의 데이터 가져오기.** 블롯, 현미경 사진, 농축 분석 결과, 회절 패턴은 지어낼 수 없으므로 네 개의 `byod_` 템플릿에는 데모 데이터가 없습니다. 맨 위에서 파일을 설정하기 전에는 그리기 전에 멈추고, 필요한 파일을 나열하며, 아무것도 쓰지 않습니다. 필요한 것: 젤 또는 블롯은 자르지 않은 이미지(PNG 또는 TIFF), 레인 표, 픽셀 단위의 밴드 상자, 사다리(ladder). 현미경 플레이트는 채널마다 이미지 파일 하나를 나열한 CSV와 µm 단위의 픽셀 크기. 농축 분석은 분석 도구가 만든 결과 표(스크립트 자체는 검정을 하지 않습니다). XRD는 패턴(`.xy` 또는 `.csv`)과 피크 목록 또는 입방 격자 상수. 이미지 템플릿은 원본 이미지를 자르고, 배치하고, 라벨을 붙이며, 이미지 전체에 하나의 선형 표시 범위를 적용합니다. 그 밖의 픽셀 편집은 하지 않습니다.
- **집단 간 차이가 아니라 구조.** 네트워크, 지속 호몰로지, Mapper, 공간 점 패턴 템플릿은 구조에 관한 질문에 답합니다(데모: 효모 단백질 상호작용 네트워크, 토끼 망막의 on형과 off형 아마크린 세포. 지속성은 Ripser로 계산). 지속성과 Mapper는 모양을 기술할 뿐 유의성 검정은 하지 않으며, 공간 템플릿은 몬테카를로 검정을 제공합니다. 범례에 무엇을 어떻게 계산했는지가 적힙니다.

## 내 데이터와 설정

모든 스크립트는 짧은 설정 블록으로 시작합니다. 고치는 곳은 거기뿐이며, 열 이름과 축 제목도 거기에 적습니다. 바꿀 수 있는 설정:

| 설정 | 하는 일 |
|---|---|
| `MODE` | `"r"` 또는 `"sql"`: 데이터 단계를 R로 쓸지 DuckDB SQL로 쓸지(그림은 같음) |
| `DATA_FILE` | CSV 또는 Excel(.xlsx, .xlsm, .xls) 파일. `NULL`이면 내장 데모 데이터를 사용 |
| `SHEET`, `SKIP` | Excel 전용: 시트(`"Tumours"` 같은 이름 또는 번호; 기본은 첫 시트)와 머리글 위의 제목 줄 수(`SKIP <- 1`) |
| `WIDE_COLS` | 집단이나 시점마다 열이 하나인 표용: `WIDE_COLS <- c("Control", "Treated")`는 `group`과 `value` 두 열로 쌓고, 그 열 이름을 설정에 적음 |
| `COLOURS` | 계열 순서대로 직접 고른 색, `c("#1B9E77", "#D95F02", "#7570B3")`, 또는 이름으로, `c(blue = "#1B9E77")`; 빨강–초록 쌍이나 무지개 색 척도는 여전히 거부됨 |
| `GROUP_COLOURS` | 이름을 붙인 집단에 색 하나, `c(Control = "grey50", Treated = "#D55E00")`; 그 집단의 범례, 곡선이나 점, 다이어그램 상자에 적용됨; 검사는 그대로 적용; 집단이 아닌 이름이면 스크립트가 멈추고 집단 목록을 알려 줌 |
| `UNIT_COL` | 박스+점, 레인클라우드, 용량-반응, 산점도+회귀, x–y 오차 막대, 그룹 막대, 미카엘리스-멘텐: 여러 행이 한 실험 단위에서 나올 때(쥐 한 마리당 세포 100개) 단위를 나타내는 열(`"mouse_id"`). 단위별로 행을 평균하므로 검정과 n은 행이 아니라 단위를 셉니다. `"none"`은 모든 행이 독립임을 확인합니다. 설정하지 않았는데 ID처럼 보이는 열이 그룹 안에서 반복되면 스크립트가 멈추고 묻습니다(D2F-E3003) |
| `TARGET <- "document"` | 보고서와 논문용 큰 글자(아래 문서 모드) |

- **설정 아래는 그대로 두세요.** Claude가 스크립트를 쓰면 답변 끝에 바꿀 줄을 정확히 알려 줍니다.
- **표 정리하기.** 맨 위에 머리글 줄 하나(짧은 이름, 병합된 셀 없음), 그 아래 관측 하나(쥐 한 마리, 환자 한 명, 시료 하나)당 한 줄, 변수 하나당 한 열. 합계 줄이나 메모 줄은 두지 말고, 숫자 열에는 숫자만 넣습니다(`<0.05`나 `5%`가 아니라 `0.05`). Excel 시트는 스크립트가 임시 CSV로 쓰고, 빈 행과 열을 지우고, 날짜를 `2026-12-07` 형식으로 쓰며, 시트나 머리글이 이상하면 조언을 내고 멈춥니다. 그 뒤 R 모드와 SQL 모드는 같은 표를 읽습니다.
- **CSV 형식은 자동으로 감지됩니다.** 유럽식 Excel이 저장한 CSV(세미콜론, 소수점 쉼표, Windows 텍스트), Excel의 "CSV UTF-8", 바이트 순서 표시(BOM)가 있는 CSV, 탭으로 구분된 파일은 설정 없이 올바르게 읽힙니다. 압축 파일(`.csv.gz`, `.tsv.gz`)도 읽힙니다.
- **Windows 경로.** R 경로에 백슬래시를 그대로 쓰면 검사가 실행되기 전에 스크립트가 멈춥니다. 슬래시 `"C:/data/my_file.csv"`를 쓰거나 경로를 `r"( )"` 안에 넣으세요(예: `r"(C:\data\my_file.csv)"`). 모든 데이터 스크립트가 머리말에서 이를 반복해 안내합니다.

### 문서 모드

11–12 pt로 조판하는 과제, 보고서, 학위 논문의 장에는 요청에 "문서 크기"를 추가하세요. 그러면 스크립트가
`TARGET <- "document"`로 설정하고 같은 디자인을 더 크게 출력합니다. 다른 모든 검사는 그대로 실행됩니다.

| | Nature (기본값) | 문서 |
|---|---|---|
| 길이 | 설계한 그대로: 너비 89 또는 183 mm | × 1.5: 89 mm 디자인은 너비 133.5 mm로 출력 |
| 텍스트 | 5–7 pt; 패널 문자 8 pt 굵게 | + 3 pt: 8–10 pt; 패널 문자 11 pt 굵게 |
| 최대 그림 크기 | 183 × 170 mm | 출력 크기 165 × 230 mm (A4는 `DOC_WIDTH_MM <- 160`; `DOC_HEIGHT_MM`은 캡션 공간을 남김) |
| 파일 | PDF, SVG, PNG, TIFF | 출력 크기의 PDF, SVG, PNG: 100 %로 삽입 |

페이지에 비해 너무 큰 디자인은 패널을 쌓아 배치하라는 등의 조언과 함께 멈춥니다.

## 도구

| 파일 | 하는 일 |
|---|---|
| [`tools/excel_to_csv.R`](tools/excel_to_csv.R) | Excel 통합 문서의 시트마다 CSV로 바꾸고 표 구조를 확인(그림 스크립트도 .xlsx를 바로 읽음) |
| [`tools/adapt_existing_ggplot.R`](tools/adapt_existing_ggplot.R) | 직접 만든 ggplot2 그림을 Nature 기준에 맞게 고침 |
| [`tools/combine_panels.R`](tools/combine_panels.R) | 여러 스크립트로 만든 그림을 하나의 다중 패널 그림으로 합침 |
| [`tools/run_tests.R`](tools/run_tests.R), [`tools/audit_pdf.R`](tools/audit_pdf.R), [`tools/make_gallery.sh`](tools/make_gallery.sh) | 관리용: 테스트, PDF 감사, 갤러리 |

통합 문서의 CSV 사본을 남기거나 먼저 확인하려면 [`tools/excel_to_csv.R`](tools/excel_to_csv.R)을 열고 `EXCEL_FILE`을 설정한 뒤 *Source*를 누르세요. 통합 문서 옆에 시트마다 CSV 하나를 쓰고, 중복된 열 이름과 숫자 열 안의 텍스트를 알려 줍니다. 스킬을 쓰면 통합 문서 자체를 Claude에게 줄 수도 있습니다.

### 기존 그림 고치기

- **ggplot2 코드:** [`tools/adapt_existing_ggplot.R`](tools/adapt_existing_ggplot.R)의 표시된 블록에 붙여넣고 크기를 설정한 뒤 *Source*를 누릅니다. 스크립트는 제목을 범례로 옮기고, Nature 테마를 적용하고, 선을 가늘게 하고, 점과 라벨을 줄이고, 최대 7가지 이산형 색을 색각 이상에 안전한 색으로 바꾸고, 모든 검사를 실행합니다.
- **Python(matplotlib 또는 seaborn):** 코드를 Claude에게 줍니다. 스킬이 이를 ggplot2로 옮기고(데이터 읽기와 통계는 유지), 같은 방식으로 고치며, 옮기지 못한 부분을 알려 줍니다.
- **이미지뿐인 경우(PNG, JPG, 스크린샷):** 안정적으로 편집할 수 없고, 학술지도 허용하지 않습니다. 해당 템플릿으로 데이터에서 다시 그리세요.

### 여러 그림을 하나로 합치기

1. 먼저 각 그림 스크립트를 같은 폴더에서 실행합니다. 모든 스크립트는 그림을 `nature_figures/<이름>.rds`로도 저장합니다.
2. [`tools/combine_panels.R`](tools/combine_panels.R)을 열고 그 파일들을 `PANELS`에 나열한 다음 `LAYOUT`으로 배치하고(그림마다 문자 하나, 행마다 한 줄, 예: `"AB\nCC"`; `#`은 빈칸), *Source*를 누릅니다.

패널은 a, b, c …로 다시 붙습니다(이미 패널 a–c가 있던 그림은 패널마다 문자 하나씩 받습니다). 합친 그림도 다른 그림과 똑같이 검사하고, 범례 초안은 각 패널 자체의 범례로 조립합니다. 공간이 너무 좁은 패널은 억지로 끼워 넣지 않고 거부합니다. 그림 안에 문자를 직접 그리는 다이어그램(감염병 모형, Gillespie, 그래프 동형)은 그 문자를 유지합니다. 그런 그림을 맨 앞에 두거나 문자를 고치세요.

### 명령줄, Docker, 오류 코드

[`skill/data2fig/scripts/data2fig.R`](skill/data2fig/scripts/data2fig.R)는 macOS, Linux, Windows 터미널에서 실행됩니다(`Rscript skill/data2fig/scripts/data2fig.R <명령>`).

| 명령 | 하는 일 |
|---|---|
| `doctor` | 이 컴퓨터를 점검합니다: R 버전, 패키지, Arial, 글꼴을 포함하는 PDF 장치 |
| `verify SCRIPT.R` | kit가 바뀌었거나 kit의 함수나 규칙을 다시 정의하는 스크립트를 거부합니다 |
| `audit FIGURE.pdf` | 완성된 PDF를 그것을 만든 스크립트 밖에서 신뢰할 수 있는 kit로 검사하고(크기, 글꼴, 글자 크기, 겹침, 마이너스 기호), 생성 기록 이후 파일이 바뀌지 않았는지 확인합니다 |
| `render SCRIPT.R [DATA]` | kit를 확인하고, 빈 임시 폴더에서 스크립트를 실행해 PDF를 검사한 뒤, 모두 통과해야만 파일을 `nature_figures/`로 복사합니다. 통계는 사람이 검토할 별도 항목으로 보고합니다 |
| `reproduce SCRIPT.R PROVENANCE.json [DATA]` | 스크립트를 다시 실행해 SVG와 원본 데이터를 저장된 파일과 바이트 단위로 비교합니다 |

[`Dockerfile`](Dockerfile)은 같은 도구를 격리된 환경에 설치합니다: 네트워크 없음, 데이터 읽기 전용, 쓰기 가능한 폴더 하나, root 없음, CPU·메모리·시간 제한([docs/docker.md](docs/docker.md)). 모든 중단 메시지는 `D2F-E2001`(열이 없음) 같은 코드로 시작하며, [코드 표](skill/data2fig/references/error-codes.md)에 각 코드의 뜻과 대처법이 있습니다.

공개 이미지 `ghcr.io/suyuhan070406-ops/data2fig`는 빌드할 필요가 없습니다. Arial은 들어 있지 않으므로(라이선스상 재배포 금지) 자신의 글꼴 폴더를 읽기 전용으로 마운트합니다([docs/docker.md](docs/docker.md)). Docker 없이 쓸 때는 [`renv.lock`](renv.lock)에 테스트에 쓴 패키지의 정확한 버전(R 4.5.2)이 기록되어 있어, `renv::restore()`로 프로젝트 라이브러리에 설치할 수 있습니다.

## 각 스크립트가 스스로를 검사하는 방법

모든 스크립트는 같은 키트 [`src/kit.R`](src/kit.R)를 담고 있으며, 다섯 단계로 검사합니다:

| 단계 | 검사 항목 | 실패하면 |
|---|---|---|
| 그리기 전 | 장치가 실제로 사용할 글꼴: Arial 또는 Helvetica | 멈추고 Arial 설치 방법을 알려 줌 |
| 플롯, `nature_check()` | 너비와 높이; 위·아래 첨자를 포함한 텍스트 5–7 pt; 패널 문자 8 pt 굵은 소문자; 격자선 없음; 연속형 축의 축선과 눈금; 색이 있는 텍스트 없음; 색각 이상 독자가 구별할 수 없는 빨강–초록 쌍(시뮬레이션); 무지개 색 척도; 플롯에서 빠진 행; 그림 밖의 라벨 | FAIL: 아무것도 저장되지 않음 |
| | 선 굵기 0.25–1 pt; 단위가 포함된 문장형 대소문자(sentence case) 축 제목; Okabe–Ito 팔레트; 점 크기 | WARN: 보고되지만 차단하지는 않음 |
| 렌더링된 PDF, `save_nature()` | Arial 또는 Helvetica 글꼴, TrueType으로 내장; 모든 단어 5–7 pt(패널 문자 8 pt); 겹치는 단어 없음; 가장자리에서 잘린 것 없음; 선, 곡선, 점, 테두리가 가로지르는 단어 없음; 하이픈이 아닌 진짜 마이너스 기호 | 아무것도 저장되지 않음 |
| 원본 데이터, `write_source()` | 한 행이 관측 하나인 표는 모두 키트가 직접 당신의 파일과 대조합니다. 바뀌거나 지어낸 값이 없어야 하고, 완전한 행은 하나도 빠지면 안 됩니다(스크립트가 `exclude_rows(n, "이유")`로 이유를 밝힌 경우 제외). 결과는 출처 기록에 들어갑니다 | D2F-E4006: 그림 파일 삭제 |
| 통계, `check_assumptions()`, `p_family()` | t 검정, 분산분석, 회귀 뒤: 잔차의 정규성(Shapiro–Wilk)과 등분산성(Brown–Forsythe). 한 질문에 대한 여러 P 값을 보정(기본 Holm) | 범례와 출처 기록에 보고. 막지 않으며 사람이 판단 |

잘못된 수정 후 `showcase_demo.R`의 출력 발췌(나머지 12개 행은 통과):

```
Nature check: bad  (89 x 60 mm)
 check           status  detail
 Text floor      FAIL    smallest glyph 4.0 pt (min 5; plotmath scripts count at 70%)
 Axes and grid   FAIL    gridlines drawn: panel.grid.major.x, panel.grid.major.y
 Palette         WARN    outside Okabe-Ito and its tints: #E41A1C, #2CA02C
 Red-green pair  FAIL    red/orange and green not distinguishable for colour-blind readers: #E41A1C/#2CA02C (colour-blind distance 5)
BLOCKED: Figure fails the Nature spec: fix the FAIL rows above before saving.
```

검사는 측정 가능한 규칙을 테스트합니다. 통계가 맞는지, 그림이 여러분의 질문에 답하는지, 보기 좋은지는 판단할 수 없으므로
PNG 미리보기를 직접 확인하세요. 규칙과 출처:
[docs/nature-rules.md](docs/nature-rules.md).

## 출력 파일

모든 파일은 R 작업 디렉터리의 `nature_figures/`에 기록됩니다.

- **그림:** `<이름>.pdf`(벡터, Arial 내장, 편집 가능한 텍스트; 제출할 파일), `.svg`, `.png`(600 dpi 미리보기), `.tiff`(300 dpi, Extended Data용).
- **`<이름>_legend.txt`:** 계산된 값으로 만든 그림 설명(legend) 초안: n, 검정과 정확한 P, 추정치를 보고하는 경우 95 % 신뢰구간, 결측값 때문에 제외된 행.
- **`<이름>_alt_text.txt`:** 화면 낭독기와 학술지 투고 시스템을 위한 그림의 짧은 설명.
- **`<이름>_source_data.csv`:** 그려진 수치(R 모드와 SQL 모드는 바이트 단위로 같은 파일을 만듭니다).
- **`<이름>.rds`:** 그림 객체. 그림을 합칠 때 사용합니다.
- **`<이름>_provenance.json`:** 파일을 만든 기록. 데이터 파일 이름과 SHA-256 해시(R 4.5 이전은 MD5), 각 그림 파일의 해시, R과 패키지 버전, kit 버전, 생성 시각. 모든 검사를 통과한 뒤에만 저장됩니다.

콘솔에는 검사 표가 나타납니다. 각 규칙마다 PASS, WARN 또는 FAIL과 측정값이 표시됩니다. FAIL이 하나라도 있으면 스크립트는 저장하기 전에 멈춥니다.

## 테스트와 상태

저장소 루트에서 `Rscript tools/run_tests.R`를 실행하면 각 사례를 빈 폴더에서 `Rscript --vanilla`로 실행합니다. 대상은 모든 예제(두 모드가 있는 것은 두 모드 모두에서 실행하며, R과 SQL의 소스 데이터가 동일하고 SVG가 생성되어야 함), 일부러 망가뜨린 그림(모두 차단되어야 함)과 까다롭지만 올바른 그림(모두 통과해야 함), 템플릿(입력이 없으면 깔끔하게 멈추고, "not data"라고 표시된 합성 입력에서는 통과해야 함), 문서 모드 그림(문서 모드 크기 한계에 맞춰 확인)입니다. 최근 실행 결과: [results/results.md](results/results.md), 464개 검사 중 464개 통과.

- **macOS:** 테스트 스위트 통과, 464개 검사 중 464개 통과(R 4.6.2, Apple silicon). 저자도 2026-12-07(미국 중부 시간)에 RStudio에서 직접 테스트함: 새 예제의 R 모드와 SQL 모드, 문서 모드, 거부되어야 하는 그림, Claude에서의 스킬 사용.
- **Windows:** [GitHub Actions](.github/workflows/tests.yml)에서 테스트 스위트 통과, 464개 검사 중 464개 통과(Windows Server, 현재 R 정식 버전). 또한 사용자 한 명이 단계를 직접 따라 그림을 저장했습니다.
- **Linux:** [GitHub Actions](.github/workflows/tests.yml)에서 테스트 스위트 통과, 464개 검사 중 464개 통과(Ubuntu, 현재 R 정식 버전, Arial 설치). 많은 Linux 시스템에는 Arial이 없으며, 이 경우 키트는 그리기 전에 멈추고 설치 방법을 알려 줍니다.
- **Docker:** [별도 워크플로](.github/workflows/docker.yml)가 이미지를 빌드하고, 네트워크 없음·데이터 읽기 전용·root 없음 조건에서 환경 점검, 그림 생성, 감사, 그림 1개 재현을 수행하며, 규칙을 약화하는 스크립트가 거부되는지 확인합니다. 모두 통과합니다.
- **실데이터 벤치마크:** 공개 데이터셋에 기반한 요청 8개를 skill이 있는 Claude와 없는 Claude가 각각 세 번씩 처리했습니다([benchmark/](benchmark/README.md)). macOS에서는 스크립트 48개가 모두 실행되었고, 독립 PDF 감사에서 skill 그룹의 그림은 24개 중 24개, 없는 그룹은 24개 중 0개가 통과했습니다(글꼴 포함을 요구하지 않으면 19개). Linux에서는 에이전트가 직접 추가한 레이블이 Arial을 잃어 skill 그룹의 스크립트 하나가 멈췄고, kit 2.5.1에서 수정했습니다. 두 그룹 모두 매번 반복 측정을 올바르게 다뤘고, 제외한 행을 보고한 것은 skill 그룹뿐이었습니다. skill은 그림당 토큰을 약 50 % 더 씁니다. 결과: [macOS](results/benchmark.md), [Linux](results/benchmark_linux.md).
- **독립 사용자:** 아직 없습니다. 절차, 기준, 보고 양식은 [docs/user-trial.md](docs/user-trial.md)에 있고, 받은 보고는 [results/user-trials.md](results/user-trials.md)에 올립니다.
- **변이 테스트:** [`tools/mutation_test.R`](tools/mutation_test.R)는 kit의 규칙 27개를 하나씩 끄고 일부러 망가뜨린 그림을 실행합니다. 각 그림은 [그 그림에 지정한 규칙](tests/broken/expected_rules.csv)으로 막혀야 하므로, 작동을 멈춘 규칙은 드러납니다. 변이 27개가 모두 드러났습니다([results/mutation.md](results/mutation.md)). 첫 실행에서는 24개 중 12개만 드러났습니다. 두 검사 층이 서로를 가리고 규칙 8개에 테스트가 없었기 때문이며, 새 테스트 케이스로 그 빈틈을 메웠습니다.
- **지원하지 않는 것:** 대화형 또는 웹 차트, 다른 플로팅 언어, AI 생성 이미지. 아미노산 서열에는 고정폭 글꼴이 필요한데, PDF 검사가 이를 거부합니다.
- **기타 그림 유형:** [docs/figure-catalogue.md](docs/figure-catalogue.md)에 119가지가 나열되어 있으며, 그중 상당수는 아직 메뉴에 없습니다. 그래도 요청해 보세요. 스킬이 그릴 수 있는 가장 가까운 유형을 알려 줍니다.

## 데이터 안내

스크립트는 여러분의 컴퓨터에서 실행됩니다. 지정한 데이터 파일(또는 내장 데모 데이터셋)만 읽고 그 밖의 파일은 읽지 않으며,
출력은 R 작업 디렉터리의 `nature_figures/`에 쓰고, 데이터를 어디로도 보내지 않습니다. 처음 실행할 때
없는 R 패키지를 CRAN(R에 설정된 저장소, 없으면 `cloud.r-project.org`)에서 내려받는데, CRAN은 그 다운로드 요청을 볼 뿐 여러분의
데이터는 보지 않습니다. SQL 모드는 R 프로세스 안에서 DuckDB를 실행합니다. Claude에서 스킬을 사용하면 제공하는 모든 것(데이터, 열
이름, 메시지)이 여러분의 Claude 계정 약관에 따라 Anthropic으로 전송됩니다. Anthropic이 공개한 정책 외의 데이터 보존 세부 사항은
이 프로젝트가 알지 못합니다.

**스크립트는 코드입니다.** 그림 스크립트는 사용자 권한으로 실행되는 일반 R 코드입니다. AI가 쓴 코드가 다 그렇듯 실행하기 전에 읽어 보세요. 스크립트의 kit(규칙과 검사)가 바뀌지 않았고 규칙을 다시 정의하는 줄도 없는지는 `Rscript skill/data2fig/scripts/data2fig.R verify your_script.R`로 확인합니다. 생성 기록에는 데이터 파일 이름만 적고 폴더는 적지 않습니다. 스크립트를 컴퓨터와 격리해 실행하려면 Docker 이미지를 사용하세요([docs/docker.md](docs/docker.md)).

## 저장소 구조

| 경로 | 설명 |
|---|---|
| [`skill/data2fig/`](skill/data2fig) | Claude 스킬: `SKILL.md`, 키트, 템플릿 |
| [`docs/`](docs) | 그림 메뉴, 규칙과 출처, 그림 카탈로그 |
| [`examples/`](examples) | 그림마다 하나씩 있는 RStudio 붙여넣기용 스크립트, [`build.sh`](build.sh)로 생성 |
| [`src/`](src) | 키트와 그림 소스(이 파일들을 수정한 다음 `./build.sh` 실행) |
| [`gallery/`](gallery) | 렌더링된 그림: PNG 미리보기와 PDF |
| [`tests/`](tests), [`tools/`](tools), [`results/`](results) | 테스트 사례, 실행기, 최신 결과 |
| [`setup.R`](setup.R), [`CLAUDE.md`](CLAUDE.md) | 1회성 패키지 설정; Claude Code로 코드를 변경할 때 참고할 메모 |
| [`Dockerfile`](Dockerfile), [`docs/docker.md`](docs/docker.md) | 격리된 실행 환경(네트워크 없음, 데이터 읽기 전용) |
| [`renv.lock`](renv.lock), [`tools/mutation_test.R`](tools/mutation_test.R) | 정확한 패키지 버전, 검사 규칙의 변이 테스트 |
| [`benchmark/`](benchmark/README.md) | skill 없는 Claude와 비교하는 실데이터 벤치마크: 과제, 스크립트, 채점 프로그램 |

## 크레딧

- 그림 규칙: *Nature*의 그림 가이드. 색: Okabe와 Ito 팔레트, 색각 시뮬레이션은 Machado, Oliveira, Fernandes (2009)를
  따름. 데모 데이터셋: 각 예제가 헤더에 명시한 R 패키지.
- 설계·사양 작성·테스트: Yuhan Su. 코드는 Claude Code로 작성.
- data2fig를 인용하려면 GitHub 페이지의 **Cite this repository**를 사용하세요([CITATION.cff](CITATION.cff)에서 생성).

## 라이선스

MIT: [LICENSE](LICENSE) 참조.
