# Build public, script-free slide decks from the published workshop artwork.
make_slides <- function(input, output, lang) {
  stopifnot(length(lang) == 1L, lang %in% c("zh", "fr"))
  tr <- function(zh, fr) if (lang == "zh") zh else fr
  page <- xml2::read_html(input, encoding = "UTF-8", options = c("HUGE", "NONET"))
  sections <- xml2::xml_find_all(page, "//section[contains(@class, 'slide')]")
  ids <- xml2::xml_attr(sections, "id")
  figures <- xml2::xml_find_all(page, "//section//img")
  src <- xml2::xml_attr(figures, "data-src")
  src[is.na(src)] <- xml2::xml_attr(figures, "src")[is.na(src)]
  shape <- xml2::xml_attr(xml2::xml_find_first(page, "//section//svg[@class='country']/path"), "d")
  stopifnot(length(ids) == 19L, !anyDuplicated(ids), all(grepl("^[a-z0-9-]+$", ids)),
            length(src) == 2L, all(grepl("^data:image/png;base64,[a-zA-Z0-9+/=]+$", src)),
            !is.na(shape), grepl("^[MZL0-9,. ]+$", shape),
            !length(xml2::xml_find_all(page, "//aside[contains(@class, 'notes')]")))

  p <- function(x, cls = "") paste0('<p class="', cls, '">', x, "</p>")
  ask <- function(x) p(x, "ask")
  credit <- function(x) p(x, "credit")
  pair <- function(a, b, c, d) paste0('<div class="pair"><div><h3>', a, "</h3>", p(b),
                                     "</div><div><h3>", c, "</h3>", p(d), "</div></div>")
  steps <- function(...) paste0("<ol>", paste0("<li>", c(...), "</li>", collapse = ""), "</ol>")
  plot_img <- function(i, alt) paste0('<img src="', src[i], '" alt="', alt, '">')
  mortality <- credit(tr("资料改编自 UN IGME，取自 UNICEF Data Warehouse，2026 年 12 月 19 日。CC BY 3.0 IGO。",
                         "Données adaptées des estimations du Groupe interorganisations des Nations Unies pour l’estimation de la mortalité juvénile (UN IGME), via UNICEF Data Warehouse, le 19 décembre 2026. CC BY 3.0 IGO."))
  vaccination <- credit(tr("资料改编自世卫组织与联合国儿童基金会的 WUENIC 2025 年修订版，取自 UNICEF Data Warehouse。CC BY 3.0 IGO。",
                           "Données adaptées des estimations OMS/UNICEF (WUENIC), révision 2025, via UNICEF Data Warehouse. CC BY 3.0 IGO."))
  aarr <- credit(tr("DSIR 1.0.0 · 年均下降率（AARR）", "DSIR 1.0.0 · Taux annuel moyen de réduction (AARR)"))
  label <- tr("DSIR 实作课", "Atelier DSIR")
  title <- tr("5 岁以下儿童死亡率如何变化？","Comment évolue la mortalité des moins de cinq ans ?")
  link <- function(i, text) paste0('<a href="#', ids[i], '">', text, "</a>")
  card <- function(i, heading, ...) {
    tag <- if (i == 1) "h1" else "h2"
    paste0('<section class="slide s', i, '" id="', ids[i], '" aria-labelledby="t', i, '">',
           '<div class="sheet"><div class="eyebrow">', label, "　/　", sprintf("%02d",i), "　·　19</div>",
           "<", tag, ' id="t', i, '">', heading, "</", tag, ">", paste0(...),
           '<div class="turn">',
           if (i > 1) link(i-1L, tr("← 上一页", "← Précédente")) else tr("上下滑动翻页", "Faites défiler les pages"),
           if (i < 19) link(i+1L, tr("下一页 →", "Suivante →")) else link(1L, tr("返回首页 ↑", "Retour au début ↑")),
           "</div></div></section>")
  }
  slides <- c(
    card(1, title,
         p(tr("用 R 分析菲律宾的年度数据", "Une analyse des données annuelles des Philippines avec R"), "big"),
         '<svg viewBox="49 0 182 212" aria-hidden="true"><path fill="#eaf5f2" fill-rule="evenodd" d="', shape, '"/></svg>'),
    card(2, tr("报告可以写到哪一年？", "Jusqu’à quelle année peut-on aller ?"),
         p(tr("编辑想知道 2015 年以来的变化。文件的最后一行写着 2025 年。你会先检查什么？",
              "La rédaction demande ce qui a changé depuis 2015. La dernière ligne indique 2025. Que vérifiez-vous en premier ?"), "big"),
         pair(tr("第一小时", "Première heure"),
              tr("选定分析时段，计算年均下降率，并用数据支持一句关于菲律宾的结论。",
                 "Choisissez la période, calculez la réduction annuelle moyenne et justifiez une phrase sur les Philippines."),
              tr("拓展练习", "Travaux pratiques complémentaires"),
              tr("核查一段 AI 生成的论述，再用越南数据重复分析。",
                 "Vérifiez une affirmation produite par une IA puis reprenez l’analyse pour le Viet Nam.")),
         ask(tr("打开练习册，运行 <code>lab.R</code> 的 A 段。",
                "Ouvrez le cahier d’exercices et exécutez le bloc A de <code>lab.R</code>."))),
    card(3, tr("这个指标衡量什么？", "Que mesure ce taux ?"),
         p(tr("5 岁以下儿童死亡率表示新生儿在满 5 岁前死亡的概率，按每 1,000 名活产儿计。",
              "La mortalité des moins de cinq ans mesure la probabilité, pour un nouveau-né, de mourir avant son cinquième anniversaire. Elle s’exprime pour 1 000 naissances vivantes."), "big"),
         p(tr("全国数据涵盖男女两性和所有财富组别。估计值由联合国儿童死亡率估算机构间小组（UN IGME）编制。本课使用联合国儿童基金会数据仓库提供的数据。",
              "La série nationale couvre les deux sexes et tous les niveaux de richesse. UN IGME produit ces estimations. L’atelier utilise un extrait de l’entrepôt de données de l’UNICEF.")),
         mortality),
    card(4, tr("哪些年份有可用的估计值？", "Quelles années ont une estimation utilisable ?"),
         p(tr("运行 A 段。把练习册中的菲律宾完整序列与源文件逐年核对。",
              "Exécutez le bloc A. Comparez toute la série des Philippines dans le cahier avec le fichier source.")),
         '<pre><code>phl &lt;- read_country("PHL")
child &lt;- select_series(phl, "CME_MRY0T4")
child[c("year", "estimate", "availability")]</code></pre>',
         p(tr("你能为哪段分析期提供依据？在 B 段填入选定的连续年份并运行。",
              "Quelle période pouvez-vous justifier ? Saisissez les années consécutives choisies dans le bloc B et exécutez-le.")),
         ask(tr("数一数有几个年度估计值。首尾之间经过了多少年？",
                "Combien d’estimations annuelles comptez-vous ? Combien d’années se sont écoulées ?")), mortality),
    card(5, tr("这条序列随时间如何变化？", "Comment la série évolue-t-elle ?"),
         p(tr("菲律宾 5 岁以下儿童死亡率，每 1,000 名活产儿，仅显示点估计。",
              "Philippines. Mortalité des moins de cinq ans pour 1 000 naissances vivantes. Estimations ponctuelles seules.")),
         plot_img(1, tr("菲律宾年度死亡率点估计。练习册列出了对应年份的数值和可用情况。",
                        "Estimations annuelles aux Philippines. Le cahier indique les valeurs disponibles par année.")), mortality),
    card(6, tr("加上估计区间后，有什么不同？", "Que changent les bornes de l’estimation ?"),
         p(tr("菲律宾 5 岁以下儿童死亡率，每 1,000 名活产儿，附各年度估计区间。",
              "Philippines. Mortalité des moins de cinq ans pour 1 000 naissances vivantes, avec les bornes annuelles.")),
         plot_img(2, tr("菲律宾年度死亡率及数据提供方公布的上下限。A 段列出相应数值。",
                        "Estimations des Philippines avec les bornes du producteur. Le bloc A donne leurs valeurs.")), mortality),
    card(7, tr("如何衡量年均变化？", "Comment mesurer la variation annuelle ?"),
         p(tr("DSIR 用小数表示年均下降率（AARR）。在 C 段比较两种方法。",
              "DSIR renvoie le taux annuel moyen de réduction (AARR) sous forme décimale. Comparez deux méthodes dans le bloc C.")),
         pair(tr("回归法", "Régression"), tr("对选定年度估计值取对数，再按年份拟合直线。",
              "Ajustez une droite aux logarithmes des estimations selon l’année."),
              tr("端点法", "Méthode des extrémités"), tr("求出从首个估计值到末个估计值所需的恒定年变化率。",
              "Trouvez le taux annuel constant qui relie la première estimation à la dernière.")),
         '<pre><code># Practise the syntax on a fictional index.
index &lt;- c(80, 77, 79, 75)
DSIR::aarr(2001:2004, index, method = "regression")</code></pre>',
         ask(tr("要公平比较，哪些输入必须保持一致？", "Quelles données faut-il garder identiques pour comparer les méthodes ?")), aarr),
    card(8, tr("怎样核验端点法的结果？", "Comment vérifier le calcul aux extrémités ?"),
         p(tr("给每一年画一道刻度。首尾估计值之间有多少个间隔？",
              "Dessinez une graduation par année. Combien d’intervalles séparent la première estimation de la dernière ?")),
         steps(tr("用末值除以首值，保留原始精度。", "Divisez la dernière valeur par la première, sans arrondir."),
               tr("求出一个年度乘数，使它逐年相乘后得到这个比值。", "Trouvez le facteur annuel qui reproduit ce rapport sur la durée écoulée."),
               tr("把乘数换算成年下降率。四舍五入前先和 DSIR 的结果比较。", "Déduisez le taux annuel de réduction. Comparez-le au résultat de DSIR avant tout arrondi.")),
         ask(tr("年变化率和整个时段的变化有什么区别？", "En quoi le taux annuel diffère-t-il de la variation totale ?"))),
    card(9, tr("写一句编辑能核实的话", "Rédigez une phrase vérifiable"),
         p(tr("菲律宾 5 岁以下儿童死亡率的估计值发生了怎样的变化？",
              "Comment la mortalité estimée des moins de cinq ans a-t-elle évolué aux Philippines ?"), "big"),
         p(tr("说明年份和单位。选一种方法，报告年均下降率。补充一项局限，另起一行注明来源。",
              "Précisez les années et l’unité. Choisissez une méthode et indiquez la réduction annuelle moyenne. Ajoutez une limite et une ligne pour la source.")),
         ask(tr("交换草稿。同伴能追溯每个数字吗？", "Échangez vos textes. Votre binôme peut-il retrouver chaque chiffre ?"))),
    card(10, tr("别人能核实你的结论吗？", "Peut-on vérifier votre conclusion ?"),
         p(tr("读出你的两句话。请同伴找到数据来源，解释年均下降率的含义。",
              "Lisez vos deux phrases à voix haute. Demandez à votre binôme de retrouver la source et d’expliquer le taux annuel.")),
         p(tr("说出一项可能影响读者如何使用结果的局限。",
              "Citez une limite susceptible de modifier l’usage que le lecteur fera de ce résultat.")),
         ask(tr("如果只有 2017 年的估计值上调，两种方法的结果各会怎样变化？",
                "Si seule l’estimation de 2017 augmentait, quel serait l’effet sur chacune des deux méthodes ?")),
         p(tr("提交修改后的文字，另附来源。", "Remettez les phrases révisées avec la source."))),
    card(11, tr("记录为零就是缺失吗？", "Un zéro est-il une donnée manquante ?"),
         p(tr("老挝，含麻疹成分疫苗第二剂（MCV2）接种率，部分年份。",
              "RDP lao. Couverture de la deuxième dose de vaccin à valence rougeole (MCV2), quelques années.")),
         "<table><thead><tr><th>", tr("年份","Année"), "</th><th>", tr("接种率","Couverture"),
         "</th><th>", tr("数据状态","Disponibilité"), "</th></tr></thead><tbody>",
         paste0("<tr><td>", c(2015:2017,2024:2025), "</td><td>", c("NA","NA","0%","54%","58%"),
                "</td><td>", rep(tr(c("缺失","有记录"), c("Manquante","Disponible")), c(2,3)),
                "</td></tr>", collapse = ""), "</tbody></table>",
         ask(tr("运行 E 段。仅凭这份文件，关于 2017 年你能说什么？",
                "Exécutez le bloc E. Que pouvez-vous dire de 2017 à partir de ce seul fichier ?")), vaccination),
    card(12, tr("怎样理解接种率的变化？", "Comment interpréter une variation de couverture ?"),
         p(tr("比较老挝 2024 年和 2025 年的 MCV2 接种率估计值。",
              "Comparez les estimations de la couverture MCV2 en RDP lao en 2024 et en 2025.")),
         pair(tr("百分点", "Points de pourcentage"), tr("两个百分数相差多少？", "Quel écart sépare les deux pourcentages ?"),
              tr("相对变化", "Variation relative"), tr("变化量占初始水平的百分之几？", "Quel pourcentage du niveau initial représente la variation ?")),
         ask(tr("如果从 2017 年开始，两种计算都能做吗？你会向数据提供方询问什么？",
                "Pourriez-vous refaire les deux calculs en partant de 2017 ? Que demanderiez-vous au producteur des données ?")), vaccination),
    card(13, tr("哪些年份最适合回答这个问题？", "Quelle période répond à la question ?"),
         p(tr("编辑想了解菲律宾 5 岁以下儿童死亡率近期的变化。请决定采用哪段时间最合适。",
              "La rédaction demande comment la mortalité des moins de cinq ans a évolué récemment aux Philippines. Choisissez la période la plus pertinente.")),
         p(tr("比较整个分析期和最近连续五年的估计值。两段时间都用相同的回归法。",
              "Comparez la période complète aux cinq estimations annuelles consécutives les plus récentes. Utilisez la même méthode de régression.")),
         ask(tr("在 F 段计算两个下降率之前，先写下选择两个起始年份的理由。",
                "Justifiez chaque année de départ avant de calculer les deux taux dans le bloc F.")), aarr),
    card(14, tr("哪些观测值影响各自的拟合结果？", "Quelles observations influencent chaque ajustement ?"),
         p(tr("在图上标出两段时间，圈出两次计算都用到的估计值。",
              "Indiquez les deux périodes sur le graphique. Marquez les estimations communes aux deux calculs.")),
         pair(tr("整个分析期","Période complète"),
              tr("哪些年份对理解完整序列最重要？","Quelles années comptent le plus dans votre interprétation de toute la série ?"),
              tr("近期","Période récente"),
              tr("哪些观测值不再参与拟合？你的解读有什么变化？","Quelles observations excluez-vous ? En quoi cela change-t-il votre interprétation ?")),
         ask(tr("如果读者在另一份报告里看到不同的下降率，你会如何解释？",
                "Que diriez-vous à une personne qui lit un taux différent dans un autre rapport ?"))),
    card(15, tr("你会发表这段 AI 生成的论述吗？", "Publieriez-vous cette affirmation d’une IA ?"),
         p(tr("以下是为练习虚构的说法。", "Affirmation fictive pour l’exercice."), "flag"),
         p(tr("“2015 年至 2025 年，由于疫苗接种率上升，菲律宾 5 岁以下儿童死亡人数每年以相同的速率下降。”",
              "« De 2015 à 2025, les décès d’enfants de moins de cinq ans aux Philippines ont diminué chaque année à un rythme constant grâce à la hausse de la couverture vaccinale. »"), "big"),
         ask(tr("至少找出四个问题。每项修正都要指出相应的数据行、计算过程或研究局限。",
                "Relevez au moins quatre problèmes. Pour chaque correction, indiquez la ligne de données, le calcul ou la limite de l’étude qui la justifie."))),
    card(16, tr("用越南数据重复分析", "Reprenez l’analyse pour le Viet Nam"),
         p(tr("打开 <code>assignment.R</code>。采用指定时段或练习册中的默认时段。",
              "Ouvrez <code>assignment.R</code>. Utilisez les années attribuées ou la période proposée dans le cahier.")),
         steps(tr("核对国家、单位和各年的估计值是否可用。", "Confirmez le pays, l’unité et la disponibilité des estimations annuelles."),
               tr("计算两种下降率，独立核验端点法的结果。", "Calculez les deux taux et vérifiez séparément le résultat aux extrémités."),
               tr("画出年度估计值和数据提供方公布的上下限。", "Tracez les estimations annuelles et les bornes publiées."),
               tr("写一段不超过 75 词的说明，另起一行注明来源。", "Rédigez au plus 75 mots et ajoutez la source sur une ligne distincte.")),
         ask(tr("提交可运行的 R 脚本、PNG 图和说明文字。", "Remettez un script R exécutable, une image PNG et votre paragraphe."))),
    card(17, tr("同伴能复现你的数字吗？", "Votre binôme peut-il reproduire vos résultats ?"),
         p(tr("交换脚本。运行前先读代码。在 <code>teach</code> 文件夹中新开一个 R 会话。",
              "Échangez vos scripts. Lisez le code avant de l’exécuter. Ouvrez une nouvelle session R dans le dossier <code>teach</code>.")),
         steps(tr("检查脚本是否读取了指定的本地文件，并且只写入新的输出路径。",
                  "Vérifiez que le script lit les fichiers locaux prévus et n’écrit que dans un nouvel emplacement."),
               tr("重新计算两个百分数。核验端点法时，比较未经四舍五入的小数。",
                  "Recalculez les deux pourcentages. Comparez les valeurs décimales non arrondies pour le calcul aux extrémités."),
               tr("核对图中和文字中的年份与单位。", "Comparez les années et les unités du graphique avec celles du texte.")),
         ask(tr("如果结果不同，找出最先出现差异的步骤。", "En cas d’écart, repérez la première étape où les résultats divergent."))),
    card(18, tr("怎样解释两种下降率？", "Comment expliquer les deux taux ?"),
         p(tr("向同伴展示越南的计算过程。指出每个百分数使用的方法。",
              "Présentez votre calcul pour le Viet Nam à votre binôme. Précisez la méthode associée à chaque pourcentage.")),
         steps(tr("哪些数据行影响了各自的下降率？", "Quelles lignes ont influencé chaque taux ?"),
               tr("脚本在哪一步核验了端点法的结果？", "Où le script vérifie-t-il le calcul aux extrémités ?"),
               tr("每年的上下限告诉了你什么？还有什么不确定？", "Que vous apprennent les bornes annuelles ? Que reste-t-il d’incertain ?")),
         ask(tr("修改这段话，让读者能追溯每个数字。", "Révisez le paragraphe pour que chaque chiffre puisse être vérifié."))),
    card(19, tr("下一份国别报告动笔前", "Avant le prochain rapport national"),
         p(tr("下次更新卫生指标之前，你会再次做哪一项检查？",
              "Quelle vérification referez-vous avant d’actualiser un indicateur de santé ?"), "big"),
         p(tr("选一个国家，指明数据序列。说明有依据的分析期、准备采用的方法，以及一个不能由这些数据支持的论断。",
              "Choisissez un pays et nommez la série. Indiquez la période que vous pouvez justifier, votre méthode et une affirmation que les données ne permettent pas d’établir.")),
         ask(tr("保存脚本，一并记录来源和获取日期。", "Enregistrez le script avec la source et la date de consultation.")))
  )
  stopifnot(length(slides) == 19L)
  css <- "
*{box-sizing:border-box}
html{scroll-snap-type:y proximity;scroll-padding-top:3.5rem}
body{margin:0;color:#102f3f;background:#fff;font:clamp(18px,min(2.15vw,3.25vh),32px)/1.42 'Segoe UI','Microsoft YaHei',sans-serif}
.slide{min-height:100vh;min-height:100svh;scroll-snap-align:start;display:grid;align-items:center;border-bottom:1px solid #cbdfdf;padding:3.7rem 5vw 2rem}
.sheet{max-width:1150px;min-width:0;width:100%;margin:auto;position:relative}
.eyebrow,.turn{color:#006c69;font-size:.76em;font-weight:650}
.eyebrow{letter-spacing:.09em;margin-bottom:1.1em;text-transform:uppercase}
h1,h2,h3{margin:0;line-height:1.12;text-wrap:balance}
h1{max-width:63%;font-size:2.5em;letter-spacing:-.035em}
h2{font-size:1.72em;letter-spacing:-.02em}
h3{font-size:1.05em;color:#006c69}
p{margin:.78em 0}.big{font-size:1.25em;line-height:1.32}
.ask{color:#006c69;font-weight:650}.credit{font-size:.72em;color:#47616c}
.flag{font-size:.85em;color:#834500}
.turn{display:flex;align-items:center;justify-content:space-between;gap:1em;margin-top:1.3em;padding-top:.6em;border-top:1px solid #a9c7c7}
.turn a{display:inline-block;color:inherit;text-underline-offset:.2em;padding:.5em 0}
.turn a:focus-visible{outline:3px solid #d5993f;outline-offset:2px}
.pair{display:grid;grid-template-columns:1fr 1fr;gap:1em;margin:.7em 0}
.pair>div{padding:.74em 1em;background:#eaf5f2;border-left:4px solid #006c69}
.pair p{margin:.4em 0 0;font-size:.92em}
pre{background:#edf6f6;margin:.7em 0;padding:.7em 1em;white-space:pre-wrap;overflow-wrap:anywhere;font-size:.88em}
code{font-family:Consolas,monospace}
ol{padding-left:1.35em}li{margin:.48em 0}li::marker{color:#006c69;font-weight:650}
img{display:block;max-width:100%;max-height:45vh;margin:auto;height:auto}
svg{position:absolute;right:0;top:0;width:33%;height:75%}
table{border-collapse:collapse;width:100%;font-variant-numeric:tabular-nums}th,td{text-align:left;border-bottom:1px solid #bcd1d1;padding:.23em .5em}
th{color:#006c69}td:nth-child(2),th:nth-child(2){text-align:right;padding-right:2em}
.s1,.s19{background:#102f3f;color:white}.s9{background:#006c69;color:white}
:is(.s1,.s9,.s19) :is(.eyebrow,.ask,.turn){color:#eaf5f2}.s1 p{max-width:62%}
@media(max-width:720px){
  .slide{padding:3.8rem 6vw 1.5rem;font-size:clamp(16px,4.5vw,21px)}
  h1{max-width:none;font-size:1.9em}.s1 p{max-width:none}
  svg{display:block;position:static;width:100%;height:31svh;margin:1em auto}
  h2{font-size:1.52em}.big{font-size:1.13em}
  .pair{grid-template-columns:1fr;gap:.65em}
  pre{font-size:.79em;padding:.75em}.turn{font-size:.9em}
  table{font-size:.91em}td,th{padding:.4em .2em}td:nth-child(2),th:nth-child(2){padding-right:.5em}
  .credit{font-size:.79em}
}
@media print{
  @page{size:A4 landscape;margin:9mm}
  html{scroll-snap-type:none}body{font-size:15pt}
  .slide{min-height:0;height:188mm;break-after:page;print-color-adjust:exact;padding:5mm}
  .slide:last-child{break-after:auto}.turn,nav{display:none}img{max-height:85mm}
}"
  writeLines(enc2utf8(c('<!doctype html>', paste0('<html lang="', tr("zh-CN","fr"), '">'),
      '<head>', '<meta charset="utf-8">', '<meta name="viewport" content="width=device-width,initial-scale=1">',
      paste0('<title>', title, " · ", label, '</title>'), "<style>", css, "</style>", "</head>",
      "<body>", "<main>", slides, "</main>", "</body>", "</html>")), output, useBytes = TRUE)
  invisible(output)
}
