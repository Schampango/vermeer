// A small high-level emulation of AmigaOS 1.3, just enough to run Vermeer.
//
// The original 68000 code (game + BASIC runtime) runs unchanged on the M68K
// interpreter. Library calls land on line-A opcodes placed in the library
// jump tables and are implemented here in TypeScript. Screen bitplanes live
// in emulated memory, because the BASIC runtime draws into them directly.

import { M68K, Bus, CPUError } from "./m68k";
import { LVO } from "./lvo";
import { FONT8X8 } from "./font8x8";

const MEM_SIZE = 0x200000; // 2 MB, chip and fast in one
/** graphics.library takes WORD coordinates: sign-extend the low 16 bits */
const W = (v: number) => (v << 16) >> 16;

export interface InputEvent {
  kind: "move" | "down" | "up" | "key";
  x?: number; y?: number;
  key?: number;      // ASCII / Latin-1 code for "key"
  rawkey?: number;
  qual?: number;
}

// Amiga raw key codes, German keymap (normal, shifted)
const KEYMAP: Record<number, [string, string]> = {
  0x00: ["`", "~"], 0x01: ["1", "!"], 0x02: ["2", "\""], 0x03: ["3", "§"], 0x04: ["4", "$"], 0x05: ["5", "%"],
  0x06: ["6", "&"], 0x07: ["7", "/"], 0x08: ["8", "("], 0x09: ["9", ")"], 0x0a: ["0", "="], 0x0b: ["ß", "?"],
  0x0c: ["'", "`"], 0x10: ["q", "Q"], 0x11: ["w", "W"], 0x12: ["e", "E"], 0x13: ["r", "R"], 0x14: ["t", "T"],
  0x15: ["z", "Z"], 0x16: ["u", "U"], 0x17: ["i", "I"], 0x18: ["o", "O"], 0x19: ["p", "P"], 0x1a: ["ü", "Ü"],
  0x1b: ["+", "*"], 0x20: ["a", "A"], 0x21: ["s", "S"], 0x22: ["d", "D"], 0x23: ["f", "F"], 0x24: ["g", "G"],
  0x25: ["h", "H"], 0x26: ["j", "J"], 0x27: ["k", "K"], 0x28: ["l", "L"], 0x29: ["ö", "Ö"], 0x2a: ["ä", "Ä"],
  0x2b: ["#", "^"], 0x30: ["<", ">"], 0x31: ["y", "Y"], 0x32: ["x", "X"], 0x33: ["c", "C"], 0x34: ["v", "V"],
  0x35: ["b", "B"], 0x36: ["n", "N"], 0x37: ["m", "M"], 0x38: [",", ";"], 0x39: [".", ":"], 0x3a: ["-", "_"],
  0x40: [" ", " "], 0x41: ["\b", "\b"], 0x42: ["\t", "\t"], 0x44: ["\r", "\r"], 0x45: ["\x1b", "\x1b"],
  0x46: ["\x7f", "\x7f"], 0x4c: ["\x9bA", "\x9bT"], 0x4d: ["\x9bB", "\x9bS"], 0x4e: ["\x9bC", "\x9b C"], 0x4f: ["\x9bD", "\x9b D"],
  0x50: ["\x9b0~", "\x9b10~"], 0x51: ["\x9b1~", "\x9b11~"], 0x52: ["\x9b2~", "\x9b12~"], 0x53: ["\x9b3~", "\x9b13~"],
  0x54: ["\x9b4~", "\x9b14~"], 0x55: ["\x9b5~", "\x9b15~"], 0x56: ["\x9b6~", "\x9b16~"], 0x57: ["\x9b7~", "\x9b17~"],
  0x58: ["\x9b8~", "\x9b18~"], 0x59: ["\x9b9~", "\x9b19~"], 0x43: ["\r", "\r"],
};
const SPECIAL: Record<string, number> = { Enter: 0x44, Backspace: 0x41, Tab: 0x42, Escape: 0x45, Delete: 0x46,
  ArrowUp: 0x4c, ArrowDown: 0x4d, ArrowRight: 0x4e, ArrowLeft: 0x4f, F1: 0x50, F2: 0x51, F3: 0x52, F4: 0x53, F5: 0x54,
  F6: 0x55, F7: 0x56, F8: 0x57, F9: 0x58, F10: 0x59 };
function rawToString(code: number, qual: number): string {
  const e = KEYMAP[code]; if (!e) return "";
  return (qual & 3) ? e[1] : e[0];
}
function stringToRaw(ch: string): [number, number] | null {
  if (ch in SPECIAL) return [SPECIAL[ch], 0];
  for (const [k, [n, sh]] of Object.entries(KEYMAP)) {
    if (n === ch) return [Number(k), 0];
    if (sh === ch) return [Number(k), 1];
  }
  return null;
}

export type Handler = (m: Amiga) => number | void | "block";

interface Lib { name: string; index: number; base: number; fns: Map<number, Handler>; }

interface FileHandle { name: string; data: Uint8Array; len: number; pos: number; dirty: boolean; }

// IDCMP classes
const MOUSEBUTTONS = 0x8, MOUSEMOVE = 0x10, RAWKEY = 0x400, VANILLAKEY = 0x200000, INTUITICKS = 0x400000;
const SELECTDOWN = 0x68, SELECTUP = 0xe8;

export class Amiga implements Bus {
  mem = new Uint8Array(MEM_SIZE);
  cpu: M68K;
  libs: Lib[] = [];
  libByName = new Map<string, Lib>();
  log: (s: string) => void = () => {};
  trace = false;
  exited = false;
  yieldRequested = false;
  frame = 0;
  pcRing: Uint32Array | null = null;
  ringPos = 0;
  breakOnText: string | null = null;
  breakPC = -1;
  codeLo = 0; codeHi = 0;

  // memory allocator
  private heapTop = 0x10000;
  allocs = new Map<number, number>();
  private free: [number, number][] = [];

  // files
  files = new Map<string, Uint8Array>();
  private handles = new Map<number, FileHandle>();
  onSave: ((name: string, data: Uint8Array) => void) | null = null;
  ioErr = 0;

  // display
  screen = 0; window = 0; bitmap = 0;
  width = 640; height = 204; depth = 4;
  palette = new Uint16Array(32);
  userPort = 0;
  mouseX = 0; mouseY = 0; mouseDown = false;
  input: InputEvent[] = [];
  private portMsgs = new Map<number, number[]>();
  private get pendingMsgs(): number[] {
    let q = this.portMsgs.get(this.userPort);
    if (!q) { q = []; this.portMsgs.set(this.userPort, q); }
    return q;
  }
  private idcmp = 0;
  wbScreen = 0;
  private sigBit = 0;

  // structures
  execBase = 0; task = 0;

  constructor() {
    this.cpu = new M68K(this);
    this.cpu.onLineA = (op) => this.lineA(op);
  }

  // ------------------------------------------------------------ bus
  read8(a: number) {
    a >>>= 0;
    this.busCycles += 4;
    if (a < MEM_SIZE) return this.mem[a];
    return this.hwRead(a, 1);
  }
  read16(a: number) {
    a >>>= 0;
    this.busCycles += 4;
    if (a + 1 < MEM_SIZE) return (this.mem[a] << 8) | this.mem[a + 1];
    return this.hwRead(a, 2);
  }
  read32(a: number) {
    a >>>= 0;
    this.busCycles += 8;
    if (a + 3 < MEM_SIZE) return ((this.mem[a] << 24) | (this.mem[a + 1] << 16) | (this.mem[a + 2] << 8) | this.mem[a + 3]) >>> 0;
    return ((this.read16(a) << 16) | this.read16(a + 2)) >>> 0;
  }
  wlo = -1; whi = -1;
  /** Approximate 68000 time: 4 cycles per bus word, plus extras (MUL/DIV, OS calls). */
  busCycles = 0;
  /** Extra time for the OS call being handled (set by graphics handlers). */
  hleCost = 0;
  /** CPU time per frame while the game runs a loop that polls mouse/joystick (about an Amiga 500). */
  pollCycles = 40000;
  private sliceStart = 0;
  private polled = -1e12;
  ciaLog: Map<number, number> | null = null;
  time() { return this.busCycles + this.cpu.extraCycles; }
  private wchk(a: number, n: number, v: number) { if (a + n > this.wlo && a < this.whi) console.log(`[${this.frame}] W${n} ${a.toString(16)}=${(v>>>0).toString(16)} pc=${this.cpu.lastPC.toString(16)}`); }
  write8(a: number, v: number) { a >>>= 0; this.busCycles += 4; if (this.whi > 0) this.wchk(a, 1, v); if (a < MEM_SIZE) this.mem[a] = v; }
  write16(a: number, v: number) { a >>>= 0; this.busCycles += 4; if (this.whi > 0) this.wchk(a, 2, v); if (a + 1 < MEM_SIZE) { this.mem[a] = v >> 8; this.mem[a + 1] = v; } }
  write32(a: number, v: number) { this.busCycles += 8; if (this.whi > 0) this.wchk(a >>> 0, 4, v);
    a >>>= 0;
    if (a + 3 < MEM_SIZE) { this.mem[a] = v >>> 24; this.mem[a + 1] = v >>> 16; this.mem[a + 2] = v >>> 8; this.mem[a + 3] = v; }
  }

  private hwRead(a: number, size: number): number {
    // CIA-A PRA ($BFE001 and mirrors): bit 6 = left mouse button (active low)
    // The game reads mouse button or joystick itself: it runs a loop that waits for input.
    if (!this.inNested) { this.polled = this.time(); if (this.ciaLog) this.ciaLog.set(this.frame, (this.ciaLog.get(this.frame) ?? 0) + 1); }
    if ((a & 0xfff000) === 0xbfe000) return (this.mouseDown ? 0 : 0x40) | 0x80 | 0x3f;
    if (a === 0xdff00a || a === 0xdff00c) return 0; // JOYxDAT
    if (a === 0xdff006) return (this.frame * 7) & 0xffff; // VHPOSR
    void size;
    return 0;
  }

  // ------------------------------------------------------------ helpers
  r16(a: number) { return this.read16(a); }
  r32(a: number) { return this.read32(a); }
  w16(a: number, v: number) { this.write16(a, v); }
  w32(a: number, v: number) { this.write32(a, v); }
  str(a: number, max = 256): string {
    let s = "";
    for (let i = 0; i < max; i++) { const c = this.mem[a + i]; if (!c) break; s += String.fromCharCode(c); }
    return s;
  }
  bstr(bptr: number): string {
    const a = bptr << 2; const n = this.mem[a];
    let s = ""; for (let i = 0; i < n; i++) s += String.fromCharCode(this.mem[a + 1 + i]);
    return s;
  }
  putStr(a: number, s: string) { for (let i = 0; i < s.length; i++) this.mem[a + i] = s.charCodeAt(i) & 0xff; this.mem[a + s.length] = 0; }

