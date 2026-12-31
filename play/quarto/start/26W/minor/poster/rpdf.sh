# > /start/renderstart.sh
#wd=$1
#www=$2
target=$2
#ls

wd="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
#wd=$SCRIPT_DIR

#wd=$target
#target=$wd
echo "wd: $wd"
cd $wd
#ls

## only once in wd
#nvm use 20
export PATH="$HOME/.nvm/versions/node/v20.20.2/bin:$PATH"
node -v
npm init -y
npm install playwright
npx playwright install chromium

#cd ~/Documents/GitHub/SPUND-LX/germanic/HA/minor
#cp /var/www/html/qt/26W/minor/poster/002.html .
#cp $www/$3.html .
#ls
#cd ~/gith/SPUND-LX/germanic/HA/minor
ls
#wd="/home/esteeadnim/gith/SPUND-LX/play/quarto/start/26W/minor/poster"
#cd $wd
#echo $wd
#ls $wd
#target=$target/26W/minor/poster
#target=$2
quarto render index.qmd --output-dir $target/temp
node ./render-pdf.mjs $target/temp/26W/minor/poster $3 $4
#cp poster_A0.pdf ~/Documents/GitHub/SPUND-LX/play/quarto/start/26W/minor
#cp $outr/26W/minor/poster/$4.pdf $target

echo "poster node finished rpdf"
