# 20261205(18.33)
# 17501.wikicorpus 2 xlfg lexicon
#################################

load("frr_wiki_articles.RData")
dep1<-function(){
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
}
###############################################
get.lex<-function(add=F,merge=NULL){
read.csv2("tokenDF_translated_pos.csv")->tdfd.p
tdfd.s<-tdfd.p[!is.na(tdfd.p$pos),]
lsa<-c(
  ADP="token prep[PRED:'LEMMA <OBJ>'];",
  NOUN="token cn[PRED:'LEMMA', @s];",
  PRON="token pr[PRED:'LEMMA', @s];",
  DET="token det[@s];",
  ADJ="token adj[PRED:'LEMMA', @s];",
  CONJ="token cj[PRED:'LEMMA', @s];",
  VERB="token v[PRED:'LEMMA <SUBJ.agent, OBJ.patient>'];")
lsa

pu<-unique(tdfd.p$pos)
pu
tdfd.p$lex<-NA
range<-1:15
range<-seq(1,nrow(tdfd.p))
tdfd.p[range,]
lex<-lapply(range,function(x){
  m<-names(lsa)%in%tdfd.p$pos[x]
  m<-m[!is.na(m)]
  if(sum(m)==0) return(c(lex=NA))
  lsN<-lsa[m]
  cat(x,lsN,"\n")
  token<-tdfd.p$frr[x]
  lemma<-tdfd.p$de[x]
  token<-gsub("[^a-zA-ZäöüÄÖÜß]","_",token)
  lemma<-gsub("[^a-zA-ZäöüÄÖÜß]","_",lemma)
  if (lemma=="in") lemma<-"in_"
  #grepl("[^a-zA-ZäöüÄÖÜß]","äußerlich")
  m<-grepl("[^a-zA-ZäöüÄÖÜß]",token)
 # if(sum(m)>0) return(c(lex=NA))
#  token<-gsub("[^a-zäöüÄÖÜß]","_",token)
 # lemma<-gsub("[']","",lemma)
  l1<-gsub("token",token,lsN)
  l2<-gsub("LEMMA",lemma,l1)
})
length(lex)
#lex[]
lex<-unlist(lex)
tdfd.p$lex<-lex
lex.t<-lex[!is.na(lex)]
length(lex.t)
lex.t
lex.add<-readLines("../xlfg/lfg//frisk/lex-add.txt")
#l0<-unlist(l0)
if(!is.null(merge)){
  lexp<-lex.p(merge)
lex.add<-c(lex.add,lexp)
}
l1<-lapply(lex.add,function(x){
  st<-strsplit(x," ")[[1]][1]
#  if(is.na(st))
 #   st<-F
})
  l1<-unlist(l1)
  l1[is.na(l1)]<-F
  print(l1)
l0<-lapply(lex.t,function(x){
  s<-strsplit(x," ")[[1]][1]
  m<-s%in%l1
  print(m)
})
  l0<-unlist(l0)
lex.t<-lex.t[!l0]
if(add)
  lex.t<-c(lex.t,lex.add)
  lex.t<-lex.t[order(lex.t)]
  m<-duplicated(lex.t)
  lex.t<-lex.t[!m]
writeLines(lex.t,"../xlfg/lfg//frisk/frr_lexicon.txt")
#xlfg<-readLines("../xlfg/lfg/english-sample_m.xlfg")
return(lex.t)
}
####################
lex.p<-function(f){
  library(xml2)
xlfg<-read_xml(f)
xml_ns_strip(xlfg)
dec<-xml_find_all(xlfg,"*//DECLARATIONS")
dec
gram<-xml_find_all(xlfg,"*//GRAMMAR")
lexi<-xml_find_all(xlfg,"*//LEXICON")
lexi.m<-paste0(paste(lex.t,collapse = "\n"))
lxt<-xml_text(lexi)
lx1<-strsplit(lxt,"\n")
lx1
lx1<-unlist(lx1)
  lx1<-gsub("&apos;","'",lx1)
  lx1<-gsub("&lt;","<",lx1)
  lx1<-gsub("&gt;",">",lx1)
}
decl.xp<-function(f){
  library(xml2)
xlfg<-read_xml(f)
xml_ns_strip(xlfg)
lexi<-xml_find_all(xlfg,"*//DECLARATIONS")
lxt<-xml_text(lexi)
lx1<-strsplit(lxt,"\n")
lx1
lx1<-unlist(lx1)
  lx1<-gsub("&apos;","'",lx1)
  lx1<-gsub("&lt;","<",lx1)
  lx1<-gsub("&gt;",">",lx1)
  writeLines(lx1,"../xlfg/lfg/frisk/declarations.txt")
}
#######################################################

decl.xp(f)
lex.t<-get.lex(T,merge=f) # to restore before merge: F

### add expo lexicon
#################
lex2<-lex.p(f)

