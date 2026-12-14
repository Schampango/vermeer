// Browser front end: canvas, input, save games, main loop.
import { Amiga } from "./amiga";
import { CPUError } from "./m68k";
import { DISK, OLD_SAVES, GAME } from "./disk-data";

const SAVE_PREFIX = GAME.savePrefix;
const INSTR_PER_FRAME = 150_000;

const canvas = document.getElementById("screen") as HTMLCanvasElement;
const ctx = canvas.getContext("2d")!;
const status = document.getElementById("status")!;
// The canvas is always 640 wide; each Amiga row is drawn twice. Low-resolution screens
// (320 pixels) are stretched to that width, so their pixels come out square as well.
const OUT_W = 640;
let W = 640, H = 204;
let img = ctx.createImageData(W, H);
let big = ctx.createImageData(OUT_W, H * 2);
function fitCanvas() {
  const w = Math.max(1, m.width), h = Math.max(1, m.height);
  if (w === W && h === H && canvas.width === OUT_W) return;
  W = w; H = h;
  canvas.width = OUT_W; canvas.height = H * 2;
  img = ctx.createImageData(W, H);
  big = ctx.createImageData(OUT_W, H * 2);
}

function b64(s: string): Uint8Array {
  const bin = atob(s); const out = new Uint8Array(bin.length);
  for (let i = 0; i < bin.length; i++) out[i] = bin.charCodeAt(i);
  return out;
}

let m: Amiga;
let running = true;
let turbo = false;

function boot() {
  m = new Amiga();
  m.log = (s) => console.debug(s);
  for (const [name, data] of Object.entries(DISK)) m.files.set(name, b64(data));
  // save games kept in the browser
  for (let i = 0; i < localStorage.length; i++) {
    const k = localStorage.key(i)!;
    if (k.startsWith(SAVE_PREFIX)) m.files.set(k.slice(SAVE_PREFIX.length), b64(localStorage.getItem(k)!));
  }
  m.onSave = (name, data) => {
    if (name.includes("/") || (name in DISK && !OLD_SAVES.includes(name))) return; // game files, not save games
    let s = ""; for (const b of data) s += String.fromCharCode(b);
    try { localStorage.setItem(SAVE_PREFIX + name, btoa(s)); } catch { /* voll oder gesperrt */ }
    showSaves();
    flash(`Spielstand „${name.toUpperCase()}“ gespeichert`);
  };
  m.onSound = playSound;
  m.boot(GAME.exe);
  running = true;
}

// ------------------------------------------------------------ sound (audio.device → WebAudio)
let actx: AudioContext | null = null;
let soundOn = true;
const chanEnd = [0, 0, 0, 0];
function audioCtx(): AudioContext | null {
  if (!actx) { try { actx = new AudioContext(); } catch { return null; } }
  return actx;
}
function playSound(samples: Int8Array, period: number, volume: number, cycles: number, unit: number) {
  if (!soundOn || turbo) return;
  const ac = audioCtx(); if (!ac || ac.state !== "running") return;
  const rate = 3546895 / period, outRate = ac.sampleRate;
  const total = Math.min(samples.length * cycles, rate * 4) ; // at most 4 s
  const n = Math.max(1, Math.round(total * outRate / rate));
  const buf = ac.createBuffer(1, n, outRate), out = buf.getChannelData(0);
  const g = Math.min(64, volume) / 64 / 128 * 0.5;
  for (let i = 0; i < n; i++) out[i] = samples[Math.floor(i * rate / outRate) % samples.length] * g;
  const ch = Math.max(0, [1, 2, 4, 8].findIndex(b => unit & b));
  const src = ac.createBufferSource(); src.buffer = buf; src.connect(ac.destination);
  const t = Math.max(ac.currentTime + 0.02, chanEnd[ch]);
  chanEnd[ch] = t + n / outRate;
  src.start(t);
}
function wakeAudio() { const ac = audioCtx(); if (ac && ac.state === "suspended") ac.resume().catch(() => {}); }
window.addEventListener("pointerdown", wakeAudio);
window.addEventListener("keydown", wakeAudio);

