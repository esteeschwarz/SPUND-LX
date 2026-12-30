# > /start/renderstart.sh
wd="$1/play/quarto/start/26W/minor/poster"
www=$2/26W/minor/poster
target=$1
#ls
cd $wd
target=$wd
echo "wd: $wd"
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
cp $www/$3.html .
#ls
#cd ~/gith/SPUND-LX/germanic/HA/minor
#quarto render 002.qmd
node ./render-pdf.mjs $wd $3 $4
#cp poster_A0.pdf ~/Documents/GitHub/SPUND-LX/play/quarto/start/26W/minor
#cp poster_A0.pdf /var/www/html/qt/26W/minor/
echo "poster finished rpdf"
