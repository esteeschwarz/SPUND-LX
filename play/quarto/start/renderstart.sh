echo "... renderstart.sh > "
echo $0 # $0=scriptname.self
echo $1
echo $2

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

html="index"
target="/var/www/html/qt"
pdf="poster_A0"

#wd=$1/play/quarto/start

wd=$SCRIPT_DIR
echo $wd

wwwp=$target/26W/minor
#targetp=$wd/26W/minor
rpdir=$wd/26W/minor/poster
#cd $wd


quarto render $wd -M git-hash=$2 -M testmeta=17533.1.t9 --output-dir $target --use-freezer
# cd ~/gith/SPUND-LX/play/quarto/start/26W/minor/poster
# cd /var/www/html/qt/26W/minor/poster
# node ./render-pdf.mjs
# #cp poster_A0.pdf ~/Documents/GitHub/SPUND-LX/play/quarto/start/26W/minor
#cp $rpdir/$html.html $pdir
echo "render finished <renderstart>, sh rpdf"
bash $rpdir/rpdf.sh $rpdir $wwwp $html $pdf # not sh here else no bash_source dir
cp $rpdir/$pdf.pdf $wwwp/
cp $rpdir/$html.html $wwwp/

### edit
echo "rpdf<renderstart.sh finished..., copied."
# echo 'cleaning worktree...'
#     git --work-tree="$WORK_DIR" stash --include-untracked -m "stash render"
#     git --work-tree="$WORK_DIR" clean -fd

# snc
# 1.