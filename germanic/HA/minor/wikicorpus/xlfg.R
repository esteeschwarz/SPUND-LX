# 20261205(18.33)
# 17501.wikicorpus 2 xlfg lexicon
#################################

load("frr_wiki_articles.RData")
tdf<-lapply(articles$text,function(x){
  s<-strsplit(x,"[ .?!,:;()\n=]")
  s<-unlist(s)
})
#library(collostructions)
tdf<-tdf[!is.na(tdf)]
tdf<-unlist(tdf)
tdf<-tolower(tdf)
tdf<-tdf[tdf!=""]
tdft<-table(tdf)
tdft<-tdft[order(tdft,decreasing=T)]
tail(tdft)
max(tdft)
head(tdft)
length(tdf)
tdfu<-unique(tdf)
head(tdfu,30)
m<-grepl("[^a-zA-ZäöüÄÖÜ’'ß-]",tdfu)
head(tdfu[m],130)
tdfr<-tdfu[!m]
length(tdfr)
head(tdfr,130)
tdfp<-prop.table(tdft)
tdfd<-data.frame(tdft)
tdfd.c<-tdfd[tdfd[,1]%in%tdfr,]
tdfd.c$de<-NA
tdfd.c$pos<-NA
colnames(tdfd.c)[1]<-"frr"
write.csv2(tdfd.c,"tokenDF.csv")
