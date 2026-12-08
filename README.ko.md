# data2fig

[English](README.md) · [中文](README.zh-CN.md) · [Español](README.es.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Français](README.fr.md)

*영어판 [README.md](README.md)의 번역입니다. 내용이 다르면 영어판을 따릅니다.*

data2fig는 데이터나 다이어그램 설명을 **하나의 R 스크립트**로 바꿔 주는 Claude 스킬입니다. 스크립트를 RStudio에
붙여넣고 *Source*를 누르면, *Nature*의 그림 기준(너비 89 또는 183 mm, 5–7 pt Arial, 8 pt 굵은 패널 문자, 색각 이상이
있는 독자도 구별할 수 있는 색, 편집 가능한 PDF와 SVG)을 충족하는 그림을 그리고, 그 규칙에 따라 그림을 검사하며,
**규칙이 하나라도 실패하면 아무것도 저장하지 않습니다**. 데이터 단계는 R로, 또는 SQL 모드에서는 DuckDB SQL로 작성되며, 둘 다
같은 그림을 만듭니다. 문서 모드는 과제, 보고서, 학위 논문용으로 같은 그림을 더 크게 출력합니다.

> **스크립트는 맨 위 설정만 고치세요.** 모든 스크립트는 짧은 설정 블록으로 시작합니다: `MODE`("r" 또는 "sql"), `DATA_FILE`(CSV 또는 Excel 파일), 열 이름, 축 제목. 거기에 더할 수 있는 선택 줄: `SHEET`와 `SKIP`(Excel), `WIDE_COLS`(집단이나 시점마다 열이 하나인 표), `COLOURS`(직접 고른 색) 또는 `GROUP_COLOURS`(이름을 붙인 집단에 색 하나; 검사는 그대로 적용), `TARGET <- "document"`(보고서와 논문용 큰 글자). 설정 아래는 그대로 두세요. Claude가 스크립트를 쓰면 답변 끝에 바꿀 줄을 정확히 알려 줍니다.

| 데이터 그림 | 생물학 그림 | 알고리즘 다이어그램 |
|---|---|---|
| ![적합선이 있는 산점도](gallery/scatter_regression.png) | ![생존 곡선](gallery/survival.png) | ![그래프 색칠](gallery/graph_colouring.png) |

**[그림 메뉴: 74개 예제 스크립트에 담긴 77가지 그림 유형, 각각 그림과 복사할 요청 포함 →](docs/figure-menu.md)**

## 제공되는 것

- **하나의 독립형 스크립트:** 패키지 설치, 규칙, 검사, 데이터 단계, 그리기가 하나의 `.R` 파일에 들어 있습니다.
- 콘솔의 **검사 표**: 각 규칙마다 PASS, WARN 또는 FAIL과 측정값이 표시됩니다. FAIL이 하나라도 있으면 스크립트는
  저장하기 전에 멈춥니다.
- `nature_figures/`의 **그림 파일 4개**: PDF(벡터, Arial 내장, 편집 가능한 텍스트; 제출할 파일), SVG,
  PNG(600 dpi 미리보기), TIFF(300 dpi, Extended Data용).
- **소스 데이터:** 그려진 수치를 CSV로 제공합니다.
- 계산된 값으로 만든 **그림 설명(legend) 초안**: n, 검정과 정확한 P, 추정치를 보고하는 경우 95 % 신뢰구간,
  결측값 때문에 제외된 행.
- **R = SQL:** `MODE`를 바꿔도 바이트 단위로 동일한 소스 데이터가 나옵니다. 테스트가 모든 데이터 예제에서 이를 확인합니다.

## 사용 방법

1. **스킬을 추가합니다.** 스킬은 [`skill/data2fig`](skill/data2fig) 폴더입니다. Claude Code에서는 이 폴더를
   `~/.claude/skills/`에 복사합니다. Claude 앱에서는 사용자 지정 스킬로 업로드합니다(폴더의 `.zip`).
