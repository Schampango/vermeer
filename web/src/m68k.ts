// Motorola 68000 interpreter.
//
// Covers the complete 68000 user-mode instruction set plus the few
// supervisor instructions a program might touch (MOVE to/from SR, RTE).
// Opcodes $Axxx (line A) are handed to `onLineA`; that is how calls into
// the emulated AmigaOS libraries are implemented.

export interface Bus {
  read8(a: number): number;
  read16(a: number): number;
  read32(a: number): number;
  write8(a: number, v: number): void;
  write16(a: number, v: number): void;
  write32(a: number, v: number): void;
}

const MASK = [0, 0xff, 0xffff, 0, 0xffffffff];
const MSB = [0, 0x80, 0x8000, 0, 0x80000000];

function sx8(v: number) { return (v << 24) >> 24; }
/** v truncated to size, always as a non-negative number */
function trunc(v: number, size: number) { return size === 4 ? v >>> 0 : v & MASK[size]; }
function sx16(v: number) { return (v << 16) >> 16; }

export class CPUError extends Error {
  constructor(msg: string, public pc: number) { super(msg); }
}

export class M68K {
  d = new Uint32Array(8);
  a = new Uint32Array(8);
  pc = 0;
  // condition codes
  x = 0; n = 0; z = 0; v = 0; c = 0;
  srHigh = 0x2000; // supervisor bit + interrupt mask, kept but unused
  cycles = 0;
  extraCycles = 0;
  stopped = false;
  onLineA: ((op: number) => void) | null = null;
  onTrap: ((n: number) => void) | null = null;
  lastPC = 0;

  // effective address scratch
  private eaKind = 0; // 0 Dn, 1 An, 2 memory, 3 immediate
  private eaReg = 0;
  private eaAddr = 0;
  private eaImm = 0;

  constructor(public bus: Bus) {}

  // ---------------------------------------------------------------- SR
  get ccr() { return (this.x << 4) | (this.n << 3) | (this.z << 2) | (this.v << 1) | this.c; }
  set ccr(v: number) {
    this.x = (v >> 4) & 1; this.n = (v >> 3) & 1; this.z = (v >> 2) & 1;
    this.v = (v >> 1) & 1; this.c = v & 1;
  }
  get sr() { return (this.srHigh & 0xff00) | this.ccr; }
  set sr(v: number) { this.srHigh = v & 0xff00; this.ccr = v & 0xff; }

  // ---------------------------------------------------------------- fetch
  private fetch16() { const v = this.bus.read16(this.pc); this.pc = (this.pc + 2) >>> 0; return v; }
  private fetch32() { const v = this.bus.read32(this.pc); this.pc = (this.pc + 4) >>> 0; return v >>> 0; }

  push32(v: number) { this.a[7] = (this.a[7] - 4) >>> 0; this.bus.write32(this.a[7], v >>> 0); }
  pop32() { const v = this.bus.read32(this.a[7]) >>> 0; this.a[7] = (this.a[7] + 4) >>> 0; return v; }
  push16(v: number) { this.a[7] = (this.a[7] - 2) >>> 0; this.bus.write16(this.a[7], v & 0xffff); }
  pop16() { const v = this.bus.read16(this.a[7]); this.a[7] = (this.a[7] + 2) >>> 0; return v; }

  // ---------------------------------------------------------------- EA
  private indexExt(base: number) {
    const ext = this.fetch16();
    const r = (ext >> 12) & 7;
    let idx = (ext & 0x8000) ? this.a[r] : this.d[r];
    if (!(ext & 0x800)) idx = sx16(idx & 0xffff);
    return (base + (idx | 0) + sx8(ext & 0xff)) >>> 0;
  }

