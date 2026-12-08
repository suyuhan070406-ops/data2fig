# data2fig

[English](README.md) · [中文](README.zh-CN.md) · [Español](README.es.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Français](README.fr.md)

*Traducción de la versión en inglés ([README.md](README.md)), que es la versión de referencia.*

data2fig es una skill de Claude que convierte tus datos, o la descripción de un diagrama, en **un único script de R**.
Pega el script en RStudio y presiona *Source*: dibuja una figura que cumple la norma de figuras de *Nature* (89 o
183 mm de ancho, Arial de 5–7 pt, letras de panel en negrita de 8 pt, colores que los lectores con daltonismo pueden
distinguir, PDF y SVG editables), comprueba la figura según esas reglas y **no guarda nada si alguna regla falla**. El
paso de datos se escribe en R o, en el modo SQL, en DuckDB SQL; ambos dan la misma figura. Un modo documento imprime
la misma figura más grande para tareas, informes y tesis.

> **Edita solo la parte de arriba del script.** Cada script empieza con un bloque corto de ajustes: `MODE` ("r" o "sql"), `DATA_FILE` (tu archivo CSV o Excel), los nombres de columna y los títulos de los ejes. Líneas opcionales que puedes añadir ahí: `SHEET` y `SKIP` (Excel), `WIDE_COLS` (una tabla con una columna por grupo o por tiempo), `COLOURS` (tus propios colores) o `GROUP_COLOURS` (un color para un grupo con nombre; las comprobaciones siguen activas) y `TARGET <- "document"` (texto más grande para informes y tesis). Deja todo lo que hay debajo de los ajustes como está. Cuando Claude escribe un script, termina su respuesta con las líneas exactas que hay que cambiar.

| Figura de datos | Figura de biología | Diagrama de algoritmo |
|---|---|---|
| ![Dispersión con rectas ajustadas](gallery/scatter_regression.png) | ![Curvas de supervivencia](gallery/survival.png) | ![Coloración de grafos](gallery/graph_colouring.png) |

**[Menú de figuras: 77 tipos de figura en 74 scripts de ejemplo, cada uno con una imagen y una petición para copiar →](docs/figure-menu.md)**

## Qué obtienes

- **Un script autocontenido:** instalación de paquetes, reglas, comprobaciones, paso de datos y dibujo en un solo
  archivo `.R`.
- **Una tabla de comprobaciones** en la consola: cada regla con PASS, WARN o FAIL y el valor medido. Cualquier FAIL
  detiene el script antes de guardar.
- **Cuatro archivos de figura** en `nature_figures/`: PDF (vectorial, Arial incrustada, texto editable; el archivo
  que hay que enviar), SVG, PNG (vista previa a 600 dpi) y TIFF (300 dpi, para Extended Data).
- **Datos fuente:** los números representados, en CSV.
- **Un borrador de leyenda** construido a partir de los valores calculados: n, la prueba estadística y el valor de P
  exacto, intervalos de confianza del 95 % cuando se informa una estimación, y las filas excluidas por valores
  faltantes.
- **R = SQL:** cambiar `MODE` da datos fuente idénticos byte a byte; las pruebas lo comprueban para cada ejemplo de
  datos.

## Cómo usarla

1. **Añade la skill.** La skill es la carpeta [`skill/data2fig`](skill/data2fig). En Claude Code, cópiala en
   `~/.claude/skills/`. En la app de Claude, súbela como skill personalizada (un `.zip` de la carpeta).
2. **Pídelo en cuatro líneas.** Si falta algo, o simplemente dices "hazme una figura de Nature", la skill muestra el
   menú de figuras y pide el resto:
   ```
   Haz una figura de Nature con data2fig.
   Datos: tumours.csv (columnas: mouse, group, day, volume_mm3)
   Mensaje: los ratones tratados desarrollan tumores más pequeños que los controles.
   Modo: SQL. Ancho: una columna (89 mm).
   ```
   Cuando puede leer tu archivo, la skill lo comprueba primero (columnas, n por grupo, valores faltantes). Dice qué
   tipo de figura eligió y por qué, y nunca inventa datos.