  alloc(size: number, clear = true): number {
    size = (size + 7) & ~7;
    if (size === 0) size = 8;
    for (let i = 0; i < this.free.length; i++) {
      const [a, s] = this.free[i];
      if (s >= size) {
        if (s === size) this.free.splice(i, 1); else this.free[i] = [a + size, s - size];
        if (this.whi > 0 && a < this.whi && a + size > this.wlo) console.log(`[${this.frame}] alloc ${a.toString(16)}+${size.toString(16)} pc=${this.cpu.lastPC.toString(16)}`);
        this.allocs.set(a, size);
        if (clear) this.mem.fill(0, a, a + size);
        return a;
      }
    }
    const a = this.heapTop;
    if (a + size > MEM_SIZE - 0x1000) return 0;
    this.heapTop += size;
    if (this.whi > 0 && a < this.whi && a + size > this.wlo) console.log(`[${this.frame}] alloc(top) ${a.toString(16)}+${size.toString(16)} pc=${this.cpu.lastPC.toString(16)}`);
    this.allocs.set(a, size);
    if (clear) this.mem.fill(0, a, a + size);
    return a;
  }
  freeMem(a: number) {
    const s = this.allocs.get(a);
    if (s === undefined) return;
    this.allocs.delete(a);
    if (this.whi > 0 && a < this.whi && a + s > this.wlo) console.log(`[${this.frame}] free ${a.toString(16)}+${s.toString(16)} pc=${this.cpu.lastPC.toString(16)}`);
    this.free.push([a, s]);
  }
  availMem() { return MEM_SIZE - this.heapTop + this.free.reduce((t, f) => t + f[1], 0); }

  // ------------------------------------------------------------ libraries
  addLib(name: string, nFuncs: number, posSize: number, fns: Record<number, Handler>): Lib {
    const index = this.libs.length;
    const negSize = nFuncs * 6 + 6;
    const block = this.alloc(negSize + posSize);
    const base = block + negSize;
    for (let k = 1; k <= nFuncs; k++) {
      const slot = base - 6 * k;
      this.w16(slot, 0xa000 | (index << 8) | k);
      this.w16(slot + 2, 0x4e75); // RTS (never reached)
    }
    const nameA = this.alloc(name.length + 1); this.putStr(nameA, name);
    this.mem[base + 8] = 9; // NT_LIBRARY
    this.w32(base + 10, nameA);
    this.w16(base + 16, negSize); this.w16(base + 18, posSize);
    this.w16(base + 20, 34); // lib_Version
    const lib: Lib = { name, index, base, fns: new Map() };
    for (const [k, f] of Object.entries(fns)) lib.fns.set(Number(k), f);
    this.libs.push(lib);
    this.libByName.set(name, lib);
    return lib;
  }

  private lineA(op: number) {
    const lib = this.libs[(op >> 8) & 0xf];
    const lvo = (op & 0xff) * 6;
    const f = lib?.fns.get(lvo);
    const cpu = this.cpu;
    if (!f) {
      const nm = LVO[lib?.name.replace(".library", "")]?.[lvo]?.[0] ?? "?";
      throw new CPUError(`unimplemented ${lib?.name} -${lvo} ${nm}`, this.cpu.lastPC);
    }
    if (this.trace) {
      const nm = LVO[lib.name.replace(".library", "")]?.[lvo]?.[0] ?? "?";
      this.log(`${lib.name} ${nm} d0=${cpu.d[0].toString(16)} d1=${cpu.d[1].toString(16)} a0=${cpu.a[0].toString(16)} a1=${cpu.a[1].toString(16)} ret=${this.r32(cpu.a[7]).toString(16)}`);
    }
    this.hleCost = 150;
    const r = f(this);
    this.busCycles += this.hleCost;
    if (r === "block") {
      cpu.pc = cpu.lastPC; // retry later
      this.yieldRequested = true;
      return;
    }
    if (typeof r === "number") cpu.d[0] = r >>> 0;
    cpu.pc = cpu.pop32();
  }

  // ------------------------------------------------------------ boot
  boot(exeName: string) {
    this.setupExec();
    this.setupDos();
    this.setupGraphics();
    this.setupIntuition();
    this.setupConsole();
    this.setupDevices();
    this.makeWorkbench();
    const sc = this.files.get("devs/system-configuration"); if (sc) this.prefs.set(sc.subarray(0, 232));

    // Process with CLI
    const task = this.alloc(0x100);
    this.task = task;
    this.mem[task + 8] = 13; // NT_PROCESS
    const cli = this.alloc(0x40);
    this.w32(task + 0xac, cli >>> 2);
    const port = task + 0x5c; this.initPort(port);
    this.w32(this.execBase + 0x114, task);
    const stackSize = 0x8000;
    const stack = this.alloc(stackSize);
    this.w32(cli + 0x34, stackSize >> 2);       // cli_DefaultStack (Langworte)
    const cmd = this.alloc(16);                 // cli_CommandName (BSTR)
    this.mem[cmd] = exeName.length; for (let i = 0; i < exeName.length; i++) this.mem[cmd + 1 + i] = exeName.charCodeAt(i);
    this.w32(cli + 0x10, cmd >>> 2);
    this.w32(task + 0x3a, stack); this.w32(task + 0x3e, stack + stackSize); // tc_SPLower/Upper
    this.w32(task + 0x84, stackSize >> 2); // pr_StackSize

    // load root hunk (overlay file): code copied, file handle at +8
    const data = this.files.get(exeName.toLowerCase());
    if (!data) throw new Error("program not found: " + exeName);
    const rootLongs = (data[28] << 24 | data[29] << 16 | data[30] << 8 | data[31]) >>> 0;
    const rootSize = rootLongs * 4;
    const seg = this.alloc(rootSize + 8);
    this.mem.set(data.subarray(32, 32 + rootSize), seg + 8);
    const code = seg + 8;
    const fh = this.openHandle(exeName, false);
    this.w32(code + 8, fh);

    // exit trap
    const exitStub = this.alloc(8);
    const exitLib = this.addLib("exit", 1, 0, { 6: (m) => { m.exited = true; m.yieldRequested = true; return "block"; } });
    this.w32(exitStub, 0x4eaefffa); // jsr -6(a6)
    void exitLib;
    const cpu = this.cpu;
    cpu.a[7] = stack + stackSize - 16;
    // return address → JSR to exit lib stub
    const exitCall = this.alloc(16);
    this.w16(exitCall, 0x2c7c); this.w32(exitCall + 2, exitLib.base); // movea.l #base,a6
    this.w32(exitCall + 6, 0x4eaefffa);                              // jsr -6(a6)
    cpu.push32(exitCall);
    const args = this.alloc(8); this.putStr(args, "\n");
    cpu.a[0] = args; cpu.d[0] = 1;
    cpu.pc = code;
  }

  initPort(port: number) {
    this.mem[port + 8] = 4; // NT_MSGPORT
    this.mem[port + 15] = 31; // signal bit
    this.w32(port + 16, this.task);
    // empty list
    this.w32(port + 20, port + 24); this.w32(port + 24, 0); this.w32(port + 28, port + 20);
  }

  // ------------------------------------------------------------ run loop
  /** Run until the program yields (waits for input / next frame) or the budget is used. */
  runSlice(maxInstr: number, maxCycles = Infinity): void {
    this.yieldRequested = false;
    const cpu = this.cpu;
    let i = 0;
    this.sliceStart = this.time();
    // polling for input during the last frames → the game runs a timed loop: real Amiga speed
    if (this.time() - this.polled < 4_000_000) maxCycles = Math.min(maxCycles, this.pollCycles);
    const end = this.sliceStart + maxCycles;
    if (this.pcRing) {
      const ring = this.pcRing;
      while (i < maxInstr && !this.yieldRequested && !this.exited) {
        if (cpu.pc === this.breakPC || (this.codeHi && (cpu.pc < this.codeLo || cpu.pc > this.codeHi) && this.read16(cpu.pc) >> 12 !== 0xa && (cpu.pc < this.irqStub || cpu.pc > this.irqStub + 16))) throw new CPUError("Haltepunkt", cpu.pc);
        ring[this.ringPos++ & 4095] = cpu.pc;
        cpu.step();
        i++;
      }
      return;
    }
    while (i < maxInstr && !this.yieldRequested && !this.exited && this.time() < end) {
      cpu.step();
      i++;
      if (this.pendingSoft.length && (i & 255) === 0) this.runSoftInts();
    }
  }

  intServers: number[] = [];
  irqStub = 0;
  private nestedDone = false;
  private inNested = false;

  vblank() {
    this.frame++;
    this.processInput();
    this.finishAudio();
    for (const node of this.intServers) this.callNested(this.r32(node + 18), this.r32(node + 14));
    this.runSoftInts();
  }

  /** Call 68000 code like an interrupt server and return to the interrupted program. */
  private callNested(code: number, data: number) {
    if (this.trace) this.log(`callNested code=${code.toString(16)} data=${data.toString(16)} soft=${this.pendingSoft.map(p=>p.toString(16))} srv=${this.intServers.map(p=>p.toString(16))}`);
    const c = this.cpu;
    if (!this.irqStub) {
      const lib = this.addLib("irq", 1, 0, { 6: (m) => { m.nestedDone = true; return "block"; } });
      this.irqStub = this.alloc(16);
      this.w16(this.irqStub, 0x2c7c); this.w32(this.irqStub + 2, lib.base); // movea.l #base,a6
      this.w32(this.irqStub + 6, 0x4eaefffa);                                // jsr -6(a6)
    }
    const d = c.d.slice(), a = c.a.slice(), pc = c.pc, sr = c.sr, last = c.lastPC, yr = this.yieldRequested;
    c.a[7] = (c.a[7] - 64) & ~1; // keep clear of the interrupted code's stack
    c.push32(this.irqStub);
    c.a[1] = data; c.a[5] = code; c.a[6] = this.execBase; c.d[1] = 0x20; c.a[0] = 0xdff000;
    c.pc = code;
    this.nestedDone = false;
    this.inNested = true;
    if (this.pcRing) {
      for (let i = 0; i < 200000 && !this.nestedDone; i++) {
        if (c.pc === this.breakPC) throw new CPUError("Haltepunkt (Interrupt)", c.pc);
        this.pcRing[this.ringPos++ & 4095] = c.pc | 0x80000000; c.step();
      }
    } else for (let i = 0; i < 200000 && !this.nestedDone; i++) c.step();
    this.inNested = false;
    c.d.set(d); c.a.set(a); c.pc = pc; c.sr = sr; c.lastPC = last;
    this.yieldRequested = yr;
  }