  /** Resolve an effective address. size = 1, 2 or 4. */
  private resolve(mode: number, reg: number, size: number) {
    switch (mode) {
      case 0: this.eaKind = 0; this.eaReg = reg; return;
      case 1: this.eaKind = 1; this.eaReg = reg; return;
      case 2: this.eaKind = 2; this.eaAddr = this.a[reg]; return;
      case 3: {
        this.eaKind = 2; this.eaAddr = this.a[reg];
        const inc = size === 1 && reg === 7 ? 2 : size;
        this.a[reg] = (this.a[reg] + inc) >>> 0; return;
      }
      case 4: {
        const dec = size === 1 && reg === 7 ? 2 : size;
        this.a[reg] = (this.a[reg] - dec) >>> 0;
        this.eaKind = 2; this.eaAddr = this.a[reg]; return;
      }
      case 5: this.eaKind = 2; this.eaAddr = (this.a[reg] + sx16(this.fetch16())) >>> 0; return;
      case 6: this.eaKind = 2; this.eaAddr = this.indexExt(this.a[reg]); return;
      case 7:
        switch (reg) {
          case 0: this.eaKind = 2; this.eaAddr = sx16(this.fetch16()) >>> 0; return;
          case 1: this.eaKind = 2; this.eaAddr = this.fetch32(); return;
          case 2: { const base = this.pc; this.eaKind = 2; this.eaAddr = (base + sx16(this.fetch16())) >>> 0; return; }
          case 3: { const base = this.pc; this.eaKind = 2; this.eaAddr = this.indexExt(base); return; }
          case 4:
            this.eaKind = 3;
            if (size === 4) this.eaImm = this.fetch32();
            else { const w = this.fetch16(); this.eaImm = size === 1 ? w & 0xff : w; }
            return;
        }
    }
    throw new CPUError(`bad EA mode ${mode}/${reg}`, this.lastPC);
  }

  private readEA(size: number): number {
    switch (this.eaKind) {
      case 0: return trunc(this.d[this.eaReg], size);
      case 1: return trunc(this.a[this.eaReg], size);
      case 2: return size === 1 ? this.bus.read8(this.eaAddr) : size === 2 ? this.bus.read16(this.eaAddr) : this.bus.read32(this.eaAddr) >>> 0;
      default: return this.eaImm >>> 0;
    }
  }

  private writeEA(size: number, v: number) {
    switch (this.eaKind) {
      case 0: {
        const m = MASK[size];
        this.d[this.eaReg] = size === 4 ? v >>> 0 : ((this.d[this.eaReg] & ~m) | (v & m)) >>> 0;
        return;
      }
      case 1: this.a[this.eaReg] = v >>> 0; return;
      case 2:
        if (size === 1) this.bus.write8(this.eaAddr, v & 0xff);
        else if (size === 2) this.bus.write16(this.eaAddr, v & 0xffff);
        else this.bus.write32(this.eaAddr, v >>> 0);
        return;
    }
    throw new CPUError("write to immediate", this.lastPC);
  }

  private ea(mode: number, reg: number, size: number) { this.resolve(mode, reg, size); return this.readEA(size); }

  // ---------------------------------------------------------------- flags
  private setNZ(v: number, size: number) {
    v &= MASK[size];
    this.n = (v & MSB[size]) ? 1 : 0;
    this.z = v === 0 ? 1 : 0;
  }
  private logicFlags(v: number, size: number) { this.setNZ(v, size); this.v = 0; this.c = 0; }

  private add(a: number, b: number, size: number, withX = false): number {
    const m = MASK[size];
    const x = withX ? this.x : 0;
    const r = trunc(a, size) + trunc(b, size) + x;
    const res = size === 4 ? r >>> 0 : r & m;
    const sm = MSB[size];
    this.c = (size === 4 ? r > 0xffffffff : r > m) ? 1 : 0;
    this.v = ((~(a ^ b) & (a ^ res)) & sm) ? 1 : 0;
    this.x = this.c;
    if (withX) { if ((res & m) !== 0) this.z = 0; this.n = (res & sm) ? 1 : 0; }
    else this.setNZ(res, size);
    return res >>> 0;
  }

  private sub(a: number, b: number, size: number, withX = false, setX = true): number {
    // returns a - b
    const m = MASK[size];
    const x = withX ? this.x : 0;
    const av = trunc(a, size), bv = trunc(b, size);
    const r = av - bv - x;
    const res = (size === 4 ? r >>> 0 : r & m) >>> 0;
    const sm = MSB[size];
    this.c = (bv + x > av) ? 1 : 0;
    this.v = (((a ^ b) & (a ^ res)) & sm) ? 1 : 0;
    if (setX) this.x = this.c;
    if (withX) { if ((res & m) !== 0) this.z = 0; this.n = (res & sm) ? 1 : 0; }
    else this.setNZ(res, size);
    return res;
  }

