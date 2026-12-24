import fs from "node:fs";
import http from "node:http";
import { createRequire } from "node:module";
import path from "node:path";

const require = createRequire(import.meta.url);
const pwDir = process.env.PW_RUNNER_DIR || "/tmp/pw-runner";
const pw = require(path.join(pwDir, "node_modules/playwright-core/index.js"));

const rootDir = process.cwd();
const engineName = process.env.PW_BROWSER || "chromium";
const browserType = pw[engineName];

if (!browserType) {
  console.error(`Unsupported PW_BROWSER=${engineName}`);
  process.exit(2);
}

const MIME = {
  ".html": "text/html; charset=utf-8",
  ".png": "image/png",
  ".webmanifest": "application/manifest+json",
  ".xml": "application/xml; charset=utf-8",
  ".txt": "text/plain; charset=utf-8",
  ".json": "application/json",
};

const VIEWPORTS = [
  { name: "iphone-se-portrait", width: 320, height: 568 },
  { name: "samsung-galaxy-360", width: 360, height: 800 },
  { name: "iphone-se-modern", width: 375, height: 667 },
  { name: "iphone16-xiaomi-redmi", width: 393, height: 852 },
  { name: "xiaomi-poco-873", width: 393, height: 873 },
  { name: "samsung-ultra-412", width: 412, height: 915 },
  { name: "iphone16-promax", width: 430, height: 932 },
  { name: "vga-640x480", width: 640, height: 480 },
  { name: "ipad-portrait", width: 768, height: 1024 },
  { name: "mobile-landscape-852", width: 852, height: 393 },
  { name: "ipad-landscape", width: 1024, height: 768 },
  { name: "macbook-1440", width: 1440, height: 900 },
  { name: "qhd-2560", width: 2560, height: 1440 },
  { name: "uhd-4k", width: 3840, height: 2160 },
];

const STATIC_ROUTES = new Map([
  ["/", { file: path.join(rootDir, "index.html"), ext: ".html" }],
  ["/index.html", { file: path.join(rootDir, "index.html"), ext: ".html" }],
  [
    "/site.webmanifest",
    { file: path.join(rootDir, "site.webmanifest"), ext: ".webmanifest" },
  ],
  ["/robots.txt", { file: path.join(rootDir, "robots.txt"), ext: ".txt" }],
  ["/sitemap.xml", { file: path.join(rootDir, "sitemap.xml"), ext: ".xml" }],
  [
    "/Resources/AppIcon.iconset/icon_128x128.png",
    {
      file: path.join(
        rootDir,
        "Resources",
        "AppIcon.iconset",
        "icon_128x128.png",
      ),
      ext: ".png",
    },
  ],
  [
    "/Resources/AppIcon.iconset/icon_256x256.png",
    {
      file: path.join(
        rootDir,
        "Resources",
        "AppIcon.iconset",
        "icon_256x256.png",
      ),
      ext: ".png",
    },
  ],
]);

const server = http.createServer((req, res) => {
  const urlPath = (req.url || "/").split("?")[0];
  if (urlPath === "/markdown-sample.html") {
    res.writeHead(200, {
      "Content-Type": "text/html; charset=utf-8",
      "X-Content-Type-Options": "nosniff",
      "X-Frame-Options": "DENY",
    });
    res.end(`<!DOCTYPE html>
<html lang="en"><head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<meta http-equiv="Content-Security-Policy" content="default-src 'none'; style-src 'unsafe-inline'; img-src data:;">
<style>
*,*::before,*::after{box-sizing:border-box}
html,body{margin:0;padding:18px 22px;max-width:100%;overflow-x:hidden;overflow-wrap:anywhere}
pre{max-width:100%;overflow-x:auto;padding:12px}
table{display:block;overflow-x:auto;width:max-content;max-width:100%;border-collapse:collapse}
th,td{border:1px solid #cbd5e1;padding:6px 12px}
@media(max-width:600px){html,body{padding:12px 14px}}
</style></head><body>
<h1>Responsive Preview Check</h1>
<p>SuperLongIdentifierWithoutSpacesToVerifyWrappingBehaviorInSmallMobileScreens_ABCDEFGHIJKLMNOPQRSTUVWXYZ_0123456789</p>
<table><thead><tr><th>Engine</th><th>Version</th><th>License</th><th>Notes</th><th>Platform</th></tr></thead>
<tbody><tr><td>Scintilla</td><td>5.7.0</td><td>HPND</td><td>macOS Cocoa Port + C++20</td><td>macOS 10.15+ Universal</td></tr></tbody></table>
</body></html>`);
    return;
  }

  const entry = STATIC_ROUTES.get(urlPath);
  if (!entry || !fs.existsSync(entry.file)) {
    res.writeHead(404);
    res.end("Not found");
    return;
  }

  res.writeHead(200, {
    "Content-Type": MIME[entry.ext] || "application/octet-stream",
    "X-Content-Type-Options": "nosniff",
    "X-Frame-Options": "DENY",
    "Referrer-Policy": "no-referrer",
    "Content-Security-Policy":
      "default-src 'self'; style-src 'self' 'unsafe-inline'; script-src 'self' 'unsafe-inline'; img-src 'self' data:",
  });
  fs.createReadStream(entry.file).pipe(res);
});