  // ------------------------------------------------------------ input
  private processInput() {
    while (this.input.length) {
      const e = this.input.shift()!;
      if (e.kind === "move") { this.mouseX = e.x!; this.mouseY = e.y!; this.queueMsg(MOUSEMOVE, 0); }
      else if (e.kind === "down") { this.mouseX = e.x!; this.mouseY = e.y!; this.mouseDown = true; this.queueMsg(MOUSEBUTTONS, SELECTDOWN); }
      else if (e.kind === "up") { this.mouseX = e.x!; this.mouseY = e.y!; this.mouseDown = false; this.queueMsg(MOUSEBUTTONS, SELECTUP); }
      else if (e.kind === "key") {
        if (this.idcmp & VANILLAKEY) { if (e.key) this.queueMsg(VANILLAKEY, e.key); }
        else this.queueMsg(RAWKEY, e.rawkey ?? 0, 0, e.qual ?? 0);
      }
    }
    for (const w of this.allWindows) {
      const lx = this.mouseX - this.r16(w + 4), ly = this.mouseY - this.r16(w + 6);
      this.w16(w + 12, ly); this.w16(w + 14, lx);
      this.w16(w + 0x6c, lx - this.mem[w + 54]); this.w16(w + 0x6e, ly - this.mem[w + 55]); // GZZMouseX/Y
    }
    if (this.screen) {
      this.w16(this.screen + 16, this.mouseY); this.w16(this.screen + 18, this.mouseX);
    }
    if (this.idcmp & INTUITICKS && this.frame % 5 === 0) this.queueMsg(INTUITICKS, 0);
  }

  private queueMsg(cls: number, code: number, vanilla?: number, qual = 0) {
    if (!this.window || !(this.idcmp & cls)) { if (cls !== VANILLAKEY && cls !== RAWKEY) return; }
    if (this.pendingMsgs.length > 64) return;
    void 0;
    const m = this.alloc(0x34);
    this.mem[m + 8] = 5; // NT_MESSAGE
    this.w16(m + 18, 0x34);
    this.w32(m + 20, cls);
    this.w16(m + 24, code);
    this.w16(m + 26, qual);
    this.w32(m + 28, vanilla ?? 0);
    this.w16(m + 32, this.mouseX); this.w16(m + 34, this.mouseY);
    this.w32(m + 36, Math.floor(this.frame / 50)); this.w32(m + 40, (this.frame % 50) * 20000);
    this.w32(m + 44, this.window);
    const port = (this.window && this.r32(this.window + 86)) || this.userPort;
    this.deliver(port, m);
  }

  // ------------------------------------------------------------ files
  private locks = new Map<number, string>();
  cwdLock = 0;
  private cwd = "";
  normPath(name: string): string {
    let base = this.cwd;
    let n = name;
    const colon = n.indexOf(":");
    if (colon >= 0) { base = ""; n = n.slice(colon + 1); }
    const parts = base ? base.split("/") : [];
    for (const seg of n.split("/")) {
      if (seg === "") { if (parts.length) parts.pop(); continue; } // leading "/" = parent
      parts.push(seg);
    }
    return parts.join("/").toLowerCase();
  }
  normPathRoot(name: string) { const c = this.cwd; this.cwd = ""; const r = this.normPath(name); this.cwd = c; return r; }
  isDir(path: string) { return path === "" || [...this.files.keys()].some(k => k.startsWith(path + "/")); }
  /** mode: 1005 MODE_OLDFILE (must exist), 1006 MODE_NEWFILE (create/truncate), 1004 MODE_READWRITE */
  openHandle(name: string, mode: number | boolean): number {
    const m = mode === true ? 1006 : mode === false ? 1005 : mode;
    const write = m === 1006;
    let key = this.normPath(name);
    if (!write && !this.files.has(key) && /\.bmap$/i.test(key)) { const alt = "b/" + key.split("/").pop(); if (this.files.has(alt)) key = alt; }
    if (!write && !this.files.has(key)) { const alt = this.normPathRoot(name); if (this.files.has(alt)) key = alt; }
    if (key === "" || this.isDir(key)) { this.ioErr = 212; return 0; } // object wrong type
    let data = this.files.get(key);
    if (m === 1005 && !data) { this.ioErr = 205; return 0; }
    const created = !data || write;
    if (created) data = new Uint8Array(0);
    const fhs = this.alloc(0x2c);
    this.handles.set(fhs, { name: key, data: data!.slice(), len: data!.length, pos: 0, dirty: created });
    return fhs >>> 2;
  }

  // ------------------------------------------------------------ exec
  private setupExec() {
    const m = this;
    const R = (r: string) => (r[0] === "d" ? m.cpu.d : m.cpu.a)[Number(r[1])];
    void R;
    const lib = this.addLib("exec.library", 105, 0x260, {
      132: () => {}, 138: () => {},                 // Forbid, Permit
      120: () => {}, 126: () => {},                 // Disable, Enable
      198: (m) => m.alloc(m.cpu.d[0], true),        // AllocMem
      210: (m) => { m.freeMem(m.cpu.a[1]); },       // FreeMem
      216: (m) => m.availMem(),                     // AvailMem
      294: (m) => m.task,                           // FindTask
      306: (m) => {                                 // SetSignal(new, mask) → old
        const old = m.r32(m.task + 0x1a);
        const mask = m.cpu.d[1];
        m.w32(m.task + 0x1a, ((old & ~mask) | (m.cpu.d[0] & mask)) >>> 0);
        return old;
      },
      318: (m) => {                                 // Wait(mask)
        const got = m.r32(m.task + 0x1a) & m.cpu.d[0];
        if (got) { m.w32(m.task + 0x1a, (m.r32(m.task + 0x1a) & ~got) >>> 0); return got; }
        return "block";
      },
      324: (m) => { m.w32(m.task + 0x1a, (m.r32(m.task + 0x1a) | m.cpu.d[0]) >>> 0); }, // Signal
      330: (m) => { const b = m.cpu.d[0] << 24 >> 24; return b === -1 ? 16 + (m.sigBit++ & 15) : b; }, // AllocSignal
      336: () => {},                                // FreeSignal
      354: () => {}, 360: () => {},                 // AddPort, RemPort
      366: (m) => { m.deliver(m.cpu.a[0], m.cpu.a[1]); }, // PutMsg
      372: (m) => m.getMsg(m.cpu.a[0]),             // GetMsg
      378: (m) => {                                 // ReplyMsg
        const msg = m.cpu.a[1], rp = m.r32(msg + 14);
        if (m.allocs.has(msg) && !rp) { m.freeMem(msg); return; } // our own IDCMP messages
        m.mem[msg + 8] = 7; // NT_REPLYMSG
        if (rp && m.mem[rp + 8] === 4) m.deliver(rp, msg);
      },
      384: (m) => {                                 // WaitPort
        const msg = m.peekMsg(m.cpu.a[0]);
        return msg ? msg : "block";
      },
      390: () => 0,                                 // FindPort
      408: (m) => m.openLibrary(m.str(m.cpu.a[1])), // OldOpenLibrary
      552: (m) => m.openLibrary(m.str(m.cpu.a[1])), // OpenLibrary
      414: () => {},                                // CloseLibrary
      444: (m) => {                                 // OpenDevice
        const name = m.str(m.cpu.a[0]);
        const io = m.cpu.a[1];
        const dev = m.libByName.get(name.toLowerCase());
        if (dev) {
          m.w32(io + 20, dev.base); m.mem[io + 31] = 0;
          if (name.toLowerCase() === "audio.device") m.audioAllocate(io);
          return 0;
        }
        m.log(`OpenDevice ${name} (nicht verfügbar)`);
        m.mem[io + 31] = 0xff; // io_Error
        return 0xff;
      },
      450: () => {},                                // CloseDevice
      456: (m) => { const io = m.cpu.a[1]; m.mem[io + 30] |= 1; m.performIO(io, true); return m.mem[io + 31] << 24 >> 24; }, // DoIO
      462: (m) => { const io = m.cpu.a[1]; m.mem[io + 30] &= ~1; if (m.performIO(io)) m.replyIO(io); },   // SendIO
      468: (m) => m.ioDone.has(m.cpu.a[1]) ? m.cpu.a[1] : 0,                                         // CheckIO
      474: (m) => {                                                                                  // WaitIO
        const io = m.cpu.a[1];
        if (m.audioPending.some(p => p.io === io)) { m.audioPending = m.audioPending.filter(p => p.io !== io); m.ioDone.add(io); }
        const port = m.r32(io + 14);
        const q = m.portMsgs.get(port);
        if (q) { const i = q.indexOf(io); if (i >= 0) q.splice(i, 1); }
        m.ioDone.delete(io);
        return m.mem[io + 31] << 24 >> 24;
      },
      480: (m) => {                                                                                  // AbortIO
        const io = m.cpu.a[1];
        if (m.audioPending.some(p => p.io === io)) { m.audioPending = m.audioPending.filter(p => p.io !== io); m.mem[io + 31] = 0xfe; m.ioDone.add(io); m.replyIO(io); }
        return 0;
      },
      498: () => 0,                                 // OpenResource
      522: (m) => { m.rawDoFmt(); },                // RawDoFmt
      534: () => 1,                                 // TypeOfMem
      624: (m) => { const c = m.cpu; m.mem.copyWithin(c.a[1], c.a[0], c.a[0] + c.d[0]); }, // CopyMem
      630: (m) => { const c = m.cpu; m.mem.copyWithin(c.a[1], c.a[0], c.a[0] + c.d[0]); },
      252: (m) => { m.listRemove(m.cpu.a[1]); },    // Remove
      240: (m) => { m.listAddHead(m.cpu.a[0], m.cpu.a[1]); },
      246: (m) => { m.listAddTail(m.cpu.a[0], m.cpu.a[1]); },
      258: (m) => m.listRemHead(m.cpu.a[0]),
      168: (m) => { if ((m.cpu.d[0] & 0xff) === 5) m.intServers.push(m.cpu.a[1]); }, // AddIntServer (VERTB)
      174: (m) => { m.intServers = m.intServers.filter(n => n !== m.cpu.a[1]); },   // RemIntServer
      156: () => 0, 150: () => 0,                   // UserState, SuperState
    });
    this.execBase = lib.base;
    this.w32(4, lib.base);
    this.w16(lib.base + 0x128, 0); // AttnFlags: plain 68000
    this.mem[lib.base + 0x212] = 50; // VBlankFrequency
    this.w32(lib.base + 0x13e, MEM_SIZE); // MaxLocMem
  }