3. **Abre el script en RStudio y presiona *Source*.** La skill lo entrega como un único archivo `.R` cuando puede; si
   no, como un único bloque de código para pegar. Los archivos aparecen en `nature_figures/` en el directorio de
   trabajo de R; si una regla falla, el script la nombra y no guarda nada.

**Reutilízalo sin IA.** El script es tuyo. Apunta `DATA_FILE` a otro CSV con las mismas columnas, o cambia `MODE`, y
vuelve a presionar *Source*.

## Pruébalo en dos minutos, sin IA

Necesitas R y RStudio. Las pruebas se ejecutaron en R 4.5.2; los datos de demostración de pingüinos de los pasos 2–4
vienen con R 4.5 o posterior. Los scripts instalan desde CRAN los paquetes que faltan en su primera ejecución, lo que
tarda más; [`setup.R`](setup.R) lo instala todo de una vez y comprueba Arial y el dispositivo PDF.

1. **Un diagrama:** abre [`examples/logic_recursion_tree.R`](examples/logic_recursion_tree.R) y presiona *Source*.
2. **Una figura de datos, modo R:** abre
   [`examples/data_scatter_regression_r_or_sql.R`](examples/data_scatter_regression_r_or_sql.R) y presiona *Source*.
   `DATA_FILE <- NULL` usa los datos de demostración incluidos.
3. **La misma figura, modo SQL:** cerca del principio, cambia `MODE <- "r"` por `MODE <- "sql"` y vuelve a presionar
   *Source*. Ahora DuckDB prepara los datos; la figura y los datos fuente son idénticos.
4. **Míralo negarse:** [`examples/showcase_demo.R`](examples/showcase_demo.R) guarda una figura correcta y luego la
   modifica con colores rojo–verde, texto de 4 pt y líneas de cuadrícula. El kit bloquea la figura modificada y
   nombra cada regla incumplida.

## Modo documento

Para tareas, informes y capítulos de tesis con texto de 11–12 pt, añade "tamaño de documento" a la petición. El
script entonces fija `TARGET <- "document"` e imprime el mismo diseño más grande; todas las demás comprobaciones se
ejecutan sin cambios.

| | Nature (predeterminado) | Documento |
|---|---|---|
| Longitudes | según el diseño: 89 o 183 mm de ancho | × 1.5: un diseño de 89 mm se imprime con 133.5 mm de ancho |
| Texto | 5–7 pt; letras de panel de 8 pt en negrita | + 3 pt: 8–10 pt; letras de panel de 11 pt en negrita |
| Figura más grande | 183 × 170 mm | 165 × 230 mm impresa (`DOC_WIDTH_MM <- 160` para A4; `DOC_HEIGHT_MM` deja espacio para un pie de figura) |
| Archivos | PDF, SVG, PNG, TIFF | PDF, SVG, PNG al tamaño impreso: insértalos al 100 % |

Un diseño demasiado grande para la página se detiene con un consejo, como apilar los paneles.

## Todos los tipos de figura

Cada nombre abre su script (pégalo en RStudio y pulsa *Source*). Las plantillas de datos (`data_`, `bio_`, `byod_`) funcionan en modo R o en modo SQL; las de matemáticas y diagramas son solo R, porque no tienen un paso de datos que hacer en SQL. El [menú de figuras](docs/figure-menu.md) añade una imagen y una petición para copiar de cada una.