// The Amiga (PAL) shows 50 frames per second; screens refresh at 60, 120 Hz or more.
let lastTime = -1, owed = 0;
function frame(now: number) {
  if (lastTime < 0) lastTime = now;
  owed = Math.min(owed + (now - lastTime) / 20, 4); // 20 ms per Amiga frame, catch up at most 4
  lastTime = now;
  if (running && owed >= 1) {
    try {
      const n = Math.floor(owed) * (turbo ? 4 : 1);
      owed -= Math.floor(owed);
      for (let k = 0; k < n && !m.exited; k++) { m.vblank(); m.runSlice(INSTR_PER_FRAME); }
    } catch (e) {
      running = false;
      const msg = e instanceof CPUError ? `${e.message} (PC $${e.pc.toString(16)})` : String(e);
      status.textContent = "Fehler in der Emulation: " + msg;
      console.error(e);
    }
    if (m.exited) { running = false; status.textContent = "Das Spiel wurde beendet. Neu laden, um noch einmal zu spielen."; }
    fitCanvas();
    m.render(img.data, W);
    // double the rows (hires pixels are twice as tall as wide), stretch low resolution
    const src = new Uint32Array(img.data.buffer), dst = new Uint32Array(big.data.buffer);
    const row = new Uint32Array(OUT_W);
    for (let y = 0; y < H; y++) {
      if (W === OUT_W) row.set(src.subarray(y * W, (y + 1) * W));
      else for (let x = 0; x < OUT_W; x++) row[x] = src[y * W + Math.floor(x * W / OUT_W)];
      dst.set(row, y * 2 * OUT_W); dst.set(row, (y * 2 + 1) * OUT_W);
    }
    ctx.putImageData(big, 0, 0);
  }
  requestAnimationFrame(frame);
}

// --------------------------------------------------------------- input
function amigaXY(e: MouseEvent | Touch) {
  const r = canvas.getBoundingClientRect();
  const x = Math.round((e.clientX - r.left) / r.width * W);
  const y = Math.round((e.clientY - r.top) / r.height * H);
  return { x: Math.max(0, Math.min(W - 1, x)), y: Math.max(0, Math.min(H - 1, y)) };
}
canvas.addEventListener("mousemove", (e) => { const p = amigaXY(e); m.input.push({ kind: "move", ...p }); });
canvas.addEventListener("mousedown", (e) => { e.preventDefault(); const p = amigaXY(e); m.input.push({ kind: "down", ...p }); canvas.focus(); });
window.addEventListener("mouseup", (e) => { const p = amigaXY(e); m.input.push({ kind: "up", ...p }); });
canvas.addEventListener("contextmenu", (e) => e.preventDefault());
canvas.addEventListener("touchstart", (e) => { e.preventDefault(); const p = amigaXY(e.touches[0]); m.input.push({ kind: "move", ...p }, { kind: "down", ...p }); }, { passive: false });
canvas.addEventListener("touchmove", (e) => { e.preventDefault(); const p = amigaXY(e.touches[0]); m.input.push({ kind: "move", ...p }); }, { passive: false });
canvas.addEventListener("touchend", (e) => { e.preventDefault(); m.input.push({ kind: "up", x: m.mouseX, y: m.mouseY }); }, { passive: false });

window.addEventListener("keydown", (e) => {
  if ((e.target as HTMLElement).tagName === "INPUT") return;
  if (e.ctrlKey || e.metaKey || e.altKey) return;
  const k = e.key;
  if (k.length === 1 || ["Enter", "Backspace", "Escape", "Delete", "Tab", "ArrowUp", "ArrowDown", "ArrowLeft", "ArrowRight"].includes(k) || /^F\d+$/.test(k)) {
    e.preventDefault();
    m.pressKey(k.length === 1 ? k : k);
  }
});