  private cond(cc: number): boolean {
    switch (cc) {
      case 0: return true;
      case 1: return false;
      case 2: return !this.c && !this.z;       // HI
      case 3: return !!(this.c || this.z);     // LS
      case 4: return !this.c;                  // CC
      case 5: return !!this.c;                 // CS
      case 6: return !this.z;                  // NE
      case 7: return !!this.z;                 // EQ
      case 8: return !this.v;                  // VC
      case 9: return !!this.v;                 // VS
      case 10: return !this.n;                 // PL
      case 11: return !!this.n;                // MI
      case 12: return this.n === this.v;       // GE
      case 13: return this.n !== this.v;       // LT
      case 14: return !this.z && this.n === this.v; // GT
      default: return !!this.z || this.n !== this.v; // LE
    }
  }

  // ---------------------------------------------------------------- run
  run(maxInstr: number) {
    for (let i = 0; i < maxInstr && !this.stopped; i++) this.step();
  }

  step() {
    this.lastPC = this.pc;
    const op = this.fetch16();
    this.cycles += 4;
    switch (op >> 12) {
      case 0x0: return this.group0(op);
      case 0x1: return this.move(op, 1);
      case 0x2: return this.move(op, 4);
      case 0x3: return this.move(op, 2);
      case 0x4: return this.group4(op);
      case 0x5: return this.group5(op);
      case 0x6: return this.branch(op);
      case 0x7: {
        if (op & 0x100) break;
        const v = sx8(op & 0xff);
        this.d[(op >> 9) & 7] = v >>> 0;
        this.logicFlags(v, 4);
        return;
      }
      case 0x8: return this.group8(op);
      case 0x9: return this.addsub(op, false);
      case 0xa:
        if (this.onLineA) return this.onLineA(op);
        break;
      case 0xb: return this.groupB(op);
      case 0xc: return this.groupC(op);
      case 0xd: return this.addsub(op, true);
      case 0xe: return this.shifts(op);
    }
    throw new CPUError(`illegal opcode $${op.toString(16)}`, this.lastPC);
  }

  // ---------------------------------------------------------------- MOVE
  private move(op: number, size: number) {
    const src = this.ea((op >> 3) & 7, op & 7, size);
    const dmode = (op >> 6) & 7, dreg = (op >> 9) & 7;
    if (dmode === 1) { // MOVEA
      this.a[dreg] = (size === 2 ? sx16(src) : src) >>> 0;
      return;
    }
    this.resolve(dmode, dreg, size);
    this.writeEA(size, src);
    this.logicFlags(src, size);
  }

  // ---------------------------------------------------------------- group 0
  private group0(op: number) {
    const mode = (op >> 3) & 7, reg = op & 7;
    if (op & 0x100) {
      // dynamic bit ops or MOVEP
      if (mode === 1) return this.movep(op);
      return this.bitop((op >> 6) & 3, this.d[(op >> 9) & 7], mode, reg);
    }
    const kind = (op >> 9) & 7;
    if (kind === 4) { // static bit op
      const bit = this.fetch16() & 0xff;
      return this.bitop((op >> 6) & 3, bit, mode, reg);
    }
    const sizeCode = (op >> 6) & 3;
    const size = [1, 2, 4][sizeCode];
    // immediate to CCR / SR
    if ((op & 0xff) === 0x3c || (op & 0xff) === 0x7c) {
      const imm = this.fetch16();
      const isSR = (op & 0xff) === 0x7c;
      const cur = isSR ? this.sr : this.ccr;
      let r = cur;
      if (kind === 0) r = cur | imm; else if (kind === 1) r = cur & imm; else if (kind === 5) r = cur ^ imm;
      if (isSR) this.sr = r; else this.ccr = r & 0x1f;
      return;
    }
    const imm = size === 4 ? this.fetch32() : (size === 2 ? this.fetch16() : this.fetch16() & 0xff);
    this.resolve(mode, reg, size);
    const d = this.readEA(size);
    switch (kind) {
      case 0: { const r = (d | imm) >>> 0; this.writeEA(size, r); this.logicFlags(r, size); return; }
      case 1: { const r = (d & imm) >>> 0; this.writeEA(size, r); this.logicFlags(r, size); return; }
      case 2: { const r = this.sub(d, imm, size); this.writeEA(size, r); return; }
      case 3: { const r = this.add(d, imm, size); this.writeEA(size, r); return; }
      case 5: { const r = (d ^ imm) >>> 0; this.writeEA(size, r); this.logicFlags(r, size); return; }
      case 6: { this.sub(d, imm, size, false, false); return; }
    }
    throw new CPUError(`illegal group0 $${op.toString(16)}`, this.lastPC);
  }