| Tema | Tipos de figura |
|---|---|
| **Comparar grupos** | [Diagrama de caja con todos los puntos](examples/data_box_points_r_or_sql.R) · [Barras agrupadas con puntos](examples/data_grouped_bars_r_or_sql.R) · [Antes y después emparejados](examples/data_paired_slopes_r_or_sql.R) · [SuperPlot (réplicas)](examples/data_superplot_r_or_sql.R) · [Diagrama de bosque](examples/data_forest_plot_r_or_sql.R) · [Coeficientes de regresión](examples/data_coefficient_plot_r_or_sql.R) · [Estudio de eventos](examples/data_event_study_r_or_sql.R) · [Comparación de métodos](examples/data_benchmark_dots_r_or_sql.R) · [Expresión relativa por qPCR (ΔΔCt)](examples/data_qpcr_ddct_r_or_sql.R) · [Gráfico de volcán](examples/data_volcano_r_or_sql.R) · [Manhattan y QQ (GWAS)](examples/data_manhattan_qq_r_or_sql.R) · [Gráfico UpSet (solapamiento de conjuntos)](examples/data_upset_r_or_sql.R) |
| **Relaciones y ajustes** | [Dispersión con rectas ajustadas](examples/data_scatter_regression_r_or_sql.R) · [Ley de potencia log–log](examples/data_loglog_powerlaw_r_or_sql.R) · [Dispersión agrupada (n muy grande)](examples/data_binned_scatter_r_or_sql.R) · [Medias con barras de error en ambos ejes](examples/data_xy_errorbars_r_or_sql.R) · [Puntuaciones de PCA](examples/data_pca_scores_r_or_sql.R) · [Ajuste de modelo con residuos](examples/data_fit_residuals_r_or_sql.R) · [Ley física linealizada](examples/data_clausius_clapeyron_r_or_sql.R) · [Matriz de correlaciones](examples/data_corr_matrix_r_or_sql.R) |
| **Biología y medicina** | [Curvas de supervivencia de Kaplan–Meier con pacientes en riesgo](examples/bio_survival_r_or_sql.R) · [Farmacocinética: curva concentración–tiempo y AUC](examples/data_pk_r_or_sql.R) · [Dosis–respuesta por grupo](examples/data_dose_response_r_or_sql.R) · [Curva dosis–respuesta con CE50](examples/data_dose_response_4pl_r_or_sql.R) · [Cinética de Michaelis–Menten](examples/data_michaelis_menten_r_or_sql.R) · [Calibración de un modelo de predicción clínica](examples/data_calibration_r_or_sql.R) · [Curva de potencia (tamaño muestral)](examples/math_power.R) · [Embebido de células individuales (t-SNE/UMAP)](examples/data_tsne_embedding_r_or_sql.R) · [Gráfico de puntos de genes marcadores](examples/data_marker_dotplot_r_or_sql.R) · [Árbol filogenético](examples/data_phylo_tree_r_or_sql.R) · [Espectro de potencia y espectrograma (EEG)](examples/data_spectrum_r_or_sql.R) · [Ruido en la expresión génica (Gillespie)](examples/math_gillespie.R) · [Modelo epidémico (SIR/SEIR)](examples/math_epidemic.R) · [Gráfico de concordancia de Bland–Altman](examples/data_bland_altman_r_or_sql.R) · [Gráficos de cascada y de nadador (respuesta tumoral)](examples/data_waterfall_swimmer_r_or_sql.R) |
| **Tiempo, distribuciones y espectros** | [Curso temporal (media ± banda)](examples/data_time_course_r_or_sql.R) · [Serie temporal con banda de incertidumbre](examples/data_timeseries_band_r_or_sql.R) · [Varias curvas con bandas en un panel](examples/data_band_overlay_r_or_sql.R) · [Histograma con densidad](examples/data_histogram_density_r_or_sql.R) · [Gráfico de nube de lluvia o de violín](examples/data_raincloud_r_or_sql.R) · [Espectros apilados (desplazados)](examples/data_stacked_spectra_r_or_sql.R) |
| **Mapas, cuadrículas y espacio** | [Mapa de color con curvas de nivel](examples/data_field_map_r_or_sql.R) · [Mapa de calor agrupado](examples/data_clustered_heatmap_r_or_sql.R) · [Mapa global de anomalías](examples/data_anomaly_map_r_or_sql.R) · [Patrón espacial de puntos (Voronoi, L de Ripley)](examples/data_spatial_r_or_sql.R) |
| **Evaluar un modelo** | [Evaluación de clasificadores (ROC, matriz de confusión)](examples/data_ml_evaluation_r_or_sql.R) · [Curvas de aprendizaje](examples/data_learning_curves_r_or_sql.R) · [Regresión bayesiana por MCMC](examples/data_mcmc_r_or_sql.R) |
| **Redes y forma de los datos** | [Red: módulos, grados, nodos centrales](examples/data_network_r_or_sql.R) · [Homología persistente](examples/data_tda_persistence_r_or_sql.R) · [Grafo Mapper](examples/data_mapper_r_or_sql.R) |
| **Matemáticas (sin datos)** | [Retrato de fase](examples/math_phase_portrait.R) · [Campo de pendientes](examples/math_slope_field.R) · [Diagrama de bifurcación](examples/math_bifurcation.R) · [Bifurcación de Hopf](examples/math_hopf.R) · [Propiedades de grafos (emparejamiento, Euler, Hamilton)](examples/math_graph_properties.R) · [Isomorfismo de grafos](examples/math_isomorphism.R) · [Complejo simplicial](examples/math_simplicial.R) |
| **Algoritmos, lógica y conteo** | [Árbol de recursión](examples/logic_recursion_tree.R) · [Máquina de estados](examples/logic_state_machine.R) · [Tabla de programación dinámica](examples/logic_dp_table.R) · [Algoritmos de grafos](examples/logic_graph_algorithms.R) · [Orden topológico](examples/logic_topological_order.R) · [Coloración de grafos](examples/logic_graph_colouring.R) · [Árbol binario de búsqueda](examples/logic_binary_search_tree.R) · [Diagrama de Hasse](examples/logic_hasse_diagram.R) · [Circuito lógico con tabla de verdad](examples/logic_logic_circuit.R) · [Red de ordenación](examples/logic_sorting_network.R) · [Flujo máximo y corte mínimo](examples/logic_max_flow.R) · [Estrellas y barras](examples/logic_stars_and_bars.R) · [Particiones de conjuntos (Stirling, Bell)](examples/logic_set_partitions.R) · [Conteo por la regla del producto](examples/logic_slot_counting.R) |
| **Diseño del estudio** | [Diagrama de flujo de la muestra (estilo CONSORT)](examples/data_exclusion_flowchart_r_or_sql.R) · [Cronograma del diseño del estudio](examples/logic_timeline.R) |
| **Trae tus datos** | [Gel o western blot con densitometría](examples/byod_gel_blot_r_or_sql.R) · [Lámina de microscopía (canales y fusión)](examples/byod_microscopy_plate_r_or_sql.R) · [Puntos de enriquecimiento de conjuntos de genes](examples/byod_enrichment_r_or_sql.R) · [DRX de polvo con líneas de referencia](examples/byod_xrd_r_or_sql.R) |