2. **네 줄로 요청합니다.** 빠진 것이 있거나 그냥 "Nature 그림 만들어 줘"라고만 말하면, 스킬이 그림 메뉴를 보여 주고
   나머지를 묻습니다:
   ```
   data2fig로 Nature 그림을 만들어 줘.
   데이터: tumours.csv (열: mouse, group, day, volume_mm3)
   메시지: 처리군 생쥐는 대조군보다 종양이 더 작게 자란다.
   모드: SQL. 너비: 1단 (89 mm).
   ```
   스킬이 파일을 읽을 수 있으면 먼저 파일을 검사합니다(열, 그룹별 n, 결측값). 어떤 그림 유형을 골랐고 왜 골랐는지
   알려 주며, 데이터를 지어내지 않습니다.
3. **RStudio에서 스크립트를 열고 *Source*를 누릅니다.** 스킬은 가능하면 하나의 `.R` 파일로, 그렇지 않으면 붙여넣을
   하나의 코드 블록으로 스크립트를 제공합니다. 파일은 R 작업 디렉터리의 `nature_figures/`에 생성됩니다. 규칙이 실패하면
   스크립트가 그 규칙을 알려 주고 아무것도 저장하지 않습니다.

**AI 없이 재사용하기.** 스크립트는 여러분의 것입니다. `DATA_FILE`이 같은 열을 가진 다른 CSV를 가리키게 하거나
`MODE`를 바꾼 다음, 다시 *Source*를 누르세요.

## AI 없이 2분 만에 해 보기

R과 RStudio가 필요합니다. 테스트는 R 4.5.2에서 실행되었으며, 2–4단계의 penguins 데모 데이터는 R 4.5 이상에 포함되어 있습니다.
스크립트는 처음 실행할 때 없는 패키지를 CRAN에서 설치하므로 시간이 더 걸립니다. [`setup.R`](setup.R)은
모든 패키지를 한 번에 설치하고 Arial과 PDF 장치를 확인합니다.

1. **다이어그램:** [`examples/logic_recursion_tree.R`](examples/logic_recursion_tree.R)을 열고 *Source*를 누릅니다.
2. **데이터 그림, R 모드:**
   [`examples/data_scatter_regression_r_or_sql.R`](examples/data_scatter_regression_r_or_sql.R)을 열고 *Source*를 누릅니다.
   `DATA_FILE <- NULL`은 내장 데모 데이터를 사용합니다.
3. **같은 그림, SQL 모드:** 맨 위 근처에서 `MODE <- "r"`을 `MODE <- "sql"`로 바꾸고 다시 *Source*를 누릅니다.
   이제 DuckDB가 데이터를 준비하며, 그림과 소스 데이터는 동일합니다.
4. **거부하는 모습 보기:** [`examples/showcase_demo.R`](examples/showcase_demo.R)은 올바른 그림을 저장한 다음, 그 그림을
   빨강–초록 색, 4 pt 텍스트, 격자선으로 수정합니다. 키트는 수정된 그림을 차단하고 어긴 규칙을 하나하나 알려 줍니다.

## 문서 모드

11–12 pt로 조판하는 과제, 보고서, 학위 논문의 장에는 요청에 "문서 크기"를 추가하세요. 그러면 스크립트가
`TARGET <- "document"`로 설정하고 같은 디자인을 더 크게 출력합니다. 다른 모든 검사는 그대로 실행됩니다.

| | Nature (기본값) | 문서 |
|---|---|---|
| 길이 | 설계한 그대로: 너비 89 또는 183 mm | × 1.5: 89 mm 디자인은 너비 133.5 mm로 출력 |
| 텍스트 | 5–7 pt; 패널 문자 8 pt 굵게 | + 3 pt: 8–10 pt; 패널 문자 11 pt 굵게 |
| 최대 그림 크기 | 183 × 170 mm | 출력 크기 165 × 230 mm (A4는 `DOC_WIDTH_MM <- 160`; `DOC_HEIGHT_MM`은 캡션 공간을 남김) |
| 파일 | PDF, SVG, PNG, TIFF | 출력 크기의 PDF, SVG, PNG: 100 %로 삽입 |

페이지에 비해 너무 큰 디자인은 패널을 쌓아 배치하라는 등의 조언과 함께 멈춥니다.

