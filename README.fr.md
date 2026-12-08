# data2fig

[English](README.md) · [中文](README.zh-CN.md) · [Español](README.es.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Français](README.fr.md)

*Traduction de la version anglaise ([README.md](README.md)), qui fait foi.*

data2fig est une compétence (skill) Claude qui transforme vos données, ou la description d'un schéma, en **un seul
script R**. Collez le script dans RStudio et cliquez sur *Source* : il trace une figure conforme aux normes de figures
de *Nature* (89 ou 183 mm de large, Arial 5–7 pt, lettres de panneau en gras 8 pt, couleurs que les lecteurs
daltoniens distinguent, PDF et SVG modifiables), vérifie la figure selon ces règles et **n'enregistre rien si une
règle n'est pas respectée**. L'étape de préparation des données est écrite en R, ou en SQL DuckDB en mode SQL ; les
deux donnent la même figure. Un mode document imprime la même figure en plus grand pour les devoirs, les rapports et
les thèses.

> **Ne modifiez que le haut du script.** Chaque script commence par un court bloc de réglages : `MODE` ("r" ou "sql"), `DATA_FILE` (votre fichier CSV ou Excel), les noms de colonnes et les titres des axes. Lignes facultatives à y ajouter : `SHEET` et `SKIP` (Excel), `WIDE_COLS` (un tableau avec une colonne par groupe ou par temps), `COLOURS` (vos propres couleurs) ou `GROUP_COLOURS` (une couleur pour un groupe nommé ; les vérifications s'appliquent toujours) et `TARGET <- "document"` (texte plus grand pour les rapports et les thèses). Laissez tout ce qui suit les réglages tel quel. Quand Claude écrit un script, il termine sa réponse par les lignes exactes à modifier.

| Figure de données | Figure de biologie | Schéma d'algorithme |
|---|---|---|
| ![Nuage de points avec droites ajustées](gallery/scatter_regression.png) | ![Courbes de survie](gallery/survival.png) | ![Coloration de graphe](gallery/graph_colouring.png) |

**[Menu des figures : 77 types de figures dans 74 scripts d'exemple, chacun avec une image et une demande à copier →](docs/figure-menu.md)**

## Ce que vous obtenez

- **Un script autonome :** installation des paquets, règles, vérifications, préparation des données et tracé dans un
  seul fichier `.R`.
- **Un tableau de vérification** dans la console : chaque règle avec PASS, WARN ou FAIL et la valeur mesurée. Un
  seul FAIL arrête le script avant l'enregistrement.
- **Quatre fichiers de figure** dans `nature_figures/` : PDF (vectoriel, Arial incorporée, texte modifiable ; le
  fichier à soumettre), SVG, PNG (aperçu à 600 dpi) et TIFF (300 dpi, pour les Extended Data).
- **Les données sources :** les valeurs tracées, en CSV.
- **Une ébauche de légende** construite à partir des valeurs calculées : n, le test et la valeur exacte de P, les
  intervalles de confiance à 95 % lorsqu'une estimation est donnée, et les lignes exclues pour valeurs manquantes.
- **R = SQL :** changer `MODE` donne des données sources identiques à l'octet près ; les tests le vérifient pour
  chaque exemple de données.

## Comment l'utiliser

1. **Ajoutez la compétence.** La compétence est le dossier [`skill/data2fig`](skill/data2fig). Dans Claude Code,
   copiez-le dans `~/.claude/skills/`. Dans l'application Claude, importez-le comme compétence personnalisée (un
   `.zip` du dossier).
2. **Demandez en quatre lignes.** S'il manque quelque chose, ou si vous dites seulement « fais-moi une figure
   Nature », la compétence affiche le menu des figures et demande le reste :
   ```
   Make a Nature figure with data2fig.
   Data: tumours.csv (columns: mouse, group, day, volume_mm3)
   Message: treated mice grow smaller tumours than controls.
   Mode: SQL. Width: single column (89 mm).
   ```
   Quand elle peut lire votre fichier, la compétence le vérifie d'abord (colonnes, n par groupe, valeurs
   manquantes). Elle indique quel type de figure elle a choisi et pourquoi, et n'invente jamais de données.
