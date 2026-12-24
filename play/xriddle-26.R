ht<-"~/Downloads/Das biografische Weihnachtsrätsel 2026_ Wer war’s_ Erraten Sie zehn schrille Persönlichkeiten2.html"
#ht<-"<div><p>einezdezez</p></div>"
library(xml2)
#install.packages("xml2")
htm<-read_html(ht)
htm<-read_xml(ht)
head(htm)
alld<-xml_find_all(htm,"*/div")
allp<-xml_find_all(alld,"*/p")
lapply(alld,function(x){
  p<-xml_find_all(x,"*/p")
  xml_text(p)})