## 모든 그림 유형

이름을 누르면 해당 스크립트가 열립니다(RStudio에 붙여 넣고 *Source*를 누르세요). 데이터 템플릿(`data_`, `bio_`, `byod_`)은 R 모드와 SQL 모드 모두 지원하고, 수학과 도식 템플릿은 SQL로 처리할 데이터 단계가 없어 R만 지원합니다. [그림 메뉴](docs/figure-menu.md)에는 각 그림의 이미지와 복사할 요청이 있습니다.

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
| **데이터 직접 제공** | [젤 또는 웨스턴 블롯과 농도 측정](examples/byod_gel_blot_r_or_sql.R) · [현미경 판(채널과 병합)](examples/byod_microscopy_plate_r_or_sql.R) · [유전자 집합 농축 점 그림](examples/byod_enrichment_r_or_sql.R) · [기준선을 붙인 분말 XRD](examples/byod_xrd_r_or_sql.R) |

## 자신의 데이터 가져오기

블롯, 현미경 사진, 농축 분석 결과, 회절 패턴은 지어낼 수 없으므로, 이 네 가지 그림 유형은 데모 데이터가 없는
템플릿입니다. 맨 위에서 파일을 지정하기 전까지 템플릿은 그리기 전에 멈추고, 필요한 파일을 나열하며, 아무것도
쓰지 않습니다.

| 템플릿 | 준비할 파일 |
|---|---|
| [젤 또는 웨스턴 블롯과 덴시토메트리](examples/byod_gel_blot_r_or_sql.R) | 자르지 않은 이미지(PNG 또는 TIFF), 레인 표, 픽셀 단위 밴드 상자, 사용한 래더 |
| [현미경 이미지 플레이트(채널과 병합)](examples/byod_microscopy_plate_r_or_sql.R) | 채널마다 이미지 파일 하나씩을 나열한 CSV, µm 단위 픽셀 크기 |
| [유전자 세트 농축 분석 도트 플롯](examples/byod_enrichment_r_or_sql.R) | 농축 분석 도구가 작성한 결과 표(스크립트 자체는 검정을 실행하지 않음) |
| [참조 스틱이 있는 분말 XRD](examples/byod_xrd_r_or_sql.R) | 측정 패턴(`.xy` 또는 `.csv`)과 피크 목록 또는 입방 격자 상수 |

이미지 템플릿은 원본 이미지를 자르고, 배치하고, 라벨을 붙이며, 이미지 전체에 하나의 선형 표시 범위를 적용합니다.
그 밖의 픽셀 편집은 하지 않습니다.

## 수학과 모형: 방정식, 그래프 이론, 위상수학, 시뮬레이션

아홉 템플릿은 데이터가 아니라 방정식이나 간선 목록으로 그림을 그립니다. 스크립트 맨 위에서 설정하면 되며, 데이터 파일과
SQL 모드는 없습니다.