  openLibrary(name: string): number {
    const l = this.libByName.get(name.toLowerCase());
    if (!l) { this.log(`OpenLibrary ${name}: nicht vorhanden`); return 0; }
    return l.base;
  }

  // simple exec lists
  listAddTail(list: number, node: number) {
    const tailPred = this.r32(list + 8);
    this.w32(node, list + 4); this.w32(node + 4, tailPred);
    this.w32(tailPred, node); this.w32(list + 8, node);
  }
  listAddHead(list: number, node: number) {
    const head = this.r32(list);
    this.w32(node, head); this.w32(node + 4, list);
    this.w32(head + 4, node); this.w32(list, node);
  }
  listRemove(node: number) {
    const succ = this.r32(node), pred = this.r32(node + 4);
    this.w32(pred, succ); this.w32(succ + 4, pred);
  }
  listRemHead(list: number): number {
    const head = this.r32(list);
    if (this.r32(head) === 0) return 0;
    this.listRemove(head); return head;
  }

  private pendingSoft: number[] = [];
  /** Put a message into a port and notify its owner (signal or software interrupt). */
  deliver(port: number, msg: number) {
    if (!this.portMsgs.has(port)) this.portMsgs.set(port, []);
    this.portMsgs.get(port)!.push(msg);
    this.mem[msg + 8] = 5; // NT_MESSAGE
    const flags = this.mem[port + 14] & 3;
    if (flags === 0) { // PA_SIGNAL
      const sb = this.mem[port + 15];
      if (sb < 32) this.w32(this.task + 0x1a, (this.r32(this.task + 0x1a) | (1 << sb)) >>> 0);
    } else if (flags === 1) { // PA_SOFTINT
      if (!this.pendingSoft.includes(port)) this.pendingSoft.push(port);
    }
  }
  runSoftInts() {
    let guard = 0;
    while (this.pendingSoft.length && guard++ < 8) {
      const port = this.pendingSoft.shift()!;
      const intr = this.r32(port + 16);
      if (this.trace) this.log(`softint port=${port.toString(16)} intr=${intr.toString(16)} flags=${this.mem[port+14]}`);
      if (!intr) continue;
      // the handler may take only one message per call: repeat while messages are left
      for (let k = 0; k < 16; k++) {
        const before = this.portMsgs.get(port)?.length ?? 0;
        this.callNested(this.r32(intr + 18), this.r32(intr + 14));
        const after = this.portMsgs.get(port)?.length ?? 0;
        if (after === 0 || after >= before) break;
      }
    }
  }
  private isUserPort(port: number) { return this.portMsgs.has(port); }
  getMsg(port: number): number {
    if (this.isUserPort(port)) {
      const msg = this.portMsgs.get(port)!.shift() ?? 0;
      // An empty poll means the game is in a busy loop that waits for input. Those loops
      // (auction clock, animations) were timed by the speed of a real Amiga: once this
      // frame has used that much time, continue with the next frame.
      return msg;
    }
    // generic port: messages queued in exec list
    return this.listRemHead(port + 20);
  }
  peekMsg(port: number): number {
    if (this.isUserPort(port)) return this.portMsgs.get(port)![0] ?? 0;
    const head = this.r32(port + 20);
    return this.r32(head) ? head : 0;
  }

  private rawDoFmt() {
    // minimal: %s %d %ld %lx %x
    const c = this.cpu;
    let fmt = this.str(c.a[0], 512);
    let data = c.a[1];
    let out = "";
    for (let i = 0; i < fmt.length; i++) {
      const ch = fmt[i];
      if (ch !== "%") { out += ch; continue; }
      let j = i + 1; let long = false;
      while ("-0123456789.".includes(fmt[j])) j++;
      if (fmt[j] === "l") { long = true; j++; }
      const t = fmt[j];
      if (t === "s") { out += this.str(this.r32(data)); data += 4; }
      else if (t === "d" || t === "x" || t === "u" || t === "c") {
        let v = long ? this.r32(data) | 0 : (this.r16(data) << 16) >> 16; data += long ? 4 : 2;
        out += t === "x" ? (v >>> 0).toString(16) : t === "c" ? String.fromCharCode(v & 255) : String(v);
      }
      i = j;
    }
    // call PutChProc (a2) is not emulated: write into a3 buffer directly
    this.putStr(c.a[3], out);
  }

  // ------------------------------------------------------------ dos
  private setupDos() {
    this.addLib("dos.library", 40, 0x40, {
      30: (m) => {                                  // Open(name, mode)
        const name = m.str(m.cpu.d[1]);
        const mode = m.cpu.d[2];
        const h = m.openHandle(name, mode);
        m.log(`Open "${name}" ${mode} → ${h ? "ok" : "fehlt"}`);
        return h;
      },
      36: (m) => {                                  // Close
        const a = m.cpu.d[1] << 2;
        const h = m.handles.get(a);
        if (h && h.dirty) {
          const data = h.data.slice(0, h.len);
          m.files.set(h.name, data);
          if (data.length) m.onSave?.(h.name, data);
        }
        m.handles.delete(a);
        return 1;
      },
      42: (m) => {                                  // Read
        const h = m.handles.get(m.cpu.d[1] << 2);
        if (!h) return -1;
        const n = Math.max(0, Math.min(m.cpu.d[3], h.len - h.pos));
        m.mem.set(h.data.subarray(h.pos, h.pos + n), m.cpu.d[2]);
        h.pos += n;
        return n;
      },
      48: (m) => {                                  // Write
        const fh = m.cpu.d[1] << 2;
        const h = m.handles.get(fh);
        const n = m.cpu.d[3];
        if (!h) { // console output
          m.log("Write: " + new TextDecoder("latin1").decode(m.mem.subarray(m.cpu.d[2], m.cpu.d[2] + n)));
          return n;
        }
        if (h.pos + n > h.data.length) {
          const grown = new Uint8Array(Math.max(h.pos + n, h.data.length * 2, 1024));
          grown.set(h.data.subarray(0, h.len)); h.data = grown;
        }
        h.data.set(m.mem.subarray(m.cpu.d[2], m.cpu.d[2] + n), h.pos);
        h.pos += n; h.len = Math.max(h.len, h.pos); h.dirty = true;
        return n;
      },
      54: () => 0, 60: () => 0,                     // Input, Output
      66: (m) => {                                  // Seek
        const h = m.handles.get(m.cpu.d[1] << 2);
        if (!h) return -1;
        const old = h.pos;
        const off = m.cpu.d[2] | 0, mode = m.cpu.d[3] | 0;
        if (mode === -1) h.pos = off; else if (mode === 0) h.pos += off; else h.pos = h.len + off;
        h.pos = Math.max(0, Math.min(h.pos, h.len));
        return old;
      },
      72: (m) => { m.files.delete(m.normPath(m.str(m.cpu.d[1]))); return 1; }, // DeleteFile
      84: (m) => {                                  // Lock
        const raw = m.str(m.cpu.d[1]);
        let name = m.normPath(raw);
        // SYS:libs/x.bmap → the game keeps its .bmap files in b/
        if (!m.files.has(name) && /\.bmap$/i.test(name)) { const alt = "b/" + name.split("/").pop(); if (m.files.has(alt)) name = alt; }
        if (m.files.has(name) || m.isDir(name)) { const l = m.alloc(16); m.locks.set(l >>> 2, name); return l >>> 2; }
        m.log(`Lock "${raw}" → nicht gefunden`);
        m.ioErr = 205; return 0;
      },
      90: (m) => { m.locks.delete(m.cpu.d[1]); },   // UnLock
      96: (m) => { const p = m.locks.get(m.cpu.d[1]) ?? ""; const l = m.alloc(16); m.locks.set(l >>> 2, p); return l >>> 2; }, // DupLock
      102: (m) => {                                 // Examine(lock, fib)
        const p = m.locks.get(m.cpu.d[1]) ?? "";
        const fib = m.cpu.d[2];
        const dir = m.isDir(p);
        m.w32(fib, 0); m.w32(fib + 4, dir ? 2 : -3);
        m.putStr(fib + 8, (p.split("/").pop() || "Vermeer").slice(0, 100));
        m.w32(fib + 120, dir ? 2 : -3);
        m.w32(fib + 124, dir ? 0 : m.files.get(p)!.length);
        return -1;
      },
      108: () => 0,                                 // ExNext
      126: (m) => {                                 // CurrentDir(lock) → old lock
        const old = m.cwdLock; m.cwdLock = m.cpu.d[1];
        m.cwd = m.locks.get(m.cpu.d[1]) ?? "";
        return old;
      },
      132: (m) => m.ioErr,                          // IoErr
      192: (m) => {                                 // DateStamp
        const a = m.cpu.d[1];
        const now = Date.now();
        const days = Math.floor((now - Date.UTC(1978, 0, 1)) / 86400000);
        const msInDay = now % 86400000;
        m.w32(a, days); m.w32(a + 4, Math.floor(msInDay / 60000)); m.w32(a + 8, Math.floor((msInDay % 60000) / 20));
        return a;
      },
      198: (m) => { return "block"; },              // Delay (handled by frame pacing)
      216: () => 0,                                 // IsInteractive
    });
    // Delay: block for d1 ticks
    const dos = this.libByName.get("dos.library")!;
    let delayUntil = -1;
    dos.fns.set(198, (m) => {
      if (delayUntil < 0) delayUntil = m.frame + Math.max(1, m.cpu.d[1]);
      if (m.frame >= delayUntil) { delayUntil = -1; return 0; }
      return "block";
    });
  }

  // ------------------------------------------------------------ graphics
  // Rasterport field offsets
  static RP = { BitMap: 4, Mask: 24, FgPen: 25, BgPen: 26, AOlPen: 27, DrawMode: 28, cp_x: 36, cp_y: 38, Font: 52, TxHeight: 58, TxWidth: 60, TxBaseline: 62 };