// --------------------------------------------------------------- UI
const savesEl = document.getElementById("saves")!;
function showSaves() {
  const names: string[] = [];
  for (let i = 0; i < localStorage.length; i++) { const k = localStorage.key(i)!; if (k.startsWith(SAVE_PREFIX)) names.push(k.slice(SAVE_PREFIX.length)); }
  const builtin = OLD_SAVES.filter(n => !names.includes(n));
  savesEl.innerHTML = "";
  const add = (label: string, list: string[], own: boolean) => {
    if (!list.length) return;
    const h = document.createElement("div"); h.className = "savehead"; h.textContent = label; savesEl.appendChild(h);
    for (const n of list.sort()) {
      const row = document.createElement("div"); row.className = "save";
      const name = document.createElement("code"); name.textContent = n.toUpperCase(); row.appendChild(name);
      if (own) {
        const dl = document.createElement("button"); dl.textContent = "Herunterladen";
        dl.onclick = async () => {
          const data = b64(localStorage.getItem(SAVE_PREFIX + n)!);
          const host = (window as unknown as { claude?: { use(n: string): Promise<{ save(o: { filename: string; data: Uint8Array }): Promise<unknown> } | null> } }).claude;
          if (host) {
            const dlc = await host.use("downloads").catch(() => null);
            if (dlc) { try { await dlc.save({ filename: n.toUpperCase() + ".txt", data }); } catch { flash("Download abgebrochen"); } return; }
            flash("Download hier nicht möglich – „Kopieren“ benutzen.");
            return;
          }
          const a = document.createElement("a"); a.href = URL.createObjectURL(new Blob([data.slice().buffer])); a.download = n.toUpperCase(); a.click();
        };
        const cp = document.createElement("button"); cp.textContent = "Kopieren";
        cp.onclick = async () => {
          const data = b64(localStorage.getItem(SAVE_PREFIX + n)!);
          let t = ""; for (const b of data) t += String.fromCharCode(b);
          try { await navigator.clipboard.writeText(t); flash(`${n.toUpperCase()} in die Zwischenablage kopiert`); } catch { flash("Kopieren nicht möglich"); }
        };
        const del = document.createElement("button"); del.textContent = "Löschen";
        del.onclick = () => {
          if (del.dataset.armed) { localStorage.removeItem(SAVE_PREFIX + n); m.files.delete(n); showSaves(); flash(`${n.toUpperCase()} gelöscht`); return; }
          del.dataset.armed = "1"; del.textContent = "Wirklich löschen?";
          setTimeout(() => { delete del.dataset.armed; del.textContent = "Löschen"; }, 3000);
        };
        row.append(dl, cp, del);
      }
      savesEl.appendChild(row);
    }
  };
  add("Eigene Spielstände (im Browser gespeichert)", names, true);
  add(GAME.oldText, builtin, false);
}

document.getElementById("import")!.addEventListener("change", async (e) => {
  const f = (e.target as HTMLInputElement).files?.[0]; if (!f) return;
  const data = new Uint8Array(await f.arrayBuffer());
  const name = f.name.toLowerCase().replace(/\.txt$/, "").replace(/[^a-z0-9._-]/g, "").slice(0, 30) || "import";
  let s = ""; for (const b of data) s += String.fromCharCode(b);
  localStorage.setItem(SAVE_PREFIX + name, btoa(s));
  m.files.set(name, data); showSaves(); flash(`Spielstand „${name.toUpperCase()}“ importiert`);
});
document.getElementById("restart")!.addEventListener("click", () => { boot(); status.textContent = ""; });
const turboBtn = document.getElementById("turbo") as HTMLButtonElement;
turboBtn.addEventListener("click", () => { turbo = !turbo; turboBtn.textContent = turbo ? "Normale Geschwindigkeit" : "Schneller"; });

const soundBtn = document.getElementById("sound") as HTMLButtonElement | null;
soundBtn?.addEventListener("click", () => { soundOn = !soundOn; soundBtn.textContent = soundOn ? "Ton aus" : "Ton an"; });

let flashTimer = 0;
function flash(s: string) { status.textContent = s; clearTimeout(flashTimer); flashTimer = window.setTimeout(() => { if (running) status.textContent = ""; }, 4000); }

boot();
showSaves();
requestAnimationFrame(frame);
canvas.focus();