| 템플릿 | 그리는 것 |
|---|---|
| [상평면도(위상 초상)](examples/math_phase_portrait.R) | dx/dt = f(x, y), dy/dt = g(x, y)에 대해: 방향 화살표, 영경사선(nullcline), 평형점과 그 유형(야코비 행렬의 고윳값으로 판정한 마디점·나선점·안장점·중심), 궤적, 안장점의 분리선. 선택: 랴푸노프 함수 V의 등위선과 dV/dt의 부호, 한 궤적 강조, 기준 직선, 시간 정방향으로만 그린 궤적 |
| [기울기장](examples/math_slope_field.R) | dy/dt = F(t, y)에 대해: 기울기장과 주어진 초깃값에서 출발한 해 곡선. 자율 방정식이면 평형해와 위상선도 그리고, 각 평형점이 안정·불안정·반안정 중 무엇인지 표시 |
| [분기 도표](examples/math_bifurcation.R) | dx/dt = F(x, μ)에 대해: 매개변수에 따른 평형점(안정은 실선, 불안정은 점선), 찾아서 이름을 붙인 분기점(안장-마디, 임계 교차, 쇠스랑), 안정 상태가 둘인 매개변수 구간(쌍안정성, 이력 현상) |
| [호프 분기](examples/math_hopf.R) | dx/dt = f(x, y, μ), dy/dt = g(x, y, μ)에 대해: μ가 변할 때 계가 진동을 시작하는 지점. μ에 따른 평형점(안정은 실선, 불안정은 점선), 안정 극한 순환의 범위, 진동수와 유형(초임계 또는 아임계)을 표시한 호프 점, 극한 순환이 있는 상평면, 시간 변화 |
| [감염병 모형](examples/math_epidemic.R) | SIR 또는 SEIR: 비율을 표시한 구획 도식과 각 구획의 인구 비율의 시간 변화; R0, 배가 시간, 정점, 최종 규모, 집단 면역 문턱값. 결정론적 모형이며 예측이 아님 |
| [그래프의 성질](examples/math_graph_properties.R) | u-v 간선으로 준 그래프에 대해: 최대 매칭(한쪽을 다 덮지 못하면 홀 조건을 깨는 집합), 순서대로 번호를 붙인 오일러 회로나 오일러 경로(없으면 차수가 홀수인 꼭짓점), 해밀턴 회로나 경로(없으면 이를 보이는 전수 탐색), 이분 그래프의 두 쪽(아니면 가장 짧은 홀수 회로), 단절점과 다리 |
| [그래프 동형](examples/math_isomorphism.R) | u-v 간선으로 준 두 그래프에 대해: 같은 그래프인지. VF2 탐색으로 찾은 동형 사상을 한 그래프를 다른 그래프의 배치로 다시 그려 보여 주고, 동형이 아니면 둘이 다름을 증명하는 불변량을 보여 줌 |
| [단체 복합체](examples/math_simplicial.R) | 꼭짓점 이름으로 준 삼각형, 간선, 꼭짓점에 대해: 평면에 그린 복합체, 오일러 지표 V − E + F, Z/2 위의 경계 행렬로 구한 베티 수(연결 성분, 구멍, 빈 공간) |
| [검정력 곡선](examples/math_power.R) | 연구 설계용: t 검정(두 집단 또는 대응) 또는 두 비율 비교에서 표본 크기에 따른 검정력을 가정한 효과 크기마다 곡선 하나로 보여 주고, 검정력 80%에 필요한 표본 크기를 함께 표시(정확한 비중심 t 분포) |
| [유전자 발현 잡음(Gillespie)](examples/math_gillespie.R) | 속도를 준 유전자 → mRNA → 단백질(또는 단백질의 직접 합성과 소실)에 대해: 정확한 확률 시뮬레이션으로 얻은 세포별 복제 수의 시간 변화, 결정론적 평균, 세포 간 분포와 이론의 비교(파노 인자, 음이항 또는 푸아송 분포) |

모든 결과는 계산으로 얻으며(뉴턴 방법, 4차 룽게-쿠타 방법, 격자 위의 영 등고선, 증가 경로, 히어홀처와 타잔 알고리즘,
백트래킹 탐색), 범례에 방법과 결과가 성립하는 이유를 적습니다. 격자에서 dV/dt를 확인하는 것은 랴푸노프 논증을 뒷받침할
뿐 증명을 대신하지는 않습니다.

## 네트워크, 위상, 공간

집단 간 차이가 아니라 구조에 관한 질문을 위한 네 가지 데이터 템플릿(R 모드 또는 SQL 모드):

| 템플릿 | 보여 주는 것 |
|---|---|
| [네트워크](examples/data_network_r_or_sql.R) | 간선 목록으로부터 모듈, 차수 분포, 허브(예: 효모 단백질 상호작용 네트워크) |
| [지속 호몰로지](examples/data_tda_persistence_r_or_sql.R) | 표본마다 측정한 많은 값(세포, 구조, 환자)이 고리, 군집, 빈 공간을 이루는지: 점들, 지속성 바코드, 지속성 도표(Ripser로 계산) |
| [Mapper 그래프](examples/data_mapper_r_or_sql.R) | 점구름의 전체 모양: 궤적이 갈라지는지, 고리를 이루는지, 따로 떨어진 무리로 나뉘는지 |
| [공간 점 패턴](examples/data_spatial_r_or_sql.R) | 시야 안 세포의 위치: 보로노이 영역, 완전 공간 무작위와 비교한 리플리 L 함수, 두 종류가 서로 독립적으로 배치되었는지(예: 토끼 망막의 on·off 무축삭세포) |