  private bitop(kind: number, bitnum: number, mode: number, reg: number) {
    if (mode === 0) {
      const bit = bitnum & 31;
      const v = this.d[reg];
      this.z = (v >>> bit) & 1 ? 0 : 1;
      if (kind === 1) this.d[reg] = (v ^ (1 << bit)) >>> 0;
      else if (kind === 2) this.d[reg] = (v & ~(1 << bit)) >>> 0;
      else if (kind === 3) this.d[reg] = (v | (1 << bit)) >>> 0;
      return;
    }
    const bit = bitnum & 7;
    this.resolve(mode, reg, 1);
    const v = this.readEA(1);
    this.z = (v >> bit) & 1 ? 0 : 1;
    if (kind === 0) return;
    const r = kind === 1 ? v ^ (1 << bit) : kind === 2 ? v & ~(1 << bit) : v | (1 << bit);
    this.writeEA(1, r);
  }

  private movep(op: number) {
    const dr = (op >> 9) & 7, ar = op & 7;
    const addr = (this.a[ar] + sx16(this.fetch16())) >>> 0;
    const opm = (op >> 6) & 7;
    if (opm === 4) this.d[dr] = ((this.d[dr] & 0xffff0000) | (this.bus.read8(addr) << 8) | this.bus.read8(addr + 2)) >>> 0;
    else if (opm === 5) this.d[dr] = ((this.bus.read8(addr) << 24) | (this.bus.read8(addr + 2) << 16) | (this.bus.read8(addr + 4) << 8) | this.bus.read8(addr + 6)) >>> 0;
    else if (opm === 6) { this.bus.write8(addr, this.d[dr] >> 8); this.bus.write8(addr + 2, this.d[dr]); }
    else { const v = this.d[dr]; this.bus.write8(addr, v >>> 24); this.bus.write8(addr + 2, v >>> 16); this.bus.write8(addr + 4, v >>> 8); this.bus.write8(addr + 6, v); }
  }