## Usa tus propios datos

Un blot, una micrografía, un resultado de enriquecimiento o un patrón de difracción no se pueden inventar, así que
estos cuatro tipos de figura son plantillas sin datos de demostración. Hasta que indiques tus archivos en la parte
superior del script, una plantilla se detiene antes de dibujar, enumera los archivos que necesita y no escribe nada.

| Plantilla | Tus archivos |
|---|---|
| [Gel o western blot con densitometría](examples/byod_gel_blot_r_or_sql.R) | la imagen sin recortar (PNG o TIFF), una tabla de carriles, recuadros de las bandas en píxeles, tu marcador de peso molecular |
| [Lámina de microscopía (canales y superposición)](examples/byod_microscopy_plate_r_or_sql.R) | un CSV que lista un archivo de imagen por canal, y el tamaño de píxel en µm |
| [Gráfico de puntos de enriquecimiento de conjuntos de genes](examples/byod_enrichment_r_or_sql.R) | la tabla de resultados que escribió tu herramienta de enriquecimiento (el script no ejecuta ninguna prueba por sí mismo) |
| [DRX de polvo con barras de referencia](examples/byod_xrd_r_or_sql.R) | tu patrón (`.xy` o `.csv`) y una lista de picos o una constante de red cúbica |

Las plantillas de imagen recortan, disponen y etiquetan tus imágenes en bruto y aplican un único rango de
visualización lineal a toda la imagen; no hacen ninguna otra edición de píxeles.

## Matemáticas y modelos: ecuaciones, grafos, topología y simulación

Nueve plantillas dibujan a partir de ecuaciones o de una lista de aristas en lugar de datos. Se configuran al principio
del script; no hay archivo de datos ni modo SQL.