  private setupGraphics() {
    const RP = Amiga.RP;
    const g = this.addLib("graphics.library", 110, 0x200, {
      54: (m) => m.textLength(m.cpu.a[1], m.cpu.a[0], m.cpu.d[0]), // TextLength
      60: (m) => { m.hleCost += 600 + 400 * m.cpu.d[0]; m.text(m.cpu.a[1], m.cpu.a[0], m.cpu.d[0]); }, // Text
      66: (m) => { m.setFont(m.cpu.a[1], m.cpu.a[0]); return 0; }, // SetFont
      72: (m) => m.openFont(m.cpu.a[0], false),     // OpenFont
      78: () => {},                                 // CloseFont
      84: () => 0, 90: () => 0,                     // Ask/SetSoftStyle
      192: (m) => {                                 // LoadRGB4(vp, colors, count)
        const c = m.cpu;
        for (let i = 0; i < c.d[0] && i < 32; i++) m.palette[i] = m.r16(c.a[1] + i * 2);
      },
      198: (m) => {                                 // InitRastPort
        const rp = m.cpu.a[1];
        m.mem.fill(0, rp, rp + 100);
        m.mem[rp + RP.Mask] = 0xff; m.mem[rp + RP.FgPen] = 1; m.mem[rp + RP.DrawMode] = 1;
        m.w16(rp + 34, 0xffff); // LinePtrn
        m.w32(rp + RP.Font, m.fontStruct); m.w16(rp + RP.TxHeight, 8); m.w16(rp + RP.TxWidth, 8); m.w16(rp + RP.TxBaseline, 6);
      },
      228: () => {},                                // WaitBlit
      234: (m) => { m.setRast(m.cpu.a[1], m.cpu.d[0]); }, // SetRast
      240: (m) => { const rp = m.cpu.a[1]; m.w16(rp + RP.cp_x, W(m.cpu.d[0])); m.w16(rp + RP.cp_y, W(m.cpu.d[1])); }, // Move
      246: (m) => { m.draw(m.cpu.a[1], W(m.cpu.d[0]), W(m.cpu.d[1])); }, // Draw
      270: (m) => { m.yieldRequested = true; },     // WaitTOF
      288: (m) => {                                 // SetRGB4(vp, n, r, g, b)
        const c = m.cpu;
        m.palette[c.d[0] & 31] = ((c.d[1] & 15) << 8) | ((c.d[2] & 15) << 4) | (c.d[3] & 15);
      },
      300: (m) => { // BltClear(mem, count, flags): flags bit 1 → count = rows<<16 | bytesPerRow
        const c = m.cpu;
        // like the blitter's BLTSIZE: 6 bits of words per row, 10 bits of rows (BASIC passes junk above)
        const n = (c.d[1] & 2) ? (((c.d[0] >>> 16) & 0x3ff) || 1024) * ((((c.d[0] >> 1) & 0x3f) || 64) * 2) : c.d[0];
        m.mem.fill(0, c.a[1], Math.min(c.a[1] + n, MEM_SIZE));
      },
      306: (m) => { const c = m.cpu; m.hleCost += m.blitCost(W(c.d[2]) - W(c.d[0]) + 1, W(c.d[3]) - W(c.d[1]) + 1, 4); m.rectFill(c.a[1], W(c.d[0]), W(c.d[1]), W(c.d[2]), W(c.d[3])); }, // RectFill
      318: (m) => m.readPixel(m.cpu.a[1], W(m.cpu.d[0]), W(m.cpu.d[1])), // ReadPixel
      324: (m) => { const rp = m.cpu.a[1]; m.plot(rp, W(m.cpu.d[0]), W(m.cpu.d[1]), m.mem[rp + RP.FgPen]); return 0; }, // WritePixel
      342: (m) => { m.mem[m.cpu.a[1] + RP.FgPen] = m.cpu.d[0]; },  // SetAPen
      348: (m) => { m.mem[m.cpu.a[1] + RP.BgPen] = m.cpu.d[0]; },  // SetBPen
      354: (m) => { m.mem[m.cpu.a[1] + RP.DrawMode] = m.cpu.d[0]; }, // SetDrMd
      390: (m) => {                                 // InitBitMap(bm, depth, w, h)
        const c = m.cpu; const bm = c.a[0];
        m.w16(bm, ((c.d[1] + 15) >> 4) << 1); m.w16(bm + 2, c.d[2]); m.mem[bm + 4] = 0; m.mem[bm + 5] = c.d[0];
      },
      396: (m) => { const c = m.cpu; m.scrollRaster(c.a[1], W(c.d[0]), W(c.d[1]), W(c.d[2]), W(c.d[3]), W(c.d[4]), W(c.d[5])); },
      468: () => {},                                // InitTmpRas
      474: () => {}, 480: () => {}, 486: () => {},
      492: (m) => m.alloc((((m.cpu.d[0] + 15) >> 4) << 1) * m.cpu.d[1]), // AllocRaster
      498: (m) => { m.freeMem(m.cpu.a[0]); },       // FreeRaster
      282: () => {},                                // InitArea
      252: (m) => { m.areaMove(m.cpu.a[1], W(m.cpu.d[0]), W(m.cpu.d[1])); },
      258: (m) => { m.areaDraw(m.cpu.a[1], W(m.cpu.d[0]), W(m.cpu.d[1])); },
      264: (m) => { m.areaEnd(m.cpu.a[1]); },
      330: (m) => { const c = m.cpu; m.flood(c.a[1], c.d[2], W(c.d[0]), W(c.d[1])); }, // Flood
      336: (m) => { const c = m.cpu; m.polyDraw(c.a[1], c.d[0], c.a[0]); },
      552: (m) => { const c = m.cpu; m.clipBlit(c.a[0], W(c.d[0]), W(c.d[1]), c.a[1], W(c.d[2]), W(c.d[3]), W(c.d[4]), W(c.d[5]), c.d[6] & 0xff); },
      30: (m) => { const c = m.cpu; m.bltBitMap(c.a[0], W(c.d[0]), W(c.d[1]), c.a[1], W(c.d[2]), W(c.d[3]), W(c.d[4]), W(c.d[5]), c.d[6] & 0xff); return 0; },
      606: (m) => { const c = m.cpu; m.clipBlit(c.a[0] /*bm*/, W(c.d[0]), W(c.d[1]), c.a[1], W(c.d[2]), W(c.d[3]), W(c.d[4]), W(c.d[5]), c.d[6] & 0xff, true); },
      570: (m) => { const cm = m.alloc(16); m.w16(cm + 2, m.cpu.d[0]); return cm; }, // GetColorMap
      576: () => {},
      582: (m) => m.palette[m.cpu.d[0] & 31],       // GetRGB4
      120: () => {}, 126: () => {}, 150: () => {}, 114: () => {}, 108: () => {}, 144: () => {}, // GELs: ignored
      96: () => {}, 102: () => {}, 138: () => {}, 132: () => {},
      516: (m) => m.alloc(16), 534: (m) => { m.freeMem(m.cpu.a[0]); }, 528: () => {}, 510: () => 1, 504: () => {},
      540: () => {}, 546: () => {},
    });
    // font structure (topaz 8)
    const f = this.alloc(0x40);
    this.fontStruct = f;
    this.w16(f + 20, 8); this.w16(f + 22, 0); this.w16(f + 24, 8); this.w16(f + 26, 6);
    this.mem[f + 32] = 32; this.mem[f + 33] = 255;
    void g;
  }
  fontStruct = 0;
  /** Preferences (devs/system-configuration if present). */
  prefs = new Uint8Array(232);
  private diskFonts = new Map<string, number>();

  /** OpenFont/OpenDiskFont: topaz is built in, other fonts come from FONTS:<name>.font. */
  openFont(ta: number, disk: boolean): number {
    const name = this.str(this.r32(ta)).toLowerCase(), ysize = this.r16(ta + 4);
    if (name.startsWith("topaz")) return this.fontStruct;
    const key = `${name}/${ysize}`;
    if (this.diskFonts.has(key)) return this.diskFonts.get(key)!;
    if (!disk) return 0;
    const fch = this.files.get("fonts/" + name);
    if (!fch || fch.length < 4) { this.log(`OpenDiskFont ${name}: nicht gefunden`); return 0; }
    const n = (fch[2] << 8) | fch[3];
    let file = "", best = -1;
    for (let i = 0; i < n; i++) {
      const e = 4 + i * 260;
      const fn = new TextDecoder("latin1").decode(fch.subarray(e, e + 256)).split("\0")[0];
      const ys = (fch[e + 256] << 8) | fch[e + 257];
      if (best < 0 || Math.abs(ys - ysize) < Math.abs(best - ysize)) { best = ys; file = fn; }
    }
    const data = this.files.get("fonts/" + file.toLowerCase());
    if (!data) { this.log(`OpenDiskFont ${file}: Datei fehlt`); return 0; }
    const seg = this.loadSeg(data);
    const tf = seg + 4 + 0x36; // moveq #0,d0; rts; DiskFontHeader; then the TextFont
    this.diskFonts.set(key, tf);
    this.log(`OpenDiskFont ${name} ${ysize} → ${file} tf=${tf.toString(16)} y=${this.r16(tf + 20)} x=${this.r16(tf + 24)}`);
    return tf;
  }

  /** Minimal LoadSeg: CODE/DATA/BSS hunks with RELOC32. Returns the start of the first hunk. */
  loadSeg(d: Uint8Array): number {
    const L = (o: number) => ((d[o] << 24) | (d[o + 1] << 16) | (d[o + 2] << 8) | d[o + 3]) >>> 0;
    let o = 4;
    while (L(o)) o += 4 + L(o) * 4; // resident library names
    o += 4;
    const count = L(o), first = L(o + 4), last = L(o + 8); o += 12;
    const n = last - first + 1;
    const addrs: number[] = [];
    for (let i = 0; i < n; i++) { addrs.push(this.alloc((L(o) & 0x3fffffff) * 4 + 8) + 8); o += 4; }
    void count;
    let h = 0;
    while (o < d.length && h < n) {
      const t = L(o) & 0x3fffffff; o += 4;
      if (t === 0x3e9 || t === 0x3ea) { const len = L(o) * 4; o += 4; this.mem.set(d.subarray(o, o + len), addrs[h]); o += len; }
      else if (t === 0x3eb) { o += 4; }
      else if (t === 0x3ec) {
        for (;;) {
          const cnt = L(o); o += 4; if (!cnt) break;
          const target = addrs[L(o)]; o += 4;
          for (let k = 0; k < cnt; k++) { const at = addrs[h] + L(o); o += 4; this.w32(at, (this.r32(at) + target) >>> 0); }
        }
      }
      else if (t === 0x3f0) { for (;;) { const cnt = L(o); o += 4; if (!cnt) break; o += cnt * 4 + 4; } } // HUNK_SYMBOL
      else if (t === 0x3f1) { o += 4 + L(o) * 4; } // HUNK_DEBUG
      else if (t === 0x3f2) { h++; }
      else break;
    }
    return addrs[0];
  }

  setFont(rp: number, font: number) {
    if (!rp || !font) return;
    const RP = Amiga.RP;
    this.w32(rp + RP.Font, font);
    this.w16(rp + RP.TxHeight, this.r16(font + 20));
    this.w16(rp + RP.TxWidth, this.r16(font + 24));
    this.w16(rp + RP.TxBaseline, this.r16(font + 26));
  }