await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve));
const { port } = server.address();
const baseUrl = `http://127.0.0.1:${port}/`;

const launchArgs =
  engineName === "chromium"
    ? [
        "--disable-gpu",
        "--disable-dev-shm-usage",
        "--no-sandbox",
        "--disable-extensions",
        "--mute-audio",
      ]
    : [];

const browser = await browserType.launch({ headless: true, args: launchArgs });
const errors = [];
const report = [];

try {
  for (const vp of VIEWPORTS) {
    const context = await browser.newContext({
      viewport: { width: vp.width, height: vp.height },
    });
    const page = await context.newPage();
    page.on("console", (m) => {
      if (m.type() === "error")
        errors.push(`[${vp.name}] console.error: ${m.text()}`);
    });
    page.on("pageerror", (e) =>
      errors.push(`[${vp.name}] pageerror: ${e.message}`),
    );

    await page.goto(baseUrl, { waitUntil: "networkidle", timeout: 25000 });
    const metrics = await page.evaluate(() => {
      const overflowX =
        document.documentElement.scrollWidth -
        document.documentElement.clientWidth;
      const brokenImgs = Array.from(document.querySelectorAll("img")).filter(
        (img) => !img.complete || img.naturalWidth === 0,
      ).length;
      const nav = performance.getEntriesByType("navigation")[0];
      const paintMs = nav ? Math.round(nav.domContentLoadedEventEnd) : 0;
      const clippedEls = [];
      for (const el of document.querySelectorAll(
        "h1, .btn, .pill, .card, .hero-sub",
      )) {
        const r = el.getBoundingClientRect();
        if (r.width > 0 && r.right > window.innerWidth + 1) {
          clippedEls.push(
            `${el.tagName}.${el.className}:${Math.round(r.right)}>${window.innerWidth}`,
          );
        }
      }
      return { overflowX, brokenImgs, paintMs, clippedEls };
    });

    if (vp.name === "iphone16-xiaomi-redmi") {
      await page.click("#lang-toggle");
      const switchedText = await page.textContent("h1");
      if (!switchedText || !switchedText.includes("Scintilla")) {
        errors.push("[i18n-toggle] language toggle failed");
      }
      const mdPage = await context.newPage();
      await mdPage.goto(`${baseUrl}markdown-sample.html`, {
        waitUntil: "load",
        timeout: 15000,
      });
      const mdOverflow = await mdPage.evaluate(
        () =>
          document.documentElement.scrollWidth -
          document.documentElement.clientWidth,
      );
      if (mdOverflow > 0) {
        errors.push(`[markdown-sample mobile] overflowX=${mdOverflow}`);
      }
      await mdPage.close();
    }

    report.push({
      viewport: vp.name,
      width: vp.width,
      height: vp.height,
      ...metrics,
    });
    if (
      metrics.overflowX > 0 ||
      metrics.brokenImgs > 0 ||
      metrics.clippedEls.length > 0
    ) {
      errors.push(`[${vp.name}] failed checks: ${JSON.stringify(metrics)}`);
    }
    await context.close();
  }
} finally {
  await browser.close();
  server.close();
}

console.log(
  JSON.stringify(
    { browser: engineName, viewportsChecked: report.length, report, errors },
    null,
    2,
  ),
);
if (errors.length > 0) {
  process.exit(1);
}
