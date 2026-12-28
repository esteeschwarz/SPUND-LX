
## only once in wd
npm init -y
npm install playwright
npx playwright install chromium

cd ~/Documents/GitHub/SPUND-LX/germanic/HA/minor
#cd ~/gith/SPUND-LX/germanic/HA/minor
quarto render 002.qmd
node render-pdf.mjs
cp poster_A0.pdf ~/Documents/GitHub/SPUND-LX/play/quarto/start/26W/minor