범례에는 무엇을 어떻게 계산했는지 적습니다. 지속성과 Mapper는 모양을 기술할 뿐 유의성 검정은 하지 않으며, 공간 템플릿은
몬테카를로 검정을 제시합니다.

## 각 스크립트가 스스로를 검사하는 방법

모든 스크립트는 같은 키트 [`src/kit.R`](src/kit.R)를 담고 있으며, 세 단계로 검사합니다:

| 단계 | 검사 항목 | 실패하면 |
|---|---|---|
| 그리기 전 | 장치가 실제로 사용할 글꼴: Arial 또는 Helvetica | 멈추고 Arial 설치 방법을 알려 줌 |
| 플롯, `nature_check()` | 너비와 높이; 위·아래 첨자를 포함한 텍스트 5–7 pt; 패널 문자 8 pt 굵은 소문자; 격자선 없음; 연속형 축의 축선과 눈금; 색이 있는 텍스트 없음; 색각 이상 독자가 구별할 수 없는 빨강–초록 쌍(시뮬레이션); 무지개 색 척도; 플롯에서 빠진 행; 그림 밖의 라벨 | FAIL: 아무것도 저장되지 않음 |
| | 선 굵기 0.25–1 pt; 단위가 포함된 문장형 대소문자(sentence case) 축 제목; Okabe–Ito 팔레트; 점 크기 | WARN: 보고되지만 차단하지는 않음 |
| 렌더링된 PDF, `save_nature()` | Arial 또는 Helvetica 글꼴, TrueType으로 내장; 모든 단어 5–7 pt(패널 문자 8 pt); 겹치는 단어 없음; 가장자리에서 잘린 것 없음; 선, 곡선, 점, 테두리가 가로지르는 단어 없음; 하이픈이 아닌 진짜 마이너스 기호 | 아무것도 저장되지 않음 |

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

## Excel 데이터 사용하기

데이터 스크립트는 CSV뿐 아니라 Excel 통합 문서(.xlsx, .xlsm, .xls)도 바로 읽습니다.

1. **시트 정리:** 맨 위에 머리글 한 줄(짧은 열 이름, 병합된 셀 없음), 그 아래로 한 행에 관측 하나(쥐 한 마리, 환자 한 명, 시료 하나), 한 열에 변수 하나. 합계 행과 메모 행은 넣지 않고, 숫자 열에는 숫자만(`0.05`로 쓰고 `<0.05`나 `5%`는 안 됨).
2. **스크립트가 통합 문서를 읽게 하기:** `DATA_FILE <- "~/Desktop/results.xlsx"`. 첫 번째 시트를 씁니다. 다른 시트는 `SHEET <- "Tumours"`(또는 번호), 머리글 위에 제목 행이 있으면 `SKIP <- 1`을 더하세요. 스크립트는 그 시트를 임시 CSV로 쓰고, 빈 행과 열을 지우고, 날짜를 `2026-12-07` 형식으로 쓰며, 시트나 머리글이 이상하면 조언과 함께 멈춥니다. 그러면 R 모드와 SQL 모드가 같은 표를 읽습니다.
3. **맨 위에서 열 이름을 설정하고 *Source*를 누르세요.**

