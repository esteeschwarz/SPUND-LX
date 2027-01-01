// import { chromium } from 'playwright';

// const browser = await chromium.launch();
// const page = await browser.newPage();

// await page.goto(`file://${process.cwd()}/001.html`, {
//   waitUntil: 'networkidle'
// });

// await page.emulateMedia({ media: 'print' });

// await page.pdf({
//   path: '../../../q/germanic/001/poster_A0.pdf',
//   width: '841mm',
//   height: '1190mm',
//   printBackground: true // background color of boxes!
// });

// await browser.close();



import { chromium } from 'playwright';
import os from 'os';
import fs from 'fs';
import path from 'path';
import { spawnSync } from "node:child_process";

const [wd, url, outputPdf] = process.argv.slice(2);
//const [wd] = process.cwd();

if (!url || !outputPdf) {
  console.error("Usage: node render.mjs <url> <output.pdf>");
  process.exit(1);
}
function findMacPlaywrightChromium() {
  const base =
    process.env.PLAYWRIGHT_BROWSERS_PATH ||
    path.join(os.homedir(), 'Library', 'Caches', 'ms-playwright');

  if (!fs.existsSync(base)) return null;

  const dirs = fs.readdirSync(base).filter(d => d.startsWith('chromium-'));

  if (!dirs.length) return null;

  // pick latest installed
  const latest = dirs.sort().reverse()[0];
const arch = os.arch(); // 'arm64' for Apple Silicon, 'x64' for Intel

const chromeFolder = arch === 'arm64' ? 'chrome-mac-arm64' : 'chrome-mac-x64';

  const chromePath = path.join(
    base,
    latest,
    chromeFolder,
    'Google Chrome for Testing.app',
    'Contents',
    'MacOS',
    'Google Chrome for Testing',
  );

  return fs.existsSync(chromePath) ? chromePath : null;
}

function resolveChromiumPath() {

  if (process.env.CHROMIUM_PATH) {
    return process.env.CHROMIUM_PATH;
  }

  if (os.platform() === 'darwin') {
    const pw = findMacPlaywrightChromium();
    if (pw) return pw;
  }

  const linuxPaths = [
    '/usr/bin/chromium',
    '/usr/bin/chromium-browser',
    '/usr/bin/google-chrome',
    '/ms-playwright/chromium-1255/chrome-linux64/chrome',
    '/snap/bin/chromium',
    
    '/ms-playwright/chromium-1208/chrome-linux64/chrome',
    '/snap/bin/chromium'

  ];

  for (const p of linuxPaths) {
    if (fs.existsSync(p)) return p;
  }

  throw new Error('No Chromium executable found.');
}

const browser = await chromium.launch({
  executablePath: resolveChromiumPath()
  // args: [
  //   "--disable-dev-shm-usage",
  //   "--disable-setuid-sandbox"
  // ]
});
// chromium.launch({
//   args: [
//     "--disable-dev-shm-usage",
//     "--disable-setuid-sandbox"
//   ]
// })

const page = await browser.newPage();

//const [url, outputPdf] = process.argv.slice(2);

// if (!url || !outputPdf) {
//   console.error("Usage: node render.mjs <url> <output.pdf>");
//   process.exit(1);
// }

const chrome = process.env.CHROME_BIN ?? "google-chrome";

// const result = spawnSync(
//   chrome,
//   [
// await page.goto(`file://${process.cwd()}/002.html`);
// await page.goto(`file://${process.cwd()}/${url}`);

console.log(url + 'rnd' + wd);
console.log(outputPdf);


//await page.goto('file://'+url+'.html');

await page.goto('file://'+wd+'/'+url+'.html');
// await page.goto('file:///var/www/html/qt/26W/minor/poster/index.html'); // cannot get
await page.emulateMedia({ media: 'print' });

await page.pdf({
  // path: `${process.cwd()}/${outputPdf}`,
  path: `${wd}/${outputPdf}.pdf`,
  width: '841mm',
  height: '1190mm',
  printBackground: true,
  pageRanges: '1' // Only export the first page

});

await browser.close();
console.log('>>>>> poster PDF successfully created. <<<<<');