| Plantilla | Qué dibuja |
|---|---|
| [Retrato de fase](examples/math_phase_portrait.R) | para dx/dt = f(x, y), dy/dt = g(x, y): flechas de dirección, nulclinas, los equilibrios con su tipo (nodo, espiral, punto de silla, centro) según los valores propios del jacobiano, trayectorias y las separatrices de los puntos de silla. Opcional: curvas de nivel de una función de Lyapunov V con el signo de dV/dt, una trayectoria resaltada, rectas de referencia, trayectorias solo hacia adelante en el tiempo |
| [Campo de pendientes](examples/math_slope_field.R) | para dy/dt = F(t, y): el campo de pendientes y las soluciones desde tus valores iniciales; para una ecuación autónoma, sus soluciones de equilibrio y su línea de fase, con cada equilibrio estable, inestable o semiestable |
| [Diagrama de bifurcación](examples/math_bifurcation.R) | para dx/dt = F(x, μ): los equilibrios frente al parámetro, estables con línea continua e inestables con línea discontinua, los puntos de bifurcación localizados y nombrados (silla-nodo, transcrítica, horquilla) y los intervalos del parámetro con dos estados estables (biestabilidad, histéresis) |
| [Bifurcación de Hopf](examples/math_hopf.R) | para dx/dt = f(x, y, μ), dy/dt = g(x, y, μ): cuándo empieza a oscilar el sistema al cambiar μ. El equilibrio frente a μ (estable con línea continua, inestable con línea discontinua), el rango del ciclo límite estable, los puntos de Hopf con su frecuencia y su tipo (supercrítico o subcrítico), el plano de fases con el ciclo y la evolución temporal |
| [Modelo epidémico](examples/math_epidemic.R) | SIR o SEIR: el diagrama de compartimentos con sus tasas y la proporción de la población en cada compartimento a lo largo del tiempo; R0, tiempo de duplicación, pico, tamaño final y umbral de inmunidad de grupo. Un modelo determinista, no una predicción |
| [Propiedades de grafos](examples/math_graph_properties.R) | para un grafo dado por aristas u-v: un emparejamiento máximo (y, si no cubre un lado, el conjunto que incumple la condición de Hall), un circuito o camino euleriano numerado en orden (o los vértices de grado impar que lo impiden), un ciclo o camino hamiltoniano (o una búsqueda exhaustiva que muestra que no existe), los dos lados de un grafo bipartito (o un ciclo impar más corto), vértices de corte y puentes |
| [Isomorfismo de grafos](examples/math_isomorphism.R) | para dos grafos dados por aristas u-v: si son el mismo grafo. Un isomorfismo hallado con la búsqueda VF2, mostrado al redibujar un grafo con la disposición del otro, o el invariante que demuestra que son distintos |
| [Complejo simplicial](examples/math_simplicial.R) | para triángulos, aristas y vértices dados por nombre: el complejo dibujado en el plano, su característica de Euler V − E + F y sus números de Betti (piezas, agujeros, cavidades) a partir de las matrices de borde sobre Z/2 |
| [Curva de potencia](examples/math_power.R) | para planificar un estudio: la potencia frente al tamaño muestral de una prueba t (dos grupos o datos pareados) o de dos proporciones, una curva por efecto supuesto, con el tamaño que cada una necesita para un 80% de potencia (distribución t no central exacta) |
| [Ruido en la expresión génica (Gillespie)](examples/math_gillespie.R) | para gen → ARNm → proteína (o proteína producida y perdida directamente) con tasas dadas: número de copias por célula a lo largo del tiempo por simulación estocástica exacta, el promedio determinista y la dispersión entre células frente a la teoría (factor de Fano; binomial negativa o Poisson) |

Todo se calcula (método de Newton, método de Runge–Kutta de cuarto orden, curvas de nivel cero en una malla, caminos
aumentantes, algoritmos de Hierholzer y de Tarjan, búsqueda con retroceso) y la leyenda indica cómo y por qué se
cumple el resultado. Comprobar dV/dt en una malla apoya un argumento de Lyapunov, pero no sustituye a la demostración.

## Redes, topología y espacio

Cuatro plantillas de datos (modo R o SQL) para preguntas sobre la estructura y no sobre diferencias entre grupos:

