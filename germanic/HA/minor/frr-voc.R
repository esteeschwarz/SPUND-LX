# 20261212(12.54)
# 17511.friisk.prepare vocab
############################

q<-"https://friisk.org"
library(httr)
library(xml2)


r<-GET(q)
t<-content(r,as="text")
html<-read_html(t)
html<-read_html("friisk.org.html")
ta<-xml_find_all(html,"*//table")
ta
length(ta)
ta[[1]]
html_new<-xml_new_root("html")
b<-xml_add_child(html_new,"body")
for (k in 1:length(ta)){
  xml_add_child(b,"div",ta[[k]])
}
lapply(ta, function(x) xml_add_child(b,"div",x))
#xml_add_child(b,"div","<p>Friisk.org</p>")
library(xml2)

doc <- read_html("friisk.org.html")

tables <- xml_find_all(doc, "//table[not(ancestor::table)]")

new_doc <- read_html('<html><head><meta charset="UTF-8"></head><body></body></html>')
body <- xml_find_first(new_doc, "//body")

for (tbl in tables) {
  xml_add_child(body, tbl)
}

write_html(new_doc, "tables.html")

library(xml2)
htm<-read_html("tables.html")
tables<-xml_find_all(htm,"*//table") # modified manually

new_doc <- read_html('<html><head><meta charset="UTF-8"></head><body></body></html>')
body <- xml_find_first(new_doc, "//body")

for (tbl in tables) {
id<-xml_attr(tbl,"id")
d<-  xml_add_child(body, "div")
h2<-xml_add_child(d,"h2",id)
xml_add_child(d,tbl)  
}

write_html(new_doc, "tables.mod.html")

#write_html(html_new,"tables.html")
