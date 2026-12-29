echo "... renderstart.sh > "
echo $0 # $0=scriptname.self
echo $1
echo $2
<<<<<<< HEAD
=======
html="index"
target="/var/www/html/qt"
pdf="$target/poster_A0.pdf"
>>>>>>> 8582a65b (mod, index, vars. t1)

cd $1/play/quarto/start

quarto render . -M git-hash=$2 -M testmeta=17533.1.t9 --output-dir "/var/www/html/qt"
# cd ~/gith/SPUND-LX/play/quarto/start/26W/minor/poster
# cd /var/www/html/qt/26W/minor/poster
# node ./render-pdf.mjs
# #cp poster_A0.pdf ~/Documents/GitHub/SPUND-LX/play/quarto/start/26W/minor
# cp poster_A0.pdf /var/www/html/qt/minor/poster/
echo "render finished <renderstart>, sh rpdf"
<<<<<<< HEAD
sh ~/gith/SPUND-LX/play/quarto/start/26W/minor/poster/rpdf.sh
=======
sh $1/26W/minor/poster/rpdf.sh $1 $html $pdf
echo "rpdf finished..."
# echo 'cleaning worktree...'
#     git --work-tree="$WORK_DIR" stash --include-untracked -m "stash render"
#     git --work-tree="$WORK_DIR" clean -fd
>>>>>>> 8582a65b (mod, index, vars. t1)