CSV 사본을 남기거나 통합 문서를 먼저 확인하려면 [`tools/excel_to_csv.R`](tools/excel_to_csv.R)을 열어 `EXCEL_FILE`을 설정하고 *Source*를 누르세요. 통합 문서 옆에 시트마다 CSV를 쓰고, 중복된 열 이름과 숫자 열 속 문자를 알려 줍니다. 스킬을 쓸 때는 통합 문서를 그대로 Claude에게 줘도 됩니다.
**다른 표.** 유럽판 Excel이 저장한 CSV(세미콜론 구분, 소수점 쉼표, Windows 인코딩)와 Excel의 "CSV UTF-8"은 설정 없이 바르게 읽힙니다. 집단이나 시점마다 열이 하나인 표(`Control`, `Treated` …)는 `WIDE_COLS <- c("Control", "Treated")`로 쌓으면 `group`과 `value` 두 열이 되므로 설정에서 그 이름을 쓰세요. `COLOURS <- c("#1B9E77", "#D95F02", "#7570B3")`는 계열 순서대로 색을 바꿉니다(이름으로도 가능: `COLOURS <- c(blue = "#1B9E77")`). 빨강–초록 조합이나 무지개 색 척도는 여전히 거부됩니다. `GROUP_COLOURS <- c(Control = "grey50", Treated = "#D55E00")`는 이름을 붙인 집단에 따로 색을 주어 범례, 곡선이나 점, 그 집단의 도식 상자가 함께 바뀝니다. 집단에 없는 이름이면 스크립트가 멈추고 있는 집단을 알려 줍니다.

## 기존 그림 고치기

- **ggplot2 코드:** [`tools/adapt_existing_ggplot.R`](tools/adapt_existing_ggplot.R)의 표시된 블록에 붙여 넣고 크기를 정한 뒤 *Source*를 누르세요. 제목을 그림 설명으로 옮기고, Nature 테마를 적용하고, 선을 가늘게 하고, 점과 글자 레이블을 줄이고, 범주 색 최대 일곱 개를 색각 이상자도 구별할 수 있는 색으로 바꾸고, 모든 검사를 실행합니다.
- **Python(matplotlib 또는 seaborn):** 코드를 Claude에게 주세요. 스킬이 ggplot2로 옮기고(데이터 읽기와 통계는 그대로) 같은 방식으로 고친 뒤 옮기지 못한 부분을 알려 줍니다.
- **이미지만 있는 경우(PNG, JPG, 스크린샷):** 믿을 만하게 고칠 수 없고 학술지도 허용하지 않습니다. 데이터로 해당 템플릿을 써서 다시 그리세요.

## 여러 그림을 하나로 합치기

1. 먼저 같은 폴더에서 각 그림 스크립트를 실행하세요. 모든 스크립트는 그림을 `nature_figures/<이름>.rds`로도 저장합니다.
2. [`tools/combine_panels.R`](tools/combine_panels.R)을 열어 `PANELS`에 그 파일들을 나열하고 `LAYOUT`으로 배치한 뒤(그림마다 글자 하나, 한 줄에 한 행, 예: `"AB\nCC"`; `#`는 빈칸) *Source*를 누르세요.

패널은 a, b, c …로 다시 매겨지고(원래 a–c 패널이 있던 그림은 패널마다 한 글자), 합친 그림도 다른 그림처럼 검사를 거치며, 각 그림의 설명으로 설명 초안이 만들어집니다. 자리가 너무 좁은 패널은 억지로 넣지 않고 거부됩니다. 그림 안에 글자를 직접 그리는 도식(감염병 모형, Gillespie, 그래프 동형)은 원래 글자가 남으니 맨 앞에 두거나 글자를 고치세요.

## 도구

| 파일 | 하는 일 |
|---|---|
| [`tools/excel_to_csv.R`](tools/excel_to_csv.R) | Excel 통합 문서의 시트마다 CSV로 바꾸고 표 구조를 확인(그림 스크립트도 .xlsx를 바로 읽음) |
| [`tools/adapt_existing_ggplot.R`](tools/adapt_existing_ggplot.R) | 직접 만든 ggplot2 그림을 Nature 기준에 맞게 고침 |
| [`tools/combine_panels.R`](tools/combine_panels.R) | 여러 스크립트로 만든 그림을 하나의 다중 패널 그림으로 합침 |
| [`tools/run_tests.R`](tools/run_tests.R), [`tools/audit_pdf.R`](tools/audit_pdf.R), [`tools/make_gallery.sh`](tools/make_gallery.sh) | 관리용: 테스트, PDF 감사, 갤러리 |