  /** Width of one character in a disk font (spacing + kerning). */
  private glyph(font: number, ch: number) {
    const lo = this.mem[font + 32], hi = this.mem[font + 33];
    const i = (ch < lo || ch > hi) ? hi - lo + 1 : ch - lo;
    const loc = this.r32(this.r32(font + 40) + i * 4);
    const space = this.r32(font + 44), kern = this.r32(font + 48);
    const prop = (this.mem[font + 23] & 0x20) && space;
    const adv = prop ? (this.r16(space + i * 2) << 16) >> 16 : this.r16(font + 24);
    const k = kern ? (this.r16(kern + i * 2) << 16) >> 16 : 0;
    return { off: loc >>> 16, w: loc & 0xffff, adv, k };
  }

  textLength(rp: number, str: number, len: number) {
    const font = this.r32(rp + Amiga.RP.Font);
    if (!font || font === this.fontStruct) return len * 8;
    let w = 0;
    for (let i = 0; i < len; i++) { const g = this.glyph(font, this.mem[str + i]); w += g.adv + g.k; }
    return w;
  }

  // ---- pixel access in planar bitmaps
  private rpBitmap(rp: number) { return this.r32(rp + Amiga.RP.BitMap); }
  private bmInfo(bm: number) {
    return { bpr: this.r16(bm), rows: this.r16(bm + 2), depth: this.mem[bm + 5] };
  }
  getPixelBM(bm: number, x: number, y: number): number {
    const bpr = this.r16(bm), rows = this.r16(bm + 2), depth = this.mem[bm + 5];
    if (x < 0 || y < 0 || x >= bpr * 8 || y >= rows) return 0;
    const off = y * bpr + (x >> 3), bit = 0x80 >> (x & 7);
    let c = 0;
    for (let p = 0; p < depth; p++) if (this.mem[this.r32(bm + 8 + p * 4) + off] & bit) c |= 1 << p;
    return c;
  }
  setPixelBM(bm: number, x: number, y: number, c: number, mask = 0xff) {
    const bpr = this.r16(bm), rows = this.r16(bm + 2), depth = this.mem[bm + 5];
    if (x < 0 || y < 0 || x >= bpr * 8 || y >= rows) return;
    const off = y * bpr + (x >> 3), bit = 0x80 >> (x & 7);
    for (let p = 0; p < depth; p++) {
      if (!(mask & (1 << p))) continue;
      const a = this.r32(bm + 8 + p * 4) + off;
      if (c & (1 << p)) this.mem[a] |= bit; else this.mem[a] &= ~bit;
    }
  }
  /** plot with draw mode: JAM1/JAM2 set, COMPLEMENT xor */
  plot(rp: number, x: number, y: number, pen: number) {
    const bm = this.rpBitmap(rp);
    const ox = this.rpOffX(rp), oy = this.rpOffY(rp);
    const mode = this.mem[rp + Amiga.RP.DrawMode];
    const mask = this.mem[rp + Amiga.RP.Mask];
    if (mode & 2) { // COMPLEMENT
      const c = this.getPixelBM(bm, x + ox, y + oy);
      this.setPixelBM(bm, x + ox, y + oy, c ^ 0xff, mask);
    } else this.setPixelBM(bm, x + ox, y + oy, pen, mask);
  }
  readPixel(rp: number, x: number, y: number) { return this.getPixelBM(this.rpBitmap(rp), x + this.rpOffX(rp), y + this.rpOffY(rp)); }
  // window layer offset (we draw windows directly into the screen bitmap)
  private layerOff = new Map<number, [number, number]>();
  private rpOffX(rp: number) { return this.layerOff.get(rp)?.[0] ?? 0; }
  private rpOffY(rp: number) { return this.layerOff.get(rp)?.[1] ?? 0; }

  setRast(rp: number, pen: number) {
    const bm = this.rpBitmap(rp);
    const { bpr, rows, depth } = this.bmInfo(bm);
    for (let p = 0; p < depth; p++) {
      const a = this.r32(bm + 8 + p * 4);
      this.mem.fill(pen & (1 << p) ? 0xff : 0, a, a + bpr * rows);
    }
  }
  rectFill(rp: number, x0: number, y0: number, x1: number, y1: number) {
    if (this.trace) this.log(`RectFill ${x0},${y0}-${x1},${y1} pen ${this.mem[rp + Amiga.RP.FgPen]} bg ${this.mem[rp + Amiga.RP.BgPen]} mode ${this.mem[rp + Amiga.RP.DrawMode]} ptrn ${this.r32(rp + 8).toString(16)} sz ${this.mem[rp + 29]}`);
    this.fillSpan(rp, x0, x1, y0, y1);
  }
  /** Fill a rectangle honouring the RastPort's area pattern (AreaPtrn/AreaPtSz) and draw mode. */
  fillSpan(rp: number, x0: number, x1: number, y0: number, y1: number) {
    const RP = Amiga.RP;
    const fg = this.mem[rp + RP.FgPen], bg = this.mem[rp + RP.BgPen];
    const mode = this.mem[rp + RP.DrawMode];
    const ptrn = this.r32(rp + 8);
    const sz = (this.mem[rp + 29] << 24) >> 24;
    if (!ptrn || sz <= 0) {
      for (let y = y0; y <= y1; y++) for (let x = x0; x <= x1; x++) this.plot(rp, x, y, fg);
      return;
    }
    const rows = 1 << sz;
    for (let y = y0; y <= y1; y++) {
      const word = this.r16(ptrn + ((y & (rows - 1)) << 1));
      for (let x = x0; x <= x1; x++) {
        const on = (word >> (15 - (x & 15))) & 1;
        if (mode & 2) { if (on) this.plot(rp, x, y, 0); }        // COMPLEMENT
        else if (on) this.plot(rp, x, y, (mode & 4) ? bg : fg);   // INVERSVID swaps
        else if (mode & 1) this.plot(rp, x, y, (mode & 4) ? fg : bg); // JAM2
      }
    }
  }
  draw(rp: number, x1: number, y1: number) {
    const RP = Amiga.RP;
    let x0 = (this.r16(rp + RP.cp_x) << 16) >> 16, y0 = (this.r16(rp + RP.cp_y) << 16) >> 16;
    const pen = this.mem[rp + RP.FgPen];
    this.line(rp, x0, y0, x1, y1, pen);
    this.w16(rp + RP.cp_x, x1); this.w16(rp + RP.cp_y, y1);
  }
  line(rp: number, x0: number, y0: number, x1: number, y1: number, pen: number) {
    const dx = Math.abs(x1 - x0), dy = -Math.abs(y1 - y0);
    const sx = x0 < x1 ? 1 : -1, sy = y0 < y1 ? 1 : -1;
    let err = dx + dy;
    for (let guard = 0; guard < 4000; guard++) {
      this.plot(rp, x0, y0, pen);
      if (x0 === x1 && y0 === y1) break;
      const e2 = 2 * err;
      if (e2 >= dy) { err += dy; x0 += sx; }
      if (e2 <= dx) { err += dx; y0 += sy; }
    }
  }
  text(rp: number, str: number, len: number) {
    const RP = Amiga.RP;
    if (this.breakOnText && new TextDecoder("latin1").decode(this.mem.subarray(str, str + len)).includes(this.breakOnText)) {
      throw new CPUError("Text-Haltepunkt: " + this.breakOnText, this.cpu.lastPC);
    }
    if (this.trace) this.log(`Text "${new TextDecoder("latin1").decode(this.mem.subarray(str, str + len))}" at ${this.r16(rp + RP.cp_x)},${this.r16(rp + RP.cp_y)} pen ${this.mem[rp + RP.FgPen]}`);
    let x = (this.r16(rp + RP.cp_x) << 16) >> 16;
    const y = ((this.r16(rp + RP.cp_y) << 16) >> 16) - 6; // baseline 6
    const fg = this.mem[rp + RP.FgPen], bg = this.mem[rp + RP.BgPen];
    const mode = this.mem[rp + RP.DrawMode];
    const font = this.r32(rp + RP.Font);
    if (font && font !== this.fontStruct) { this.textDiskFont(rp, font, str, len, x, fg, bg, mode); return; }
    for (let i = 0; i < len; i++) {
      const ch = this.mem[str + i];
      for (let row = 0; row < 8; row++) {
        const bits = FONT8X8[ch * 8 + row];
        for (let col = 0; col < 8; col++) {
          const on = (bits << col) & 0x80;
          if (mode & 2) { if (on) { this.mem[rp + RP.DrawMode] = 2; this.plot(rp, x + col, y + row, 0); this.mem[rp + RP.DrawMode] = mode; } }
          else if (on) this.plot(rp, x + col, y + row, (mode & 4) ? bg : fg);
          else if (mode & 1) this.plot(rp, x + col, y + row, (mode & 4) ? fg : bg); // JAM2
        }
      }
      x += 8;
    }
    this.w16(rp + RP.cp_x, x);
  }
  private textDiskFont(rp: number, font: number, str: number, len: number, x: number, fg: number, bg: number, mode: number) {
    const RP = Amiga.RP;
    const h = this.r16(font + 20), base = this.r16(font + 26);
    const y = ((this.r16(rp + RP.cp_y) << 16) >> 16) - base;
    const data = this.r32(font + 34), mod = this.r16(font + 38);
    const plotP = (px: number, py: number, on: boolean) => {
      if (mode & 2) { if (on) { this.mem[rp + RP.DrawMode] = 2; this.plot(rp, px, py, 0); this.mem[rp + RP.DrawMode] = mode; } }
      else if (on) this.plot(rp, px, py, (mode & 4) ? bg : fg);
      else if (mode & 1) this.plot(rp, px, py, (mode & 4) ? fg : bg);
    };
    for (let i = 0; i < len; i++) {
      const g = this.glyph(font, this.mem[str + i]);
      const gx = x + g.k;
      if (mode & 1) for (let row = 0; row < h; row++) for (let c = 0; c < g.adv; c++) plotP(x + c, y + row, false);
      for (let row = 0; row < h; row++) {
        const rowAddr = data + row * mod;
        for (let c = 0; c < g.w; c++) {
          const bit = g.off + c;
          if ((this.mem[rowAddr + (bit >> 3)] << (bit & 7)) & 0x80) plotP(gx + c, y + row, true);
        }
      }
      x += g.adv + g.k;
    }
    this.w16(rp + RP.cp_x, x);
  }