| Plantilla | Qué muestra |
|---|---|
| [Red](examples/data_network_r_or_sql.R) | a partir de una lista de aristas: los módulos, la distribución de grados y los nodos más conectados (ejemplo: la red de interacción de proteínas de levadura) |
| [Homología persistente](examples/data_tda_persistence_r_or_sql.R) | si muchas medidas por muestra (células, conformaciones, pacientes) forman ciclos, grupos o cavidades: los puntos, el código de barras de persistencia y el diagrama de persistencia, calculados con Ripser |
| [Grafo de Mapper](examples/data_mapper_r_or_sql.R) | la forma global de una nube de puntos: si una trayectoria se ramifica, vuelve sobre sí misma o se divide en grupos separados |
| [Patrón espacial de puntos](examples/data_spatial_r_or_sql.R) | posiciones de células en un campo: celdas de Voronoi, la función L de Ripley frente a la aleatoriedad espacial completa, y si dos tipos se sitúan de forma independiente (ejemplo: células amacrinas on y off de una retina de conejo) |

Las leyendas indican qué se calculó y cómo. La persistencia y Mapper describen la forma y no hacen pruebas de
significación; la plantilla espacial da pruebas de Monte Carlo.

## Cómo se comprueba cada script a sí mismo

Cada script lleva el mismo kit, [`src/kit.R`](src/kit.R), y se comprueba en tres etapas:

| Etapa | Qué se comprueba | Si falla |
|---|---|---|
| Antes de dibujar | la fuente que los dispositivos usarán realmente: Arial o Helvetica | se detiene y explica cómo instalar Arial |
| El gráfico, `nature_check()` | ancho y alto; texto de 5–7 pt, superíndices y subíndices incluidos; letras de panel de 8 pt en negrita y minúscula; sin líneas de cuadrícula; líneas de eje y marcas en los ejes continuos; sin texto en color; pares rojo–verde que un lector con daltonismo no puede distinguir (por simulación); escalas arcoíris; filas descartadas del gráfico; etiquetas fuera de la figura | FAIL: no se guarda nada |
| | grosores de línea de 0.25–1 pt; títulos de eje con mayúscula solo en la primera palabra y con unidades; paleta Okabe–Ito; tamaño de punto | WARN: se informa, no bloquea |
| El PDF renderizado, `save_nature()` | fuentes Arial o Helvetica, incrustadas como TrueType; cada palabra de 5–7 pt (letras de panel de 8 pt); sin palabras superpuestas; nada cortado en el borde; ninguna palabra atravesada por una línea, curva, punto o marco; verdaderos signos menos, no guiones | no se guarda nada |

Extracto de `showcase_demo.R` tras las modificaciones incorrectas (las otras 12 filas pasan):

```
Nature check: bad  (89 x 60 mm)
 check           status  detail
 Text floor      FAIL    smallest glyph 4.0 pt (min 5; plotmath scripts count at 70%)
 Axes and grid   FAIL    gridlines drawn: panel.grid.major.x, panel.grid.major.y
 Palette         WARN    outside Okabe-Ito and its tints: #E41A1C, #2CA02C
 Red-green pair  FAIL    red/orange and green not distinguishable for colour-blind readers: #E41A1C/#2CA02C (colour-blind distance 5)
BLOCKED: Figure fails the Nature spec: fix the FAIL rows above before saving.
```

Las comprobaciones evalúan reglas medibles. No pueden saber si el análisis estadístico es correcto, si la figura
responde a tu pregunta o si se ve bien, así que mira la vista previa PNG. Reglas y fuentes:
[docs/nature-rules.md](docs/nature-rules.md).

## Datos de Excel

Los scripts de datos leen libros de Excel (.xlsx, .xlsm, .xls) además de archivos CSV.

1. **Ordena la hoja:** una fila de encabezado arriba (nombres cortos, sin celdas combinadas) y debajo una fila por observación (un ratón, un paciente, una muestra) y una columna por variable; sin filas de totales ni notas; solo números en las columnas numéricas (`0.05`, no `<0.05` ni `5%`).
2. **Apunta el script al libro:** `DATA_FILE <- "~/Desktop/results.xlsx"`. Se usa la primera hoja; añade `SHEET <- "Tumours"` (o un número) para otra, y `SKIP <- 1` si hay una fila de título sobre el encabezado. El script escribe esa hoja en un CSV temporal, quita filas y columnas vacías, escribe las fechas como `2026-12-07` y se detiene con un consejo si la hoja o el encabezado parecen incorrectos. Los modos R y SQL leen entonces la misma tabla.
3. **Ajusta los nombres de columna arriba y pulsa *Source*.**

