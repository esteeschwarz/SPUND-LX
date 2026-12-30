echo "... renderstart.sh > "
echo $0 # $0=scriptname.self
echo $1
echo $2
html="index"
target="/var/www/html/qt"
pdf="$target/poster_A0.pdf"
wd=$1/play/quarto/start
#cd $wd


quarto render $wd -M git-hash=$2 -M testmeta=17533.1.t9 --output-dir "/var/www/html/qt" --use-freezer
# cd ~/gith/SPUND-LX/play/quarto/start/26W/minor/poster
# cd /var/www/html/qt/26W/minor/poster
# node ./render-pdf.mjs
# #cp poster_A0.pdf ~/Documents/GitHub/SPUND-LX/play/quarto/start/26W/minor
# cp poster_A0.pdf /var/www/html/qt/minor/poster/
echo "render finished <renderstart>, sh rpdf"
sh $wd/26W/minor/poster/rpdf.sh $1 $target $html $pdf
### edit
echo "renderstart.sh finished..."
# echo 'cleaning worktree...'
#     git --work-tree="$WORK_DIR" stash --include-untracked -m "stash render"
#     git --work-tree="$WORK_DIR" clean -fd

# snc
# 1.