  // ---------------------------------------------------------------- group 4
  private group4(op: number) {
    const mode = (op >> 3) & 7, reg = op & 7;
    if ((op & 0x1c0) === 0x1c0) { // LEA
      this.resolve(mode, reg, 4);
      this.a[(op >> 9) & 7] = this.eaAddr;
      return;
    }
    if ((op & 0x1c0) === 0x180) { // CHK.W
      const bound = sx16(this.ea(mode, reg, 2));
      const v = sx16(this.d[(op >> 9) & 7] & 0xffff);
      if (v < 0 || v > bound) { this.n = v < 0 ? 1 : 0; throw new CPUError("CHK exception", this.lastPC); }
      return;
    }
    switch (op & 0xfc0) {
      case 0x0c0: { // MOVE from SR
        this.resolve(mode, reg, 2); this.writeEA(2, this.sr); return;
      }
      case 0x4c0: { this.ccr = this.ea(mode, reg, 2) & 0x1f; return; } // MOVE to CCR
      case 0x6c0: { this.sr = this.ea(mode, reg, 2); return; }          // MOVE to SR
      case 0x800: { // NBCD
        this.resolve(mode, reg, 1);
        const v = this.readEA(1);
        const r = this.bcdSub(0, v);
        this.writeEA(1, r); return;
      }
      case 0x840: {
        if (mode === 0) { // SWAP
          const v = this.d[reg];
          const r = ((v >>> 16) | (v << 16)) >>> 0;
          this.d[reg] = r; this.logicFlags(r, 4); return;
        }
        this.resolve(mode, reg, 4); this.push32(this.eaAddr); return; // PEA
      }
      case 0x880: case 0x8c0: case 0xc80: case 0xcc0: {
        if (mode === 0 && (op & 0xfc0) === 0x880) { // EXT.W
          const v = sx8(this.d[reg] & 0xff) & 0xffff;
          this.d[reg] = ((this.d[reg] & 0xffff0000) | v) >>> 0; this.logicFlags(v, 2); return;
        }
        if (mode === 0 && (op & 0xfc0) === 0x8c0) { // EXT.L
          const v = sx16(this.d[reg] & 0xffff) >>> 0;
          this.d[reg] = v; this.logicFlags(v, 4); return;
        }
        return this.movem(op);
      }
      case 0xac0: { // TAS / ILLEGAL
        if (op === 0x4afc) throw new CPUError("ILLEGAL", this.lastPC);
        this.resolve(mode, reg, 1);
        const v = this.readEA(1);
        this.logicFlags(v, 1);
        this.writeEA(1, v | 0x80); return;
      }
    }
    const size = [1, 2, 4, 0][(op >> 6) & 3];
    switch (op & 0xf00) {
      case 0x000: if (size) { this.resolve(mode, reg, size); const r = this.sub(0, this.readEA(size), size, true); this.writeEA(size, r); return; } break; // NEGX
      case 0x200: if (size) { this.resolve(mode, reg, size); this.readEA(size); this.writeEA(size, 0); this.n = 0; this.z = 1; this.v = 0; this.c = 0; return; } break; // CLR
      case 0x400: if (size) { this.resolve(mode, reg, size); const r = this.sub(0, this.readEA(size), size); this.writeEA(size, r); return; } break; // NEG
      case 0x600: if (size) { this.resolve(mode, reg, size); const r = ~this.readEA(size) >>> 0; this.writeEA(size, r); this.logicFlags(r, size); return; } break; // NOT
      case 0xa00: if (size) { const v = this.ea(mode, reg, size); this.logicFlags(v, size); return; } break; // TST
    }
    if ((op & 0xfff0) === 0x4e40) { if (this.onTrap) return this.onTrap(op & 15); throw new CPUError(`TRAP #${op & 15}`, this.lastPC); }
    if ((op & 0xfff8) === 0x4e50) { // LINK
      const disp = sx16(this.fetch16());
      this.push32(this.a[reg]);
      this.a[reg] = this.a[7];
      this.a[7] = (this.a[7] + disp) >>> 0; return;
    }
    if ((op & 0xfff8) === 0x4e58) { // UNLK
      this.a[7] = this.a[reg];
      this.a[reg] = this.pop32(); return;
    }
    if ((op & 0xfff0) === 0x4e60) { // MOVE USP
      if (op & 8) this.a[reg] = this.a[7]; return;
    }
    switch (op) {
      case 0x4e70: return; // RESET
      case 0x4e71: return; // NOP
      case 0x4e72: this.sr = this.fetch16(); this.stopped = true; return; // STOP
      case 0x4e73: { this.sr = this.pop16(); this.pc = this.pop32(); return; } // RTE
      case 0x4e75: this.pc = this.pop32(); return; // RTS
      case 0x4e76: if (this.v) throw new CPUError("TRAPV", this.lastPC); return;
      case 0x4e77: { this.ccr = this.pop16() & 0x1f; this.pc = this.pop32(); return; } // RTR
    }
    if ((op & 0xffc0) === 0x4e80) { // JSR
      this.resolve(mode, reg, 4);
      const t = this.eaAddr;
      this.push32(this.pc); this.pc = t; return;
    }
    if ((op & 0xffc0) === 0x4ec0) { // JMP
      this.resolve(mode, reg, 4); this.pc = this.eaAddr; return;
    }
    throw new CPUError(`illegal group4 $${op.toString(16)}`, this.lastPC);
  }

  private movem(op: number) {
    const mask = this.fetch16();
    const toReg = !!(op & 0x400);
    const size = (op & 0x40) ? 4 : 2;
    const mode = (op >> 3) & 7, reg = op & 7;
    if (!toReg && mode === 4) { // predecrement: mask reversed (bit0 = A7)
      let addr = this.a[reg];
      for (let i = 0; i < 16; i++) {
        if (mask & (1 << i)) {
          const r = 15 - i;
          addr = (addr - size) >>> 0;
          const v = r < 8 ? this.d[r] : this.a[r - 8];
          if (size === 4) this.bus.write32(addr, v); else this.bus.write16(addr, v & 0xffff);
        }
      }
      this.a[reg] = addr;
      return;
    }
    let addr: number;
    if (mode === 3) addr = this.a[reg];
    else { this.resolve(mode, reg, size); addr = this.eaAddr; }
    for (let r = 0; r < 16; r++) {
      if (!(mask & (1 << r))) continue;
      if (toReg) {
        const v = size === 4 ? this.bus.read32(addr) >>> 0 : sx16(this.bus.read16(addr)) >>> 0;
        if (r < 8) this.d[r] = v; else this.a[r - 8] = v;
      } else {
        const v = r < 8 ? this.d[r] : this.a[r - 8];
        if (size === 4) this.bus.write32(addr, v); else this.bus.write16(addr, v & 0xffff);
      }
      addr = (addr + size) >>> 0;
    }
    if (mode === 3) this.a[reg] = addr;
  }

