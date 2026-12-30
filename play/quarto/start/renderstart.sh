echo "... renderstart.sh > "
echo $0 # $0=scriptname.self
echo $1
echo $2
html="index"
target="/var/www/html/qt"

pdf="poster_A0"
wd=$1/play/quarto/start
rpdir=$target/26W/minor
targetp=$wd/26W/minor
pdir=$targetp/poster
#cd $wd


quarto render $wd -M git-hash=$2 -M testmeta=17533.1.t9 --output-dir $target --use-freezer
# cd ~/gith/SPUND-LX/play/quarto/start/26W/minor/poster
# cd /var/www/html/qt/26W/minor/poster
# node ./render-pdf.mjs
# #cp poster_A0.pdf ~/Documents/GitHub/SPUND-LX/play/quarto/start/26W/minor
cp $rpdir/$html.html $pdir
echo "render finished <renderstart>, sh rpdf"
sh $pdir/rpdf.sh $pdir $pdir $html $pdf
cp $pdir/$pdf.pdf $rpdir/
### edit
echo "rpdf<renderstart.sh finished..., copied."
# echo 'cleaning worktree...'
#     git --work-tree="$WORK_DIR" stash --include-untracked -m "stash render"
#     git --work-tree="$WORK_DIR" clean -fd

# snc
# 1.