3. **Ouvrez le script dans RStudio et cliquez sur *Source*.** La compétence le fournit sous forme d'un fichier `.R`
   quand elle le peut, sinon sous forme d'un bloc de code à coller. Les fichiers apparaissent dans `nature_figures/`
   dans le répertoire de travail de R ; si une règle n'est pas respectée, le script la nomme et n'enregistre rien.

**Réutilisez-le sans IA.** Le script vous appartient. Faites pointer `DATA_FILE` vers un autre CSV avec les mêmes
colonnes, ou changez `MODE`, puis cliquez de nouveau sur *Source*.

## Essayez en deux minutes, sans IA

Il vous faut R et RStudio. Les tests ont été exécutés avec R 4.5.2 ; les données de démonstration des manchots des
étapes 2 à 4 sont fournies avec R 4.5 ou plus récent. Au premier lancement, les scripts installent depuis CRAN les
paquets manquants, ce qui prend plus de temps ; [`setup.R`](setup.R) installe tout d'un coup et vérifie Arial et le
périphérique PDF.

1. **Un schéma :** ouvrez [`examples/logic_recursion_tree.R`](examples/logic_recursion_tree.R) et cliquez sur
   *Source*.
2. **Une figure de données, mode R :** ouvrez
   [`examples/data_scatter_regression_r_or_sql.R`](examples/data_scatter_regression_r_or_sql.R) et cliquez sur
   *Source*. `DATA_FILE <- NULL` utilise les données de démonstration intégrées.
3. **La même figure, mode SQL :** près du début, remplacez `MODE <- "r"` par `MODE <- "sql"` et cliquez de nouveau
   sur *Source*. DuckDB prépare maintenant les données ; la figure et les données sources sont identiques.
4. **Voyez-le refuser :** [`examples/showcase_demo.R`](examples/showcase_demo.R) enregistre une figure correcte,
   puis la modifie avec des couleurs rouge–vert, du texte à 4 pt et un quadrillage. Le kit bloque la figure modifiée
   et nomme chaque règle enfreinte.

## Mode document

Pour les devoirs, rapports et chapitres de thèse composés en 11–12 pt, ajoutez « taille document » à la demande. Le
script fixe alors `TARGET <- "document"` et imprime le même dessin en plus grand ; toutes les autres vérifications
s'appliquent sans changement.

