# 20261205(18.33)
# 17501.wikicorpus to xlfg lexicon
##################################

load(paste0(Sys.getenv("GIT_TOP"),"/SPUND-LX/germanic/HA/minor/wikicorpus/frr_wiki_articles.RData"))

c1<-articles$text[!is.na(articles$text)]
head(c1,100)

t1<-strsplit(c1,"[ .,;!?()\\[\\]{}\"'<>]+")