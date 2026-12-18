// Build: embeds the disk files and produces one HTML file per game: dist/<spiel>/index.html.
import { readFileSync, writeFileSync, readdirSync, statSync, mkdirSync } from "node:fs";
import { join, relative, dirname } from "node:path";
import { build } from "esbuild";

// One build per game: GAME=vermeer (default) or GAME=hanse.
const GAMES = {
  vermeer: {
    disk: "../build/extracted/disk",
    saves: "../original/savegames",
    out: "dist/vermeer/index.html",
    exe: "vermeer",
    // only what the game needs
    keep: (p) => /^(vermeer|daten\.vam|v\.a|b\/.*\.bmap|v\.his\/[a-n]|v\.pic\/(bilder\.put|karte|vico|vicor|v_put|v_titel))$/.test(p),
    text: {
      TITLE: "Vermeer – Ariolasoft 1988",
      SEARCH: "Das Amiga-Wirtschaftsspiel Vermeer von 1988 läuft hier im Browser: Man reist ab 1918 um die Welt, kauft Plantagen, handelt Waren und ersteigert Gemälde. Bedienung mit Maus und Tastatur im Original-Pixellook, Spielstände bleiben im Browser. Retro-Spiel, Emulation, Strategiespiel.",
      H1: "VERMEER",
      SUB: "Ariolasoft 1988 · von Ralf Glau · Amiga-Original im Browser",
      HELP: "<li>Alles läuft mit der <b>Maus</b>, wie am Amiga: auf Felder, Symbole und JA/NEIN klicken.</li><li>Namen und Beträge über die <b>Tastatur</b> eingeben, mit <kbd>Enter</kbd> bestätigen.</li><li>Spielstände („Abspeichern“ in der Übersicht) bleiben in diesem Browser erhalten und lassen sich herunterladen.</li><li><b>Schneller</b> lässt die Zeit im Spiel vierfach laufen.</li>",
      OLD: "Alte Spielstände von 1989–1995 – bei „Altes Spiel weiter?“ JA wählen und den Namen eingeben",
    },
  },
  hanse: {
    disk: "../build/hanse/disk",
    saves: "../original/hanse/savegames",
    out: "dist/hanse/index.html",
    exe: "hanse",
    keep: (p) => !/^(c|l|s|libs|devs\/keymaps)\/|\.info$/.test(p),
    text: {
      TITLE: "Hanse – Ariolasoft 1988",
      SEARCH: "Das Amiga-Handelsspiel Hanse von 1988 läuft hier im Browser: Als Kaufmann im 14. Jahrhundert handelt man zwischen Lübeck, Visby, Bergen und Nowgorod, baut Schiffe und steigt in der Hanse auf. Bedienung mit Maus und Tastatur im Original-Pixellook, Spielstände bleiben im Browser. Retro-Spiel, Emulation, Strategiespiel.",
      H1: "HANSE",
      SUB: "Ariolasoft 1988 · von Ralf Glau und Thomas Heimen · Amiga-Original im Browser",
      HELP: "<li>Alles läuft mit der <b>Maus</b>, wie am Amiga: auf Felder, Symbole und JA/NEIN klicken.</li><li>Namen und Mengen über die <b>Tastatur</b> eingeben, mit <kbd>Enter</kbd> bestätigen. Bei „&gt; Taste &lt;“ eine Taste drücken oder klicken.</li><li>Gespeicherte Spiele bleiben in diesem Browser erhalten und lassen sich herunterladen.</li><li><b>Schneller</b> lässt das Spiel vierfach laufen.</li>",
      OLD: "Alte Spielstände – bei „Begonnenes Spiel fortsetzen?“ JA wählen und den Namen eingeben",
    },
  },
};
const game = GAMES[process.env.GAME ?? "vermeer"];
const disk = process.env.DISK ?? game.disk;
const saves = game.saves;
const keep = game.keep;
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
  `export const OLD_SAVES: string[] = ${JSON.stringify(old.sort())};\n` +
  `export const GAME = ${JSON.stringify({ exe: game.exe, savePrefix: game.exe + "-save:", oldText: game.text.OLD })};\n`);
console.log(`${Object.keys(files).length} Dateien eingebettet`);

const r = await build({ entryPoints: ["src/main.ts"], bundle: true, minify: true, write: false, format: "iife", target: "es2020" });
const js = r.outputFiles[0].text;
let html = readFileSync("index.template.html", "utf8");
for (const [k, v] of Object.entries(game.text)) html = html.replaceAll(`{{${k}}}`, v);
html = html.replace("/*SCRIPT*/", () => js.replace(/<\/script/gi, "<\\/script"));
mkdirSync(dirname(game.out), { recursive: true });
writeFileSync(game.out, html);
console.log(`${game.out}: ${(html.length / 1024).toFixed(0)} KB`);
