
wd="~/Documents/GitHub"
wd="/home/esteeadnim/gith"
#cd "$wd"
#ls $wd
cd "$wd/SPUND-LX/play/quarto/start/26W/minor/_poster"
#cd ~/gith/SPUND-LX/germanic/HA/minor
## only once in wd

#npm init -y
#npm install playwright
#npx playwright install chromium

quarto render 002.qmd
node render-pdf.mjs
cp poster_A0.pdf "$wd/SPUND-LX/play/quarto/start/26W/minor"
quarto render handout-friesisch.qmd
cp handout-friesisch.pdf "$wd/SPUND-LX/play/quarto/start/26W/minor"

