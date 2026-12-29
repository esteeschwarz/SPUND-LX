echo "... renderstart.sh > "
echo $0 # $0=scriptname.self
echo $1
echo $2

cd $1/play/quarto/start
ls

quarto render . -M git-hash=$2 -M testmeta=17533.1.t9 --output-dir "/var/www/html/qt"
# cd ~/gith/SPUND-LX/play/quarto/start/26W/minor/poster
# cd /var/www/html/qt/26W/minor/poster
# node ./render-pdf.mjs
# #cp poster_A0.pdf ~/Documents/GitHub/SPUND-LX/play/quarto/start/26W/minor
# cp poster_A0.pdf /var/www/html/qt/minor/poster/
echo "render finished <renderstart>, sh rpdf"
sh ~/gith/SPUND-LX/play/quarto/start/26W/minor/poster/rpdf.sh