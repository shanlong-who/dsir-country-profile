# Only these reviewed inputs may enter the downloadable examples.
reviewed <- c(
  "data/example/LAO.csv" = "30a44f7be3fbdb284477357a87d52ab61e64d3c4c755703df955874af459e3ea",
  "data/example/PHL.csv" = "6aa3087721d4d3a2a12591b809539c6142fc202e8de3d1cf049c4b41712044a1",
  "data/example/PRK.csv" = "ef736a0b1d102d8829f3cba80e34ade0ad6ce08e93f6652f432195890102140c",
  "data/example/VNM.csv" = "5acb0b18dd5872a10d308bdd26dc506bf0576b88b05719f8134a2f04e69e4b3b",
  "data/sources.csv" = "763dc0b838405bb462bdd0dd88acb63490145cdc9225080d595b7eaf87c8086e",
  "website/philippines.png" = "9e65f27ced87db2b5883e6106bc077199b8ae95b7cebc8e8ace8c10b44650d6a",
  "website/share-en.png" = "dbbe3fa0a0d6019a919af769276ef888a33e2528785acf784c1f2c94ef4e7a62",
  "website/share-zh.png" = "4fb17a3e87964d24f2dced18d3724e9cb3592aac455d6058037986c55341c2c1",
  "website/share-fr.png" = "1666483ce504b3d2004eccd0489bc544d49667e263174c8869f4908c55d71a75"
)
for (file in names(reviewed)) {
  if (!identical(snapshot_hash(file), reviewed[[file]])) {
    stop("Unreviewed example or image. Check the source, attribution and rights for ", file)
  }
}