  scrollRaster(rp: number, dx: number, dy: number, x0: number, y0: number, x1: number, y1: number) {
    const w = x1 - x0 + 1, h = y1 - y0 + 1;
    const buf = new Uint8Array(w * h);
    for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
      const sx = x + dx, sy = y + dy;
      buf[y * w + x] = (sx >= 0 && sx < w && sy >= 0 && sy < h) ? this.readPixel(rp, x0 + sx, y0 + sy) : this.mem[rp + Amiga.RP.BgPen];
    }
    const mode = this.mem[rp + Amiga.RP.DrawMode]; this.mem[rp + Amiga.RP.DrawMode] = 1;
    for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) this.plot(rp, x0 + x, y0 + y, buf[y * w + x]);
    this.mem[rp + Amiga.RP.DrawMode] = mode;
  }
  private area: [number, number][] = [];
  areaMove(rp: number, x: number, y: number) { if (this.area.length > 1) this.areaEnd(rp); this.area = [[x, y]]; }
  areaDraw(_rp: number, x: number, y: number) { this.area.push([x, y]); }
  /** Blitter time for an area: words × lines × planes × cycles per word. */
  blitCost(w: number, h: number, perWord: number) { return w > 0 && h > 0 ? Math.ceil(w / 16 + 1) * h * 4 * perWord : 0; }

  areaEnd(rp: number) {
    if (this.area.length > 2) {
      const xs = this.area.map(p => p[0]), ys = this.area.map(p => p[1]);
      this.hleCost += 2000 + this.blitCost(Math.max(...xs) - Math.min(...xs) + 1, Math.max(...ys) - Math.min(...ys) + 1, 8);
    }
    const pts = this.area; this.area = [];
    if (pts.length < 2) return;
    const pen = this.mem[rp + Amiga.RP.FgPen];
    const ys = pts.map(p => p[1]);
    for (let y = Math.min(...ys); y <= Math.max(...ys); y++) {
      const xs: number[] = [];
      for (let i = 0; i < pts.length; i++) {
        const [ax, ay] = pts[i], [bx, by] = pts[(i + 1) % pts.length];
        if ((ay <= y && by > y) || (by <= y && ay > y)) xs.push(ax + (y - ay) * (bx - ax) / (by - ay));
      }
      xs.sort((a, b) => a - b);
      for (let k = 0; k + 1 < xs.length; k += 2) this.fillSpan(rp, Math.ceil(xs[k]), Math.floor(xs[k + 1]), y, y);
      void pen;
    }
  }
  flood(rp: number, mode: number, x: number, y: number) {
    const pen = this.mem[rp + Amiga.RP.FgPen];
    const outline = this.mem[rp + Amiga.RP.AOlPen];
    const target = this.readPixel(rp, x, y);
    const stack: [number, number][] = [[x, y]];
    const seen = new Set<number>();
    while (stack.length && seen.size < 200000) {
      const [px, py] = stack.pop()!;
      if (px < 0 || py < 0 || px >= this.width || py >= this.height) continue;
      const k = py * 2048 + px; if (seen.has(k)) continue; seen.add(k);
      const c = this.readPixel(rp, px, py);
      if (mode === 0 ? c === outline : c !== target) continue;
      this.plot(rp, px, py, pen);
      stack.push([px + 1, py], [px - 1, py], [px, py + 1], [px, py - 1]);
    }
  }
  polyDraw(rp: number, n: number, arr: number) {
    for (let i = 0; i < n; i++) this.draw(rp, (this.r16(arr + i * 4) << 16) >> 16, (this.r16(arr + i * 4 + 2) << 16) >> 16);
  }
  private minterm(src: number, dst: number, mt: number) {
    // only common minterms: $c0 copy, $30 inverted copy, $50 invert dst, $60 xor, $80 and, $e0 or
    switch (mt) {
      case 0xc0: return src;
      case 0x30: return ~src;
      case 0x50: return ~dst;
      case 0x60: return src ^ dst;
      case 0x80: return src & dst;
      case 0xe0: return src | dst;
      case 0x20: return ~src & dst;
      default: return src;
    }
  }
  bltBitMap(sbm: number, sx: number, sy: number, dbm: number, dx: number, dy: number, w: number, h: number, mt: number) {
    const buf = new Uint8Array(w * h);
    for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) buf[y * w + x] = this.getPixelBM(sbm, sx + x, sy + y);
    for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
      const d = this.getPixelBM(dbm, dx + x, dy + y);
      this.setPixelBM(dbm, dx + x, dy + y, this.minterm(buf[y * w + x], d, mt) & 0xff);
    }
  }
  clipBlit(src: number, sx: number, sy: number, drp: number, dx: number, dy: number, w: number, h: number, mt: number, srcIsBitmap = false) {
    if (this.trace) this.log(`ClipBlit src(${sx},${sy}) → (${dx},${dy}) ${w}x${h} mt=${mt.toString(16)}`);
    this.hleCost += 300 + this.blitCost(w, h, 8);
    const sbm = srcIsBitmap ? src : this.rpBitmap(src);
    const sox = srcIsBitmap ? 0 : this.rpOffX(src), soy = srcIsBitmap ? 0 : this.rpOffY(src);
    this.bltBitMap(sbm, sx + sox, sy + soy, this.rpBitmap(drp), dx + this.rpOffX(drp), dy + this.rpOffY(drp), w, h, mt);
  }

  // ------------------------------------------------------------ audio.device, narrator.device, translator.library
  ioDone = new Set<number>();
  onSound: ((samples: Int8Array, period: number, volume: number, cycles: number, unit: number) => void) | null = null;
  onSpeak: ((text: string) => void) | null = null;
  private lastTranslated = "";

  /** ADCMD_ALLOCATE during OpenDevice: take the first requested channel combination. */
  audioAllocate(io: number) {
    const data = this.r32(io + 34), len = this.r32(io + 38);
    const combo = len > 0 && data ? this.mem[data] : 15;
    this.w32(io + 24, combo || 1);
    this.w16(io + 32, 1); // ioa_AllocKey
  }

  /** Audio writes finish after their playing time (in frames); the reply comes then. */
  audioPending: { io: number; due: number }[] = [];

  /** Execute an IO request. Returns false when it completes later (audio CMD_WRITE). */
  performIO(io: number, quick = false): boolean {
    const dev = this.r32(io + 20);
    const lib = this.libs.find(l => l.base === dev);
    const cmd = this.r16(io + 28);
    this.mem[io + 31] = 0;
    this.ioDone.delete(io);
    if (lib?.name === "audio.device") {
      if (cmd === 0x20) this.audioAllocate(io);          // ADCMD_ALLOCATE
      if (cmd === 3) {                                  // CMD_WRITE
        const data = this.r32(io + 34), len = this.r32(io + 38);
        const period = this.r16(io + 42), vol = this.r16(io + 44), cycles = this.r16(io + 46) || 1;
        if (data && len && period) {
          const samples = new Int8Array(this.mem.slice(data, data + Math.min(len, 131072)).buffer);
          this.onSound?.(samples, period, vol, cycles, this.r32(io + 24));
          const seconds = len * cycles * period / 3546895;
          if (!quick) {
            this.audioPending.push({ io, due: this.frame + Math.max(1, Math.round(seconds * 50)) });
            return false;
          }
        }
      }
      if (cmd === 0x21 || cmd === 5) {                  // ADCMD_FREE / CMD_FLUSH: finish what is queued
        for (const p of this.audioPending) p.due = 0;
      }
    } else if (lib?.name === "narrator.device") {
      if (cmd === 3 && this.lastTranslated) { this.onSpeak?.(this.lastTranslated); this.lastTranslated = ""; }
    }
    this.ioDone.add(io);
    return true;
  }

  /** Called every frame: reply audio requests whose sound has finished. */
  private finishAudio() {
    if (!this.audioPending.length) return;
    const due = this.audioPending.filter(p => p.due <= this.frame);
    if (!due.length) return;
    this.audioPending = this.audioPending.filter(p => p.due > this.frame);
    for (const p of due) { this.ioDone.add(p.io); this.replyIO(p.io); }
  }

  /** Reply a finished request to its reply port, unless it was a quick IO. */
  replyIO(io: number) {
    if (this.mem[io + 30] & 1) return;
    const port = this.r32(io + 14);
    if (port) this.deliver(port, io);
  }

  private setupDevices() {
    const beginIO: Handler = (m) => { const io = m.cpu.a[1]; if (m.performIO(io)) m.replyIO(io); };
    const abortIO: Handler = (m) => {
      const io = m.cpu.a[1];
      if (m.audioPending.some(p => p.io === io)) { m.audioPending = m.audioPending.filter(p => p.io !== io); m.mem[io + 31] = 0xfe; m.ioDone.add(io); m.replyIO(io); }
      return 0;
    };
    this.addLib("diskfont.library", 6, 0x30, {
      30: (m) => m.openFont(m.cpu.a[0], true),     // OpenDiskFont
      36: () => 0,                                 // AvailFonts: nothing to report
    });
    this.addLib("audio.device", 8, 0x40, { 30: beginIO, 36: abortIO });
    this.addLib("narrator.device", 8, 0x40, { 30: beginIO, 36: abortIO });
    this.addLib("translator.library", 6, 0x30, {
      30: (m) => {                                  // Translate(in, inlen, out, outlen)
        const c = m.cpu;
        const text = new TextDecoder("latin1").decode(m.mem.subarray(c.a[0], c.a[0] + c.d[0]));
        m.lastTranslated = text;
        const out = text.toUpperCase().slice(0, Math.max(0, c.d[1] - 1));
        m.putStr(c.a[1], out);
        return 0;
      },
    });
  }

  // ------------------------------------------------------------ console.device (nur RawKeyConvert)
  private setupConsole() {
    this.addLib("console.device", 10, 0x40, {
      48: (m) => {                                  // RawKeyConvert(event, buf, len, keymap)
        const c = m.cpu;
        const ev = c.a[0];
        const code = m.r16(ev + 6), qual = m.r16(ev + 8);
        if (code & 0x80) return 0;
        const s = rawToString(code, qual);
        for (let i = 0; i < s.length && i < c.d[1]; i++) m.mem[c.a[1] + i] = s.charCodeAt(i);
        return s.length;
      },
    });
  }

  /** Queue a key press given as character or special key name. */
  pressKey(ch: string) {
    const r = stringToRaw(ch);
    if (!r) return;
    this.input.push({ kind: "key", rawkey: r[0], key: ch.length === 1 ? ch.charCodeAt(0) : 0, qual: r[1] } as InputEvent);
    this.input.push({ kind: "key", rawkey: r[0] | 0x80, key: 0, qual: r[1] } as InputEvent);
  }

  // ------------------------------------------------------------ intuition
  intuitionBase = 0;
  allWindows: number[] = [];
  windows: { win: number; bm: number; x: number; y: number; w: number; h: number; scr: number }[] = [];
  private setupIntuition() {
    const ilib = this.addLib("intuition.library", 80, 0x60, {
      198: (m) => m.openScreen(m.cpu.a[0]),          // OpenScreen
      204: (m) => m.openWindow(m.cpu.a[0]),          // OpenWindow
      66: () => {}, 72: () => {},                    // CloseScreen/Window
      54: () => {}, 60: () => {},                    // ClearMenuStrip, ClearPointer
      96: () => {},                                  // DisplayBeep
      102: () => 0,                                  // DoubleClick
      132: (m) => { const c = m.cpu; m.mem.set(m.prefs.subarray(0, Math.min(c.d[0], 232)), c.a[0]); return c.a[0]; }, // GetPrefs
      126: (m) => { const c = m.cpu; m.mem.set(m.prefs.subarray(0, Math.min(c.d[0], 232)), c.a[0]); return c.a[0]; }, // GetDefPrefs
      324: (m) => { const c = m.cpu; m.prefs.set(m.mem.subarray(c.a[0], c.a[0] + Math.min(c.d[0], 232))); return c.a[0]; }, // SetPrefs
      150: (m) => {                                  // ModifyIDCMP(win, flags)
        const win = m.cpu.a[0];
        m.idcmp = m.cpu.d[0];
        m.w32(win + 82, m.idcmp);
        let up = m.r32(win + 86);
        if (!up && m.idcmp) { up = m.alloc(34); m.initPort(up); m.w32(win + 86, up); }
        if (up) { m.userPort = up; if (!m.portMsgs.has(up)) m.portMsgs.set(up, []); }
        m.window = win;
        return 1;
      },
      246: () => {}, 252: () => {}, 312: () => {}, 342: () => {}, // ScreenToBack/Front, WindowToFront, WBenchToFront
      264: () => 1,                                  // SetMenuStrip
      270: () => {},                                 // SetPointer
      276: () => {},                                 // SetWindowTitles
      282: () => {},                                 // ShowTitle
      300: (m) => m.screen + 44,                     // ViewPortAddress
      396: (m) => m.alloc(m.cpu.d[0]),               // AllocRemember (simplified)
      408: () => {},                                 // FreeRemember
      348: () => 1,                                  // AutoRequest → "OK"
      456: () => {},                                 // RefreshWindowFrame
      450: () => {},                                 // ActivateWindow
      84: (m) => { m.w32(m.cpu.a[0], Math.floor(m.frame / 50)); m.w32(m.cpu.a[1], (m.frame % 50) * 20000); }, // CurrentTime
      390: () => {}, 384: () => {}, 378: () => {},   // RethinkDisplay etc.
      234: () => {},                                 // ReportMouse
      168: () => {}, 162: () => {}, 288: () => {}, 306: () => {},
      426: (m) => {                                  // GetScreenData(buf, size, type, screen)
        const b = m.cpu.a[0];
        m.mem.fill(0, b, b + m.cpu.d[0]);
        m.w16(b + 12, 640); m.w16(b + 14, 200); return 1;
      },
      210: () => 1, 78: () => 1,                     // Open/CloseWorkBench
    });
    this.intuitionBase = ilib.base;
  }

  /** Workbench screen (640x200x2), on which BASIC opens its first output window. */
  private makeWorkbench() {
    const ns = this.alloc(32);
    this.w16(ns + 4, 640); this.w16(ns + 6, 200); this.w16(ns + 8, 2);
    this.w16(ns + 14, 0x8000); this.w16(ns + 16, 1); // HIRES, WBENCHSCREEN
    const s = this.openScreen(ns);
    this.wbScreen = s;
    const ib = this.intuitionBase;
    this.w32(ib + 0x38, s); this.w32(ib + 0x3c, s);
  }

  openScreen(ns: number): number {
    const w = this.r16(ns + 4) || 640, h = this.r16(ns + 6) || 200, depth = this.r16(ns + 8) || 2;
    this.width = w; this.height = h; this.depth = depth;
    const s = this.alloc(0x160);
    this.screen = s;
    if (this.intuitionBase) { this.w32(s, this.r32(this.intuitionBase + 0x3c)); this.w32(this.intuitionBase + 0x3c, s); this.w32(this.intuitionBase + 0x38, s); }
    this.w16(s + 12, w); this.w16(s + 14, h);
    this.mem[s + 30] = 10; // BarHeight
    // ViewPort at 44, RastPort at 84, BitMap at 184
    const vp = s + 44; this.w16(vp + 24, w); this.w16(vp + 26, h); this.w16(vp + 32, 0x8004);
    const cm = this.alloc(16); this.w32(vp + 4, cm);
    const bm = s + 184;
    this.bitmap = bm;
    this.w16(bm, ((w + 15) >> 4) << 1); this.w16(bm + 2, h); this.mem[bm + 5] = depth;
    for (let p = 0; p < depth; p++) this.w32(bm + 8 + p * 4, this.alloc((((w + 15) >> 4) << 1) * h));
    const rp = s + 84;
    this.initRP(rp, bm);
    // default palette (Workbench 1.3 colours)
    const def = [0x05a, 0xfff, 0x002, 0xf80, 0x000, 0xfff, 0x0bf, 0xf0f, 0x0f0, 0xff0, 0xf00, 0x0ff, 0x888, 0xaaa, 0x555, 0xddd];
    for (let i = 0; i < 16; i++) this.palette[i] = def[i];
    this.log(`OpenScreen ${w}x${h}x${depth}`);
    return s;
  }

  initRP(rp: number, bm: number) {
    const RP = Amiga.RP;
    this.mem.fill(0, rp, rp + 100);
    this.w32(rp + RP.BitMap, bm);
    this.mem[rp + RP.Mask] = 0xff; this.mem[rp + RP.FgPen] = 1; this.mem[rp + RP.DrawMode] = 1;
    this.w16(rp + 34, 0xffff);
    this.w32(rp + RP.Font, this.fontStruct);
    this.w16(rp + RP.TxHeight, 8); this.w16(rp + RP.TxWidth, 8); this.w16(rp + RP.TxBaseline, 6);
  }

  openWindow(nw: number): number {
    const left = this.r16(nw), top = this.r16(nw + 2);
    const w = this.r16(nw + 4) || this.width, h = this.r16(nw + 6) || this.height;
    const flags = this.r32(nw + 14);
    this.idcmp = this.r32(nw + 10);
    const type = this.r16(nw + 46);
    const scr = type === 15 && this.r32(nw + 30) ? this.r32(nw + 30) : this.wbScreen;
    const scrBM = scr + 184;
    const win = this.alloc(0x90);
    this.window = win;
    this.allWindows.push(win);
    this.w16(win + 4, left); this.w16(win + 6, top); this.w16(win + 8, w); this.w16(win + 10, h);
    const sw = this.r16(scr + 12), sh = this.r16(scr + 14);
    this.w16(win + 16, this.r16(nw + 38) || w); this.w16(win + 18, this.r16(nw + 40) || h); // Min
    this.w16(win + 20, this.r16(nw + 42) || sw); this.w16(win + 22, this.r16(nw + 44) || sh); // Max
    this.w32(win + 24, flags | 0x2000); // WINDOWACTIVE
    this.w32(win + 46, scr);
    this.w32(scr + 4, win); // FirstWindow
    if (this.intuitionBase) {
      const old = this.r32(this.intuitionBase + 0x34);
      if (old) this.w32(old + 24, this.r32(old + 24) & ~0x2000);
      this.w32(this.intuitionBase + 0x34, win);
    }
    const rp = this.alloc(100);
    const superBM = (flags & 0x80) ? this.r32(nw + 34) : 0;
    this.initRP(rp, superBM || scrBM);
    if (superBM) this.windows.push({ win, bm: superBM, x: left, y: top, w, h, scr });
    this.screen = scr; this.bitmap = scrBM;
    this.width = this.r16(scr + 12); this.height = this.r16(scr + 14);
    if (!superBM) this.layerOff.set(rp, [left, top]);
    this.w32(win + 50, rp);
    // borders: borderless if BORDERLESS flag ($800)
    const borderless = (flags & 0x800) || scr !== this.wbScreen;
    const bl = borderless ? 0 : 4, bt = borderless ? 0 : 11;
    this.mem[win + 54] = bl; this.mem[win + 55] = bt; this.mem[win + 56] = bl; this.mem[win + 57] = 2;
    this.w16(win + 112, w); this.w16(win + 114, h); // GZZWidth/Height
    const port = this.alloc(34); this.initPort(port);
    this.userPort = port;
    this.portMsgs.set(port, []);
    this.w32(win + 86, port);
    this.w32(win + 82, this.idcmp);
    const title = this.r32(nw + 26);
    this.log(`OpenWindow ${left},${top} ${w}x${h} flags=${flags.toString(16)} idcmp=${this.idcmp.toString(16)} "${title ? this.str(title) : ""}"`);
    return win;
  }

  // ------------------------------------------------------------ display output
  /** Convert the screen bitmap to RGBA. */
  render(rgba: Uint8ClampedArray | Uint8Array, outW: number) {
    if (!this.bitmap) return;
    const bm = this.bitmap;
    const bpr = this.r16(bm), rows = this.r16(bm + 2), depth = this.mem[bm + 5];
    const planes: number[] = [];
    for (let p = 0; p < depth; p++) planes.push(this.r32(bm + 8 + p * 4));
    const pal = new Uint32Array(32);
    for (let i = 0; i < 32; i++) {
      const c = this.palette[i];
      pal[i] = ((c >> 8) & 15) * 17 | (((c >> 4) & 15) * 17) << 8 | ((c & 15) * 17) << 16;
    }
    const w = Math.min(bpr * 8, outW, this.width);
    for (let y = 0; y < rows && y < this.height; y++) {
      for (let x = 0; x < w; x++) {
        const off = y * bpr + (x >> 3), bit = 0x80 >> (x & 7);
        let c = 0;
        for (let p = 0; p < depth; p++) if (this.mem[planes[p] + off] & bit) c |= 1 << p;
        const o = (y * outW + x) * 4, col = pal[c];
        rgba[o] = col & 255; rgba[o + 1] = (col >> 8) & 255; rgba[o + 2] = (col >> 16) & 255; rgba[o + 3] = 255;
      }
    }
    // windows with their own (super) bitmap on this screen
    for (const win of this.windows) {
      if (win.scr !== this.screen) continue;
      for (let y = 0; y < win.h && y + win.y < rows; y++) for (let x = 0; x < win.w && x + win.x < w; x++) {
        const c = this.getPixelBM(win.bm, x, y);
        const o = ((y + win.y) * outW + x + win.x) * 4, col = pal[c];
        rgba[o] = col & 255; rgba[o + 1] = (col >> 8) & 255; rgba[o + 2] = (col >> 16) & 255; rgba[o + 3] = 255;
      }
    }
  }
}
