library(quarto)
library(zip)
library(chromote)
library(jsonlite)
library(pdftools)
prepare_handouts <- function(src, script.dir, work) {
  source(file.path(src,"tools","print.R"),local=TRUE,encoding="UTF-8")
  source(file.path(src,"tools","build.R"),local=TRUE,encoding="UTF-8")
  paths <- readLines(file.path(src,"tools/source-files.txt"))
  paths <- setdiff(paths,c("teach/student.qmd","teach/instructor.qmd"))
  selected <- readLines(file.path(src,"tools/student-files.txt"))
  for(lang in c("zh","fr")){
    p <- file.path(work,lang)
    copy_set(src,p,paths)
    for(doc in c("student.qmd","instructor.qmd")){
      stopifnot(file.copy(file.path(script.dir,"handouts",lang,doc),file.path(p,"teach",doc)))
      at_folder(file.path(p,"teach"),quarto_render(doc,quiet=TRUE))
    }
    at_folder(p,print_handouts("print"))
    st <- file.path(p,"DSIR-Student")
    copy_set(p,st,selected)
    writeLines(if(lang=="zh")"解压全部文件后，请打开 teach/student.html。打印版在 print/student.pdf。" else
      "Décompressez le dossier et ouvrez teach/student.html. Le fichier à imprimer est print/student.pdf.",
      file.path(st,"START.txt"),useBytes=TRUE)
    hash_list(st)
    zip_set(p,"DSIR-Student",file.path(p,"student-kit.zip"))
  }
}