Para guardar una copia en CSV, o revisar antes un libro, abre [`tools/excel_to_csv.R`](tools/excel_to_csv.R), ajusta `EXCEL_FILE` y pulsa *Source*: escribe un CSV por hoja junto al libro y avisa de nombres de columna repetidos y de texto en columnas numéricas. Con la skill puedes darle a Claude el propio libro.
**Otras tablas.** Un CSV guardado por un Excel europeo (punto y coma, coma decimal, texto de Windows) o el "CSV UTF-8" de Excel se leen bien sin ningún ajuste. Una tabla con una columna por grupo o por tiempo (`Control`, `Treated`, …) se apila con `WIDE_COLS <- c("Control", "Treated")`: el script tiene entonces dos columnas, `group` y `value`, que hay que nombrar en los ajustes. `COLOURS <- c("#1B9E77", "#D95F02", "#7570B3")` sustituye los colores en orden de serie (o por nombre: `COLOURS <- c(blue = "#1B9E77")`); un par rojo–verde o una escala arcoíris se siguen rechazando. `GROUP_COLOURS <- c(Control = "grey50", Treated = "#D55E00")` da a grupos con nombre su propio color, en la leyenda, las curvas o puntos y las cajas del diagrama de ese grupo; un nombre que no es un grupo detiene el script y lista los grupos.

## Adaptar una figura existente

- **Código ggplot2:** pégalo en el bloque marcado de [`tools/adapt_existing_ggplot.R`](tools/adapt_existing_ggplot.R), ajusta el tamaño y pulsa *Source*. El script pasa el título a la leyenda, aplica el tema de Nature, adelgaza las líneas, reduce puntos y etiquetas, cambia hasta siete colores discretos por otros aptos para daltónicos y ejecuta todas las comprobaciones.
- **Python (matplotlib o seaborn):** da el código a Claude; la skill lo traduce a ggplot2 (manteniendo la lectura de datos y la estadística) y luego lo adapta igual, diciendo qué no se pudo trasladar.
- **Solo una imagen (PNG, JPG, captura):** no se puede editar de forma fiable y las revistas no lo permiten. Vuelve a dibujarla a partir de los datos con la plantilla correspondiente.

## Combinar figuras en una

1. Ejecuta antes cada script de figura en la misma carpeta: cada uno guarda además su figura como `nature_figures/<nombre>.rds`.
2. Abre [`tools/combine_panels.R`](tools/combine_panels.R), enumera esos archivos en `PANELS`, ordénalos con `LAYOUT` (una letra por figura, una línea por fila, p. ej. `"AB\nCC"`; `#` deja un hueco) y pulsa *Source*.

Los paneles se vuelven a rotular a, b, c… (una figura que ya tenía paneles a–c conserva una letra por panel), la figura combinada se comprueba como cualquier otra y se arma un borrador de leyenda con las leyendas de los paneles. Un panel con muy poco espacio se rechaza en lugar de apretarlo. Los diagramas que dibujan sus letras dentro del dibujo (modelo epidémico, Gillespie, isomorfismo de grafos) las conservan: ponlos primero o edita las letras.

## Herramientas

| Archivo | Qué hace |
|---|---|
| [`tools/excel_to_csv.R`](tools/excel_to_csv.R) | Convierte cada hoja de un libro de Excel en un CSV y revisa la estructura (los scripts de figura también leen .xlsx directamente) |
| [`tools/adapt_existing_ggplot.R`](tools/adapt_existing_ggplot.R) | Ajusta tu propia figura de ggplot2 al estándar de Nature |
| [`tools/combine_panels.R`](tools/combine_panels.R) | Combina figuras hechas por varios scripts en una figura de varios paneles |
| [`tools/run_tests.R`](tools/run_tests.R), [`tools/audit_pdf.R`](tools/audit_pdf.R), [`tools/make_gallery.sh`](tools/make_gallery.sh) | Para mantenimiento: las pruebas, la auditoría del PDF y la galería |

## Rutas de Windows

