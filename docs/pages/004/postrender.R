sys<-Sys.getenv("SYS")
if(!sys%in%c("samsa","pro7"))
  system("sh 26W/minor/render-pdf.sh")
  
print(sys)