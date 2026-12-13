# data2fig

[English](README.md) · [中文](README.zh-CN.md) · [Español](README.es.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Français](README.fr.md)

*Traducción de la versión en inglés ([README.md](README.md)), que es la versión de referencia.*

data2fig es una skill de Claude que convierte tus datos, o la descripción de un diagrama, en **un único script de R**. Pega el script en RStudio y presiona *Source*: dibuja una figura que cumple la norma de figuras de *Nature* (89 o 183 mm de ancho, Arial de 5–7 pt, letras de panel en negrita de 8 pt, colores que los lectores con daltonismo pueden distinguir, PDF y SVG editables), la comprueba según esas reglas y **no guarda nada si alguna regla falla**.
El paso de datos se escribe en R o, en el modo SQL, en DuckDB SQL; ambos dan la misma figura. Un modo documento imprime la misma figura más grande para tareas, informes y tesis.

| Figura de datos | Figura de biología | Diagrama de algoritmo |
|---|---|---|
| ![Dispersión con rectas ajustadas](gallery/scatter_regression.png) | ![Curvas de supervivencia](gallery/survival.png) | ![Coloración de grafos](gallery/graph_colouring.png) |

**[Menú de figuras: 77 tipos de figura en 74 scripts de ejemplo, cada uno con una imagen y una petición para copiar →](docs/figure-menu.md)**

## Inicio rápido

