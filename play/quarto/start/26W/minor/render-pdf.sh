cd ../poster
quarto render index.qmd
#cp index.html ../../../../output/pages/004/postera0.html
node render-pdf-git.mjs
#cp poster_A0.pdf ../../../q/germanic/001/16838_HA_stschwarz-posterA0.pdf
cp poster_A0.pdf ../../../../output/pages/004/26W/minor/poster_A0.pdf
echo "render, copy finished..."