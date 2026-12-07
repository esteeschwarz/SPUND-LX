df<-read.csv("/Users/guhl/Documents/GitHub/SPUND-LX/play/quarto/start/26W/form/epic-novel.csv")
t<-knitr::kable(df)
library(clipr)
write_clip(t)