get.lfg<-function(){
library(xml2)
xlfg<-read_xml("../xlfg/lfg/frisk/template6.xlfg")
xml_ns_strip(xlfg)
dec<-xml_find_all(xlfg,"*//DECLARATIONS")
dec
gram<-xml_find_all(xlfg,"*//GRAMMAR")
lexi<-xml_find_all(xlfg,"*//LEXICON")
lexi.m<-paste0(paste(lex.t,collapse = "\n"))

#xml_replace(lexi,xml_cdata(lexi.m))
#lexi<-lexi.m
#xml2::xml_set_text(lexi,lexi.m)
doc <- xml_new_root("parent")
s4<-xml_add_child(doc, "LEXICON")
s4
xml_add_child(s4, xml_cdata(lexi.m))
 cat(as.character(s4))
cat(as.character(doc))
s5<-xml_find_all(doc,"LEXICON")
cat(as.character(s5))
####################
xml_replace(lexi,s5)
####################
doc <- xml_new_root("parent")
s4<-xml_add_child(doc, "GRAMMAR")
s4
grammar<-readLines("../xlfg/lfg/lfg-02-sample/eng-sample-gram.txt")
grammar<-paste0(paste(grammar,collapse = "\n"))
xml_add_child(s4, xml_cdata(grammar))
 cat(as.character(s4))
cat(as.character(doc))
s5<-xml_find_all(doc,"GRAMMAR")
cat(as.character(s5))
####################
xml_replace(gram,s5)
s6<-xml_find_all(xlfg,"*//LEXICON")
cat(as.character(s6))
return(xlfg)
}
#xml_find_all(xlfg,"*//LEXICON")
## wks.
getwd()
xlfg<-get.lfg()
write_xml(xlfg,"../xlfg/lfg/frisk/test.xlfg")
#frr.t<-readLines("frr_wiki.txt")
# frr<-frr.t[frr.t!=""]
# length(frr)
# head(frr,30)
# frr<-unique(frr)

# tdf<-lapply(articles$text,function(x){
#   s<-strsplit(x,"[ .?!,:;()\n=]")
#   s<-unlist(s)
# })
# tdft<-unlist(tdf)
# tdft<-tdft[!is.na(tdft)]
library(quanteda)
articles$clean<-gsub("[^a-zA-ZäöüÄÖÜß ]","_",articles$text)
text<-articles$clean
text
#text<-gsub("[^a-zA-ZäöüÄÖÜß]","1",text)

tokens<-tokens(text,what="word",remove_numbers = T,remove_punct = T,remove_symbols = T,remove_separators = T,remove_twitter = T)
# all.p.tok.5<-tokens_ngrams(tokens,5,concatenator = " ")
# all.p.tok.4<-tokens_ngrams(tokens,4,concatenator = " ")
# all.p.tok.3<-tokens_ngrams(tokens,3,concatenator = " ")
#tokens<-gsub("[^a-zA-ZäöüÄÖÜß]","1",tokens)
tlex<-tdfd.p$frr[!is.na(tdfd.p$lex)]
length(tlex)


tlex<-gsub("[^a-zA-ZäöüÄÖÜß]","_",tlex)
tlex  

tok_l<-function(x) length(x)

###############################
x<-3
head(tokens,100)
t.l.x<-lapply(3:6, function(x){
all.p.tok.x<-tokens_ngrams(tokens,x,concatenator = " ")
  l<-tok_l(all.p.tok.x)
m.l.5<-l>=x
print(sum(m.l.5))
all.p.tok.n.l<-all.p.tok.x[m.l.5]
#all.p.tok.n.l[2]
n51<-unlist(all.p.tok.n.l)

n51<-unique(n51)
n51
print(length(n51))
print(head(n51))
length(tlex)
print(head(tlex))
l<-n51[1]
  l
n510<-lapply(n51,function(l) {
  s<-strsplit(unlist(l)," ")
  s<-unlist(s)
  s<-tolower(s)
  s
  m<-s%in%tlex
  tlex
 # r<-n51[m]
 # ir<-n51[!m]
  print(sum(m))
  if(sum(m)<x) return(F) else return(T)
})
n511<-n51[unlist(n510)]
print(length(n510))
print(head(n510))
  return(n511)
})
head(t.l.x[[1]])
tlx1<-unlist(t.l.x)
tlx1<-t.l.x[!is.na(t.l.x)]
head(tlx1,30)
#length(lex.t)
#lex.t
#length(unique(tokens))
#tu<-unique(tokens)
#tu<-unique(unlist(tokens))
#tu

