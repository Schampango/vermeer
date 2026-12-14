// Run Vermeer headless in Node and write screenshots.
//   npx esbuild test/run-node.ts --bundle --platform=node --outfile=build/run-node.cjs && node build/run-node.cjs [frames] [script]
import { readFileSync, readdirSync, statSync, writeFileSync, mkdirSync } from "node:fs";
import { join, relative } from "node:path";
import { deflateSync } from "node:zlib";
import { Amiga, InputEvent } from "../src/amiga";
import { CPUError } from "../src/m68k";

const diskDir = process.env.DISK ?? "../build/extracted/disk";
const outDir = process.env.OUT ?? "build/shots";
mkdirSync(outDir, { recursive: true });

function loadDir(m: Amiga, dir: string) {
  for (const f of readdirSync(dir)) {
    const p = join(dir, f);
    if (statSync(p).isDirectory()) loadDir(m, p);
    else m.files.set(relative(diskDir, p).toLowerCase(), new Uint8Array(readFileSync(p)));
  }
}

function png(path: string, w: number, h: number, rgba: Uint8Array) {
  const crcTable = new Int32Array(256).map((_, n) => { let c = n; for (let k = 0; k < 8; k++) c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1; return c; });
  const crc = (b: Uint8Array) => { let c = -1; for (const x of b) c = crcTable[(c ^ x) & 255] ^ (c >>> 8); return (c ^ -1) >>> 0; };
  const chunk = (type: string, data: Uint8Array) => {
    const b = new Uint8Array(12 + data.length); const dv = new DataView(b.buffer);
    dv.setUint32(0, data.length); b.set(new TextEncoder().encode(type), 4); b.set(data, 8);
    dv.setUint32(8 + data.length, crc(b.subarray(4, 8 + data.length))); return b;
  };
  const raw = new Uint8Array((w * 4 + 1) * h);
  for (let y = 0; y < h; y++) { raw[y * (w * 4 + 1)] = 0; raw.set(rgba.subarray(y * w * 4, (y + 1) * w * 4), y * (w * 4 + 1) + 1); }
  const ihdr = new Uint8Array(13); const dv = new DataView(ihdr.buffer);
  dv.setUint32(0, w); dv.setUint32(4, h); ihdr[8] = 8; ihdr[9] = 6;
  const parts = [new Uint8Array([137, 80, 78, 71, 13, 10, 26, 10]), chunk("IHDR", ihdr), chunk("IDAT", deflateSync(raw)), chunk("IEND", new Uint8Array())];
  writeFileSync(path, Buffer.concat(parts));
}