  // ---------------------------------------------------------------- group 5
  private group5(op: number) {
    const mode = (op >> 3) & 7, reg = op & 7;
    if (((op >> 6) & 3) === 3) {
      const cc = (op >> 8) & 15;
      if (mode === 1) { // DBcc
        const disp = sx16(this.fetch16());
        if (this.cond(cc)) return;
        const w = ((this.d[reg] & 0xffff) - 1) & 0xffff;
        this.d[reg] = ((this.d[reg] & 0xffff0000) | w) >>> 0;
        if (w !== 0xffff) this.pc = (this.lastPC + 2 + disp) >>> 0;
        return;
      }
      this.resolve(mode, reg, 1); // Scc
      this.writeEA(1, this.cond(cc) ? 0xff : 0);
      return;
    }
    const size = [1, 2, 4][(op >> 6) & 3];
    let q = (op >> 9) & 7; if (q === 0) q = 8;
    if (mode === 1) { // ADDQ/SUBQ to An: whole register, no flags
      this.a[reg] = ((op & 0x100) ? this.a[reg] - q : this.a[reg] + q) >>> 0;
      return;
    }
    this.resolve(mode, reg, size);
    const d = this.readEA(size);
    const r = (op & 0x100) ? this.sub(d, q, size) : this.add(d, q, size);
    this.writeEA(size, r);
  }

  // ---------------------------------------------------------------- branches
  private branch(op: number) {
    const cc = (op >> 8) & 15;
    let disp = sx8(op & 0xff);
    const base = this.pc;
    if (disp === 0) disp = sx16(this.fetch16());
    if (cc === 1) { // BSR
      this.push32(this.pc);
      this.pc = (base + disp) >>> 0; return;
    }
    if (this.cond(cc)) this.pc = (base + disp) >>> 0;
  }

  // ---------------------------------------------------------------- group 8 (OR, DIV, SBCD)
  private group8(op: number) {
    const mode = (op >> 3) & 7, reg = op & 7, dr = (op >> 9) & 7;
    const opm = (op >> 6) & 7;
    if (opm === 3 || opm === 7) { // DIVU / DIVS
      const src = this.ea(mode, reg, 2);
      this.extraCycles += 136;
      const signed = opm === 7;
      const divisor = signed ? sx16(src) : src;
      if (divisor === 0) throw new CPUError("division by zero", this.lastPC);
      const dividend = signed ? (this.d[dr] | 0) : this.d[dr] >>> 0;
      const q = Math.trunc(dividend / divisor);
      const r = dividend - q * divisor;
      if (signed ? (q < -32768 || q > 32767) : q > 0xffff) { this.v = 1; this.c = 0; return; }
      this.d[dr] = (((r & 0xffff) << 16) | (q & 0xffff)) >>> 0;
      this.setNZ(q & 0xffff, 2); this.v = 0; this.c = 0;
      return;
    }
    if ((op & 0x1f0) === 0x100) { // SBCD
      const rm = op & 8;
      let s: number, d: number;
      if (rm) {
        this.a[reg] = (this.a[reg] - (reg === 7 ? 2 : 1)) >>> 0; s = this.bus.read8(this.a[reg]);
        this.a[dr] = (this.a[dr] - (dr === 7 ? 2 : 1)) >>> 0; d = this.bus.read8(this.a[dr]);
        this.bus.write8(this.a[dr], this.bcdSub(d, s));
      } else {
        const r = this.bcdSub(this.d[dr] & 0xff, this.d[reg] & 0xff);
        this.d[dr] = ((this.d[dr] & ~0xff) | r) >>> 0;
      }
      return;
    }
    const size = [1, 2, 4][opm & 3];
    if (opm & 4) { // OR Dn,<ea>
      this.resolve(mode, reg, size);
      const r = (this.readEA(size) | this.d[dr]) & MASK[size];
      this.writeEA(size, r); this.logicFlags(r, size);
    } else {
      const r = (this.ea(mode, reg, size) | this.d[dr]) & MASK[size];
      this.resolve(0, dr, size); this.writeEA(size, r); this.logicFlags(r, size);
    }
  }