#tu
#tu0<-!tu%in%tlex
#sum(tu0)
#tu0<-tu[tu0]
#tu0
################
xlfg<-get.lfg()
library(xml2)
sent<-xml_find_all(xlfg,"*//SENTENCES")
sent
length(unlist(tlx1))
length(sent)
#cdata<-"[CDATA[sample sentence]]"
#s<-test
#s<-cdata
#ss<-xml_find_all(sent,"SENTENCE")
# for(k in 1:length(n51)){
#   #s<-n51[k]
#   print(s)
# ##  s<-paste0("<![CDATA[",s,"]]>")
  
#   #xml_add_child(sent,"SENTENCE",xml_cdata(s)) %>% xml_set_attr("GRAMMATICAL","1")
#  # xml_add_child(sent,"SENTENCE",xml_cdata("![CDATA[d/>]]")) %>% xml_set_attr("GRAMMATICAL","1")
# #xml_add_child(sent,"SENTENCE",xml_cdata(as.character(sprintf("![CDATA[%s]]",sx))))
# xml_add_sibling(ss,xml_cdata(as.character(cdata)))
  
#   #xml_add_sibling(sent,xml_cdata(s))
#   }
#   xml_set_attr(sent,"GRAMMATICAL","1")

as.character(sent)
tlx1<-unlist(t.l.x)
length(tlx1)
#sx<-"samplesentenceyy"
#ss<-xml_find_all(sent,"SENTENCE")
#ss
#xml<-lapply(tlx1,function(sx){
doc <- xml_new_root("parent")
#doc<-sent
sent

s4<-xml_add_child(doc, "SENTENCES")
#s4<-xml_find_all(doc,"*//SENTENCES")
s4
range<-1:length(tlx1)
range<-sample(range,50)
#for(k in 1:length(tlx1)){
for(k in range){
s1<-xml_add_child(s4, "SENTENCE")
  xml_set_attr(s1,"GRAMMATICAL","1")

  #s<-n51[k]
  sx<-tlx1[k]
  print(sx)
#  sx<-paste0("![CDATA[",x,"]]")
 # cdata<-sprintf("![CDATA[%s]]",sx)
#text<-"if (a < b) ..."
#sent <- xml2::xml_add_child(nodes, "sent")
#xml2::xml_add_child(sent, xml2::xml_cdata(text))
#text<-"![CDATA[if (a < b > c> d) ...]]"
text<-sprintf("![CDATA[%s]]",sx)
  text<-sx
  print(text)
  if(length(text)>1) return(NULL)
xml_add_child(s1, xml_cdata(text))
#s3 <- xml2::xml_add_child(sent, "SENTENCE")
#print(ss)
#ss  
#xml2::xml_add_child(s3, xml2::xml_cdata(as.character(text)))

#xml_add_child(ss,"SENTENCE",xml_cdata(as.character(sprintf("![CDATA[%s]]",sx))))
  
 
}
#ss
#doc

cat(as.character(doc))
#xml_ns_strip(doc)
#parent<-xml_find_all(doc,"parent")
s5<-xml_find_all(doc,"SENTENCES")
cat(as.character(s5))
#sent
#?xml_replace
xml_replace(sent,s5)
s6<-xml_find_all(xlfg,"*//SENTENCES")
cat(as.character(s6))
  #xml_set_attr(sent,"GRAMMATICAL","1")
#?xml_set_attr
write_xml(xlfg,"../xlfg/lfg/frisk/frr.xlfg")
#?xml_cdata
############################################
#wks.
x <- xml_new_root("root")
xml_add_child(x,"s")
s1<-xml_find_all(x,"s")
s1
sx<-"samplesentence"
#xml_add_sibling(s1,xml_cdata("![CDATA[d/>]]"))
xml_add_sibling(s1,xml_cdata(as.character(sprintf("![CDATA[%s]]",sx))))
as.character(x)
xml_add_child(s1,"s2",xml_cdata(as.character(sprintf("<![CDATA[%s]]>",sx))))
as.character(x)

doc<-get.lfg()
nodes <- xml2::xml_find_all(doc, "*//SENTENCES")
length(nodes)
nodes
for (i in seq_along(nodes)) {
  xml2::xml_add_child(nodes[[i]], "SENTENCE",xml2::xml_cdata("if (a < b) ..."))
}
as.character(nodes)
text<-"![CDATA[if (a < b > c> d) ...]]"
s3 <- xml2::xml_add_child(nodes, "sent")
#s3
xml2::xml_add_child(s3, xml2::xml_cdata(text))
as.character(nodes)
s3 <- xml2::xml_add_child(nodes, "sent")
xml2::xml_add_child(s3, xml2::xml_cdata(text))

cat(as.character(nodes))
xml2::write_xml(doc, "output.xml")

library(xml2)

doc <- xml_new_root("parent")
doc<-sent
sent
s1<-xml_add_child(doc, "SENTENCE")
xml_add_child(s1, xml_cdata(text))

cat(as.character(doc))
  cat(as.character(sent))

#system("Rscript xlfg_lint.R ../xlfg/lfg/frisk/frr_lexicon.txt")
