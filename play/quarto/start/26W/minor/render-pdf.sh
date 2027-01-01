ls
cp -r 26W/minor/poster ../output/temp
ls ../output
echo '<../output >temp/poster, . '
cd ../output/temp/poster
ls
cd 26W/minor/poster
#cp index.html ../../../../output/pages/004/postera0.html
########
#node -v
#npm init -y
#npm install playwright
#npx playwright install chromium
# only once for local render, in runner destroys docker playwright...
################################
quarto render index.qmd --output-dir ../poster
echo '--------- after render..., ls . , call mjs, ls . ---------'
ls
node render-pdf-git.mjs
#cp poster_A0.pdf ../../../q/germanic/001/16838_HA_stschwarz-posterA0.pdf
ls
cp ../poster/poster_A0.pdf ../../../../../pages/004/26W/minor/poster_A0.pdf
echo "render, copy finished..."