  private bcdSub(d: number, s: number): number {
    let lo = (d & 0xf) - (s & 0xf) - this.x;
    let hi = (d >> 4) - (s >> 4);
    if (lo < 0) { lo += 10; hi--; }
    let c = 0;
    if (hi < 0) { hi += 10; c = 1; }
    const r = ((hi << 4) | lo) & 0xff;
    this.c = this.x = c;
    if (r) this.z = 0;
    return r;
  }

  private bcdAdd(d: number, s: number): number {
    let lo = (d & 0xf) + (s & 0xf) + this.x;
    let hi = (d >> 4) + (s >> 4);
    if (lo > 9) { lo -= 10; hi++; }
    let c = 0;
    if (hi > 9) { hi -= 10; c = 1; }
    const r = ((hi << 4) | lo) & 0xff;
    this.c = this.x = c;
    if (r) this.z = 0;
    return r;
  }

  // ---------------------------------------------------------------- ADD / SUB
  private addsub(op: number, isAdd: boolean) {
    const mode = (op >> 3) & 7, reg = op & 7, dr = (op >> 9) & 7;
    const opm = (op >> 6) & 7;
    if (opm === 3 || opm === 7) { // ADDA / SUBA
      const size = opm === 3 ? 2 : 4;
      let s = this.ea(mode, reg, size);
      if (size === 2) s = sx16(s);
      this.a[dr] = (isAdd ? this.a[dr] + s : this.a[dr] - s) >>> 0;
      return;
    }
    const size = [1, 2, 4][opm & 3];
    if ((opm & 4) && (mode === 0 || mode === 1)) { // ADDX / SUBX
      if (mode === 0) {
        const r = isAdd ? this.add(this.d[dr], this.d[reg], size, true) : this.sub(this.d[dr], this.d[reg], size, true);
        this.resolve(0, dr, size); this.writeEA(size, r);
      } else {
        this.resolve(4, reg, size); const s = this.readEA(size);
        this.resolve(4, dr, size); const d = this.readEA(size);
        const r = isAdd ? this.add(d, s, size, true) : this.sub(d, s, size, true);
        this.writeEA(size, r);
      }
      return;
    }
    if (opm & 4) { // Dn op <ea> -> <ea>
      this.resolve(mode, reg, size);
      const d = this.readEA(size);
      const r = isAdd ? this.add(d, this.d[dr], size) : this.sub(d, this.d[dr], size);
      this.writeEA(size, r);
    } else {
      const s = this.ea(mode, reg, size);
      const r = isAdd ? this.add(this.d[dr], s, size) : this.sub(this.d[dr], s, size);
      this.resolve(0, dr, size); this.writeEA(size, r);
    }
  }

  // ---------------------------------------------------------------- group B (CMP, EOR)
  private groupB(op: number) {
    const mode = (op >> 3) & 7, reg = op & 7, dr = (op >> 9) & 7;
    const opm = (op >> 6) & 7;
    if (opm === 3 || opm === 7) { // CMPA
      const size = opm === 3 ? 2 : 4;
      let s = this.ea(mode, reg, size);
      if (size === 2) s = sx16(s) >>> 0;
      this.sub(this.a[dr], s, 4, false, false);
      return;
    }
    const size = [1, 2, 4][opm & 3];
    if (opm & 4) {
      if (mode === 1) { // CMPM
        this.resolve(3, reg, size); const s = this.readEA(size);
        this.resolve(3, dr, size); const d = this.readEA(size);
        this.sub(d, s, size, false, false); return;
      }
      this.resolve(mode, reg, size); // EOR
      const r = (this.readEA(size) ^ this.d[dr]) & MASK[size];
      this.writeEA(size, r); this.logicFlags(r, size);
      return;
    }
    const s = this.ea(mode, reg, size);
    this.sub(this.d[dr], s, size, false, false);
  }