| | Nature (par défaut) | Document |
|---|---|---|
| Longueurs | telles que dessinées : 89 ou 183 mm de large | × 1,5 : un dessin de 89 mm s'imprime sur 133,5 mm |
| Texte | 5–7 pt ; lettres de panneau 8 pt gras | + 3 pt : 8–10 pt ; lettres de panneau 11 pt gras |
| Plus grande figure | 183 × 170 mm | 165 × 230 mm imprimés (`DOC_WIDTH_MM <- 160` pour l'A4 ; `DOC_HEIGHT_MM` laisse de la place pour une légende) |
| Fichiers | PDF, SVG, PNG, TIFF | PDF, SVG, PNG à la taille imprimée : insérer à 100 % |

Un dessin trop grand pour la page s'arrête avec un conseil, par exemple empiler les panneaux.

## Tous les types de figures

Chaque nom ouvre son script (collez-le dans RStudio et cliquez sur *Source*). Les modèles de données (`data_`, `bio_`, `byod_`) fonctionnent en mode R ou en mode SQL ; les modèles de mathématiques et de schémas sont en R seulement, car ils n'ont pas d'étape de données à confier à SQL. Le [menu des figures](docs/figure-menu.md) ajoute une image et une demande à copier pour chacun.

| Thème | Types de figures |
|---|---|
| **Comparer des groupes** | [Boîte à moustaches avec tous les points](examples/data_box_points_r_or_sql.R) · [Barres groupées avec points](examples/data_grouped_bars_r_or_sql.R) · [Avant–après appariés](examples/data_paired_slopes_r_or_sql.R) · [SuperPlot (réplicats)](examples/data_superplot_r_or_sql.R) · [Forest plot](examples/data_forest_plot_r_or_sql.R) · [Coefficients de régression](examples/data_coefficient_plot_r_or_sql.R) · [Étude d'événement](examples/data_event_study_r_or_sql.R) · [Comparaison de méthodes](examples/data_benchmark_dots_r_or_sql.R) · [Expression relative en qPCR (ΔΔCt)](examples/data_qpcr_ddct_r_or_sql.R) · [Graphique en volcan](examples/data_volcano_r_or_sql.R) · [Manhattan et QQ (GWAS)](examples/data_manhattan_qq_r_or_sql.R) · [Graphique UpSet (recouvrement d'ensembles)](examples/data_upset_r_or_sql.R) |
| **Relations et ajustements** | [Nuage de points avec droites ajustées](examples/data_scatter_regression_r_or_sql.R) · [Loi de puissance log–log](examples/data_loglog_powerlaw_r_or_sql.R) · [Nuage de points par cases (n très grand)](examples/data_binned_scatter_r_or_sql.R) · [Moyennes avec barres d'erreur sur les deux axes](examples/data_xy_errorbars_r_or_sql.R) · [Scores d'ACP](examples/data_pca_scores_r_or_sql.R) · [Ajustement de modèle avec résidus](examples/data_fit_residuals_r_or_sql.R) · [Loi physique linéarisée](examples/data_clausius_clapeyron_r_or_sql.R) · [Matrice de corrélations](examples/data_corr_matrix_r_or_sql.R) |
| **Biologie et médecine** | [Courbes de survie de Kaplan–Meier avec effectifs à risque](examples/bio_survival_r_or_sql.R) · [Pharmacocinétique : courbe concentration–temps et AUC](examples/data_pk_r_or_sql.R) · [Dose–réponse par groupe](examples/data_dose_response_r_or_sql.R) · [Courbe dose–réponse avec CE50](examples/data_dose_response_4pl_r_or_sql.R) · [Cinétique de Michaelis–Menten](examples/data_michaelis_menten_r_or_sql.R) · [Calibration d'un modèle de prédiction clinique](examples/data_calibration_r_or_sql.R) · [Courbe de puissance (effectif)](examples/math_power.R) · [Plongement de cellules uniques (t-SNE/UMAP)](examples/data_tsne_embedding_r_or_sql.R) · [Points de gènes marqueurs](examples/data_marker_dotplot_r_or_sql.R) · [Arbre phylogénétique](examples/data_phylo_tree_r_or_sql.R) · [Spectre de puissance et spectrogramme (EEG)](examples/data_spectrum_r_or_sql.R) · [Bruit de l'expression génique (Gillespie)](examples/math_gillespie.R) · [Modèle épidémique (SIR/SEIR)](examples/math_epidemic.R) · [Graphique d'accord de Bland–Altman](examples/data_bland_altman_r_or_sql.R) · [Graphiques en cascade et en nageurs (réponse tumorale)](examples/data_waterfall_swimmer_r_or_sql.R) |
| **Temps, distributions et spectres** | [Cinétique (moyenne ± bande)](examples/data_time_course_r_or_sql.R) · [Série temporelle avec bande d'incertitude](examples/data_timeseries_band_r_or_sql.R) · [Plusieurs courbes avec bandes dans un panneau](examples/data_band_overlay_r_or_sql.R) · [Histogramme avec densité](examples/data_histogram_density_r_or_sql.R) · [Graphique raincloud ou en violon](examples/data_raincloud_r_or_sql.R) · [Spectres empilés (décalés)](examples/data_stacked_spectra_r_or_sql.R) |
| **Cartes, grilles et espace** | [Carte de couleurs avec contours](examples/data_field_map_r_or_sql.R) · [Carte thermique avec classification](examples/data_clustered_heatmap_r_or_sql.R) · [Carte mondiale d'anomalies](examples/data_anomaly_map_r_or_sql.R) · [Semis de points spatial (Voronoï, L de Ripley)](examples/data_spatial_r_or_sql.R) |
| **Évaluer un modèle** | [Évaluation d'un classifieur (ROC, matrice de confusion)](examples/data_ml_evaluation_r_or_sql.R) · [Courbes d'apprentissage](examples/data_learning_curves_r_or_sql.R) · [Régression bayésienne par MCMC](examples/data_mcmc_r_or_sql.R) |
| **Réseaux et forme des données** | [Réseau : modules, degrés, nœuds centraux](examples/data_network_r_or_sql.R) · [Homologie persistante](examples/data_tda_persistence_r_or_sql.R) · [Graphe Mapper](examples/data_mapper_r_or_sql.R) |
| **Mathématiques (sans données)** | [Portrait de phase](examples/math_phase_portrait.R) · [Champ de pentes](examples/math_slope_field.R) · [Diagramme de bifurcation](examples/math_bifurcation.R) · [Bifurcation de Hopf](examples/math_hopf.R) · [Propriétés d'un graphe (couplage, Euler, Hamilton)](examples/math_graph_properties.R) · [Isomorphisme de graphes](examples/math_isomorphism.R) · [Complexe simplicial](examples/math_simplicial.R) |
| **Algorithmes, logique et dénombrement** | [Arbre de récursion](examples/logic_recursion_tree.R) · [Machine à états](examples/logic_state_machine.R) · [Table de programmation dynamique](examples/logic_dp_table.R) · [Algorithmes de graphes](examples/logic_graph_algorithms.R) · [Ordre topologique](examples/logic_topological_order.R) · [Coloration de graphe](examples/logic_graph_colouring.R) · [Arbre binaire de recherche](examples/logic_binary_search_tree.R) · [Diagramme de Hasse](examples/logic_hasse_diagram.R) · [Circuit logique avec table de vérité](examples/logic_logic_circuit.R) · [Réseau de tri](examples/logic_sorting_network.R) · [Flot maximal et coupe minimale](examples/logic_max_flow.R) · [Étoiles et barres](examples/logic_stars_and_bars.R) · [Partitions d'ensembles (Stirling, Bell)](examples/logic_set_partitions.R) · [Dénombrement par la règle du produit](examples/logic_slot_counting.R) |
| **Protocole d'étude** | [Diagramme de flux (style CONSORT)](examples/data_exclusion_flowchart_r_or_sql.R) · [Chronologie du protocole](examples/logic_timeline.R) |
| **Apportez vos données** | [Gel ou western blot avec densitométrie](examples/byod_gel_blot_r_or_sql.R) · [Planche de microscopie (canaux et fusion)](examples/byod_microscopy_plate_r_or_sql.R) · [Points d'enrichissement de jeux de gènes](examples/byod_enrichment_r_or_sql.R) · [DRX sur poudre avec raies de référence](examples/byod_xrd_r_or_sql.R) |

## Utilisez vos propres données

Un western blot, une micrographie, un résultat d'enrichissement ou un diagramme de diffraction ne s'inventent pas :
ces quatre types de figures sont donc des modèles sans données de démonstration. Tant que vous n'avez pas indiqué vos
fichiers en haut du script, un modèle s'arrête avant de tracer, liste les fichiers dont il a besoin et n'écrit rien.

| Modèle | Vos fichiers |
|---|---|
| [Gel ou western blot avec densitométrie](examples/byod_gel_blot_r_or_sql.R) | l'image non recadrée (PNG ou TIFF), un tableau des pistes, les cadres des bandes en pixels, votre marqueur de taille |
| [Planche de microscopie (canaux et superposition)](examples/byod_microscopy_plate_r_or_sql.R) | un CSV listant un fichier image par canal, et la taille du pixel en µm |
| [Diagramme à points d'enrichissement](examples/byod_enrichment_r_or_sql.R) | le tableau de résultats écrit par votre outil d'enrichissement (le script n'effectue lui-même aucun test) |
| [DRX sur poudre avec raies de référence](examples/byod_xrd_r_or_sql.R) | votre diagramme (`.xy` ou `.csv`) et une liste de pics ou un paramètre de maille cubique |

Les modèles d'images recadrent, disposent et annotent vos images brutes et appliquent une seule plage d'affichage
linéaire à toute l'image ; ils ne modifient aucun pixel autrement.

## Mathématiques et modèles : équations, graphes, topologie et simulation

Neuf modèles tracent à partir d'équations ou d'une liste d'arêtes plutôt que de données. Réglez-les en haut du
script ; il n'y a ni fichier de données ni mode SQL.

| Modèle | Ce qu'il trace |
|---|---|
| [Portrait de phase](examples/math_phase_portrait.R) | pour dx/dt = f(x, y), dy/dt = g(x, y) : flèches de direction, isoclines nulles, les points d'équilibre avec leur type (nœud, foyer, col, centre) d'après les valeurs propres de la jacobienne, trajectoires et séparatrices des cols. En option : courbes de niveau d'une fonction de Lyapunov V avec le signe de dV/dt, une trajectoire mise en évidence, des droites de référence, des trajectoires seulement vers l'avant dans le temps |
| [Champ de pentes](examples/math_slope_field.R) | pour dy/dt = F(t, y) : le champ de pentes et les solutions issues de vos valeurs initiales ; pour une équation autonome, ses solutions d'équilibre et sa ligne de phase, chaque équilibre étant stable, instable ou semi-stable |
| [Diagramme de bifurcation](examples/math_bifurcation.R) | pour dx/dt = F(x, μ) : les équilibres en fonction du paramètre, stables en trait plein et instables en tirets, les points de bifurcation trouvés et nommés (nœud-col, transcritique, fourche) et les plages du paramètre avec deux états stables (bistabilité, hystérésis) |
| [Bifurcation de Hopf](examples/math_hopf.R) | pour dx/dt = f(x, y, μ), dy/dt = g(x, y, μ) : quand le système se met à osciller lorsque μ varie. L'équilibre en fonction de μ (stable en trait plein, instable en tirets), l'étendue du cycle limite stable, les points de Hopf avec leur fréquence et leur type (supercritique ou sous-critique), le plan de phase avec le cycle et l'évolution dans le temps |
| [Modèle épidémique](examples/math_epidemic.R) | SIR ou SEIR : le schéma des compartiments avec leurs taux et la part de la population dans chaque compartiment au cours du temps ; R0, temps de doublement, pic, taille finale et seuil d'immunité collective. Un modèle déterministe, pas une prévision |
| [Propriétés d'un graphe](examples/math_graph_properties.R) | pour un graphe donné par des arêtes u-v : un couplage maximum (et, s'il ne couvre pas un côté, l'ensemble qui viole la condition de Hall), un circuit ou une chaîne eulérienne numérotés dans l'ordre (ou les sommets de degré impair qui l'excluent), un cycle ou une chaîne hamiltonienne (ou une recherche exhaustive qui montre qu'il n'y en a pas), les deux côtés d'un graphe biparti (ou un plus court cycle impair), les sommets d'articulation et les ponts |
| [Isomorphisme de graphes](examples/math_isomorphism.R) | pour deux graphes donnés par des arêtes u-v : s'ils sont le même graphe. Un isomorphisme trouvé par la recherche VF2, montré en redessinant un graphe sur la disposition de l'autre, ou l'invariant qui prouve qu'ils diffèrent |
| [Complexe simplicial](examples/math_simplicial.R) | pour des triangles, des arêtes et des sommets donnés par leur nom : le complexe dessiné dans le plan, sa caractéristique d'Euler V − E + F et ses nombres de Betti (morceaux, trous, cavités) à partir des matrices de bord sur Z/2 |
| [Courbe de puissance](examples/math_power.R) | pour planifier une étude : la puissance en fonction de l'effectif pour un test t (deux groupes ou appariés) ou deux proportions, une courbe par effet supposé, avec l'effectif nécessaire à chacun pour 80 % de puissance (loi t non centrale exacte) |
| [Bruit de l'expression génique (Gillespie)](examples/math_gillespie.R) | pour gène → ARNm → protéine (ou protéine produite et perdue directement) avec des taux donnés : le nombre de copies par cellule au cours du temps par simulation stochastique exacte, la moyenne déterministe et la dispersion entre cellules comparée à la théorie (facteur de Fano ; binomiale négative ou Poisson) |

Tout est calculé (méthode de Newton, méthode de Runge–Kutta d'ordre quatre, courbes de niveau zéro sur une grille,
chemins augmentants, algorithmes de Hierholzer et de Tarjan, recherche par retour sur trace) et la légende indique
comment et pourquoi le résultat est vrai. Vérifier dV/dt sur une grille appuie un argument de Lyapunov, mais ne
remplace pas la démonstration.

## Réseaux, topologie et espace

Quatre modèles de données (mode R ou SQL) pour des questions de structure plutôt que de différences entre groupes :

| Modèle | Ce qu'il montre |
|---|---|
| [Réseau](examples/data_network_r_or_sql.R) | à partir d'une liste d'arêtes : les modules, la distribution des degrés et les nœuds les plus connectés (exemple : le réseau d'interactions protéiques de la levure) |
| [Homologie persistante](examples/data_tda_persistence_r_or_sql.R) | si de nombreuses mesures par échantillon (cellules, conformations, patients) forment des boucles, des groupes ou des cavités : les points, le code-barres de persistance et le diagramme de persistance, calculés avec Ripser |
| [Graphe de Mapper](examples/data_mapper_r_or_sql.R) | la forme globale d'un nuage de points : une trajectoire se ramifie-t-elle, forme-t-elle une boucle ou se sépare-t-elle en groupes ? |
| [Semis de points spatial](examples/data_spatial_r_or_sql.R) | positions de cellules dans un champ : cellules de Voronoï, fonction L de Ripley face au hasard spatial complet, et indépendance de deux types (exemple : cellules amacrines on et off d'une rétine de lapin) |

Les légendes indiquent ce qui a été calculé et comment. La persistance et Mapper décrivent une forme et ne font aucun
test de significativité ; le modèle spatial donne des tests de Monte-Carlo.

## Comment chaque script se vérifie lui-même

Chaque script contient le même kit, [`src/kit.R`](src/kit.R), et vérifie en trois étapes :

| Étape | Ce qui est vérifié | En cas d'échec |
|---|---|---|
| Avant le tracé | la police que les périphériques utiliseront réellement : Arial ou Helvetica | arrêt, avec la marche à suivre pour installer Arial |
| Le graphique, `nature_check()` | largeur et hauteur ; texte de 5–7 pt, exposants et indices compris ; lettres de panneau en minuscules grasses 8 pt ; pas de quadrillage ; lignes d'axe et graduations sur les axes continus ; pas de texte coloré ; paires rouge–vert qu'un lecteur daltonien ne distingue pas (simulation) ; échelles arc-en-ciel ; lignes retirées du graphique ; étiquettes hors de la figure | FAIL : rien n'est enregistré |
| | épaisseurs de trait 0,25–1 pt ; titres d'axes avec majuscule initiale et unités ; palette Okabe–Ito ; taille des points | WARN : signalé, ne bloque pas |
| Le PDF rendu, `save_nature()` | polices Arial ou Helvetica, incorporées en TrueType ; chaque mot entre 5 et 7 pt (lettres de panneau 8 pt) ; aucun mot superposé ; rien de coupé au bord ; aucun mot traversé par une ligne, une courbe, un point ou un cadre ; vrais signes moins, pas des traits d'union | rien n'est enregistré |

Extrait de `showcase_demo.R` après les mauvaises modifications (les 12 autres lignes passent) :

```
Nature check: bad  (89 x 60 mm)
 check           status  detail
 Text floor      FAIL    smallest glyph 4.0 pt (min 5; plotmath scripts count at 70%)
 Axes and grid   FAIL    gridlines drawn: panel.grid.major.x, panel.grid.major.y
 Palette         WARN    outside Okabe-Ito and its tints: #E41A1C, #2CA02C
 Red-green pair  FAIL    red/orange and green not distinguishable for colour-blind readers: #E41A1C/#2CA02C (colour-blind distance 5)
BLOCKED: Figure fails the Nature spec: fix the FAIL rows above before saving.
```

Les vérifications testent des règles mesurables. Elles ne peuvent pas dire si les statistiques sont justes, si la
figure répond à votre question ni si elle est belle : regardez donc l'aperçu PNG. Règles et sources :
[docs/nature-rules.md](docs/nature-rules.md).

## Données Excel

Les scripts de données lisent les classeurs Excel (.xlsx, .xlsm, .xls) aussi bien que les fichiers CSV.

1. **Rangez la feuille :** une ligne d'en-tête en haut (noms courts, pas de cellules fusionnées), puis une ligne par observation (une souris, un patient, un échantillon) et une colonne par variable ; pas de ligne de totaux ni de notes ; uniquement des nombres dans les colonnes numériques (`0.05`, pas `<0.05` ni `5%`).
2. **Pointez le script vers le classeur :** `DATA_FILE <- "~/Desktop/results.xlsx"`. La première feuille est utilisée ; ajoutez `SHEET <- "Tumours"` (ou un numéro) pour une autre, et `SKIP <- 1` si une ligne de titre surmonte l'en-tête. Le script écrit cette feuille dans un CSV temporaire, retire les lignes et colonnes vides, écrit les dates sous la forme `2026-12-07`, et s'arrête avec un conseil si la feuille ou l'en-tête semble incorrect. Les modes R et SQL lisent alors le même tableau.
3. **Réglez les noms de colonnes en haut et cliquez sur *Source*.**

Pour garder une copie CSV, ou vérifier d'abord un classeur, ouvrez [`tools/excel_to_csv.R`](tools/excel_to_csv.R), réglez `EXCEL_FILE` et cliquez sur *Source* : il écrit un CSV par feuille à côté du classeur et signale les noms de colonne répétés et le texte dans les colonnes numériques. Avec la skill, vous pouvez donner le classeur lui-même à Claude.
**Autres tableaux.** Un CSV enregistré par un Excel européen (points-virgules, virgules décimales, texte Windows) ou le « CSV UTF-8 » d'Excel se lisent correctement sans réglage. Un tableau avec une colonne par groupe ou par temps (`Control`, `Treated`, …) est empilé par `WIDE_COLS <- c("Control", "Treated")` : le script a alors deux colonnes, `group` et `value`, à nommer dans ses réglages. `COLOURS <- c("#1B9E77", "#D95F02", "#7570B3")` remplace les couleurs dans l'ordre des séries (ou par nom : `COLOURS <- c(blue = "#1B9E77")`) ; une paire rouge–vert ou une échelle arc-en-ciel reste refusée. `GROUP_COLOURS <- c(Control = "grey50", Treated = "#D55E00")` donne à des groupes nommés leur propre couleur, dans la légende, les courbes ou points et les cases du schéma de ce groupe ; un nom qui n'est pas un groupe arrête le script et liste les groupes.

## Adapter une figure existante

- **Code ggplot2 :** collez-le dans le bloc marqué de [`tools/adapt_existing_ggplot.R`](tools/adapt_existing_ggplot.R), réglez la taille et cliquez sur *Source*. Le script déplace le titre dans la légende, applique le thème Nature, affine les traits, réduit points et étiquettes, remplace jusqu'à sept couleurs de catégories par des couleurs lisibles par les daltoniens et lance toutes les vérifications.
- **Python (matplotlib ou seaborn) :** donnez le code à Claude ; la skill le traduit en ggplot2 (en gardant la lecture des données et les statistiques), puis l'adapte de la même façon en signalant ce qui n'a pas pu être repris.
- **Seulement une image (PNG, JPG, capture) :** elle ne peut pas être modifiée de façon fiable, et les revues ne l'autorisent pas. Redessinez-la à partir des données avec le modèle correspondant.

## Assembler plusieurs figures en une

1. Lancez d'abord chaque script de figure dans le même dossier : chacun enregistre aussi sa figure sous `nature_figures/<nom>.rds`.
2. Ouvrez [`tools/combine_panels.R`](tools/combine_panels.R), listez ces fichiers dans `PANELS`, disposez-les avec `LAYOUT` (une lettre par figure, une ligne par rangée, p. ex. `"AB\nCC"` ; `#` laisse un vide), puis cliquez sur *Source*.

Les panneaux sont renumérotés a, b, c… (une figure qui avait déjà des panneaux a–c garde une lettre par panneau), la figure assemblée est vérifiée comme les autres, et un brouillon de légende est formé à partir des légendes des panneaux. Un panneau qui manque de place est refusé plutôt que comprimé. Les schémas qui dessinent leurs lettres dans le dessin (modèle épidémique, Gillespie, isomorphisme de graphes) les gardent : placez-les en premier ou corrigez les lettres.

## Outils

| Fichier | Rôle |
|---|---|
| [`tools/excel_to_csv.R`](tools/excel_to_csv.R) | Convertit chaque feuille d'un classeur Excel en CSV et vérifie la structure (les scripts de figure lisent aussi les .xlsx directement) |
| [`tools/adapt_existing_ggplot.R`](tools/adapt_existing_ggplot.R) | Met votre propre figure ggplot2 aux normes de Nature |
| [`tools/combine_panels.R`](tools/combine_panels.R) | Assemble des figures faites par plusieurs scripts en une figure à plusieurs panneaux |
| [`tools/run_tests.R`](tools/run_tests.R), [`tools/audit_pdf.R`](tools/audit_pdf.R), [`tools/make_gallery.sh`](tools/make_gallery.sh) | Pour la maintenance : les tests, l'audit du PDF et la galerie |

## Chemins sous Windows

Une barre oblique inverse seule dans un chemin R arrête le script avant toute vérification. Utilisez des barres
obliques, `"C:/data/my_file.csv"`, ou collez le chemin dans `r"( )"`, comme dans `r"(C:\data\my_file.csv)"`. Chaque
script de données le rappelle dans son en-tête.

## Tests

Depuis la racine du dépôt, `Rscript tools/run_tests.R` exécute chaque cas dans un dossier vide avec
`Rscript --vanilla` :

- chaque exemple, dans les deux modes quand il les a, avec des données sources et un SVG identiques en R et en SQL ;
- des figures volontairement défectueuses, qui doivent toutes être bloquées, et des figures délicates mais
  correctes, qui doivent toutes passer ;
- les modèles, qui doivent s'arrêter proprement sans entrée et passer sur des entrées synthétiques marquées « pas des
  données » ;
- des figures en mode document, vérifiées par rapport aux limites du mode document.

Dernière exécution : [results/results.md](results/results.md), 386 vérifications sur 386 réussies.

## Avis sur les données

Les scripts s'exécutent sur votre ordinateur. Ils lisent les fichiers de données que vous indiquez (ou un jeu de
démonstration intégré) et aucun autre, écrivent leurs résultats dans `nature_figures/` dans le répertoire de travail
de R et n'envoient vos données nulle part. Au premier lancement, ils téléchargent depuis CRAN (`cloud.r-project.org`)
les paquets R manquants ; CRAN voit ces demandes de téléchargement, pas vos données. Le mode SQL exécute DuckDB dans
le processus R. Quand vous utilisez la compétence dans Claude, tout ce que vous lui donnez (données, noms de colonnes,
messages) est envoyé à Anthropic selon les conditions de votre compte Claude ; ce projet ne connaît pas d'autres
détails de conservation que les politiques publiées par Anthropic.

## État et limites

- **macOS :** la suite de tests passe, 386 vérifications sur 386 (R 4.5.2, Apple silicon). L'auteur l'a aussi testé à la main dans RStudio le 2026-12-07 (heure du Centre des États-Unis) : les nouveaux exemples en mode R et SQL, le mode document, une figure qui doit être refusée et la skill dans Claude.
- **Windows :** un utilisateur a suivi les étapes et enregistré une figure ; la suite de tests n'a pas été exécutée
  sous Windows.
- **Linux :** non testé. Beaucoup de systèmes Linux n'ont pas Arial ; le kit s'arrête alors avant de tracer et
  explique comment l'installer.
- **Non couvert :** graphiques interactifs ou web, autres langages de tracé, images générées par IA. Les séquences
  d'acides aminés demandent une police à chasse fixe, que l'audit du PDF refuse.
- **Autres types de figures :** [docs/figure-catalogue.md](docs/figure-catalogue.md) en liste 119, dont beaucoup ne
  sont pas encore dans le menu. Demandez quand même : la compétence nomme le type le plus proche qu'elle sait tracer.

## Plan du dépôt

| Chemin | Contenu |
|---|---|
| [`skill/data2fig/`](skill/data2fig) | La compétence Claude : `SKILL.md`, le kit et les modèles |
| [`docs/`](docs) | Menu des figures, règles et sources, catalogue des figures |
| [`examples/`](examples) | Un script à coller dans RStudio par figure, construit par [`build.sh`](build.sh) |
| [`src/`](src) | Le kit et les sources des figures (modifiez-les, puis lancez `./build.sh`) |
| [`gallery/`](gallery) | Figures rendues : aperçu PNG et PDF |
| [`tests/`](tests), [`tools/`](tools), [`results/`](results) | Cas de test, le programme qui les exécute et les derniers résultats |
| [`setup.R`](setup.R), [`CLAUDE.md`](CLAUDE.md) | Installation unique des paquets ; notes pour modifier le code avec Claude Code |

## Crédits

- Règles des figures : le guide des figures de *Nature*. Couleurs : la palette d'Okabe et Ito, avec la simulation de
  la vision des couleurs de Machado, Oliveira et Fernandes (2009). Jeux de données de démonstration : les paquets R
  que chaque exemple nomme dans son en-tête.
- Conçu, spécifié et testé par Yuhan Su ; code écrit avec Claude Code.

## Licence

MIT : voir [LICENSE](LICENSE).
