# Localize the static reports without modifying the underlying estimates.
localize_report <- local({
  labels <- r"---(DSIR Field Kit|DSIR 工具包|Boîte à outils DSIR
Country summary|国别摘要|Résumé par pays
Report set|报告目录|Sommaire
Health profile|卫生概况|Profil sanitaire
SDG 3.2|可持续发展目标 3.2|Cible 3.2 des ODD
Mortality|死亡率|Mortalité
Country reports|国别报告|Rapports par pays
Country health profile|国家卫生概况|Profil sanitaire du pays
Offline example|离线示例|Exemple hors ligne
Western Pacific Region|西太平洋区域|Région du Pacifique occidental
African Region|非洲区域|Région africaine
South-East Asia Region|东南亚区域|Région de l’Asie du Sud-Est
European Region|欧洲区域|Région européenne
Eastern Mediterranean Region|东地中海区域|Région de la Méditerranée orientale
Region of the Americas|美洲区域|Région des Amériques
Immunization, child survival and tuberculosis|免疫接种、儿童生存与结核病|Vaccination, survie de l’enfant et tuberculose
Overview|概览|Aperçu
Data availability|数据可用性|Données disponibles
Immunization|免疫接种|Vaccination
Child survival|儿童生存|Survie de l’enfant
Tuberculosis|结核病|Tuberculose
Sources & data|来源与数据|Sources et données
National estimates|全国估计值|Estimations nationales
Five indicators at a glance|五项指标概览|Cinq indicateurs clés
Latest available|最新数据|Dernières valeurs
Common year|共同年份|Année commune
No common year|无共同年份|Aucune année commune
Indicator|指标|Indicateur
Year|年份|Année
Estimate|估计值|Estimation
Reported interval|来源报告的区间|Intervalle publié
Trend from 2015|2015 年以来的趋势|Tendance depuis 2015
Measles, second dose|麻疹疫苗第二剂|Rougeole, 2ᵉ dose
coverage (%)|接种覆盖率（%）|couverture (%)
Not provided|未提供|Non communiqué
DTP, third dose|百白破疫苗第三剂|DTC, 3ᵉ dose
Under-five mortality|5 岁以下儿童死亡率|Mortalité des moins de 5 ans
per 1,000 live births|每千名活产儿|pour 1 000 naissances vivantes
Neonatal mortality|新生儿死亡率|Mortalité néonatale
Tuberculosis incidence|结核病发病率|Incidence de la tuberculose
per 100,000 people per year|每年每 10 万人口|pour 100 000 habitants par an
The year selector applies only to this table. Each miniature trend uses its own scale. Select an indicator for its full series.|年份切换只影响本表。每张迷你趋势图使用独立的刻度。选择指标可查看完整序列。|Le choix de l’année concerne uniquement ce tableau. Chaque mini-graphique a sa propre échelle. Sélectionnez un indicateur pour voir la série complète.
Which years have data?|哪些年份有数据？|Pour quelles années dispose-t-on de données ?
Observation year|观测年份|Année d’observation
Blue cells indicate an available estimate. A dash marks a missing year in this extract.|蓝色表示有估计值，短横线表示本次提取的数据中该年缺失。|Les cases bleues indiquent une estimation disponible. Un tiret signale une année sans estimation dans cet extrait.
Vaccination coverage|疫苗接种覆盖率|Couverture vaccinale
· Coverage (%)|· 接种覆盖率（%）|· Couverture (%)
MCV2 measures coverage by the locally recommended age. DTP3 measures third-dose coverage among one-year-olds. These measures describe different vaccination schedules.|MCV2 表示在当地建议年龄前已接种第二剂含麻疹成分疫苗的儿童比例。DTP3 表示 1 岁儿童中已接种第三剂百白破疫苗的比例。两项指标对应不同的接种程序。|Le MCV2 mesure la couverture de la deuxième dose de vaccin antirougeoleux à l’âge recommandé localement. Le DTP3 mesure la couverture de la troisième dose du vaccin diphtérie-tétanos-coqueluche chez les enfants d’un an. Ces deux indicateurs suivent des calendriers vaccinaux différents.
Age changed|接种年龄有变|Changement d’âge
Age code|年龄代码|Code d’âge
Check the changing MCV2 age before comparing years.|比较不同年份前，请先核对 MCV2 的接种年龄变化。|Avant de comparer les années, vérifiez les changements d’âge pour le MCV2.
Mortality in early life|儿童早期死亡率|Mortalité en début de vie
Under five years · per 1,000 live births|5 岁以下 · 每千名活产儿|Moins de 5 ans · pour 1 000 naissances vivantes
First 28 days · per 1,000 live births|出生后前 28 天 · 每千名活产儿|28 premiers jours · pour 1 000 naissances vivantes
Shading shows the bounds supplied with the estimates, where available. Changes in point estimates alone do not establish statistical significance.|若来源提供了估计区间，阴影表示其上下限。仅凭点估计的变化无法判断差异是否具有统计学意义。|La zone ombrée indique les bornes fournies avec les estimations, lorsqu’elles sont disponibles. La variation des seules estimations ponctuelles ne suffit pas à établir la signification statistique.
Estimated TB incidence|估计的结核病发病率|Incidence estimée de la tuberculose
Annual incidence per 100,000 population|每 10 万人口年发病数|Incidence annuelle pour 100 000 habitants
This indicator measures estimated incidence. Counts of TB notifications are a different measure.|本指标反映估计发病率。结核病报告病例数属于另一项指标。|Cet indicateur mesure l’incidence estimée. Le nombre de cas de tuberculose notifiés constitue une autre mesure.
No data|无数据|Aucune donnée
No estimate returned for this period.|此期间未返回估计值。|Aucune estimation pour cette période.
MCV2 has no estimate for this period.|此期间没有 MCV2 估计值。|Aucune estimation du MCV2 pour cette période.
Incidence data unavailable|无发病率数据|Données d’incidence indisponibles
The selected source returned no national estimate for this period. This gap gives no information about the level of incidence.|所选来源未提供此期间的全国估计值。不能根据数据缺失推断发病率高低。|La source choisie ne fournit aucune estimation nationale pour cette période. Cette absence de données ne renseigne pas sur le niveau de l’incidence.
Inspect the underlying estimates|查看原始估计值|Consulter les estimations de base
Expand an indicator to see annual values, population selection and retrieval time in UTC. A dash means that a value or bound is unavailable. Source links require internet access and may return revised values or additional population groups.|展开指标可查看年度数值、所选人群和数据获取时间（UTC）。短横线表示数值或区间界限缺失。访问来源链接需要联网，返回的数值可能已修订，也可能包含其他人群。|Dépliez un indicateur pour consulter les valeurs annuelles, la population retenue et l’heure d’extraction en UTC. Un tiret indique une valeur ou une borne indisponible. Les liens vers les sources nécessitent Internet et peuvent donner accès à des révisions ou à d’autres groupes de population.
WHO/UNICEF estimates by the locally recommended age. Unit: coverage (%).|世卫组织和联合国儿童基金会按当地建议接种年龄估算。单位为接种覆盖率（%）。|Estimations de l’OMS et de l’UNICEF à l’âge recommandé localement. Couverture exprimée en pourcentage.
Access source data ↗|访问源数据 ↗|Accéder aux données sources ↗
Lower|下限|Borne inférieure
Upper|上限|Borne supérieure
UNICEF Data Warehouse, WHO/UNICEF estimates of national immunization coverage (WUENIC), 2025 revision ·|联合国儿童基金会数据仓库，世卫组织和联合国儿童基金会的国家免疫接种覆盖率估计值（WUENIC），2025 年修订版 ·|Entrepôt de données de l’UNICEF, estimations OMS/UNICEF de la couverture vaccinale nationale (WUENIC), révision de 2025 ·
WHO/UNICEF estimates among one-year-olds. Unit: coverage (%).|世卫组织和联合国儿童基金会对 1 岁儿童的估计值。单位为接种覆盖率（%）。|Estimations de l’OMS et de l’UNICEF chez les enfants d’un an. Couverture exprimée en pourcentage.
Both sexes, under five years, all wealth groups. Unit: per 1,000 live births.|5 岁以下儿童，男女合计，所有财富组。按每千名活产儿计。|Enfants de moins de 5 ans, les deux sexes et tous les niveaux de richesse confondus. Taux pour 1 000 naissances vivantes.
UNICEF Data Warehouse, UN Inter-agency Group for Child Mortality Estimation (UN IGME) ·|联合国儿童基金会数据仓库，联合国儿童死亡率估算机构间小组（UN IGME）·|Entrepôt de données de l’UNICEF, Groupe interorganisations des Nations Unies pour l’estimation de la mortalité juvénile (UN IGME) ·
Both sexes, days 0–27. Unit: per 1,000 live births.|出生后 0 至 27 天，男女合计。按每千名活产儿计。|Nouveau-nés de 0 à 27 jours, les deux sexes confondus. Taux pour 1 000 naissances vivantes.
Estimated annual incidence, all ages. Unit: per 100,000 people per year.|所有年龄组的估计年发病率。按每年每 10 万人口计。|Incidence annuelle estimée, tous âges confondus. Taux pour 100 000 habitants par an.
The World Bank: World Development Indicators: Global Tuberculosis Report, World Health Organization (WHO) ·|世界银行《世界发展指标》，世界卫生组织（WHO）《全球结核病报告》·|Banque mondiale, Indicateurs du développement dans le monde, Rapport mondial sur la tuberculose de l’Organisation mondiale de la Santé (OMS) ·
CC BY 4.0 with World Bank dataset terms|CC BY 4.0 及世界银行数据集条款|CC BY 4.0 et conditions de la Banque mondiale relatives aux données
How this profile was prepared|本概况的编制方法|Méthode de préparation du profil
National estimates are aligned by year. Lines break at gaps. Values are rounded for display. Charts and summaries are derived from the series above.|全国估计值按年份对齐。折线在数据缺失处断开。显示值经过四舍五入。图表与摘要均依据上述序列生成。|Les estimations nationales sont alignées par année. Les courbes s’interrompent aux années manquantes. Les valeurs affichées sont arrondies. Les graphiques et les résumés reposent sur les séries ci-dessus.
UNICEF Data Warehouse · WHO/UNICEF national immunization estimates (WUENIC), 2025 revision, and UN IGME child mortality estimates ·|联合国儿童基金会数据仓库 · 世卫组织和联合国儿童基金会的国家免疫接种覆盖率估计值（WUENIC），2025 年修订版，以及 UN IGME 的儿童死亡率估计值 ·|Entrepôt de données de l’UNICEF · Estimations OMS/UNICEF de la couverture vaccinale nationale (WUENIC), révision de 2025, et estimations de la mortalité des enfants de l’UN IGME ·
The World Bank: World Development Indicators: Global Tuberculosis Report, World Health Organization (WHO). SH.TBS.INCD, WDI updated 11 November 2026 ·|世界银行《世界发展指标》，世界卫生组织（WHO）《全球结核病报告》。SH.TBS.INCD，世界发展指标于 2026 年 11 月 11 日更新 ·|Banque mondiale, Indicateurs du développement dans le monde, Rapport mondial sur la tuberculose de l’Organisation mondiale de la Santé (OMS). SH.TBS.INCD, mise à jour des WDI du 11 novembre 2026 ·
and|及|et
World Bank dataset terms|世界银行数据集条款|Conditions de la Banque mondiale relatives aux données
. Retain these credits and terms when sharing.|。分享时请保留上述来源署名和条款。|. Conservez ces mentions et conditions lors du partage.
Outline data from|边界轮廓数据来源|Contours géographiques fournis par
Back to overview ↑|返回概览 ↑|Retour à l’aperçu ↑
Reports|报告|Rapports
Country outline|国家轮廓图|Contour du pays
Report sections|报告章节|Sections du rapport
/ Country reports|/ 国别报告|/ Rapports par pays
Compare immunization, child survival and tuberculosis by year.|按年度比较免疫接种、儿童生存和结核病指标。|Comparez les indicateurs de vaccination, de survie des enfants et de tuberculose par année.
Progress towards SDG 3.2|可持续发展目标 3.2 的进展|Progrès vers la cible 3.2 des ODD
Check current estimates against both thresholds and explore a 2030 scenario.|将当前估计值与两项阈值对照，查看 2030 年的情景推算。|Comparez les estimations actuelles aux deux seuils et explorez un scénario pour 2030.
Mortality analysis|死亡率分析|Analyse de la mortalité
Child survival and uncertainty bounds. The offline extract has child mortality probabilities only. A live run can also request age-specific death rates.|儿童生存与不确定性区间。离线数据只包含儿童死亡概率，联网运行时还可以查询分年龄死亡率。|Survie des enfants et bornes d’incertitude. L’extrait hors ligne contient uniquement les probabilités de décès des enfants. Une requête en ligne permet aussi d’obtenir les taux de mortalité par âge.
Reproduce this selection|复现本次分析|Reproduire cette sélection
From the profile folder, run|在 profile 文件夹中运行|Dans le dossier profile, exécutez
Keep these files together. A later live query can revise historical values. Check source terms before sharing results.|请将这些文件放在一起。以后联网查询时，历史数值可能已修订。分享结果前请核对来源的使用条款。|Conservez ces fichiers ensemble. Une requête ultérieure peut renvoyer des valeurs historiques révisées. Vérifiez les conditions des sources avant de partager les résultats.
Observations|观测数据|Observations
Target calculations|目标计算结果|Calculs des cibles
Run record|运行记录|Journal d’exécution
Back to top ↑|返回顶部 ↑|Haut de page ↑
Mortality in early life and across ages|儿童早期及各年龄段死亡率|Mortalité en début de vie et aux différents âges
These child mortality rates describe the probability of dying before a specified age, expressed per 1,000 live births. Neonatal deaths are included in under-five deaths.|这些儿童死亡率表示在特定年龄前死亡的概率，按每千名活产儿计。5 岁以下儿童死亡包括新生儿死亡。|Ces taux expriment la probabilité de décéder avant un âge donné, pour 1 000 naissances vivantes. Les décès néonatals sont inclus dans les décès avant 5 ans.
Before age five|5 岁前|Avant 5 ans
First 28 days|出生后前 28 天|28 premiers jours
Shading marks source bounds. Gaps interrupt the lines. Differences in point estimates alone cannot establish a significant change.|阴影表示数据来源提供的区间。折线在数据缺失处断开。仅凭点估计的差异无法判断变化是否显著。|La zone ombrée indique les bornes publiées. Les courbes s’interrompent aux années manquantes. Les différences entre les seules estimations ponctuelles ne permettent pas de conclure à une évolution significative.
Show annual estimates and bounds|查看年度估计值和区间|Voir les estimations annuelles et leurs bornes
Under five|5 岁以下|Moins de 5 ans
Neonatal|新生儿|Nouveau-nés
Age-specific mortality|分年龄死亡率|Mortalité par âge
What does the age schedule imply?|分年龄死亡率能说明什么？|Que révèle le profil de mortalité par âge ?
The offline extract has child mortality probabilities only. A live run can also request age-specific death rates.|离线数据只包含儿童死亡概率。联网运行时还可以查询分年龄死亡率。|L’extrait hors ligne contient uniquement les probabilités de décès des enfants. Une requête en ligne permet aussi d’obtenir les taux de mortalité par âge.
Life expectancy and age standardization require a full age schedule. The two child mortality probabilities cannot supply it.|计算预期寿命和进行年龄标准化需要完整的分年龄死亡率，仅有两项儿童死亡概率并不足够。|Le calcul de l’espérance de vie et la standardisation selon l’âge exigent des taux pour tous les groupes d’âge. Les deux probabilités de décès des enfants ne suffisent pas.
For an online run from the profile folder, use|要联网运行，请在 profile 文件夹中执行|Pour une requête en ligne, exécutez dans le dossier profile
. Coverage varies by country and year.|。数据覆盖情况因国家和年份而异。|. La couverture varie selon le pays et l’année.
Sources and reuse|来源与再利用|Sources et réutilisation
Check the two national series|核对两项全国数据序列|Vérifier les deux séries nationales
Adapted from UN IGME child mortality estimates through the UNICEF Data Warehouse under|改编自联合国儿童基金会数据仓库中的 UN IGME 儿童死亡率估计值，遵循|Adaptation des estimations de la mortalité des enfants produites par l’UN IGME, disponibles dans l’entrepôt de données de l’UNICEF sous licence
. This analysis selects national series, aligns years, rounds displays and derives comparisons. Source estimates can change.|。本分析选取全国序列，按年份对齐，对显示值进行四舍五入并计算比较结果。来源估计值可能修订。|. Cette analyse sélectionne les séries nationales, aligne les années, arrondit les valeurs affichées et calcule les écarts. Les estimations initiales peuvent être révisées.
Open|打开|Ouvrez
for full precision, missing years and source links. A dash means unavailable.|可查看未四舍五入的数值、缺失年份和来源链接。短横线表示无数据。|pour consulter les valeurs non arrondies, les années manquantes et les liens vers les sources. Un tiret indique une donnée indisponible.
Child mortality per 1,000 live births|儿童死亡率，按每千名活产儿计|Mortalité des enfants pour 1 000 naissances vivantes
How far are the two child survival targets?|距离两项儿童生存目标还有多远？|Où en est-on par rapport aux deux cibles de survie de l’enfant ?
SDG 3.2 sets two thresholds for 2030. Compare the latest point estimate for each indicator with its own threshold, then examine the pace of change.|可持续发展目标 3.2 为 2030 年设定了两个阈值。先将每个指标的最新点估计与相应阈值对照，再查看变化速度。|La cible 3.2 des ODD fixe deux seuils pour 2030. Comparez la dernière estimation ponctuelle de chaque indicateur au seuil correspondant, puis examinez le rythme d’évolution.
Indicator 3.2.1|指标 3.2.1|Indicateur 3.2.1
Indicator 3.2.2|指标 3.2.2|Indicateur 3.2.2
At the fitted pace, the 2030 value would be|若延续拟合的年变化速度，2030 年每千名活产儿的估计死亡数将为|Au rythme estimé par régression, le taux en 2030 serait de
per 1,000 live births, above the threshold.|，高于阈值。|pour 1 000 naissances vivantes, au-dessus du seuil.
per 1,000 live births, at or below the threshold.|，等于或低于阈值。|pour 1 000 naissances vivantes, au niveau du seuil ou en dessous.
The fitted trend and the endpoint calculation point in opposite directions. Inspect the annual series before quoting a single pace.|拟合趋势与仅用首尾年份计算的变化方向相反。引用单一变化速度前请先检查年度序列。|La tendance estimée par régression et le calcul fondé sur les deux extrémités de la série indiquent des évolutions opposées. Examinez la série annuelle avant de citer un seul taux.
Dots show estimates. Solid lines join consecutive years. The dashed line extends the fitted annual pace from the latest observation. The panels use separate scales.|圆点表示估计值，实线连接连续年份。虚线从最近一次观测值出发，按拟合的年度变化速度延伸。两张图分别使用各自的刻度。|Les points représentent les estimations. Les traits pleins relient les années consécutives. Les pointillés prolongent le rythme annuel estimé à partir de la dernière observation. Les deux graphiques utilisent des échelles distinctes.
The 2030 values are conditional scenarios. They do not express a probability of reaching a target. See the|2030 年数值是有条件的情景推算，不能表示达标概率。请查阅|Les valeurs de 2030 correspondent à des scénarios conditionnels. Elles ne donnent pas la probabilité d’atteindre une cible. Consultez le
mortality report|死亡率报告|rapport sur la mortalité
for the reported uncertainty bounds.|了解数据来源提供的不确定性区间。|pour connaître les bornes d’incertitude publiées.
Annual change|年度变化|Variation annuelle
How fast would the rates need to fall?|每年需要下降多少？|À quel rythme les taux devraient-ils diminuer ?
Latest year|最近年份|Dernière année
Fitted pace|拟合年降幅|Baisse annuelle estimée
Endpoints only|仅用首尾年份|Première et dernière années
Required to 2030|到 2030 年所需年降幅|Baisse annuelle requise d’ici 2030
Each percentage describes a relative change per year. A negative reduction means an increase. A zero required reduction means that holding the latest level would meet the numerical threshold.|百分比表示每年的相对变化。降幅为负表示数值上升。所需降幅为零表示维持最新水平即可达到数值阈值。|Chaque pourcentage décrit une variation relative annuelle. Une baisse négative indique une hausse. Si la baisse requise est nulle, le maintien du dernier niveau suffit pour respecter le seuil.
How to reproduce these calculations|如何复现计算|Comment reproduire ces calculs
DSIR::aarr() fits log(rate) against calendar year using every observed year. The annual reduction is 1 − exp(slope). The endpoint method uses only the first and last positive rates when the entire series is positive.|DSIR::aarr() 使用所有有观测值的年份，将死亡率的自然对数对日历年份做线性回归。年降幅为 1 − exp(斜率)。当整个观测序列的死亡率均为正值时，首尾法只使用首年和末年的死亡率。|DSIR::aarr() ajuste le logarithme du taux en fonction de l’année civile pour toutes les années observées. La baisse annuelle vaut 1 − exp(pente). Si tous les taux observés sont positifs, la méthode des extrémités ne retient que le premier et le dernier.
From the latest rate r in year y, set n = 2030 − y. The scenario is r × (1 − fitted reduction)ⁿ. When r exceeds the threshold T, the required reduction is 1 − (T / r)^(1 / n). Calculations use unrounded rates and reductions as fractions.|设最近一年 y 的死亡率为 r，令 n = 2030 − y。情景推算值为 r × (1 − 拟合年降幅)ⁿ。若 r 高于阈值 T，所需年降幅为 1 − (T / r)^(1 / n)。计算时使用未四舍五入的死亡率，降幅以小数表示。|Soit r le dernier taux observé, en année y, et n = 2030 − y. Le scénario donne r × (1 − baisse annuelle estimée)ⁿ. Si r dépasse le seuil T, la baisse requise vaut 1 − (T / r)^(1 / n). Les calculs utilisent les taux non arrondis et les baisses sous forme de fractions.
No missing years are filled. A gap between observations does not change calendar time. These calculations omit sampling and model uncertainty. Short windows and revisions can change the result.|不填补缺失年份。即使中间缺少观测值，经过的日历年数也不变。计算未纳入抽样和模型不确定性。较短的时间窗口或数据修订都可能影响结果。|Les années manquantes ne sont pas imputées. Les lacunes ne modifient pas la durée écoulée. Le calcul ne tient pas compte de l’incertitude liée à l’échantillonnage ou au modèle. Une courte période ou une révision peut modifier le résultat.
Benchmarks from|阈值来源|Seuils tirés du document
United Nations, Goal 3, target 3.2|联合国可持续发展目标 3，具体目标 3.2|Nations Unies, objectif 3, cible 3.2
. These are local comparisons with the thresholds. Download|。本报告在本地将估计值与阈值进行比较。下载|. Les comparaisons avec les seuils sont calculées localement. Télécharger
Observed point estimates and 2030 comparison|观测年份的点估计与 2030 年对照|Estimations ponctuelles et comparaison pour 2030
Annual rates of reduction|年下降率|Taux annuels de réduction
UNICEF Data Warehouse · World Bank WDI|联合国儿童基金会数据仓库 · 世界银行世界发展指标|Entrepôt de données de l’UNICEF · Indicateurs du développement dans le monde de la Banque mondiale
UNICEF Data Warehouse and World Bank WDI|联合国儿童基金会数据仓库与世界银行世界发展指标|Entrepôt de données de l’UNICEF et Indicateurs du développement dans le monde de la Banque mondiale
UN IGME via UNICEF Data Warehouse|UN IGME，经由联合国儿童基金会数据仓库获取|UN IGME via l’entrepôt de données de l’UNICEF
Retrieved|获取时间|Extraction du
Intervals|区间|Intervalles
Source note in English|来源说明英文原文|Note originale en anglais)---"
  rows <- strsplit(strsplit(labels, "\n", fixed = TRUE)[[1]], "|", fixed = TRUE)
  stopifnot(all(lengths(rows) == 3L))
  keys <- vapply(rows, "[", "", 1L)
  stopifnot(!anyDuplicated(keys))
  dictionaries <- list(zh = setNames(vapply(rows, "[", "", 2L), keys),
                       fr = setNames(vapply(rows, "[", "", 3L), keys))
  parts <- c("Country health profile", "Health profile", "Country reports", "SDG 3.2",
             "Mortality", "Offline example", keys[10:15], "National estimates",
             "Data availability", "Immunization", "Child survival", "Tuberculosis incidence",
             "Tuberculosis", "Sources & data", "Measles, second dose", "DTP, third dose",
             "Under-five mortality", "Neonatal mortality", "Common year",
             "UNICEF Data Warehouse · World Bank WDI", "UNICEF Data Warehouse and World Bank WDI",
             "UN IGME via UNICEF Data Warehouse", "Retrieved")
  stopifnot(all(parts %in% keys))
  function(doc, lang, code, country) {
    if (lang == "en") return(doc)
    stopifnot(lang %in% names(dictionaries))
    tr <- function(zh, fr) if (lang == "zh") zh else fr
    dict <- dictionaries[[lang]]
    original <- sub(" · [^·]+ · DSIR$", "", xml_text(xml_find_first(doc, "//head/title")))
    nodes <- xml_find_all(doc, "//head/title/text()|//body//text()[not(ancestor::style or ancestor::code or ancestor::script)]")
    aria <- xml_find_all(doc, "//*[@aria-label]")
    raw <- c(xml_text(nodes), xml_attr(aria, "aria-label"))
    core <- trimws(gsub("[[:space:]\u00a0]+", " ", raw, perl = TRUE))
    notes <- grepl("^(Some UN IGME|The UN IGME estimates|The most recent official national estimates|The State Statistics Service of Ukraine)", core)
    translated <- unname(dict[core])
    dynamic <- is.na(translated) & grepl("[a-zA-Z]", core) & !notes
    x <- core[dynamic]
    change <- function(pattern, zh, fr) {
      x <<- gsub(pattern, tr(zh, fr), x, perl = TRUE)
    }
    change("Latest estimates by year · ", "按年份列出的最新估计值 · ", "Dernières estimations par année · ")
    change("\\(([0-9]) of 5\\)", "（5 项中有 \\1 项）", "(\\1 sur 5)")
    change("No year has estimates for all five indicators[.]", "没有任何一年同时具备全部五项指标的估计值。", "Aucune année ne couvre les cinq indicateurs.")
    change("No estimates for (.+?)[.]", "\\1暂无估计值。", "Aucune estimation disponible pour cet indicateur — \\1.")
    change("([0-9]+) is the latest year with all five estimates[.] Trends in this table end in ([0-9]+)[.]",
           "五项估计值均有数据的最近年份为 \\1 年。表中趋势截至 \\2 年。",
           "La dernière année couvrant les cinq estimations est \\1. Les tendances du tableau s’arrêtent en \\2.")
    change("([0-9]+) of ([0-9]+) indicator–year combinations have an estimate[.] Missing values are never counted as zero[.]",
           "在 \\2 个指标与年份的组合中，\\1 个有估计值。缺失值不计为零。",
           "Sur \\2 combinaisons d’indicateur et d’année, \\1 disposent d’une estimation. Une valeur manquante ne compte jamais comme zéro.")
    change("([0-9]+) of ([0-9]+) indicator-years have a point estimate[.]",
           "\\2 个指标与年份的组合中有 \\1 个具备点估计值。", "Une estimation ponctuelle existe pour \\1 combinaisons d’indicateur et d’année sur \\2.")
    change("The latest year with all five indicators is ([0-9]+)[.]", "五项指标均有数据的最近年份为 \\1 年。", "La dernière année couvrant les cinq indicateurs est \\1.")
    change("The five indicators have no common year[.]", "五项指标没有共同年份。", "Les cinq indicateurs n’ont aucune année en commun.")
    for (direction in c("rose", "fell")) {
      change(paste0("(DTP3|MCV2) coverage ", direction, " from ([0-9.]+%) in (....) to ([0-9.]+%) in (....)[.]"),
             paste0("\\1 覆盖率从 \\3 年的 \\2 ", if (direction == "rose") "升" else "降", "至 \\5 年的 \\4。"),
             paste0("La couverture par le \\1 ", if (direction == "rose") "a augmenté" else "a diminué", ", passant de \\2 en \\3 à \\4 en \\5."))
    }
    change("(DTP3|MCV2) coverage was ([0-9.]+%) in both (....) and (....)[.]", "\\1 覆盖率在 \\3 年和 \\4 年均为 \\2。", "La couverture par le \\1 était de \\2 en \\3 et en \\4.")
    change("(DTP3|MCV2) coverage was ([0-9.]+%) in (....)[.]", "\\3 年的 \\1 覆盖率为 \\2。", "La couverture par le \\1 était de \\2 en \\3.")
    change("(Under-five mortality|Neonatal mortality) was estimated at (.*?) per 1,000 live births in (....)[.]",
           "\\3 年的\\1估计为每 1,000 名活产儿 \\2 例。", "\\1 — estimation de \\2 pour 1 000 naissances vivantes en \\3.")
    change("Neonatal deaths are included in under-five mortality[.]", "5 岁以下儿童死亡人数包括新生儿死亡人数。", "La mortalité des moins de 5 ans inclut les décès néonatals.")
    change("^(.+) per 100,000 people in (....)$", "\\2 年每 100,000 人 \\1 例", "\\1 pour 100 000 habitants en \\2")
    change("The source supplied no interval[.]", "来源未提供区间。", "La source ne fournit pas d’intervalle.")
    change("The previous estimate was (.+) in (....)[.]", "上一次估计值为 \\2 年的 \\1。", "L’estimation précédente était de \\1 en \\2.")
    change("^(....) available$", "\\1 年有数据", "\\1 — données disponibles")
    change("^(....) missing$", "\\1 年缺失", "\\1 — données manquantes")
    change("^In (....) the estimate was$", "\\1 年的估计值为", "En \\1, l’estimation était de")
    change("per 1,000 live births[.] Reported bounds were (.+) to (.+)[.]",
           "（每 1,000 名活产儿）。来源报告的区间为 \\1 至 \\2。", "pour 1 000 naissances vivantes. Les bornes publiées étaient de \\1 et \\2.")
    change("Both sexes, under five years, all wealth groups[.]", "男女合计，5 岁以下，所有财富组。", "Les deux sexes, moins de 5 ans, tous niveaux de richesse confondus.")
    change("Both sexes, days 0–27[.]", "男女合计，出生后第 0–27 天。", "Les deux sexes, de 0 à 27 jours.")
    change("Above the threshold of (.+) per 1,000 live births[.]", "高于每 1,000 名活产儿 \\1 例的阈值。", "Au-dessus du seuil de \\1 pour 1 000 naissances vivantes.")
    change("At or below the threshold of (.+) per 1,000 live births[.]", "等于或低于每 1,000 名活产儿 \\1 例的阈值。", "Au niveau ou en dessous du seuil de \\1 pour 1 000 naissances vivantes.")
    change("Rates per 1,000 live births[.] Horizontal line at (.+)[.]", "每 1,000 名活产儿的死亡数。水平线位于 \\1。", "Taux pour 1 000 naissances vivantes. Ligne horizontale à \\1.")
    change("([0-9]+) observed years in (....–....) [.] The last estimate precedes the requested end year (....) in this extract[.]",
           "\\2 年间有 \\1 个年份有观测值。本次提取的最后一个估计值早于指定的截止年份 \\3 年。",
           "\\1 années observées sur la période \\2. Dans cet extrait, la dernière estimation précède l’année de fin demandée (\\3).")
    change("^in ([0-9]{4})$", "\\1 年", "en \\1")
    change(" in ([0-9]{4})", "（\\1 年）", " en \\1")
    for (part in parts) x <- gsub(part, dict[[part]], x, fixed = TRUE)
    x <- gsub(original, country, x, fixed = TRUE)
    translated[dynamic] <- x
    keep <- which(!is.na(translated) & translated != core)
    raw[keep] <- paste0(ifelse(grepl("^[[:space:]]", raw[keep]), " ", ""), translated[keep],
                        ifelse(grepl("[[:space:]]$", raw[keep]), " ", ""))
    ids <- keep[keep <= length(nodes)]
    xml_text(nodes[ids]) <- raw[ids]
    if (length(aria)) xml_attr(aria, "aria-label") <- raw[length(nodes) + seq_along(aria)]
    if (any(notes) && exists("atlas_source_note", mode = "function")) {
      note <- atlas_source_note(code, lang)
      if (!is.na(note)) for (i in which(notes)) {
        block <- xml_parent(nodes[[i]])
        xml_set_attr(block, "lang", "en")
        xml_add_sibling(block, "p", paste(note, dict[["Source note in English"]], "↓"),
                        class = "note", .where = "before")
      }
    }
    style <- xml_find_all(doc, "//style[contains(.,'Interval · ')]")
    if (length(style)) xml_text(style) <- sub("Interval · ", tr("区间 · ", "Intervalle · "), xml_text(style), fixed = TRUE)
    xml_add_child(xml_find_first(doc, "//head"), "style", "
body{overflow-wrap:anywhere}.suite a{white-space:normal}.hero .kicker,.kicker{text-transform:none;letter-spacing:.05em}
.brand div,.brand nav{flex-wrap:wrap}
@media(min-width:900px){.toggle>label{position:static}.toggle label[for=latest],.toggle label[for=common]{width:auto}}
")
    doc
  }
})
