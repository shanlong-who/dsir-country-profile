# Apply to a fresh export of the English Field Kit 1.0.1 website.
library(DSIR)
library(countrycode)
library(xml2)
library(stringi)
library(digest)
library(htmltools)

read_doc <- function(path) read_html(path, encoding="UTF-8",
  options=c("NONET","HUGE","RECOVER","NOERROR","NOWARNING"))
read_lines <- function(f) readLines(f,encoding="UTF-8",warn=FALSE)
save_lines <- function(x,f) writeLines(enc2utf8(x),f,useBytes=TRUE)
base <- "https://shanlong-who.github.io/dsir-country-profile/field-kit/"
languages <- c(en="en",zh="zh-CN",fr="fr")
prefix <- c(en="",zh="zh/",fr="fr/")
labels <- c(en="English",zh="中文",fr="Français")
public_url <- function(path,lang) paste0(base,prefix[lang],sub("index[.]html$","",path))
level <- function(path) strrep("../",stri_count_fixed(path,"/"))
country_names <- function(lang) {
  iso <- DSIR::who_countries$iso3
  n <- countrycode::codelist[[paste0("cldr.name.",lang)]][match(iso,countrycode::codelist$iso3c)]
  names(n) <- iso
  n["FSM"] <- if(lang=="zh") "密克罗尼西亚联邦" else "États fédérés de Micronésie"
  if(lang=="fr") n["VNM"] <- "Viet Nam"
  stopifnot(!anyNA(n),!anyDuplicated(n))
  n
}
nav <- function(path,lang,anchor="",inline=FALSE) {
  back <- paste0(level(path),if(lang=="en") "" else "../")
  n <- vapply(names(languages),function(x) {
    suffix <- if(path=="teach/workshop.html" && x=="en") sub("^#","#/",anchor) else anchor
    paste0('<a lang="',languages[x],'" hreflang="',languages[x],'" href="',back,prefix[x],path,suffix,'"',
           if(x==lang)' aria-current="page"' else "",'>',labels[x],'</a>')
  },"")
  paste0('<div class="kit-languages',if(inline)' kit-inline' else '','" role="navigation" aria-label="',
    switch(lang,en="Language",zh="语言",fr="Langue"),'">',
    if(!inline)paste0('<a class="kit-home" href="',level(path),'index.html">DSIR</a>'),
    paste(n,collapse=""),'</div>')
}
style <- '<style>
.kit-languages{box-sizing:border-box;display:flex;justify-content:flex-end;align-items:center;flex-wrap:wrap;gap:4px 8px;padding:5px max(4vw,12px);background:#0e3040;color:#fff;font:600 14px/1.5 system-ui,sans-serif;letter-spacing:0;text-transform:none}
.kit-languages a{color:#fff;text-decoration:none;padding:5px 7px;white-space:nowrap;margin:0;border:0}
.kit-languages .kit-home{margin-right:auto;font-weight:750;letter-spacing:.04em}
.kit-languages a:hover,.kit-languages a:focus-visible{outline:2px solid #78d7c4;outline-offset:0}
.kit-languages a[aria-current]{background:#dcf5ee;color:#123b44;border-radius:4px}
.kit-languages.kit-inline{background:transparent;margin:0;padding:0;gap:3px}
.kit-languages.kit-inline a{font-size:13px;color:#006460}
.kit-languages.kit-inline a[aria-current]{color:#102f3f}
:lang(zh) h1,:lang(zh) h2,:lang(zh) h3{font-family:"Microsoft YaHei","Noto Sans CJK SC",sans-serif;line-height:1.3;letter-spacing:0}
html[lang="zh-CN"] .cover h1{max-width:13em}
html[lang="fr"] .cover h1{max-width:20ch}
html[lang="fr"] .suite a{white-space:normal}
html[lang="fr"] :is(h1,h2,h3,td,th,.names a){overflow-wrap:anywhere}
@media(max-width:420px){.kit-languages{padding:5px 8px;gap:3px}.kit-languages a{font-size:13px;padding:5px}}
@media print{.kit-languages{display:none!important}}
</style>'
metadata <- function(path) paste0(vapply(c(names(languages),"x-default"),function(x){
 k <- if (x=="x-default") "en" else x
 h <- if(x=="x-default") x else languages[x]
 paste0('<link rel="alternate" hreflang="',h,'" href="',public_url(path,k),'">')
},""),collapse="")
decorate <- function(lines,path,lang) {
  is.deck <- path=="teach/workshop.html"
  extra <- c(metadata(path),style)
  if(is.deck) extra <- c(extra,'<style>.kit-languages:not(.kit-inline){position:fixed;right:0;top:0;z-index:5000;padding:2px 5px;border-radius:0 0 0 5px}.kit-languages:not(.kit-inline) a{padding:3px 5px;font-size:12px}.kit-languages .kit-home{display:none}.kit-languages.kit-inline{justify-content:center}</style>')
  pos <- which(grepl("</head>",lines,fixed=TRUE))[1]
  if(!any(grepl('rel="canonical"',lines[seq_len(pos)],fixed=TRUE))) extra <- c(extra,paste0('<link rel="canonical" href="',public_url(path,lang),'">'))
  lines[pos] <- sub("</head>",paste0(paste(extra,collapse="\n"),"</head>"),lines[pos],fixed=TRUE)
  body <- grep("<body[ >]",lines)[1]
  stopifnot(!is.na(body),!is.na(pos))
  mark <- regmatches(lines[body],regexpr("<body[^>]*>",lines[body]))
  lines[body] <- sub(mark,paste0(mark,nav(path,lang)),lines[body],fixed=TRUE)
  if(path=="atlas.html"){
    k <- grep('<article class="country" id="',lines,fixed=TRUE)
    stopifnot(length(k)==194)
    for(i in k) {
      code <- substr(sub('.*<article class="country" id="','',lines[i]),1,3)
      token <- paste0('<article class="country" id="',code,'">')
      lines[i] <- sub(token,paste0(token,nav(path,lang,paste0("#",code),TRUE)),lines[i],fixed=TRUE)
    }
  }
  if(path=="index.html"){
    key <- '<section class="lane" id="class">'
    lines <- sub(key,paste0(nav(path,lang,"#class",TRUE),key),lines,fixed=TRUE)
  }
  lines
}
local_home <- function(doc,lang,txt) {
  nodes <- xml_find_all(doc,"//body//text()[normalize-space() and not(ancestor::svg or ancestor::pre or ancestor::code or ancestor::textarea)]")
  stopifnot(length(nodes)==92L)
  values <- gsub("~"," ",txt[[if(lang=="zh")1 else 2]],fixed=TRUE)
  xml_text(nodes) <- values
  a <- xml_find_first(doc,"//textarea")
  xml_text(a) <- paste(ai_prompt(lang),values[67],sep="\n")
  xml_attr(a,"aria-label") <- values[68]
  field <- xml_find_first(doc,"//svg")
  xml_attr(field,"aria-label") <- values[14]
  field <- xml_find_first(doc,"//head/title")
  xml_text(field) <- paste(values[8],"· DSIR")
  doc
}
local_links <- function(doc,path,lang) {
  links <- xml_find_all(doc,"//body//a[@href]")
  u <- xml_attr(links,"href")
  is.file <- !grepl("^(#|https?:|mailto:|data:|$)|[.]html([#?]|$)",u)
  use.local <- grepl("^(student-kit[.]zip|print/.*[.]pdf|assistant/starter[.]txt|starter[.]txt)$",u)
  i <- which(is.file & !use.local)
  if(length(i)){
    part <- if(dirname(path)==".") "" else paste0(dirname(path),"/")
    dest <- file.path(level(path),"..",paste0(part,u[i]))
    dest <- sub("^/","",gsub("//","/",dest,fixed=TRUE))
    xml_attr(links[i],"href") <- dest
  }
  doc
}
build_languages <- function(site,script.dir,lessons,which.lang=c("zh","fr","en"),subset.pages=NULL) {
  src <- file.path(site,"field-kit")
  for(n in c("ai","atlas","slides","reports")){
    f <- file.path(script.dir,paste0(n,".R"))
    if(file.exists(f))source(f,encoding="UTF-8",local=environment(build_languages))
  }
  txt <- read.delim(file.path(script.dir,"home.tsv"),header=FALSE,quote="",fileEncoding="UTF-8",stringsAsFactors=FALSE)
  codes <- DSIR::who_countries$iso3
  pages <- c("index.html","atlas.html","reports/index.html","teach/workshop.html","teach/instructor.html","teach/student.html",
   "assistant/guide.html","assistant/example/answer.html",
   paste0("assistant/library/",list.files(file.path(src,"assistant/library"),pattern="answer.html",recursive=TRUE)),
   unlist(lapply(codes,function(id)file.path("reports",id,c("index.html","health.html","sdg.html","mortality.html")))))
  stopifnot(length(pages)==804L,all(file.exists(file.path(src,pages))))
  if(!is.null(subset.pages))pages <- pages[grepl(subset.pages,pages)]
  for(lang in which.lang) {
    folder <- if(lang=="en") src else file.path(src,lang)
    if(lang!="en"){
      dir.create(file.path(folder,"assistant"),recursive=TRUE,showWarnings=FALSE)
      dir.create(file.path(folder,"print"),recursive=TRUE,showWarnings=FALSE)
      save_lines(ai_prompt(lang),file.path(folder,"assistant","starter.txt"))
      for(f in c("print/student.pdf","print/instructor.pdf","student-kit.zip"))
        stopifnot(file.copy(file.path(lessons,lang,f),file.path(folder,f),overwrite=TRUE))
      countries <- country_names(lang)
    }
    for(path in pages){
      from <- file.path(src,path)
      target <- file.path(folder,path)
      if(!dir.exists(dirname(target)))dir.create(dirname(target),recursive=TRUE)
      if(lang!="en"){
        if(path=="teach/workshop.html"){
          make_slides(from,target,lang)
        } else {
          doc <- read_doc(if(startsWith(path,"teach/"))file.path(lessons,lang,path) else from)
          if(path=="index.html")doc <- local_home(doc,lang,txt)
          if(path %in% c("atlas.html","reports/index.html")){
            doc <- localize_atlas(doc,lang,countries,path!="atlas.html")
            field <- xml_find_first(doc,"//head/title")
            xml_text(field) <- paste(if(lang=="zh")
              if(path=="atlas.html")"194 国卫生指标手册" else "国别报告目录" else
              if(path=="atlas.html")"Atlas sanitaire de 194 pays" else "Répertoire des rapports nationaux","· DSIR")
          }
          if(startsWith(path,"assistant/"))doc <- localize_ai(doc,lang,path)
          if(grepl("^reports/[A-Z]{3}/",path)){
            code <- substr(path,9,11)
            doc <- localize_report(doc,lang,code,unname(countries[code]))
          }
          doc <- local_links(doc,path,lang)
          field <- xml_root(doc)
          xml_attr(field,"lang") <- languages[lang]
          head <- xml_find_first(doc,"//head")
          xml_remove(xml_find_all(head,"./link[@rel='canonical']|./meta[starts-with(@property,'og:') or @name='description']"))
          title <- xml_text(xml_find_first(head,"./title"))
          desc <- if(path=="index.html") txt[[if(lang=="zh")1 else 2]][9] else title
          xml_add_child(head,"meta",name="description",content=desc)
          xml_add_child(head,"meta",property="og:url",content=public_url(path,lang))
          xml_add_child(head,"meta",property="og:title",content=title)
          xml_add_child(head,"meta",property="og:description",content=desc)
          write_html(doc,target,encoding="UTF-8",options=c("format","no_declaration","as_html"))
        }
      }
      x <- read_lines(target)
      stopifnot(!any(grepl("kit-languages",x,fixed=TRUE)))
      save_lines(decorate(x,path,lang),target)
      if(path=="index.html")stopifnot(file.copy(target,file.path(folder,"START.html"),overwrite=TRUE))
      if(match(path,pages)%%200==0)message(lang," ",match(path,pages))
    }
  }
  invisible(pages)
}
