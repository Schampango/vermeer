// Calls the BASIC runtime's own arithmetic routines on the emulated CPU
// and compares the results with JavaScript. Finds CPU emulation bugs.
import { readFileSync } from "node:fs";
import { M68K, Bus } from "../src/m68k";

const exe = new Uint8Array(readFileSync("../build/extracted/runtime.bin"));
const mem = new Uint8Array(0x100000);
const bus: Bus = {
  read8: a => mem[a & 0xfffff], read16: a => (mem[a & 0xfffff] << 8) | mem[(a + 1) & 0xfffff],
  read32: a => ((mem[a & 0xfffff] << 24) | (mem[(a + 1) & 0xfffff] << 16) | (mem[(a + 2) & 0xfffff] << 8) | mem[(a + 3) & 0xfffff]) >>> 0,
  write8: (a, v) => { mem[a & 0xfffff] = v; }, write16: (a, v) => { mem[a & 0xfffff] = v >> 8; mem[(a + 1) & 0xfffff] = v; },
  write32: (a, v) => { mem[a & 0xfffff] = v >>> 24; mem[(a + 1) & 0xfffff] = v >>> 16; mem[(a + 2) & 0xfffff] = v >>> 8; mem[(a + 3) & 0xfffff] = v; },
};
const RT = 0x40000;
mem.set(exe, RT);
mem[0x100] = 0xa0; mem[0x101] = 0x00; // halt
const cpu = new M68K(bus);
let halted = false;
cpu.onLineA = () => { halted = true; };

const f32 = (x: number) => { const b = new DataView(new ArrayBuffer(4)); b.setFloat32(0, x); return b.getUint32(0); };
const fromF32 = (u: number) => { const b = new DataView(new ArrayBuffer(4)); b.setUint32(0, u); return b.getFloat32(0); };
const f64 = (x: number) => { const b = new DataView(new ArrayBuffer(8)); b.setFloat64(0, x); return [b.getUint32(0), b.getUint32(4)]; };
const fromF64 = (h: number, l: number) => { const b = new DataView(new ArrayBuffer(8)); b.setUint32(0, h); b.setUint32(4, l); return b.getFloat64(0); };

function call(entry: number, regs: Record<string, number>) {
  cpu.a[7] = 0x80000; cpu.a[0] = 0x60000; cpu.a[4] = RT;
  for (const [k, v] of Object.entries(regs)) (k[0] === "d" ? cpu.d : cpu.a)[Number(k[1])] = v >>> 0;
  cpu.push32(0x100);
  const jt = RT + entry * 4;
  cpu.pc = jt;
  halted = false;
  for (let i = 0; i < 100000 && !halted; i++) cpu.step();
  if (!halted) throw new Error("no return");
}

let fails = 0;
function check(name: string, got: number, want: number) {
  const ok = Math.abs(got - want) <= Math.abs(want) * 1e-6 + 1e-9;
  if (!ok) fails++;
  console.log(`${ok ? "ok  " : "FAIL"} ${name}: ${got} (erwartet ${want})`);
}

const pairs: [number, number][] = [[1.5, 2.25], [100, -0.75], [3.14159, 2], [-7, -8.5], [1e6, 3e-3], [0.1, 0.2]];
for (const [x, y] of pairs) {
  call(20, { d0: f32(x), d1: f32(y) }); check(`sng ${x}+${y}`, fromF32(cpu.d[0]), Math.fround(x + y));
  call(21, { d0: f32(x), d1: f32(y) }); check(`sng ${x}-${y}`, fromF32(cpu.d[0]), Math.fround(x - y));
  call(22, { d0: f32(x), d1: f32(y) }); check(`sng ${x}*${y}`, fromF32(cpu.d[0]), Math.fround(x * y));
  call(23, { d0: f32(x), d1: f32(y) }); check(`sng ${x}/${y}`, fromF32(cpu.d[0]), Math.fround(x / y));
  const [xh, xl] = f64(x), [yh, yl] = f64(y);
  call(24, { d0: xh, d1: xl, d2: yh, d3: yl }); check(`dbl ${x}+${y}`, fromF64(cpu.d[0], cpu.d[1]), x + y);
  call(25, { d0: xh, d1: xl, d2: yh, d3: yl }); check(`dbl ${x}-${y}`, fromF64(cpu.d[0], cpu.d[1]), x - y);
  call(26, { d0: xh, d1: xl, d2: yh, d3: yl }); check(`dbl ${x}*${y}`, fromF64(cpu.d[0], cpu.d[1]), x * y);
  call(27, { d0: xh, d1: xl, d2: yh, d3: yl }); check(`dbl ${x}/${y}`, fromF64(cpu.d[0], cpu.d[1]), x / y);
}
for (const v of [0, 1, -1, 1234, -32768, 100000]) {
  call(33, { d0: v }); check(`int→sng ${v}`, fromF32(cpu.d[0]), v);
}
for (const v of [0.4, 2.6, -3.5, 1234.2]) {
  call(35, { d0: f32(v) }); check(`sng→int ${v}`, cpu.d[0] << 16 >> 16, Math.round(v));
  call(37, { d0: f32(v) }); check(`sng→dbl ${v}`, fromF64(cpu.d[0], cpu.d[1]), Math.fround(v));
  const [h, l] = f64(v);
  call(38, { d0: h, d1: l }); check(`dbl→sng ${v}`, fromF32(cpu.d[0]), Math.fround(v));
}
console.log(fails ? `${fails} Fehler` : "alles ok");
