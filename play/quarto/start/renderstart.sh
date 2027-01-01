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
rptemp=$wd/26W/minor/temp
#cd $wd
rpdir=$wd/26W/minor/poster
#mkdir $rptemp

#quarto render $wd -M git-hash=$2 -M testmeta=17533.1.t9 --output-dir $target --use-freezer
quarto render $wd -M git-hash=$2 -M testmeta=17533.1.t9 --output-dir $target
# cd ~/gith/SPUND-LX/play/quarto/start/26W/minor/poster
# cd /var/www/html/qt/26W/minor/poster
# node ./render-pdf.mjs
# #cp poster_A0.pdf ~/Documents/GitHub/SPUND-LX/play/quarto/start/26W/minor
#cp -r $wwwp $rptemp
echo "render finished <renderstart>, sh rpdf"
#cp -r $wwwp/poster $rptemp
ls $wwwp
echo '<wwwp >rptemp>'
ls $rptemp
echo '<rptemp >rpdir>'
ls $rpdir
bash $rpdir/rpdf.sh $rpdir $rptemp $html $pdf # not sh here else no bash_source dir
# cp $rptemp/26W/minor/poster/$pdf.pdf $wwwp/
#cp $rptemp/poster/$html.html $wwwp/poster/
cp $rptemp/26W/minor/poster/$pdf.pdf $wwwp/

### edit
echo "rpdf<renderstart.sh finished..., copied."
# echo 'cleaning worktree...'
#     git --work-tree="$WORK_DIR" stash --include-untracked -m "stash render"
#     git --work-tree="$WORK_DIR" clean -fd

# snc
# 1.