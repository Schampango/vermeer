// Build: embeds the disk files and produces a single dist/index.html.
import { readFileSync, writeFileSync, readdirSync, statSync, mkdirSync } from "node:fs";
import { join, relative } from "node:path";
import { build } from "esbuild";

const disk = process.env.DISK ?? "../build/extracted/disk";
const saves = "../original/savegames";
// only what the game needs
const keep = (p) => /^(vermeer|daten\.vam|v\.a|b\/.*\.bmap|v\.his\/[a-n]|v\.pic\/(bilder\.put|karte|vico|vicor|v_put|v_titel))$/.test(p);
const files = {};
function walk(dir, base) {
  for (const f of readdirSync(dir)) {
    const p = join(dir, f);
    if (statSync(p).isDirectory()) walk(p, base);
    else { const rel = relative(base, p).toLowerCase(); if (keep(rel)) files[rel] = readFileSync(p).toString("base64"); }
  }
}
walk(disk, disk);
const old = [];
for (const group of readdirSync(saves)) for (const f of readdirSync(join(saves, group))) {
  const n = f.toLowerCase(); files[n] = readFileSync(join(saves, group, f)).toString("base64"); old.push(n);
}
mkdirSync("src", { recursive: true });
writeFileSync("src/disk-data.ts",
  "// Erzeugt von build.mjs – nicht von Hand ändern.\n" +
  `export const DISK: Record<string, string> = ${JSON.stringify(files)};\n` +
  `export const OLD_SAVES: string[] = ${JSON.stringify(old.sort())};\n`);
console.log(`${Object.keys(files).length} Dateien eingebettet`);

const r = await build({ entryPoints: ["src/main.ts"], bundle: true, minify: true, write: false, format: "iife", target: "es2020" });
const js = r.outputFiles[0].text;
const html = readFileSync("index.template.html", "utf8").replace("/*SCRIPT*/", () => js.replace(/<\/script/gi, "<\\/script"));
mkdirSync("dist", { recursive: true });
writeFileSync("dist/index.html", html);
console.log(`dist/index.html: ${(html.length / 1024).toFixed(0)} KB`);