**Con Claude.** Añade la skill una sola vez: copia la carpeta [`skill/data2fig`](skill/data2fig) en `~/.claude/skills/` (Claude Code) o súbela como skill personalizada, un `.zip` de la carpeta (app de Claude). El zip ya preparado es `data2fig-skill.zip`, en la [última versión](https://github.com/suyuhan070406-ops/data2fig/releases/latest). Cambios de cada versión: [CHANGELOG.md](CHANGELOG.md).

1. **Envía una petición**, por ejemplo:
   ```
   Haz una figura de Nature con data2fig.
   Datos: tumours.csv (columnas: mouse, group, day, volume_mm3)
   Mensaje: los ratones tratados desarrollan tumores más pequeños que los controles.
   Modo: SQL. Ancho: una columna (89 mm).
   ```
   Si falta algo, o solo dices "hazme una figura Nature", la skill muestra el menú de figuras y pregunta el resto. Cuando puede leer tu archivo, lo revisa primero (columnas, n por grupo, valores faltantes), dice qué tipo de figura eligió y por qué, y nunca inventa datos.
2. **Recibes** un script `.R` (como archivo cuando puede; si no, un bloque de código para pegar) y una respuesta que termina con las líneas exactas que hay que cambiar arriba.
3. **Ábrelo en RStudio y presiona *Source*.** Los archivos aparecen en `nature_figures/`, en el directorio de trabajo de R; si una regla falla, el script la nombra y no guarda nada.

**Sin IA.** El script es tuyo y puedes reutilizarlo. Necesitas R y RStudio. Las pruebas se ejecutaron con R 4.5.2; los datos de demostración de pingüinos (penguins) de los pasos 2–4 vienen con R 4.5 o posterior. Los scripts instalan los paquetes que falten desde CRAN en la primera ejecución, que por eso tarda más; [`setup.R`](setup.R) instala todo de una vez y comprueba Arial y el dispositivo PDF.

1. **Un diagrama:** abre [`examples/logic_recursion_tree.R`](examples/logic_recursion_tree.R) y presiona *Source*.
2. **Una figura de datos, modo R:** abre [`examples/data_scatter_regression_r_or_sql.R`](examples/data_scatter_regression_r_or_sql.R) y presiona *Source*. `DATA_FILE <- NULL` usa los datos de demostración incorporados; apunta `DATA_FILE` a otro CSV con las mismas columnas para usar los tuyos.
3. **La misma figura, modo SQL:** cerca del principio, cambia `MODE <- "r"` por `MODE <- "sql"` y presiona *Source* otra vez. Ahora DuckDB prepara los datos; la figura y los datos fuente son idénticos (byte a byte; las pruebas lo comprueban en cada ejemplo con datos).
4. **Míralo rechazar:** [`examples/showcase_demo.R`](examples/showcase_demo.R) guarda una figura correcta y luego la edita con colores rojo–verde, texto de 4 pt y líneas de cuadrícula. El kit bloquea la figura editada y nombra cada regla incumplida.

## Qué puede dibujar

77 tipos de figura en 74 scripts de ejemplo. Cada nombre abre su script (pégalo en RStudio y presiona *Source*); el [menú de figuras](docs/figure-menu.md) añade una imagen y una petición para copiar de cada una.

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
| **Trae tus datos** | [Gel o western blot con densitometría](examples/byod_gel_blot_r_or_sql.R) · [Placa de microscopía (canales y fusión)](examples/byod_microscopy_plate_r_or_sql.R) · [Puntos de enriquecimiento de conjuntos de genes](examples/byod_enrichment_r_or_sql.R) · [DRX de polvo con líneas de referencia](examples/byod_xrd_r_or_sql.R) |

- **Con datos y sin datos.** Las plantillas de datos (`data_`, `bio_`, `byod_`) funcionan en modo R o en modo SQL. Las plantillas `math_` y `logic_` son solo de R y no necesitan datos: arriba del script fijas las ecuaciones, la lista de aristas o el contenido del diagrama, porque no hay un paso de datos que SQL pueda hacer.
- **Todo se calcula.** Todo se calcula (método de Newton, Runge–Kutta de cuarto orden, contornos de nivel cero sobre una malla, caminos de aumento, algoritmos de Hierholzer y de Tarjan, búsqueda con retroceso) y la leyenda dice cómo y por qué se sostiene el resultado. Comprobar dV/dt en una malla respalda un argumento de Lyapunov, pero no sustituye la demostración; el modelo epidémico es determinista, no una predicción.
- **Trae tus propios datos.** Un blot, una micrografía, un resultado de enriquecimiento o un patrón de difracción no se pueden inventar, así que las cuatro plantillas `byod_` no tienen datos de demostración: hasta que indiques tus archivos arriba, se detienen antes de dibujar, enumeran los archivos que necesitan y no escriben nada. Necesitan: gel o blot, la imagen sin recortar (PNG o TIFF), una tabla de carriles, cajas de bandas en píxeles y tu marcador de tamaños (ladder); placa de microscopía, un CSV que enumere un archivo de imagen por canal y el tamaño de píxel en µm; enriquecimiento, la tabla de resultados que escribió tu herramienta (el script no ejecuta ninguna prueba); DRX, tu patrón (`.xy` o `.csv`) y una lista de picos o una constante de red cúbica. Las plantillas de imagen recortan, disponen y rotulan tus imágenes originales y aplican un único rango de visualización lineal a toda la imagen; no hacen ninguna otra edición de píxeles.
- **Estructura, no diferencias entre grupos.** Las plantillas de red, homología persistente, Mapper y patrón espacial responden preguntas sobre estructura (demos: la red de interacción de proteínas de levadura; células amacrinas on y off de la retina de conejo; la persistencia se calcula con Ripser). La persistencia y Mapper describen la forma y no hacen ninguna prueba de significación; la plantilla espacial da pruebas de Monte Carlo. Las leyendas dicen qué se calculó.

## Tus datos y ajustes

Cada script empieza con un bloque corto de ajustes. Cambia solo ese bloque y escribe ahí los nombres de columna y los títulos de los ejes. Los ajustes que puedes cambiar:

| Ajuste | Qué hace |
|---|---|
| `MODE` | `"r"` o `"sql"`: si el paso de datos se escribe en R o en DuckDB SQL (misma figura) |
| `DATA_FILE` | tu archivo CSV o Excel (.xlsx, .xlsm, .xls); `NULL` usa los datos de demostración incorporados |
| `SHEET`, `SKIP` | solo Excel: la hoja (un nombre como `"Tumours"` o un número; la primera por defecto) y el número de filas de título sobre el encabezado (`SKIP <- 1`) |
| `WIDE_COLS` | para una tabla con una columna por grupo o por tiempo: `WIDE_COLS <- c("Control", "Treated")` la apila en dos columnas, `group` y `value`, que luego nombras en los ajustes |
| `COLOURS` | tus propios colores en el orden de las series, `c("#1B9E77", "#D95F02", "#7570B3")`, o por nombre, `c(blue = "#1B9E77")`; un par rojo–verde o una escala arcoíris se siguen rechazando |
| `GROUP_COLOURS` | un color para un grupo con nombre, `c(Control = "grey50", Treated = "#D55E00")`, en su leyenda, sus curvas o puntos y las cajas del diagrama; las comprobaciones siguen activas; un nombre que no es un grupo detiene el script y enumera los grupos |
| `UNIT_COL` | puntos con caja, raincloud, dosis–respuesta, dispersión con regresión, barras de error x–y, barras agrupadas, Michaelis–Menten: la columna que nombra la unidad experimental cuando varias filas vienen de una (`"mouse_id"` para 100 células de cada ratón): se promedian las filas de cada unidad, así la prueba y n cuentan unidades, no filas; `"none"` confirma que cada fila es independiente. Si no se define y una columna con nombre de ID se repite dentro de un grupo, el script se detiene y pregunta (D2F-E3003) |
| `TARGET <- "document"` | texto más grande para informes y tesis (Modo documento, abajo) |

- **Deja todo lo que hay debajo de los ajustes como está.** Cuando Claude escribe un script, termina su respuesta con las líneas exactas que hay que cambiar.
- **Tabla ordenada.** Una fila de encabezado arriba (nombres cortos, sin celdas combinadas), luego una fila por observación (un ratón, un paciente, una muestra) y una columna por variable; sin filas de totales ni de notas; solo números en las columnas numéricas (`0.05`, no `<0.05` ni `5%`). Con una hoja de Excel, el script la escribe en un CSV temporal, quita las filas y columnas vacías, escribe las fechas como `2026-12-07` y se detiene con un consejo si la hoja o el encabezado parecen incorrectos; después los modos R y SQL leen la misma tabla.
- **Los formatos de CSV se detectan.** Un CSV guardado por un Excel europeo (punto y coma, comas decimales, texto de Windows), el "CSV UTF-8" de Excel, un CSV con marca de orden de bytes (BOM) y un archivo separado por tabuladores se leen correctamente sin ningún ajuste. También los archivos comprimidos (`.csv.gz`, `.tsv.gz`).
- **Rutas de Windows.** Una barra invertida simple en una ruta de R detiene el script antes de que pueda ejecutarse ninguna comprobación. Usa barras normales, `"C:/data/my_file.csv"`, o pon la ruta dentro de `r"( )"`, como en `r"(C:\data\my_file.csv)"`. Todos los scripts de datos lo repiten en su cabecera.

### Modo documento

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

## Herramientas

| Archivo | Qué hace |
|---|---|
| [`tools/excel_to_csv.R`](tools/excel_to_csv.R) | Convierte cada hoja de un libro de Excel en un CSV y revisa la estructura (los scripts de figura también leen .xlsx directamente) |
| [`tools/adapt_existing_ggplot.R`](tools/adapt_existing_ggplot.R) | Ajusta tu propia figura de ggplot2 al estándar de Nature |
| [`tools/combine_panels.R`](tools/combine_panels.R) | Combina figuras hechas por varios scripts en una figura de varios paneles |
| [`tools/run_tests.R`](tools/run_tests.R), [`tools/audit_pdf.R`](tools/audit_pdf.R), [`tools/make_gallery.sh`](tools/make_gallery.sh) | Para mantenimiento: las pruebas, la auditoría del PDF y la galería |

Para conservar una copia en CSV de un libro de Excel, o para revisarlo antes, abre [`tools/excel_to_csv.R`](tools/excel_to_csv.R), indica `EXCEL_FILE` y presiona *Source*: escribe un CSV por hoja junto al libro e informa de nombres de columna repetidos y de texto en columnas numéricas. Con la skill puedes darle a Claude el propio libro.

### Adaptar una figura existente

- **Código de ggplot2:** pégalo en el bloque marcado de [`tools/adapt_existing_ggplot.R`](tools/adapt_existing_ggplot.R), fija el tamaño y presiona *Source*. El script mueve el título a la leyenda, aplica el tema Nature, adelgaza las líneas, reduce los puntos y las etiquetas, cambia hasta siete colores discretos por otros seguros para el daltonismo y ejecuta todas las comprobaciones.
- **Python (matplotlib o seaborn):** dale el código a Claude; la skill lo traduce a ggplot2 (conservando tu lectura de datos y tus estadísticas), lo adapta de la misma manera y te dice qué no se pudo trasladar.
- **Solo una imagen (PNG, JPG, captura de pantalla):** no se puede editar de forma fiable y las revistas no la admiten. Vuelve a dibujarla a partir de los datos con la plantilla correspondiente.

### Combinar figuras en una

1. Ejecuta primero cada script de figura, en la misma carpeta: cada script guarda además su figura como `nature_figures/<nombre>.rds`.
2. Abre [`tools/combine_panels.R`](tools/combine_panels.R), enumera esos archivos en `PANELS` y dispónlos en `LAYOUT` (una letra por figura, una línea por fila, p. ej. `"AB\nCC"`; `#` deja un hueco) y presiona *Source*.

Los paneles se vuelven a rotular a, b, c … (una figura que ya tenía paneles a–c conserva una letra por panel), la figura combinada se comprueba como cualquier otra y se arma una leyenda provisional a partir de las leyendas de los propios paneles. Un panel que recibe muy poco espacio se rechaza en lugar de apretarlo. Los diagramas que dibujan sus letras dentro del dibujo (modelo epidémico, Gillespie, isomorfismo de grafos) conservan esas letras: ponlos primero o edita las letras.

### Línea de comandos, Docker y códigos de error

[`skill/data2fig/scripts/data2fig.R`](skill/data2fig/scripts/data2fig.R) se ejecuta desde una terminal en macOS, Linux y Windows (`Rscript skill/data2fig/scripts/data2fig.R <orden>`):

| Orden | Qué hace |
|---|---|
| `doctor` | Comprueba este ordenador: versión de R, paquetes, Arial y un dispositivo PDF que incrusta fuentes |
| `verify SCRIPT.R` | Rechaza un script cuyo kit se modificó o que redefine una función o regla del kit |
| `audit FIGURA.pdf` | Comprueba un PDF terminado con el kit de confianza, fuera del script que lo creó (tamaño, fuentes, tamaños de texto, solapamientos, signos menos), y que ningún archivo cambió desde su registro de procedencia |
| `render SCRIPT.R [DATOS]` | Verifica, ejecuta el script en una carpeta temporal vacía, audita sus PDF y solo entonces copia los archivos a `nature_figures/`; el informe deja la estadística como un punto aparte que debe revisar una persona |
| `reproduce SCRIPT.R PROCEDENCIA.json [DATOS]` | Vuelve a ejecutar el script y compara byte a byte el SVG y los datos fuente con los guardados |

[`Dockerfile`](Dockerfile) instala las mismas herramientas en un entorno aislado: sin red, datos de solo lectura, una única carpeta con escritura, sin root y con límites de CPU, memoria y tiempo ([docs/docker.md](docs/docker.md)). Cada mensaje de parada empieza con un código como `D2F-E2001` (falta una columna); [la tabla de códigos](skill/data2fig/references/error-codes.md) explica qué significa cada uno y qué hacer.

La imagen publicada `ghcr.io/suyuhan070406-ops/data2fig` no necesita compilarse; no incluye Arial (su licencia prohíbe redistribuirla), así que montas tu propia carpeta de fuentes en solo lectura ([docs/docker.md](docs/docker.md)). Sin Docker, [`renv.lock`](renv.lock) registra las versiones exactas de los paquetes con que se hicieron las pruebas (R 4.5.2): `renv::restore()` las instala en una biblioteca del proyecto.

## Cómo se comprueba cada script a sí mismo

Cada script lleva el mismo kit, [`src/kit.R`](src/kit.R), y se comprueba en cinco etapas:

| Etapa | Qué se comprueba | Si falla |
|---|---|---|
| Antes de dibujar | la fuente que los dispositivos usarán realmente: Arial o Helvetica | se detiene y explica cómo instalar Arial |
| El gráfico, `nature_check()` | ancho y alto; texto de 5–7 pt, superíndices y subíndices incluidos; letras de panel de 8 pt en negrita y minúscula; sin líneas de cuadrícula; líneas de eje y marcas en los ejes continuos; sin texto en color; pares rojo–verde que un lector con daltonismo no puede distinguir (por simulación); escalas arcoíris; filas descartadas del gráfico; etiquetas fuera de la figura | FAIL: no se guarda nada |
| | grosores de línea de 0.25–1 pt; títulos de eje con mayúscula solo en la primera palabra y con unidades; paleta Okabe–Ito; tamaño de punto | WARN: se informa, no bloquea |
| El PDF renderizado, `save_nature()` | fuentes Arial o Helvetica, incrustadas como TrueType; cada palabra de 5–7 pt (letras de panel de 8 pt); sin palabras superpuestas; nada cortado en el borde; ninguna palabra atravesada por una línea, curva, punto o marco; verdaderos signos menos, no guiones | no se guarda nada |
| Los datos de origen, `write_source()` | el propio kit compara con tu archivo cada tabla de filas individuales (una por observación): ningún valor cambiado o inventado, y ninguna fila completa omitida salvo que el script diga por qué con `exclude_rows(n, "motivo")`; el resultado va al registro de procedencia | D2F-E4006: se borran los archivos de la figura |
| La estadística, `check_assumptions()`, `p_family()` | tras una prueba t, un ANOVA o una regresión: normalidad de los residuos (Shapiro–Wilk) e igualdad de varianzas (Brown–Forsythe); varios valores P de una misma pregunta, ajustados (Holm por defecto) | se informa en la leyenda y en el registro de procedencia; nunca bloquea, decide una persona |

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

## Archivos de salida

Todo se escribe en `nature_figures/`, en el directorio de trabajo de R:

- **La figura:** `<nombre>.pdf` (vectorial, Arial incrustada, texto editable; el archivo que se envía), `.svg`, `.png` (vista previa a 600 dpi) y `.tiff` (300 dpi, para Extended Data).
- **`<nombre>_legend.txt`:** una leyenda provisional construida con los valores calculados: n, la prueba y la P exacta, intervalos de confianza del 95 % cuando se informa una estimación y las filas excluidas por valores faltantes.
- **`<nombre>_alt_text.txt`:** una descripción breve de la figura para lectores de pantalla y sistemas de envío de revistas.
- **`<nombre>_source_data.csv`:** los números dibujados (los modos R y SQL dan archivos idénticos byte a byte).
- **`<nombre>.rds`:** el objeto de la figura, para combinar figuras.
- **`<nombre>_provenance.json`:** cómo se hicieron los archivos: el nombre del archivo de datos y su hash SHA-256 (MD5 en R anterior a 4.5), el hash de cada archivo de la figura, las versiones de R y de los paquetes, la versión del kit y la hora. Solo se escribe cuando pasan todas las comprobaciones.

La consola muestra una tabla de comprobaciones: cada regla con PASS, WARN o FAIL y el valor medido. Cualquier FAIL detiene el script antes de guardar.

## Pruebas y estado

Desde la raíz del repositorio, `Rscript tools/run_tests.R` ejecuta cada caso en una carpeta vacía con `Rscript --vanilla`: todos los ejemplos, en ambos modos cuando los tienen, con datos fuente idénticos en R y SQL y SVG obligatorio; figuras rotas a propósito, que deben ser bloqueadas todas, y figuras difíciles pero correctas, que deben pasar todas; las plantillas, que deben detenerse limpiamente sin entrada y pasar con entradas sintéticas rotuladas "not data"; y figuras del modo documento, comprobadas con los límites del documento. Última ejecución: [results/results.md](results/results.md), 464 de 464 comprobaciones pasan.

- **macOS:** el conjunto de pruebas pasa, 464 de 464 comprobaciones (R 4.6.2, Apple silicon). El autor también lo probó a mano en RStudio el 2026-12-07 (hora del centro de EE. UU.): los ejemplos nuevos en modo R y SQL, el modo documento, una figura que debe ser rechazada y la skill en Claude.
- **Windows:** el conjunto de pruebas pasa, 464 de 464 comprobaciones, en [GitHub Actions](.github/workflows/tests.yml) (Windows Server, versión actual de R). Además, un usuario siguió los pasos a mano y guardó una figura.
- **Linux:** el conjunto de pruebas pasa, 464 de 464 comprobaciones, en [GitHub Actions](.github/workflows/tests.yml) (Ubuntu, versión actual de R, con Arial instalada). Muchos sistemas Linux no tienen Arial; en ese caso el kit se detiene antes de dibujar y explica cómo instalarla.
- **Docker:** [un flujo aparte](.github/workflows/docker.yml) construye la imagen y, sin red, con datos de solo lectura y sin root, comprueba el entorno, dibuja, audita y reproduce una figura, y confirma que se rechaza un script que debilita una regla. Pasa.
- **Benchmark con datos reales:** 8 peticiones sobre conjuntos de datos publicados, respondidas tres veces por Claude con la skill y tres veces sin ella ([benchmark/](benchmark/README.md)). En macOS funcionaron los 48 scripts; la auditoría independiente del PDF aprobó 24 de 24 figuras con la skill y 0 de 24 sin ella (19 de 24 si no se exigieran fuentes incrustadas). En Linux se detuvo un script con la skill porque una etiqueta que el agente añadió a mano perdió Arial; el kit 2.5.1 lo corrige. Ambos brazos trataron bien las medidas repetidas todas las veces; solo el brazo con la skill informó de las filas excluidas. La skill cuesta alrededor de un 50 % más de tokens por figura. Resultados: [macOS](results/benchmark.md), [Linux](results/benchmark_linux.md).
- **Usuarios independientes:** ninguno todavía. El protocolo, los estándares y el formulario están en [docs/user-trial.md](docs/user-trial.md); los informes se listarán en [results/user-trials.md](results/user-trials.md).
- **Prueba de mutación:** [`tools/mutation_test.R`](tools/mutation_test.R) desactiva una a una las 27 reglas del kit y ejecuta las figuras rotas a propósito; cada una debe ser detenida por la regla [indicada para ella](tests/broken/expected_rules.csv), así se nota cualquier regla que deje de funcionar. Se detectan los 27 mutantes ([results/mutation.md](results/mutation.md)). La primera ejecución detectó solo 12 de 24: dos capas de comprobación se ocultaban entre sí y ocho reglas no tenían prueba; los nuevos casos cerraron esos huecos.
- **No cubierto:** gráficos interactivos o web, otros lenguajes para gráficos, imágenes generadas por IA. Las secuencias de aminoácidos necesitan una fuente monoespaciada, que la auditoría del PDF rechaza.
- **Otros tipos de figura:** [docs/figure-catalogue.md](docs/figure-catalogue.md) enumera 119, muchos de ellos aún no incluidos en el menú. Pídelo de todos modos: la skill nombra el tipo más cercano que puede dibujar.

## Aviso sobre los datos

Los scripts se ejecutan en tu computadora. Leen los archivos de datos que nombres (o un conjunto de datos de
demostración incluido) y ningún otro, escriben su salida en `nature_figures/` en el directorio de trabajo de R y no
envían tus datos a ninguna parte. En la primera ejecución descargan los paquetes de R que faltan desde CRAN
(el repositorio configurado en R; si no hay ninguno, `cloud.r-project.org`), que ve esas solicitudes de descarga, no tus datos. El modo SQL ejecuta DuckDB dentro del
proceso de R. Cuando usas la skill en Claude, todo lo que le das (datos, nombres de columnas, mensajes) se envía a
Anthropic según las condiciones de tu cuenta de Claude; este proyecto no conoce los detalles de conservación más allá
de las políticas publicadas por Anthropic.

**Los scripts son código.** Un script de figura es código R normal que se ejecuta con los permisos de tu usuario: léelo antes de ejecutarlo, como cualquier código escrito por una IA. Para confirmar que el kit del script (las reglas y las comprobaciones) no ha cambiado y que ninguna línea redefine una regla, ejecuta `Rscript skill/data2fig/scripts/data2fig.R verify tu_script.R`. El registro de procedencia guarda el nombre del archivo de datos, no su carpeta. Para ejecutar un script aislado de tu ordenador, usa la imagen de Docker ([docs/docker.md](docs/docker.md)).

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
| [`Dockerfile`](Dockerfile), [`docs/docker.md`](docs/docker.md) | El entorno aislado (sin red, datos de solo lectura) |
| [`renv.lock`](renv.lock), [`tools/mutation_test.R`](tools/mutation_test.R) | Versiones exactas de los paquetes; la prueba de mutación de las comprobaciones |
| [`benchmark/`](benchmark/README.md) | Benchmark con datos reales frente a Claude sin la skill: tareas, scripts, evaluador |

## Créditos

- Reglas de figuras: la guía de figuras de *Nature*. Colores: la paleta de Okabe e Ito, con simulación de la visión
  del color según Machado, Oliveira y Fernandes (2009). Conjuntos de datos de demostración: los paquetes de R que cada
  ejemplo nombra en su encabezado.
- Diseñado, especificado y probado por Yuhan Su; código escrito con Claude Code.
- Para citar data2fig, usa **Cite this repository** en la página de GitHub (a partir de [CITATION.cff](CITATION.cff)).

## Licencia

MIT: consulta [LICENSE](LICENSE).