const m = new Amiga();
m.log = (s) => console.log(`[${m.frame}] ${s}`);
m.trace = !!process.env.TRACE;
m.onSave = (n, d) => { console.log(`GESPEICHERT ${n}: ${d.length} Byte, ${new TextDecoder("latin1").decode(d).split("\n").length - 1} Zeilen`); writeFileSync("build/save_" + n.replace(/\//g, "_"), d); };
if (process.env.RING) { m.pcRing = new Uint32Array(4096); m.breakOnText = process.env.RING; }
const cyclog: string[] = [];
if (process.env.WR) { const [lo, hi] = process.env.WR.split("-").map(x => parseInt(x, 16)); const of = m.mem.fill.bind(m.mem); (m.mem as any).fill = (v: number, a = 0, b = m.mem.length) => { if (a < hi && b > lo) console.log(`[${m.frame}] fill ${a.toString(16)}-${b.toString(16)} pc=${m.cpu.lastPC.toString(16)} ${new Error().stack!.split("\n")[2]}`); return of(v, a, b); }; const os = m.mem.set.bind(m.mem); (m.mem as any).set = (arr: ArrayLike<number>, a = 0) => { if (a < hi && a + arr.length > lo) console.log(`[${m.frame}] set ${a.toString(16)}+${arr.length.toString(16)} pc=${m.cpu.lastPC.toString(16)} ${new Error().stack!.split("\n")[2]}`); return os(arr, a); }; }
if (process.env.CIALOG) { m.ciaLog = new Map(); process.on('exit', () => console.log([...m.ciaLog!].map(([k, v]) => k.toString(16) + ':' + v).join(' '))); }
process.on('exit', () => { if (process.env.CYCLOG) require('fs').writeFileSync('build/cyc.txt', cyclog.join('\n')); });
if (process.env.WR) { const [lo, hi] = process.env.WR.split('-').map(x => parseInt(x, 16)); m.wlo = lo; m.whi = hi; }
if (process.env.CODE) { m.pcRing = new Uint32Array(4096); const [lo, hi] = process.env.CODE.split("-").map(x => parseInt(x, 16)); m.codeLo = lo; m.codeHi = hi; }
if (process.env.BREAK) { m.pcRing = new Uint32Array(4096); m.breakPC = parseInt(process.env.BREAK, 16); }
loadDir(m, diskDir);
if (process.env.PRELOAD) { const [path, name] = process.env.PRELOAD.split(":"); m.files.set(name, new Uint8Array(readFileSync(path))); }
m.boot(process.env.PROG ?? "vermeer");

const frames = Number(process.argv[2] ?? 300);
// script: "frame:action" e.g. "100:click:320,100;150:key:13"
const script = new Map<number, InputEvent[]>();
for (const part of (process.argv[3] ?? "").split(";").filter(Boolean)) {
  const [f, act, arg] = part.split(":");
  const evs: InputEvent[] = [];
  if (act === "move") { const [x, y] = arg.split(",").map(Number); evs.push({ kind: "move", x, y }); }
  if (act === "click") { const [x, y] = arg.split(",").map(Number); evs.push({ kind: "move", x, y }, { kind: "down", x, y }); script.set(Number(f) + 3, [{ kind: "up", x, y }]); }
  if (act === "type") evs.push({ kind: "key", key: -1, qual: 0, rawkey: 0, x: -2, y: 0, ...({ text: arg } as object) } as InputEvent);
  if (act === "shot") evs.push({ kind: "move", x: -1 });
  script.set(Number(f), [...(script.get(Number(f)) ?? []), ...evs]);
}
const shotAt = new Set((process.env.SHOTS ?? "").split(",").filter(Boolean).map(Number));
const rgba = new Uint8Array(640 * 256 * 4);
let lastPC = 0;
const t0 = Date.now(); let totalInstr = 0;
try {
  for (let f = 0; f < frames && !m.exited; f++) {
    const evs = script.get(f);
    if (evs) for (const e of evs) {
      if (e.x === -2) { for (const ch of (e as unknown as { text: string }).text.split("")) m.pressKey(ch === "|" ? "Enter" : ch); }
      else if (e.x !== -1) m.input.push(e);
    }
    m.vblank();
    const c0 = m.cpu.cycles; const t0 = m.time(); m.runSlice(Number(process.env.BUDGET ?? 400000), f >= Number(process.env.CYCFROM ?? 0) ? Number(process.env.CYCLES ?? Infinity) : Infinity); if (process.env.CYCLOG) cyclog.push(`${f} ${m.time() - t0}`); totalInstr += (m.cpu.cycles - c0) / 4;
    lastPC = m.cpu.pc;
    if (process.env.WATCH2 && f >= 140 && f <= 200 && f % 3 === 0) {
      const v = (o: number) => (m.r16(0x1fd02 + o) << 16) >> 16;
      console.log(f, "f54", v(0xf54), "fba", v(0xfba), "fbc", v(0xfbc), "fbe", v(0xfbe), "pc", m.cpu.pc.toString(16));
    }
    if (process.env.WATCH && f >= 595 && f <= 620) {
      const a0 = 0x4df70; const r = (o: number, n: number) => n === 1 ? m.mem[a0 + o] : n === 2 ? m.r16(a0 + o) : m.r32(a0 + o);
      const a2 = m.cpu.a[2]; const v = (o: number) => (m.r16(0x1fd02 + o) << 16) >> 16;
      console.log("   a2", a2.toString(16), "fbe", v(0xfbe), "fb8", v(0xfb8), "fba", v(0xfba), "fbc", v(0xfbc), "fa8", v(0xfa8), "fb0", v(0xfb0), "fac", v(0xfac), "fb4", v(0xfb4));
      console.log(f, "113a", r(0x113a, 2), "115a", r(0x115a, 1), "1158", r(0x1158, 1), "1136", r(0x1136, 4).toString(16), "112e", r(0x112e, 4).toString(16), "1154", r(0x1154, 4).toString(16), "win", m.window.toString(16));
    }
    if (shotAt.has(f) || evs?.some(e => e.x === -1)) { m.render(rgba, m.width); png(`${outDir}/f${f}.png`, m.width, m.height, rgba); }
  }
} catch (e) {
  if (e instanceof CPUError) console.log(`CPU-Fehler bei PC=$${e.pc.toString(16)}: ${e.message}`);
  else console.log(e);
  const c = m.cpu;
  console.log("D:", [...c.d].map(v => v.toString(16)).join(" "));
  console.log("A:", [...c.a].map(v => v.toString(16)).join(" "));
}
writeFileSync("build/mem.bin", m.mem);
if (m.pcRing) {
  const out: string[] = [];
  for (let k = 0; k < 4096; k++) out.push(m.pcRing[(m.ringPos + k) & 4095].toString(16));
  writeFileSync("build/ring.txt", out.join("\n"));
}
m.render(rgba, m.width);
png(`${outDir}/last.png`, m.width, m.height, rgba);
console.log("D:", [...m.cpu.d].map(v => v.toString(16)).join(" "));
console.log("A:", [...m.cpu.a].map(v => v.toString(16)).join(" "));
console.log(`${(totalInstr / 1e6).toFixed(1)} Mio. Befehle in ${Date.now() - t0} ms = ${(totalInstr / (Date.now() - t0) / 1000).toFixed(1)} Mio./s`);
console.log(`Ende: Frame ${m.frame}, PC=$${m.cpu.pc.toString(16)} (letzter ${lastPC.toString(16)}), exited=${m.exited}`);