Una barra invertida simple en una ruta de R detiene el script antes de que pueda ejecutarse ninguna comprobación. Usa
barras normales, `"C:/data/my_file.csv"`, o pega la ruta dentro de `r"( )"`, como en `r"(C:\data\my_file.csv)"`. Cada
script de datos lo repite en su encabezado.

## Pruebas

Desde la raíz del repositorio, `Rscript tools/run_tests.R` ejecuta cada caso en una carpeta vacía con
`Rscript --vanilla`:

- cada ejemplo, en ambos modos cuando los tiene, con datos fuente idénticos en R y SQL y con SVG obligatorio;
- figuras con errores introducidos a propósito, que deben bloquearse todas, y figuras complicadas pero correctas, que
  deben pasar todas;
- las plantillas, que deben detenerse limpiamente sin entrada y pasar con entradas sintéticas etiquetadas como
  "not data";
- las figuras en modo documento, comprobadas con los límites del modo documento.

Última ejecución: [results/results.md](results/results.md), 386 de 386 comprobaciones pasan.

## Aviso sobre los datos

Los scripts se ejecutan en tu computadora. Leen los archivos de datos que nombres (o un conjunto de datos de
demostración incluido) y ningún otro, escriben su salida en `nature_figures/` en el directorio de trabajo de R y no
envían tus datos a ninguna parte. En la primera ejecución descargan los paquetes de R que faltan desde CRAN
(`cloud.r-project.org`), que ve esas solicitudes de descarga, no tus datos. El modo SQL ejecuta DuckDB dentro del
proceso de R. Cuando usas la skill en Claude, todo lo que le das (datos, nombres de columnas, mensajes) se envía a
Anthropic según las condiciones de tu cuenta de Claude; este proyecto no conoce los detalles de conservación más allá
de las políticas publicadas por Anthropic.

## Estado y limitaciones

- **macOS:** el conjunto de pruebas pasa, 386 de 386 comprobaciones (R 4.5.2, Apple silicon). El autor también lo probó a mano en RStudio el 2026-12-07 (hora del centro de EE. UU.): los ejemplos nuevos en modo R y SQL, el modo documento, una figura que debe ser rechazada y la skill en Claude.
- **Windows:** un usuario siguió los pasos y guardó una figura; el conjunto de pruebas no se ha ejecutado en Windows.
- **Linux:** sin probar. Muchos sistemas Linux no tienen Arial; en ese caso el kit se detiene antes de dibujar y
  explica cómo instalarla.
- **No cubierto:** gráficos interactivos o web, otros lenguajes para gráficos, imágenes generadas por IA. Las
  secuencias de aminoácidos necesitan una fuente monoespaciada, que la auditoría del PDF rechaza.
- **Otros tipos de figura:** [docs/figure-catalogue.md](docs/figure-catalogue.md) enumera 119, muchos de ellos aún no
  incluidos en el menú. Pídelo de todos modos: la skill nombra el tipo más cercano que puede dibujar.

## Mapa del repositorio

| Ruta | Qué es |
|---|---|
| [`skill/data2fig/`](skill/data2fig) | La skill de Claude: `SKILL.md`, el kit y las plantillas |
| [`docs/`](docs) | Menú de figuras, reglas y fuentes, catálogo de figuras |
| [`examples/`](examples) | Un script para pegar en RStudio por figura, generado por [`build.sh`](build.sh) |
| [`src/`](src) | El kit y el código fuente de las figuras (edítalos y luego ejecuta `./build.sh`) |
| [`gallery/`](gallery) | Figuras renderizadas: vista previa PNG y PDF |
| [`tests/`](tests), [`tools/`](tools), [`results/`](results) | Casos de prueba, el ejecutor y los últimos resultados |
| [`setup.R`](setup.R), [`CLAUDE.md`](CLAUDE.md) | Configuración de paquetes, una sola vez; notas para modificar el código con Claude Code |

## Créditos

- Reglas de figuras: la guía de figuras de *Nature*. Colores: la paleta de Okabe e Ito, con simulación de la visión
  del color según Machado, Oliveira y Fernandes (2009). Conjuntos de datos de demostración: los paquetes de R que cada
  ejemplo nombra en su encabezado.
- Diseñado, especificado y probado por Yuhan Su; código escrito con Claude Code.

## Licencia

MIT: consulta [LICENSE](LICENSE).