  // ---------------------------------------------------------------- group C (AND, MUL, EXG, ABCD)
  private groupC(op: number) {
    const mode = (op >> 3) & 7, reg = op & 7, dr = (op >> 9) & 7;
    const opm = (op >> 6) & 7;
    if (opm === 3 || opm === 7) { // MULU / MULS
      const s = this.ea(mode, reg, 2);
      this.extraCycles += 34;
      let r: number;
      if (opm === 7) r = Math.imul(sx16(s), sx16(this.d[dr] & 0xffff));
      else r = (s & 0xffff) * (this.d[dr] & 0xffff);
      this.d[dr] = r >>> 0;
      this.logicFlags(r >>> 0, 4);
      return;
    }
    if ((op & 0x1f0) === 0x100) { // ABCD
      if (op & 8) {
        this.a[reg] = (this.a[reg] - (reg === 7 ? 2 : 1)) >>> 0; const s = this.bus.read8(this.a[reg]);
        this.a[dr] = (this.a[dr] - (dr === 7 ? 2 : 1)) >>> 0; const d = this.bus.read8(this.a[dr]);
        this.bus.write8(this.a[dr], this.bcdAdd(d, s));
      } else {
        const r = this.bcdAdd(this.d[dr] & 0xff, this.d[reg] & 0xff);
        this.d[dr] = ((this.d[dr] & ~0xff) | r) >>> 0;
      }
      return;
    }
    if ((op & 0x1f8) === 0x140) { const t = this.d[dr]; this.d[dr] = this.d[reg]; this.d[reg] = t; return; }
    if ((op & 0x1f8) === 0x148) { const t = this.a[dr]; this.a[dr] = this.a[reg]; this.a[reg] = t; return; }
    if ((op & 0x1f8) === 0x188) { const t = this.d[dr]; this.d[dr] = this.a[reg]; this.a[reg] = t; return; }
    const size = [1, 2, 4][opm & 3];
    if (opm & 4) {
      this.resolve(mode, reg, size);
      const r = (this.readEA(size) & this.d[dr]) & MASK[size];
      this.writeEA(size, r); this.logicFlags(r, size);
    } else {
      const r = (this.ea(mode, reg, size) & this.d[dr]) & MASK[size];
      this.resolve(0, dr, size); this.writeEA(size, r); this.logicFlags(r, size);
    }
  }

  // ---------------------------------------------------------------- shifts
  private shifts(op: number) {
    let size: number, count: number, type: number, left: boolean;
    let val: number;
    const memory = ((op >> 6) & 3) === 3;
    if (memory) {
      size = 2; count = 1; type = (op >> 9) & 3; left = !!(op & 0x100);
      this.resolve((op >> 3) & 7, op & 7, 2);
      val = this.readEA(2);
    } else {
      size = [1, 2, 4][(op >> 6) & 3];
      const ir = op & 0x20;
      const cr = (op >> 9) & 7;
      count = ir ? this.d[cr] & 63 : (cr === 0 ? 8 : cr);
      type = (op >> 3) & 3; left = !!(op & 0x100);
      val = trunc(this.d[op & 7], size);
    }
    const bits = size * 8;
    const msb = MSB[size];
    const m = MASK[size];
    let r = val;
    this.v = 0;
    if (count === 0) {
      this.c = type === 2 ? this.x : 0;
    } else {
      switch (type) {
        case 0: // AS
          if (left) {
            let ov = 0;
            for (let i = 0; i < count; i++) {
              const before = r & msb;
              this.c = this.x = before ? 1 : 0;
              r = (r * 2) & m;
              if ((r & msb) !== before) ov = 1;
            }
            this.v = ov;
          } else {
            const sign = r & msb;
            for (let i = 0; i < count; i++) {
              this.c = this.x = r & 1;
              r = (r >>> 1) | sign;
            }
          }
          break;
        case 1: // LS
          for (let i = 0; i < count; i++) {
            if (left) { this.c = this.x = (r & msb) ? 1 : 0; r = (r * 2) & m; }
            else { this.c = this.x = r & 1; r = r >>> 1; }
          }
          break;
        case 2: // ROX
          for (let i = 0; i < count; i++) {
            if (left) { const out = (r & msb) ? 1 : 0; r = ((r * 2) & m) | this.x; this.x = out; }
            else { const out = r & 1; r = (r >>> 1) | (this.x ? msb : 0); this.x = out; }
          }
          this.c = this.x;
          break;
        case 3: // RO
          for (let i = 0; i < count; i++) {
            if (left) { const out = (r & msb) ? 1 : 0; r = ((r * 2) & m) | out; this.c = out; }
            else { const out = r & 1; r = (r >>> 1) | (out ? msb : 0); this.c = out; }
          }
          break;
      }
      r = r >>> 0;
    }
    void bits;
    this.setNZ(r, size);
    if (memory) this.writeEA(2, r);
    else { this.resolve(0, op & 7, size); this.writeEA(size, r); }
  }
}
