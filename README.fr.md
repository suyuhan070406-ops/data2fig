# data2fig

[English](README.md) · [中文](README.zh-CN.md) · [Español](README.es.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Français](README.fr.md)

*Traduction de la version anglaise ([README.md](README.md)), qui fait foi.*

data2fig est une skill de Claude qui transforme vos données, ou la description d'un diagramme, en **un seul script R**. Collez le script dans RStudio et appuyez sur *Source* : il trace une figure conforme à la norme de figures de *Nature* (89 ou 183 mm de large, Arial de 5–7 pt, lettres de panneau en gras de 8 pt, couleurs que les lecteurs daltoniens distinguent, PDF et SVG modifiables), la vérifie selon ces règles et **n'enregistre rien si une règle échoue**.
L'étape de données s'écrit en R ou, en mode SQL, en DuckDB SQL ; les deux donnent la même figure. Un mode document imprime la même figure en plus grand pour les devoirs, rapports et thèses.

| Figure de données | Figure de biologie | Schéma d'algorithme |
|---|---|---|
| ![Nuage de points avec droites ajustées](gallery/scatter_regression.png) | ![Courbes de survie](gallery/survival.png) | ![Coloration de graphe](gallery/graph_colouring.png) |

**[Menu des figures : 77 types de figures dans 74 scripts d'exemple, chacun avec une image et une demande à copier →](docs/figure-menu.md)**

## Démarrage rapide

**Avec Claude.** Ajoutez la skill une seule fois : copiez le dossier [`skill/data2fig`](skill/data2fig) dans `~/.claude/skills/` (Claude Code), ou importez-le comme skill personnalisée, un `.zip` du dossier (application Claude). Le zip prêt à l'emploi est `data2fig-skill.zip`, dans la [dernière version](https://github.com/suyuhan070406-ops/data2fig/releases/latest). Changements de chaque version : [CHANGELOG.md](CHANGELOG.md).

1. **Envoyez une demande**, par exemple :
   ```
   Fais une figure Nature avec data2fig.
   Données : tumours.csv (colonnes : mouse, group, day, volume_mm3)
   Message : les souris traitées développent des tumeurs plus petites que les témoins.
   Mode : SQL. Largeur : une colonne (89 mm).
   ```
   S'il manque quelque chose, ou si vous dites seulement « fais-moi une figure Nature », la skill affiche le menu des figures et pose les questions restantes. Quand elle peut lire votre fichier, elle le vérifie d'abord (colonnes, n par groupe, valeurs manquantes), dit quel type de figure elle a choisi et pourquoi, et n'invente jamais de données.
2. **Vous obtenez** un script `.R` (sous forme de fichier quand c'est possible, sinon un bloc de code à coller) et une réponse qui se termine par les lignes exactes à modifier en haut.
3. **Ouvrez-le dans RStudio et appuyez sur *Source*.** Les fichiers apparaissent dans `nature_figures/`, dans le répertoire de travail de R ; si une règle échoue, le script la nomme et n'enregistre rien.

**Sans IA.** Le script est à vous et vous pouvez le réutiliser. Il vous faut R et RStudio. Les tests ont tourné sous R 4.5.2 ; les données de démonstration des manchots (penguins) des étapes 2–4 sont fournies avec R 4.5 ou plus récent. Les scripts installent les paquets manquants depuis le CRAN au premier lancement, qui est donc plus long ; [`setup.R`](setup.R) installe tout d'un coup et vérifie Arial et le périphérique PDF.

1. **Un diagramme :** ouvrez [`examples/logic_recursion_tree.R`](examples/logic_recursion_tree.R) et appuyez sur *Source*.
2. **Une figure de données, mode R :** ouvrez [`examples/data_scatter_regression_r_or_sql.R`](examples/data_scatter_regression_r_or_sql.R) et appuyez sur *Source*. `DATA_FILE <- NULL` utilise les données de démonstration intégrées ; pointez `DATA_FILE` vers un autre CSV aux mêmes colonnes pour utiliser les vôtres.
3. **La même figure, mode SQL :** près du début, remplacez `MODE <- "r"` par `MODE <- "sql"` et appuyez de nouveau sur *Source*. DuckDB prépare maintenant les données ; la figure et les données sources sont identiques (octet pour octet ; les tests le vérifient pour chaque exemple avec données).
4. **Voyez-le refuser :** [`examples/showcase_demo.R`](examples/showcase_demo.R) enregistre une figure correcte, puis la modifie avec des couleurs rouge–vert, un texte de 4 pt et des lignes de grille. Le kit bloque la figure modifiée et nomme chaque règle enfreinte.

## Ce qu'elle peut tracer

77 types de figures dans 74 scripts d'exemple. Chaque nom ouvre son script (collez-le dans RStudio et appuyez sur *Source*) ; le [menu des figures](docs/figure-menu.md) ajoute pour chacune une image et une demande à copier.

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

- **Avec ou sans données.** Les modèles de données (`data_`, `bio_`, `byod_`) fonctionnent en mode R ou en mode SQL. Les modèles `math_` et `logic_` sont réservés à R et n'ont besoin d'aucune donnée : vous fixez en haut du script les équations, la liste d'arêtes ou le contenu du diagramme, car il n'y a pas d'étape de données que SQL pourrait faire.
- **Tout est calculé.** Tout est calculé (méthode de Newton, Runge–Kutta d'ordre quatre, courbes de niveau zéro sur une grille, chemins augmentants, algorithmes de Hierholzer et de Tarjan, recherche par retour sur trace) et la légende dit comment et pourquoi le résultat tient. Vérifier dV/dt sur une grille appuie un argument de Lyapunov, mais ne remplace pas la preuve ; le modèle épidémique est déterministe, ce n'est pas une prévision.
- **Apportez vos propres données.** Un blot, une micrographie, un résultat d'enrichissement ou un diagramme de diffraction ne s'inventent pas ; les quatre modèles `byod_` n'ont donc pas de données de démonstration : tant que vous n'avez pas indiqué vos fichiers en haut, ils s'arrêtent avant de tracer, énumèrent les fichiers nécessaires et n'écrivent rien. Il leur faut : gel ou blot, l'image non recadrée (PNG ou TIFF), un tableau des pistes, les cadres des bandes en pixels et votre échelle de taille (ladder) ; planche de microscopie, un CSV énumérant un fichier image par canal et la taille du pixel en µm ; enrichissement, le tableau de résultats écrit par votre outil (le script ne lance aucun test) ; XRD, votre diagramme (`.xy` ou `.csv`) et une liste de pics ou un paramètre de maille cubique. Les modèles d'image recadrent, disposent et étiquettent vos images brutes et appliquent une seule plage d'affichage linéaire à toute l'image ; ils ne font aucune autre modification de pixels.
- **De la structure, pas des différences entre groupes.** Les modèles de réseau, d'homologie persistante, de Mapper et de motif spatial répondent à des questions de structure (démos : le réseau d'interactions de protéines de levure ; cellules amacrines on et off de la rétine de lapin ; la persistance est calculée avec Ripser). La persistance et Mapper décrivent la forme et ne font aucun test de signification ; le modèle spatial donne des tests de Monte-Carlo. Les légendes disent ce qui a été calculé.

## Vos données et réglages

Chaque script commence par un court bloc de réglages. Ne modifiez que celui-là et indiquez-y les noms de colonnes et les titres d'axes. Les réglages que vous pouvez changer :

| Réglage | Ce qu'il fait |
|---|---|
| `MODE` | `"r"` ou `"sql"` : l'étape de données est écrite en R ou en DuckDB SQL (même figure) |
| `DATA_FILE` | votre fichier CSV ou Excel (.xlsx, .xlsm, .xls) ; `NULL` utilise les données de démonstration intégrées |
| `SHEET`, `SKIP` | Excel seulement : la feuille (un nom comme `"Tumours"` ou un numéro ; la première par défaut) et le nombre de lignes de titre au-dessus de l'en-tête (`SKIP <- 1`) |
| `WIDE_COLS` | pour un tableau à une colonne par groupe ou par temps : `WIDE_COLS <- c("Control", "Treated")` l'empile en deux colonnes, `group` et `value`, que vous nommez ensuite dans les réglages |
| `COLOURS` | vos propres couleurs dans l'ordre des séries, `c("#1B9E77", "#D95F02", "#7570B3")`, ou par nom, `c(blue = "#1B9E77")` ; une paire rouge–vert ou une échelle arc-en-ciel reste refusée |
| `GROUP_COLOURS` | une couleur pour un groupe nommé, `c(Control = "grey50", Treated = "#D55E00")`, dans sa légende, ses courbes ou points et les cases du diagramme ; les vérifications restent actives ; un nom qui n'est pas un groupe arrête le script et énumère les groupes |
| `UNIT_COL` | points avec boîte, raincloud, dose–réponse, nuage de points avec régression, barres d'erreur x–y, barres groupées, Michaelis–Menten : la colonne qui nomme l'unité expérimentale quand plusieurs lignes en viennent (`"mouse_id"` pour 100 cellules par souris) : les lignes sont moyennées par unité, le test et n comptent donc des unités, pas des lignes ; `"none"` confirme que chaque ligne est indépendante. Si elle n'est pas définie et qu'une colonne nommée comme un identifiant se répète dans un groupe, le script s'arrête et demande (D2F-E3003) |
| `TARGET <- "document"` | texte plus grand pour les rapports et thèses (Mode document, ci-dessous) |

- **Laissez tout ce qui est sous les réglages tel quel.** Quand Claude écrit un script, il termine sa réponse par les lignes exactes à modifier.
- **Tableau propre.** Une ligne d'en-tête en haut (noms courts, pas de cellules fusionnées), puis une ligne par observation (une souris, un patient, un échantillon) et une colonne par variable ; pas de lignes de totaux ni de notes ; seulement des nombres dans les colonnes numériques (`0.05`, pas `<0.05` ni `5%`). Pour une feuille Excel, le script l'écrit dans un CSV temporaire, supprime les lignes et colonnes vides, écrit les dates sous la forme `2026-12-07` et s'arrête avec un conseil si la feuille ou l'en-tête semble incorrect ; les modes R et SQL lisent ensuite le même tableau.
- **Les formats CSV sont détectés.** Un CSV enregistré par un Excel européen (points-virgules, virgules décimales, texte Windows), le « CSV UTF-8 » d'Excel, un CSV avec marque d'ordre des octets (BOM) et un fichier séparé par des tabulations sont lus correctement sans aucun réglage. Les fichiers compressés (`.csv.gz`, `.tsv.gz`) aussi.
- **Chemins Windows.** Une simple barre oblique inverse dans un chemin R arrête le script avant qu'aucune vérification puisse s'exécuter. Utilisez des barres obliques, `"C:/data/my_file.csv"`, ou placez le chemin dans `r"( )"`, comme dans `r"(C:\data\my_file.csv)"`. Chaque script de données le rappelle dans son en-tête.

### Mode document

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

## Outils

| Fichier | Rôle |
|---|---|
| [`tools/excel_to_csv.R`](tools/excel_to_csv.R) | Convertit chaque feuille d'un classeur Excel en CSV et vérifie la structure (les scripts de figure lisent aussi les .xlsx directement) |
| [`tools/adapt_existing_ggplot.R`](tools/adapt_existing_ggplot.R) | Met votre propre figure ggplot2 aux normes de Nature |
| [`tools/combine_panels.R`](tools/combine_panels.R) | Assemble des figures faites par plusieurs scripts en une figure à plusieurs panneaux |
| [`tools/run_tests.R`](tools/run_tests.R), [`tools/audit_pdf.R`](tools/audit_pdf.R), [`tools/make_gallery.sh`](tools/make_gallery.sh) | Pour la maintenance : les tests, l'audit du PDF et la galerie |

Pour garder une copie CSV d'un classeur, ou pour le vérifier d'abord, ouvrez [`tools/excel_to_csv.R`](tools/excel_to_csv.R), renseignez `EXCEL_FILE` et appuyez sur *Source* : il écrit un CSV par feuille à côté du classeur et signale les noms de colonnes répétés et le texte dans les colonnes numériques. Avec la skill, vous pouvez donner le classeur lui-même à Claude.

### Adapter une figure existante

- **Code ggplot2 :** collez-le dans le bloc repéré de [`tools/adapt_existing_ggplot.R`](tools/adapt_existing_ggplot.R), fixez la taille et appuyez sur *Source*. Le script déplace le titre dans la légende, applique le thème Nature, affine les lignes, réduit les points et les étiquettes, remplace jusqu'à sept couleurs discrètes par des couleurs sûres pour le daltonisme et lance toutes les vérifications.
- **Python (matplotlib ou seaborn) :** donnez le code à Claude ; la skill le traduit en ggplot2 (en gardant votre lecture des données et vos statistiques), l'adapte de la même façon et vous dit ce qui n'a pas pu être repris.
- **Seulement une image (PNG, JPG, capture d'écran) :** elle ne peut pas être modifiée de façon fiable et les revues ne l'acceptent pas. Redessinez-la à partir des données avec le modèle correspondant.

### Assembler plusieurs figures en une

1. Lancez d'abord chaque script de figure, dans le même dossier : chaque script enregistre aussi sa figure sous `nature_figures/<nom>.rds`.
2. Ouvrez [`tools/combine_panels.R`](tools/combine_panels.R), énumérez ces fichiers dans `PANELS` et disposez-les dans `LAYOUT` (une lettre par figure, une ligne par rangée, p. ex. `"AB\nCC"` ; `#` laisse un vide), puis appuyez sur *Source*.

Les panneaux sont relettrés a, b, c … (une figure qui avait déjà des panneaux a–c garde une lettre par panneau), la figure combinée est vérifiée comme n'importe quelle autre et une légende provisoire est assemblée à partir des légendes des panneaux eux-mêmes. Un panneau qui reçoit trop peu de place est refusé plutôt que comprimé. Les diagrammes qui dessinent leurs lettres à l'intérieur du dessin (modèle épidémique, Gillespie, isomorphisme de graphes) gardent ces lettres : placez-les en premier, ou modifiez les lettres.

### Ligne de commande, Docker et codes d'erreur

[`skill/data2fig/scripts/data2fig.R`](skill/data2fig/scripts/data2fig.R) s'exécute depuis un terminal sous macOS, Linux et Windows (`Rscript skill/data2fig/scripts/data2fig.R <commande>`) :

| Commande | Ce qu'elle fait |
|---|---|
| `doctor` | Vérifie cet ordinateur : version de R, paquets, Arial et un périphérique PDF qui incorpore les polices |
| `verify SCRIPT.R` | Refuse un script dont le kit a été modifié ou qui redéfinit une fonction ou une règle du kit |
| `audit FIGURE.pdf` | Vérifie un PDF terminé avec le kit de confiance, hors du script qui l'a produit (taille, polices, tailles de texte, chevauchements, signes moins), et qu'aucun fichier n'a changé depuis son fichier de provenance |
| `render SCRIPT.R [DONNÉES]` | Vérifie, exécute le script dans un dossier temporaire vide, audite ses PDF et ne copie les fichiers dans `nature_figures/` qu'après tout cela ; le rapport laisse les statistiques comme un point distinct, à examiner par une personne |
| `reproduce SCRIPT.R PROVENANCE.json [DONNÉES]` | Relance le script et compare octet par octet le SVG et les données sources aux fichiers enregistrés |

[`Dockerfile`](Dockerfile) installe les mêmes outils dans un environnement isolé : pas de réseau, données en lecture seule, un seul dossier accessible en écriture, pas de root, limites de CPU, de mémoire et de durée ([docs/docker.md](docs/docker.md)). Chaque message d'arrêt commence par un code comme `D2F-E2001` (une colonne manque) ; [le tableau des codes](skill/data2fig/references/error-codes.md) explique chacun et ce qu'il faut faire.

L'image publiée `ghcr.io/suyuhan070406-ops/data2fig` ne demande aucune construction ; elle ne contient pas Arial (sa licence en interdit la redistribution), vous montez donc votre propre dossier de polices en lecture seule ([docs/docker.md](docs/docker.md)). Sans Docker, [`renv.lock`](renv.lock) enregistre les versions exactes des paquets utilisées pour les tests (R 4.5.2) : `renv::restore()` les installe dans une bibliothèque du projet.

## Comment chaque script se vérifie lui-même

Chaque script contient le même kit, [`src/kit.R`](src/kit.R), et vérifie en cinq étapes :

| Étape | Ce qui est vérifié | En cas d'échec |
|---|---|---|
| Avant le tracé | la police que les périphériques utiliseront réellement : Arial ou Helvetica | arrêt, avec la marche à suivre pour installer Arial |
| Le graphique, `nature_check()` | largeur et hauteur ; texte de 5–7 pt, exposants et indices compris ; lettres de panneau en minuscules grasses 8 pt ; pas de quadrillage ; lignes d'axe et graduations sur les axes continus ; pas de texte coloré ; paires rouge–vert qu'un lecteur daltonien ne distingue pas (simulation) ; échelles arc-en-ciel ; lignes retirées du graphique ; étiquettes hors de la figure | FAIL : rien n'est enregistré |
| | épaisseurs de trait 0,25–1 pt ; titres d'axes avec majuscule initiale et unités ; palette Okabe–Ito ; taille des points | WARN : signalé, ne bloque pas |
| Le PDF rendu, `save_nature()` | polices Arial ou Helvetica, incorporées en TrueType ; chaque mot entre 5 et 7 pt (lettres de panneau 8 pt) ; aucun mot superposé ; rien de coupé au bord ; aucun mot traversé par une ligne, une courbe, un point ou un cadre ; vrais signes moins, pas des traits d'union | rien n'est enregistré |
| Les données sources, `write_source()` | chaque tableau de lignes individuelles (une par observation) est comparé à votre fichier par le kit lui-même : aucune valeur modifiée ou inventée, et aucune ligne complète omise sauf si le script dit pourquoi avec `exclude_rows(n, "raison")` ; le résultat va dans le registre de provenance | D2F-E4006 : les fichiers de la figure sont supprimés |
| Les statistiques, `check_assumptions()`, `p_family()` | après un test t, une ANOVA ou une régression : normalité des résidus (Shapiro–Wilk) et égalité des variances (Brown–Forsythe) ; plusieurs valeurs P pour une même question, ajustées (Holm par défaut) | signalé dans la légende et le registre de provenance ; ne bloque jamais, une personne décide |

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

## Fichiers produits

Tout est écrit dans `nature_figures/`, dans le répertoire de travail de R :

- **La figure :** `<nom>.pdf` (vectoriel, Arial intégrée, texte modifiable ; le fichier à soumettre), `.svg`, `.png` (aperçu à 600 dpi) et `.tiff` (300 dpi, pour les Extended Data).
- **`<nom>_legend.txt` :** une légende provisoire construite à partir des valeurs calculées : n, le test et le P exact, intervalles de confiance à 95 % quand une estimation est donnée, et les lignes exclues pour valeurs manquantes.
- **`<nom>_alt_text.txt` :** une courte description de la figure pour les lecteurs d'écran et les systèmes de soumission des revues.
- **`<nom>_source_data.csv` :** les nombres tracés (les modes R et SQL donnent des fichiers identiques octet pour octet).
- **`<nom>.rds` :** l'objet figure, pour assembler des figures.
- **`<nom>_provenance.json` :** comment les fichiers ont été produits : le nom du fichier de données et son empreinte SHA-256 (MD5 avec R antérieur à 4.5), l'empreinte de chaque fichier de la figure, les versions de R et des paquets, la version du kit et l'heure. Écrit seulement quand toutes les vérifications passent.

La console affiche un tableau de vérifications : chaque règle avec PASS, WARN ou FAIL et la valeur mesurée. Un seul FAIL arrête le script avant l'enregistrement.

## Tests et état

Depuis la racine du dépôt, `Rscript tools/run_tests.R` exécute chaque cas dans un dossier vide avec `Rscript --vanilla` : tous les exemples, dans les deux modes quand ils en ont, avec des données sources identiques en R et en SQL et un SVG exigé ; des figures volontairement fausses, qui doivent toutes être bloquées, et des figures délicates mais correctes, qui doivent toutes passer ; les modèles, qui doivent s'arrêter proprement sans entrée et réussir sur des entrées synthétiques étiquetées « not data » ; et des figures en mode document, vérifiées par rapport aux limites du document. Dernière exécution : [results/results.md](results/results.md), 463 vérifications sur 463 réussies.

- **macOS :** la suite de tests passe, 463 vérifications sur 463 (R 4.6.2, Apple silicon). L'auteur l'a aussi testé à la main dans RStudio le 2026-12-07 (heure du Centre des États-Unis) : les nouveaux exemples en mode R et SQL, le mode document, une figure qui doit être refusée et la skill dans Claude.
- **Windows :** la suite de tests passe, 463 vérifications sur 463, sur [GitHub Actions](.github/workflows/tests.yml) (Windows Server, version actuelle de R). Un utilisateur a aussi suivi les étapes à la main et enregistré une figure.
- **Linux :** la suite de tests passe, 463 vérifications sur 463, sur [GitHub Actions](.github/workflows/tests.yml) (Ubuntu, version actuelle de R, Arial installée). Beaucoup de systèmes Linux n'ont pas Arial ; le kit s'arrête alors avant de tracer et explique comment l'installer.
- **Docker :** [un workflow séparé](.github/workflows/docker.yml) construit l'image et, sans réseau, avec des données en lecture seule et sans root, vérifie l'environnement, dessine, audite et reproduit une figure, et confirme qu'un script qui affaiblit une règle est refusé. Il passe.
- **Benchmark sur données réelles :** 8 demandes sur des jeux de données publiés, traitées trois fois par Claude avec la skill et trois fois sans elle ([benchmark/](benchmark/README.md)). Sous macOS, les 48 scripts ont tourné ; l'audit PDF indépendant a validé 24 figures sur 24 avec la skill et 0 sur 24 sans elle (19 sur 24 si les polices incorporées n'étaient pas exigées). Sous Linux, un script avec la skill s'est arrêté parce qu'une étiquette ajoutée à la main par l'agent avait perdu Arial ; le kit 2.5.1 corrige cela. Les deux bras ont bien traité les mesures répétées à chaque fois ; seul le bras avec la skill a signalé les lignes exclues. La skill coûte environ 50 % de tokens de plus par figure. Résultats : [macOS](results/benchmark.md), [Linux](results/benchmark_linux.md).
- **Utilisateurs indépendants :** aucun pour l'instant. Le protocole, les critères et le formulaire sont dans [docs/user-trial.md](docs/user-trial.md) ; les rapports seront listés dans [results/user-trials.md](results/user-trials.md).
- **Test de mutation :** [`tools/mutation_test.R`](tools/mutation_test.R) désactive tour à tour chacune des 27 règles du kit et exécute les figures cassées exprès ; chacune doit être arrêtée par la règle [indiquée pour elle](tests/broken/expected_rules.csv), de sorte qu'une règle qui cesse de fonctionner est remarquée. Les 27 mutants sont remarqués ([results/mutation.md](results/mutation.md)). La première exécution n'en remarquait que 12 sur 24 : deux couches de vérification se masquaient et huit règles n'avaient pas de test ; les nouveaux cas ont comblé ces lacunes.
- **Non couvert :** graphiques interactifs ou web, autres langages de tracé, images générées par IA. Les séquences d'acides aminés demandent une police à chasse fixe, que l'audit du PDF refuse.
- **Autres types de figures :** [docs/figure-catalogue.md](docs/figure-catalogue.md) en liste 119, dont beaucoup ne sont pas encore dans le menu. Demandez quand même : la skill nomme le type le plus proche qu'elle sait tracer.

## Avis sur les données

Les scripts s'exécutent sur votre ordinateur. Ils lisent les fichiers de données que vous indiquez (ou un jeu de
démonstration intégré) et aucun autre, écrivent leurs résultats dans `nature_figures/` dans le répertoire de travail
de R et n'envoient vos données nulle part. Au premier lancement, ils téléchargent depuis CRAN (le dépôt configuré dans R, sinon `cloud.r-project.org`)
les paquets R manquants ; CRAN voit ces demandes de téléchargement, pas vos données. Le mode SQL exécute DuckDB dans
le processus R. Quand vous utilisez la skill dans Claude, tout ce que vous lui donnez (données, noms de colonnes,
messages) est envoyé à Anthropic selon les conditions de votre compte Claude ; ce projet ne connaît pas d'autres
détails de conservation que les politiques publiées par Anthropic.

**Les scripts sont du code.** Un script de figure est du code R ordinaire qui s'exécute avec les droits de votre utilisateur : lisez-le avant de l'exécuter, comme tout code écrit par une IA. Pour vérifier que le kit du script (les règles et les vérifications) n'a pas été modifié et qu'aucune ligne ne redéfinit une règle, lancez `Rscript skill/data2fig/scripts/data2fig.R verify votre_script.R`. Le fichier de provenance note le nom du fichier de données, pas son dossier. Pour exécuter un script isolé de votre ordinateur, utilisez l'image Docker ([docs/docker.md](docs/docker.md)).

## Plan du dépôt

| Chemin | Contenu |
|---|---|
| [`skill/data2fig/`](skill/data2fig) | La skill Claude : `SKILL.md`, le kit et les modèles |
| [`docs/`](docs) | Menu des figures, règles et sources, catalogue des figures |
| [`examples/`](examples) | Un script à coller dans RStudio par figure, construit par [`build.sh`](build.sh) |
| [`src/`](src) | Le kit et les sources des figures (modifiez-les, puis lancez `./build.sh`) |
| [`gallery/`](gallery) | Figures rendues : aperçu PNG et PDF |
| [`tests/`](tests), [`tools/`](tools), [`results/`](results) | Cas de test, le programme qui les exécute et les derniers résultats |
| [`setup.R`](setup.R), [`CLAUDE.md`](CLAUDE.md) | Installation unique des paquets ; notes pour modifier le code avec Claude Code |
| [`Dockerfile`](Dockerfile), [`docs/docker.md`](docs/docker.md) | L'environnement isolé (pas de réseau, données en lecture seule) |
| [`renv.lock`](renv.lock), [`tools/mutation_test.R`](tools/mutation_test.R) | Versions exactes des paquets ; le test de mutation des vérifications |
| [`benchmark/`](benchmark/README.md) | Benchmark sur données réelles contre Claude sans la skill : tâches, scripts, évaluateur |

## Crédits

- Règles des figures : le guide des figures de *Nature*. Couleurs : la palette d'Okabe et Ito, avec la simulation de
  la vision des couleurs de Machado, Oliveira et Fernandes (2009). Jeux de données de démonstration : les paquets R
  que chaque exemple nomme dans son en-tête.
- Conçu, spécifié et testé par Yuhan Su ; code écrit avec Claude Code.
- Pour citer data2fig, utilisez **Cite this repository** sur la page GitHub (généré à partir de [CITATION.cff](CITATION.cff)).

## Licence

MIT : voir [LICENSE](LICENSE).