## Windows 경로

R 경로에 백슬래시를 그대로 쓰면 어떤 검사도 실행되기 전에 스크립트가 멈춥니다. `"C:/data/my_file.csv"`처럼
슬래시를 쓰거나, `r"(C:\data\my_file.csv)"`처럼 경로를 `r"( )"` 안에 붙여넣으세요. 모든 데이터 스크립트는
헤더에 이 내용을 다시 적어 둡니다.

## 테스트

저장소 루트에서 `Rscript tools/run_tests.R`을 실행하면 각 사례를 빈 폴더에서 `Rscript --vanilla`로 실행합니다:

- 모든 예제를, 두 모드가 있는 경우 두 모드 모두에서 실행하며, R과 SQL의 소스 데이터가 동일하고 SVG가 있어야 합니다;
- 일부러 망가뜨린 그림은 모두 차단되어야 하고, 까다롭지만 올바른 그림은 모두 통과해야 합니다;
- 템플릿은 입력 없이 깔끔하게 멈추고, "not data"라고 표시된 합성 입력에서는 통과해야 합니다;
- 문서 모드 그림은 문서 범위에 맞는지 검사합니다.

최신 실행 결과: [results/results.md](results/results.md), 386개 검사 중 386개 통과.

## 데이터 안내

스크립트는 여러분의 컴퓨터에서 실행됩니다. 지정한 데이터 파일(또는 내장 데모 데이터셋)만 읽고 그 밖의 파일은 읽지 않으며,
출력은 R 작업 디렉터리의 `nature_figures/`에 쓰고, 데이터를 어디로도 보내지 않습니다. 처음 실행할 때
없는 R 패키지를 CRAN(`cloud.r-project.org`)에서 내려받는데, CRAN은 그 다운로드 요청을 볼 뿐 여러분의
데이터는 보지 않습니다. SQL 모드는 R 프로세스 안에서 DuckDB를 실행합니다. Claude에서 스킬을 사용하면 제공하는 모든 것(데이터, 열
이름, 메시지)이 여러분의 Claude 계정 약관에 따라 Anthropic으로 전송됩니다. Anthropic이 공개한 정책 외의 데이터 보존 세부 사항은
이 프로젝트가 알지 못합니다.

## 상태와 한계

- **macOS:** 테스트 스위트 통과, 386개 검사 중 386개 통과(R 4.5.2, Apple silicon). 저자도 2026-12-07(미국 중부 시간)에 RStudio에서 직접 테스트함: 새 예제의 R 모드와 SQL 모드, 문서 모드, 거부되어야 하는 그림, Claude에서의 스킬 사용.
- **Windows:** 사용자 한 명이 단계를 따라 그림을 저장했습니다. 테스트 스위트는 Windows에서 실행되지 않았습니다.
- **Linux:** 테스트되지 않았습니다. 많은 Linux 시스템에는 Arial이 없으며, 이 경우 키트는 그리기 전에 멈추고 설치 방법을 알려 줍니다.
- **지원하지 않는 것:** 대화형 또는 웹 차트, 다른 플로팅 언어, AI 생성 이미지. 아미노산 서열에는
  고정폭 글꼴이 필요한데, PDF 검사가 이를 거부합니다.
- **기타 그림 유형:** [docs/figure-catalogue.md](docs/figure-catalogue.md)에 119가지가 나열되어 있으며, 그중 상당수는 아직 메뉴에 없습니다.
  그래도 요청해 보세요. 스킬이 그릴 수 있는 가장 가까운 유형을 알려 줍니다.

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

## 크레딧

- 그림 규칙: *Nature*의 그림 가이드. 색: Okabe와 Ito 팔레트, 색각 시뮬레이션은 Machado, Oliveira, Fernandes (2009)를
  따름. 데모 데이터셋: 각 예제가 헤더에 명시한 R 패키지.
- 설계·사양 작성·테스트: Yuhan Su. 코드는 Claude Code로 작성.

## 라이선스

MIT: [LICENSE](LICENSE) 참조.
