"""Decompiler: compilierter AmigaBASIC-Code → BASIC-artiger Pseudocode.

Arbeitsweise: Der Code wird linear durchlaufen und dabei symbolisch
ausgeführt. Register, Prozessorstack (A7) und String-Stack (A5) enthalten
keine Zahlen, sondern Ausdrücke als Text. Sobald etwas Sichtbares passiert
(Speichern in eine Variable, Laufzeitbefehl, Sprung, Aufruf), wird eine
Zeile Pseudocode ausgegeben.

Was nicht erkannt wird, erscheint als Kommentar `' asm: …`, damit nichts
verloren geht. An Sprungzielen wird der Registerzustand verworfen.

Namenskonventionen:
  v_f44%      Variable bei $f44(a2); Suffix = Typ (% Wort, & Langwort,
              ! einfach, # doppelt, $ String)
  a_610%(i)   Feld bei $610(a2)
  g_564       Variable relativ zu A3 (Compiler-Hilfsbereich)
  RT[$aa]     Feld in den Laufzeitdaten (A0)
  SUB_22166   Unterprogramm an Adresse 22166
  L_1d24      Sprungmarke
"""
from __future__ import annotations

import re
from dataclasses import dataclass, field

from .disasm import disassemble
from .runtime_map import name as rt_name

REG = re.compile(r"^[ad][0-7]$")
SIZE = {"b": 1, "w": 2, "l": 4}


@dataclass
class V:
    """Ein symbolischer Wert."""
    text: str
    typ: str = "?"      # % & ! # $ addr ? bool
    prec: int = 9       # Bindungsstärke für Klammern
    conv: bool = False  # durch Typumwandlung entstanden (keine Typ-Evidenz)

    def p(self, need: int) -> str:
        return self.text if self.prec >= need else f"({self.text})"


def lit(n: int) -> V:
    return V(str(n), "%" if -32768 <= n < 32768 else "&")


@dataclass
class State:
    regs: dict = field(default_factory=dict)
    astack: list = field(default_factory=list)   # A7
    sstack: list = field(default_factory=list)   # A5
    flags: tuple | None = None                   # ("cmp", a, b) / ("tst", a)

    def reset(self):
        self.regs.clear()
        self.astack.clear()
        self.sstack.clear()
        self.flags = None


def _imm(op: str) -> int | None:
    m = re.fullmatch(r"#(-?)\$([0-9a-f]+)", op)
    if not m:
        m = re.fullmatch(r"#(-?)(\d+)", op)
        if not m:
            return None
        v = int(m.group(2))
    else:
        v = int(m.group(2), 16)
    return -v if m.group(1) else v


def _sext(v: int, size: int) -> int:
    bits = size * 8
    v &= (1 << bits) - 1
    return v - (1 << bits) if v & (1 << (bits - 1)) else v


def split_ops(op_str: str) -> list[str]:
    out, depth, cur = [], 0, ""
    for ch in op_str:
        if ch == "(":
            depth += 1
        elif ch == ")":
            depth -= 1
        if ch == "," and depth == 0:
            out.append(cur.strip())
            cur = ""
        else:
            cur += ch
    if cur.strip():
        out.append(cur.strip())
    return out


IEEE_SINGLE = {}


def _float_const(v: int) -> str | None:
    import struct as _s
    if v in (0,):
        return None
    f = _s.unpack(">f", _s.pack(">I", v & 0xFFFFFFFF))[0]
    if f != 0 and 1e-6 < abs(f) < 1e9:
        r = round(f, 6)
        return repr(r).rstrip("0").rstrip(".") if "e" not in repr(r) else repr(r)
    return None


class Decompiler:
    def __init__(self, code: bytes, type_hints: dict | None = None):
        self.code = code
        self.lines = list(disassemble(code))
        self.hints = type_hints if type_hints is not None else {}
        self.evidence: dict[str, str] = {}
        self.labels: set[int] = set()
        self.subs: set[int] = set()
        self.gosubs: set[int] = set()
        # Felder: Elementgröße aus den Initialisierungen "move.w #$a00N, X+8(a2)"
        self.array_size: dict[int, int] = {}
        for a, h, t in self.lines:
            m = re.match(r"move\.w\s+#\$a00([2468]), \$([0-9a-f]+)\(a2\)", t)
            if m:
                self.array_size[int(m.group(2), 16) - 8] = int(m.group(1))
        self._collect_targets()

    # ------------------------------------------------------------ Ziele
    def _collect_targets(self):
        # Compiler-Prüfung "Feld schon angelegt?": tst.l (a1) / bne.b X /
        # moveq #5,d1 / jsr RAISE_ERROR – wird komplett übersprungen.
        self.skip: set[int] = set()
        for i in range(len(self.lines) - 3):
            (a0_, _, t0), (a1_, _, t1), (a2_, _, t2), (a3_, _, t3) = self.lines[i:i + 4]
            if t0.startswith("tst.l    (a1)") and t1.startswith("bne.b") and \
                    t2.startswith("moveq    #$5, d1") and "(#3)" in t3:
                self.skip.update({a0_, a1_, a2_, a3_})
                self.skip_targets = getattr(self, "skip_targets", set())
                self.skip_targets.add(int(t1.split("$")[1], 16))
        skip_t = getattr(self, "skip_targets", set())
        self.skip_targets = skip_t
        # Makros: mehrere Befehle, die zusammen eine Operation bilden
        self.macros: dict[int, tuple[str, int]] = {}
        L = self.lines
        for i in range(len(L) - 5):
            t = [x[2] for x in L[i:i + 6]]
            # Gleitkomma-Negation: tst.l d0 / beq.b +4 / bchg.b #$1f, d0
            if t[0].startswith("tst.l    d0") and t[1].startswith("beq.b") and \
                    t[2].startswith("bchg.b   #$1f, d0"):
                self.macros[L[i][0]] = ("fneg", 3)
                skip_t.add(int(t[1].split("$")[1], 16))
            # Gleitkomma-Vergleich: tst.l d0/bpl/tst.l d1/bpl/exg d0,d1
            if t[0].startswith("tst.l    d0") and t[1].startswith("bpl.b") and \
                    t[2].startswith("tst.l    d1") and t[3].startswith("bpl.b") and \
                    t[4].startswith("exg.l    d0, d1"):
                self.macros[L[i][0]] = ("nop", 5)
                skip_t.add(int(t[1].split("$")[1], 16))
            # Ganzzahl-Betrag: tst.w d0 / bpl.b +2 / neg.w d0
            if re.match(r"tst\.[wl]\s+d0", t[0]) and t[1].startswith("bpl.b") and \
                    re.match(r"neg\.[wl]\s+d0", t[2]):
                self.macros[L[i][0]] = ("abs", 3)
                skip_t.add(int(t[1].split("$")[1], 16))
        for a, h, t in self.lines:
            if a in self.skip:
                continue
            m = re.match(r"(b\w+|db\w+|bra\.\w|jmp)\s+\$([0-9a-f]+)$", t)
            if m and not t.startswith(("bsr.b",)) or (m and "TEXT" not in t and t.startswith("bsr.b")):
                pass
            mm = re.match(r"(\w+(?:\.\w)?)\s+(?:d\d, )?\$([0-9a-f]+)\b", t)
            if mm and (mm.group(1).startswith(("b", "db")) and "TEXT" not in t):
                tgt = int(mm.group(2), 16)
                if mm.group(1).startswith("bsr"):
                    self.gosubs.add(tgt)
                elif not mm.group(1).startswith("db") and tgt not in skip_t:
                    self.labels.add(tgt)
            mc = re.search(r"CALL \$([0-9a-f]+)", t)
            if mc:
                self.subs.add(int(mc.group(1), 16))

    # ------------------------------------------------------------ Namen
    def var(self, base: str, off: int, size: int) -> V:
        key = f"{base}{off:x}"
        typ = self.hints.get(key) or {1: "%", 2: "%", 4: "&"}[size]
        if base == "a2":
            return V(f"v_{off:x}{typ}", typ)
        if base == "a3":
            return V(f"g_{off:x}{typ}", typ)
        if base == "a0":
            return V(f"RT[${off:x}]", "?")
        return V(f"[{base}+${off:x}]", "?")

    def note_type(self, v: V, typ: str):
        m = re.match(r"([vga])_([0-9a-f]+)", v.text)
        if m:
            base = {"v": "a2", "g": "a3", "a": "a2"}[m.group(1)]
            self.evidence[f"{base}{m.group(2)}"] = typ

    # ------------------------------------------------------------ Operanden
    def read(self, st: State, op: str, size: int) -> V:
        if REG.match(op):
            v = st.regs.get(op)
            return v if v is not None else V(f"{op}?", "?")
        n = _imm(op)
        if n is not None:
            n = _sext(n, size)
            if size == 4 and abs(n) > 0x3F000000:
                f = _float_const(n)
                if f:
                    return V(f, "!")
            return lit(n)
        m = re.fullmatch(r"(-?)\$([0-9a-f]+)\((a[0-6])\)", op)
        if m:
            off = int(m.group(2), 16) * (-1 if m.group(1) else 1)
            if m.group(3) in ("a1", "a3") and st.regs.get(m.group(3)) is not None:
                ar = st.regs[m.group(3)]
                if ar.typ == "addr" and off == 2:
                    return V(f"SADD({ar.text}$)", "&")
                if ar.typ == "ptr" and ar.text.startswith("[a6") and off == 2:
                    return V(f"SADD(PEEKW({ar.text}))", "&")
            return self.var(m.group(3), off, size)
        m = re.fullmatch(r"\(a([1-6])\)\+?", op)
        if m and st.regs.get(f"a{m.group(1)}") is not None and st.regs[f"a{m.group(1)}"].typ == "ref":
            return V(st.regs[f"a{m.group(1)}"].text, "?")
        if m and st.regs.get(f"a{m.group(1)}") is not None and st.regs[f"a{m.group(1)}"].typ == "addr" and op.endswith("+"):
            return V(f"LEN({st.regs[f'a{m.group(1)}'].text}$)", "%")
        if op == "(a7)+":
            return st.astack.pop() if st.astack else V("pop?", "?")
        if op == "(a7)":
            return st.astack[-1] if st.astack else V("top?", "?")
        if op == "(a5)+":
            return st.sstack.pop() if st.sstack else V("spop?", "?")
        m = re.fullmatch(r"\(a2, (d[0-7])\.l\)", op)
        if m:
            return self._elem(st, size, m.group(1))
        m = re.fullmatch(r"\(a([1-6])\)", op)
        if m:
            a = st.regs.get(f"a{m.group(1)}")
            if a is not None and a.typ == "addr":
                return V(a.text, "?")
            if a is not None and a.typ == "ptr":
                return V(f"PEEK{'BWL'[[1, 2, 4].index(size)] if size != 1 else ''}({a.text})", "%")
            return V(f"PEEK(a{m.group(1)})", "?")
        m = re.fullmatch(r"\$([0-9a-f]+)\(a7\)", op)
        if m:
            idx = int(m.group(1), 16)
            return V(f"stack[{idx}]", "?")
        return V(f"<{op}>", "?")

    def write(self, st: State, op: str, val: V, size: int, emit):
        if REG.match(op):
            st.regs[op] = val
            return
        if op == "-(a7)":
            st.astack.append(val)
            return
        if op == "-(a5)":
            st.sstack.append(val)
            return
        if op == "(a7)":
            if st.astack:
                st.astack[-1] = val
            return
        m = re.fullmatch(r"(-?)\$([0-9a-f]+)\((a[0-6])\)", op)
        if m:
            off = int(m.group(2), 16) * (-1 if m.group(1) else 1)
            tgt = self.var(m.group(3), off, size)
            if m.group(3) == "a0":
                if off == 0x4b8:
                    self.chrbuf = val
                    return
                if off not in (0x9a, 0xd52, 0xb6, 0xa0, 0xac):
                    emit(f"{tgt.text} = {val.text}")
                return
            if val.typ in ("!", "#"):
                self.note_type(tgt, val.typ)
            emit(f"{tgt.text} = {val.text}")
            return
        m = re.fullmatch(r"\(a2, (d[0-7])\.l\)", op)
        if m:
            tgt = self._elem(st, size, m.group(1))
            if val.typ in ("!", "#") and not val.conv and "%" not in tgt.text:
                self.note_type(tgt, val.typ)
            emit(f"{tgt.text} = {val.text}")
            return
        m = re.fullmatch(r"\(a([1-6])\)\+?", op)
        if m and st.regs.get(f"a{m.group(1)}") is not None and \
                st.regs[f"a{m.group(1)}"].text.startswith("RT[$4b8"):
            self.chrbuf = val
            return
        if m:
            a = st.regs.get(f"a{m.group(1)}")
            if a is not None and a.typ in ("ptr", "addr") and re.match(r"^a_[0-9a-f]+\(", a.text):
                mm = re.match(r"^a_([0-9a-f]+)\((.*)\)$", a.text)
                typ = self.array_type(int(mm.group(1), 16), size) if mm else ""
                if mm and val.typ in ("!", "#") and not val.conv and self.array_size.get(int(mm.group(1), 16)) == 4:
                    self.evidence["a2" + mm.group(1)] = val.typ
                    typ = val.typ
                emit(f"a_{mm.group(1)}{typ}({mm.group(2)}) = {val.text}" if mm else f"{a.text} = {val.text}")
                return
            if a is not None and a.typ == "ptr" and re.match(r"^v_[0-9a-f]+", a.text):
                emit(f"{a.text} = {val.text}")
                return
            if a is not None and a.typ == "ptr":
                kw = {1: "POKE", 2: "POKEW", 4: "POKEL"}[size]
                emit(f"{kw} {a.text}, {val.text}")
                return
            dest = a.text if a is not None and a.typ == "addr" else f"POKE(a{m.group(1)})"
            emit(f"{dest} = {val.text}")
            return
        if re.fullmatch(r"\$[0-9a-f]+\(a7\)", op):
            return  # Argumentzähler für Bibliotheksaufrufe
        emit(f"' asm: write {op} = {val.text}")

    # ------------------------------------------------------------ Hauptschleife
    def run(self, start: int = 0, end: int | None = None) -> list[str]:
        out: list[str] = []
        st = State()
        indent = "  "

        def emit(s: str):
            out.append(indent + s)

        prev_movem_marker = []
        self._marker = prev_movem_marker
        skip_n = 0
        for a, h, t in self.lines:
            if a < start:
                continue
            if end is not None and a >= end:
                break
            if a in self.subs:
                out.append("")
                out.append(f"SUB_{a:05x}:")
                st.reset()
            elif a in self.gosubs:
                out.append(f"L_{a:05x}:   ' GOSUB-Ziel")
                st.reset()
            elif a in self.labels:
                out.append(f"L_{a:05x}:")
                st.reset()
            if a in self.skip:
                continue
            if skip_n:
                skip_n -= 1
                continue
            if a in self.macros:
                kind, n = self.macros[a]
                skip_n = n - 1
                x = st.regs.get("d0", V("d0?"))
                if kind == "fneg":
                    st.regs["d0"] = V(f"-{x.p(8)}", x.typ, 8)
                elif kind == "abs":
                    st.regs["d0"] = V(f"ABS({x.text})", x.typ)
                continue
            try:
                self.step(st, a, t, emit, prev_movem_marker)
            except Exception as ex:  # noqa: BLE001
                emit(f"' asm: {t}   (Fehler: {ex})")
                st.reset()
        return out

    # ------------------------------------------------------------ Befehle
    def step(self, st: State, a: int, t: str, emit, marker):
        mn, _, ops = t.partition(" ")
        ops = ops.split(";")[0].strip()
        comment = t.split(";", 1)[1].strip() if ";" in t else ""
        o = split_ops(ops)
        base, _, sz = mn.partition(".")
        size = SIZE.get(sz, 2)

        if re.match(r"move\.w\s+#\$a00[2468], \$[0-9a-f]+\(a2\)", t):
            return  # Felddeskriptor-Initialisierung, siehe Kopf der Ausgabe
        if comment.startswith("TEXT "):
            st.astack.append(V(comment[5:], "lit$"))
            return
        if base in ("movem",):
            if o[1] == "-(a7)":
                marker.append(len(st.astack))
            elif o[0] == "(a7)+":
                if marker:
                    del st.astack[marker.pop():]
            return
        if base in ("link", "unlk", "nop"):
            return
        if base == "moveq":
            st.regs[o[1]] = lit(_sext(_imm(o[0]), 1))
            return
        if base in ("move", "movea"):
            if o[1] in ("a7",) or o[0] == "a7" and o[1] == "a1":
                if o[0] == "a7":
                    st.regs["a1"] = V("@top", "stackref")
                return
            if o[0] == "a5" and o[1] == "-(a7)":
                # Referenz auf obersten String-Stack-Eintrag (byref-Argument)
                top = st.sstack[-1] if st.sstack else V("?")
                st.astack.append(V(top.text, "ref"))
                return
            if o[1] == "a5" or o[0] == "a5":
                return
            if o[1] in ("a4", "a6"):
                return
            v = self.read(st, o[0], size)
            if base == "movea" and v.typ not in ("addr", "stackref", "ref"):
                v = V(v.text, "ptr", v.prec)
            if o[0] in ("a1", "a2", "a3") and v.typ == "addr" and o[1].startswith("d"):
                v = V(f"VARPTR({v.text})", "&")
            self.write(st, o[1], v, size, emit)
            return
        if base == "lea" or base == "pea":
            src = o[0]
            m = re.fullmatch(r"(-?)\$([0-9a-f]+)\((a[0-6])\)", src)
            if m:
                off = int(m.group(2), 16) * (-1 if m.group(1) else 1)
                v = self.var(m.group(3), off, 2)
                name = re.sub(r"[%&!#$]$", "", v.text)
                val = V(name, "addr")
            elif re.fullmatch(r"\(a2, d[0-7]\.l\)", src):
                e = self._elem(st, 0, src[5:7])
                val = V(e.text, "addr")
            elif re.fullmatch(r"\(a[1-6]\)", src) and st.regs.get(src[1:3]) is not None:
                a_ = st.regs[src[1:3]]
                val = V(f"PEEKW({a_.text})" if a_.typ == "ptr" and a_.text.startswith("[a6") else a_.text, "addr")
            else:
                val = V(f"<{src}>", "addr")
            if base == "lea":
                st.regs[o[1]] = val
            else:
                st.astack.append(val)
            return
        if base in ("ext", "tst") and base == "ext":
            return
        if base == "tst":
            st.flags = ("tst", self.read(st, o[0], size))
            return
        if base in ("cmp", "cmpi", "cmpa"):
            st.flags = ("cmp", self.read(st, o[1], size), self.read(st, o[0], size))
            return
        if base in ("add", "addi", "addq", "sub", "subi", "subq", "adda", "suba"):
            if o[1] in ("a7", "a5"):
                n = _imm(o[0]) or 0
                if base.startswith("add") and o[1] == "a7":
                    for _ in range(n // 2):
                        pass  # Stackaufräumen: astack-Einträge entfernen
                    self._drop(st.astack, n)
                if base.startswith("add") and o[1] == "a5":
                    self._drop(st.sstack, n)
                return
            sym = "+" if base.startswith("add") else "-"
            x = self.read(st, o[1], size)
            y = self.read(st, o[0], size)
            res = V(f"{x.p(6)} {sym} {y.p(7)}", x.typ if x.typ != "?" else y.typ, 6)
            self.write(st, o[1], res, size, emit)
            st.flags = ("tst", res)
            return
        if base in ("muls", "mulu", "divs", "divu", "and", "andi", "or", "ori", "eor", "eori"):
            sym = {"muls": "*", "mulu": "*", "divs": "\\", "divu": "\\", "and": "AND",
                   "andi": "AND", "or": "OR", "ori": "OR", "eor": "XOR", "eori": "XOR"}[base]
            prec = 7 if sym in "*\\" else 4
            x = self.read(st, o[1], size)
            y = self.read(st, o[0], size)
            res = V(f"{x.p(prec)} {sym} {y.p(prec + 1)}", "%", prec)
            self.write(st, o[1], res, size, emit)
            return
        if base in ("neg", "not"):
            x = self.read(st, o[0], size)
            res = V(f"-{x.p(8)}" if base == "neg" else f"NOT {x.p(8)}", x.typ, 8)
            if base == "neg" and x.typ == "bool":
                res = x  # -1 = wahr in BASIC
            self.write(st, o[0], res, size, emit)
            return
        if base in ("asl", "lsl", "asr", "lsr"):
            if len(o) == 2:
                n = _imm(o[0])
                x = self.read(st, o[1], size)
                if n is not None:
                    f = 2 ** n
                    res = V(f"{x.p(7)} * {f}" if base[1:] == "sl" else f"{x.p(7)} \\ {f}", "%", 7)
                    self.write(st, o[1], res, size, emit)
                    return
        if base == "exg":
            x, y = st.regs.get(o[0]), st.regs.get(o[1])
            st.regs[o[0]], st.regs[o[1]] = y, x
            if st.regs[o[0]] is None:
                del st.regs[o[0]]
            if st.regs[o[1]] is None:
                del st.regs[o[1]]
            return
        if base == "swap":
            x = self.read(st, o[0], 4)
            st.regs[o[0]] = V(f"SWAP({x.text})", "?")
            return
        if base == "clr":
            if o[0] in ("(a1)+", "-(a5)", "-(a7)"):
                if o[0] == "-(a5)":
                    st.sstack.append(lit(0))
                return
            self.write(st, o[0], lit(0), size, emit)
            return
        if base.startswith("s") and len(base) in (2, 3) and base[1:] in COND:
            st.regs[o[0]] = self._cond(st, base[1:])
            return
        if base.startswith("b") and base[1:] in COND and base != "bsr":
            cond = self._cond(st, base[1:])
            emit(f"IF {cond.text} THEN GOTO L_{int(o[0][1:], 16):05x}")
            st.reset()
            return
        if base == "bra":
            emit(f"GOTO L_{int(o[0][1:], 16):05x}")
            st.reset()
            return
        if base == "bsr":
            emit(f"GOSUB L_{int(o[0][1:], 16):05x}")
            st.reset()
            return
        if base == "rts":
            emit("RETURN")
            st.reset()
            return
        if base == "dbra":
            return  # Compiler-Hilfsschleife (z. B. RT[$90..] löschen)
        if base == "jsr":
            mc = re.search(r"CALL \$([0-9a-f]+)", comment)
            if mc:
                args = st.astack[marker[-1]:] if marker else list(st.astack)
                shown = [x.text for x in args if x.typ != "addr" or True]
                emit(f"CALL SUB_{int(mc.group(1), 16):05x}({', '.join(shown)})")
                st.regs.pop("d0", None)
                return
            mr = re.search(r"\(#(\d+)\)", comment)
            if mr:
                self.runtime(st, int(mr.group(1)), emit)
                return
        emit(f"' asm: {t}")

    def _elem(self, st: State, size: int, reg: str = "d4") -> V:
        e = st.regs.get(reg)
        if e is None:
            return V("elem?", "?")
        m = re.match(r"a_([0-9a-f]+)\((.*)\)$", e.text)
        if not m:
            return e
        typ = self.array_type(int(m.group(1), 16), size)
        return V(f"a_{m.group(1)}{typ}({m.group(2)})", typ)

    def array_type(self, off: int, size: int = 0) -> str:
        n = self.array_size.get(off)
        if n == 2:
            return "%"
        if n == 6:
            return "$"
        if n == 8:
            return "#"
        h = self.hints.get(f"a2{off:x}")
        if h:
            return h
        if n == 4:
            return "&"
        return {1: "%", 2: "%", 4: "&"}.get(size, "")

    def _args(self, st: State) -> list:
        lo = self._marker[-1] if self._marker else 0
        return [x for x in st.astack[lo:] if x.typ != "lit$"]

    def _drop(self, stack: list, nbytes: int):
        # grobe Näherung: Worte und Langworte zählen als je ein Eintrag
        k = 0
        while nbytes > 0 and stack:
            v = stack.pop()
            nbytes -= 6 if v.typ in ("lit$",) else (4 if v.typ in ("addr", "ref", "&", "!") else 2)
            k += 1

    def _cond(self, st: State, cc: str) -> V:
        f = st.flags
        if f is None:
            return V(f"flags_{cc}?", "bool")
        if f[0] == "cmp":
            a, b = f[1], f[2]
            op = {"eq": "=", "ne": "<>", "lt": "<", "le": "<=", "gt": ">", "ge": ">=",
                  "mi": "<", "pl": ">=", "cs": "<", "cc": ">=", "hi": ">", "ls": "<="}.get(cc, cc)
            return V(f"{a.p(5)} {op} {b.p(5)}", "bool", 5)
        if f[0] == "strcmp":
            op = {"eq": "=", "ne": "<>", "lt": "<", "le": "<=", "gt": ">", "ge": ">="}.get(cc, cc)
            return V(f"{f[1].p(5)} {op} {f[2].p(5)}", "bool", 5)
        x = f[1]
        if x.typ == "bool":
            return x if cc in ("ne", "mi") else V(f"NOT {x.p(8)}", "bool", 8)
        op = {"eq": "=", "ne": "<>", "lt": "<", "le": "<=", "gt": ">", "ge": ">=",
              "mi": "<", "pl": ">="}.get(cc, cc)
        return V(f"{x.p(5)} {op} 0", "bool", 5)

    # ------------------------------------------------------------ Laufzeit
    def runtime(self, st: State, idx: int, emit):
        r = st.regs
        d0 = lambda: r.get("d0", V("d0?"))  # noqa: E731
        d1 = lambda: r.get("d1", V("d1?"))  # noqa: E731
        name = rt_name(idx)

        def sng(op):
            x, y = d0(), d1()
            if not x.conv:
                self.note_type(x, "!")
            if not y.conv:
                self.note_type(y, "!")
            prec = 6 if op in "+-" else 7
            r["d0"] = V(f"{x.p(prec)} {op} {y.p(prec + 1)}", "!", prec)

        def dbl(op):
            x, y = d0(), r.get("d2", V("d2?"))
            prec = 6 if op in "+-" else 7
            r["d0"] = V(f"{x.p(prec)} {op} {y.p(prec + 1)}", "#", prec)

        if idx in (20, 21, 22, 23):
            sng({20: "+", 21: "-", 22: "*", 23: "/"}[idx]); return
        if idx in (24, 25, 26, 27):
            dbl({24: "+", 25: "-", 26: "*", 27: "/"}[idx]); return
        if idx == 18:
            r["d0"] = V(f"{d0().p(7)} * {d1().p(8)}", "&", 7); return
        if idx == 19:
            r["d0"] = V(f"{d0().p(7)} \\ {d1().p(8)}", "&", 7); return
        if idx in (33, 34, 37):
            r["d0"] = V(d0().text, "!" if idx == 33 else "#", d0().prec, conv=True); return
        if idx in (35, 36):
            r["d0"] = V(f"CINT({d0().text})", "%"); return
        if idx == 38:
            r["d0"] = V(d0().text, "!", d0().prec); return
        if idx in (40, 41):
            r["d0"] = V(f"{d0().p(8)} ^ {d1().p(9)}", "!", 8); return
        if idx in (66, 67):
            r["d0"] = V(f"INT({d0().text})", "!" if idx == 66 else "#"); return
        if idx in (46, 50):
            r["d0"] = V(f"FIX({d0().text})" if idx == 46 else f"CINT({d0().text})", "%"); return
        if idx == 117:
            r["d0"] = V(f"RND({d0().text})" if d0().text != "1" else "RND", "#"); return
        if idx == 5:
            a1 = r.get("a1")
            if a1 is not None and a1.typ == "stackref":
                # Konstante: Länge oben, Textadresse darunter
                lit_ = next((x for x in reversed(st.astack) if x.typ in ("lit$", "addr")), None)
                if lit_ is not None and lit_.typ == "addr" and lit_.text.startswith("RT[$4b8"):
                    cb = getattr(self, "chrbuf", None)
                    st.sstack.append(V(f"CHR$({cb.text if cb else '?'})", "$"))
                else:
                    st.sstack.append(V(f'"{lit_.text[1:-1] if lit_ and lit_.typ == "lit$" else "?"}"', "$"))
            elif a1 is not None:
                t_ = a1.text if "$" in a1.text else re.sub(r"^([av]_[0-9a-f]+)", r"\1$", a1.text)
                st.sstack.append(V(t_, "$"))
                self.note_type(a1, "$")
            else:
                st.sstack.append(V("str?", "$"))
            return
        if idx == 6:
            v = st.sstack.pop() if st.sstack else V("str?")
            a1 = r.get("a1", V("a1?"))
            self.note_type(a1, "$")
            dest = a1.text if "$" in a1.text else re.sub(r"^([av]_[0-9a-f]+)", r"\1$", a1.text)
            emit(f"{dest} = {v.text}")
            return
        if idx == 91:
            b = st.sstack.pop() if st.sstack else V("?")
            a_ = st.sstack.pop() if st.sstack else V("?")
            st.sstack.append(V(f"{a_.p(6)} + {b.p(7)}", "$", 6)); return
        if idx == 90:
            b = st.sstack.pop() if st.sstack else V("?")
            a_ = st.sstack.pop() if st.sstack else V("?")
            st.flags = ("strcmp", a_, b); return
        if idx in (92, 93):
            s = st.sstack.pop() if st.sstack else V("?")
            st.sstack.append(V(f"{'LEFT$' if idx == 92 else 'RIGHT$'}({s.text}, {d0().text})", "$")); return
        if idx == 94:
            s = st.sstack.pop() if st.sstack else V("?")
            st.sstack.append(V(f"MID$({s.text}, {d0().text}, {d1().text})", "$")); return
        if idx == 96:
            st.sstack.append(V(f"STR$({d0().text})", "$")); return
        if idx == 99:
            s = st.sstack.pop() if st.sstack else V("?")
            st.sstack.append(V(f"UCASE$({s.text})", "$")); return
        if idx == 100:
            st.sstack.append(V(f"SPACE$({d0().text})", "$")); return
        if idx == 101:
            st.sstack.append(V(f"STRING$({d0().text}, {d1().text})", "$")); return
        if idx == 104:
            s = st.sstack.pop() if st.sstack else V("?")
            r["d0"] = V(f"VAL({s.text})", "!"); return
        if idx == 9:
            st.sstack.append(V("INKEY$", "$")); return
        if idx == 8:
            st.sstack.append(V(f"INPUT$({d0().text}, #{d1().text})", "$")); return
        if idx == 89:
            return  # Freigabe eines temporären Strings – unsichtbar
        if idx == 106:
            n = 1
            m = r.get("d5")
            if m is not None and m.text.isdigit():
                n = int(m.text)
            idxs = st.astack[-n:] if len(st.astack) >= n else []
            arr = r.get("a1", V("arr?"))
            name_ = arr.text.replace("v_", "a_")
            r["d4"] = V(f"{name_}({', '.join(x.text for x in idxs)})", "elem")
            return
        if idx == 107:
            n = 1
            arr = r.get("a1", V("arr?"))
            dims = [x.text for x in st.astack[-1:]]
            d5 = r.get("d5")
            if d5 is not None and d5.text.lstrip("-").isdigit():
                n = int(d5.text) & 0xFF or 1
                dims = [x.text for x in st.astack[-n:]]
            mm = re.match(r"v_([0-9a-f]+)", arr.text)
            typ = self.array_type(int(mm.group(1), 16)) if mm else ""
            emit(f"DIM {arr.text.replace('v_', 'a_')}{typ}({', '.join(dims)})")
            return
        if idx == 134:
            emit(f"LOCATE {d1().text}, {d0().text}"); return
        if idx == 13:
            ch = st.sstack[-1].text if st.sstack else "?"
            emit(f"CLOSE #{ch}"); return
        if idx == 12:
            fn = st.sstack.pop() if st.sstack else V("?")
            emit(f"OPEN RT[$90], #RT[$aa], {fn.text}"); return
        if idx in (7, 16):
            n = r.get("d5")
            k = int(n.text) if n is not None and n.text.isdigit() else 1
            items = [x for x in st.astack if x.typ in ("addr", "ref")][-k:]
            kw = "PRINT #" if idx == 7 else "INPUT #"
            emit(f"{kw}RT[$aa], {', '.join(x.text for x in items)}"); return
        if idx == 72:
            emit(f"LINE INPUT #RT[$aa], {r.get('a1', V('?')).text}$"); return
        if idx == 130:
            lib = st.sstack.pop().text.strip('"') if st.sstack else "?"
            args = [x.text for x in self._args(st) if x.typ == "ref"]
            call = f"{lib}({', '.join(args)})"
            emit(f"CALL {call}")
            r["d0"] = V(call, "&")
            return
        if idx == 132:
            emit("CLS"); return
        if idx == 1:
            n = r.get("d2")
            emit(f"' SUB-Rahmen {n.text if n is not None else '?'}"); return
        if idx == 3:
            emit(f"ERROR {r.get('d1', V('?')).text}"); return
        # allgemeiner Fall
        words = [x.text for x in self._args(st)]
        regs = " ".join(f"{k}={r[k].text}" for k in ("d0", "d1", "d5") if k in r)
        emit(f"{name} {', '.join(words)}   ' {regs}")
        if idx in (140, 149, 161, 162):
            r["d0"] = V(f"{name[3:]}({d0().text})", "%")


_FOR_CHECK1 = re.compile(r"^\s*IF d1\? >= 0 THEN GOTO (L_\w+)$")
_FOR_CHECK2 = re.compile(r"^\s*IF d0\? <= d2\? THEN GOTO (L_\w+)$")
_ASSIGN = re.compile(r"^(\s*)(\S+) = (.+)$")


_MOD = re.compile(r"(?P<x>[\w!%&#$]+(?:\([^()]*\))?) - (?P=x) \\ (?P<n>[\w!%&#$.]+(?:\([^()]*\))?) \* (?P=n)")


def tidy(lines: list[str]) -> list[str]:
    """Kleine Aufräumarbeiten am fertigen Text."""
    lines = [_MOD.sub(lambda m: f"{m.group('x')} MOD {m.group('n')}", l) for l in lines]
    out: list[str] = []
    for i, l in enumerate(lines):
        st = l.strip()
        # "CALL f(x)" direkt gefolgt von "v = f(x)": nur die Zuweisung behalten
        if st.startswith("CALL ") and i + 1 < len(lines) and \
                lines[i + 1].strip().endswith(" = " + st[5:]):
            continue
        # Kanalnummer einsetzen
        m = re.match(r"^\s*RT\[\$aa\] = (\S+)$", l)
        if m and i + 1 < len(lines) and "#RT[$aa]" in lines[i + 1]:
            lines[i + 1] = lines[i + 1].replace("#RT[$aa]", "#" + m.group(1))
            continue
        out.append(l)
    return out


def structure_subs(lines: list[str]) -> list[str]:
    """Fasst den Compiler-Rahmen eines SUB zusammen und benennt Parameter.

    Muster: SUB_x: / [a6+$-4] = -1 / GOSUB L1 / L1: / ' SUB-Rahmen n /
    bset … / IF flags_eq? … / ERROR 36 / L2: / GOSUB L3 / ERROR 3 / L3:
    """
    out: list[str] = []
    i = 0
    while i < len(lines):
        l = lines[i]
        m = re.match(r"^(SUB_[0-9a-f]+):$", l)
        if m:
            j = i + 1
            n = None
            while j < len(lines) and j < i + 14:
                if re.match(r"^\s*' SUB-Rahmen", lines[j]):
                    n = 0
                if re.match(r"^\s*ERROR 3$", lines[j]) and j + 1 < len(lines) and lines[j + 1].startswith("L_"):
                    break
                j += 1
            if n is not None and j < i + 14:
                # Parameterzahl aus den benutzten Offsets [a6+$8], [a6+$c] …
                k = j + 2
                offs = set()
                while k < len(lines) and not re.match(r"^SUB_[0-9a-f]+:$", lines[k]) and lines[k] != "":
                    offs.update(int(x, 16) for x in re.findall(r"\[a6\+\$([0-9a-f]+)\]", lines[k]))
                    k += 1
                offs = [o for o in offs if o >= 8 and o % 4 == 0]
                n = (max(offs) - 8) // 4 + 1 if offs else 0
                params = ", ".join(f"p{k}" for k in range(1, n + 1))
                out.append(f"SUB {m.group(1)}({params}) STATIC")
                # Rumpf bis zum nächsten SUB/Programmende; Parameter einsetzen
                k = j + 2
                while k < len(lines) and not re.match(r"^SUB_[0-9a-f]+:$", lines[k]) and lines[k] != "":
                    body = lines[k]

                    def par(mm, n=n):
                        off = int(mm.group(2), 16)
                        idx = n - (off - 8) // 4
                        return f"p{idx}" if 1 <= idx <= n else mm.group(0)
                    body = re.sub(r"PEEK[WL]?\(\[a6\+\$([-]?)([0-9a-f]+)\]\)", par, body)
                    body = re.sub(r"\[a6\+\$-4\] = .*$", "", body)
                    body = body.replace("' asm: bclr.b   #$7, -$8(a3)", "").rstrip()
                    if body.strip():
                        out.append(body)
                    k += 1
                out.append("END SUB")
                i = k
                continue
        out.append(l)
        i += 1
    return out


def structure_for(lines: list[str]) -> list[str]:
    """Erkennt das FOR/NEXT-Muster des Compilers.

    Init:   var = start / lim = ende / step = schritt / GOTO L_check
    Rumpf:  L_body: … / var = var + step
    Prüfung: L_check: IF d1? >= 0 … / L_x: / IF d0? <= d2? THEN GOTO L_body
    """
    out = list(lines)
    changed = True
    while changed:
        changed = False
        for i in range(len(out) - 4):
            m_goto = re.match(r"^\s*GOTO (L_\w+)$", out[i])
            if not m_goto or i < 3:
                continue
            chk = m_goto.group(1)
            a1, a2, a3 = (_ASSIGN.match(out[i - k]) for k in (3, 2, 1))
            if not (a1 and a2 and a3):
                continue
            var, start, lim, step = a1.group(2), a1.group(3), a2.group(3), a3.group(3)
            lim_v, step_v = a2.group(2), a3.group(2)
            if i + 1 >= len(out) or not out[i + 1].startswith("L_"):
                continue
            body = out[i + 1].split(":")[0]
            # Prüfblock suchen
            try:
                j = next(k for k in range(i + 2, len(out)) if out[k].startswith(chk + ":"))
            except StopIteration:
                continue
            if j + 3 >= len(out) or not _FOR_CHECK1.match(out[j + 1]) or \
                    not out[j + 2].startswith("L_") or not _FOR_CHECK2.match(out[j + 3]):
                continue
            if _FOR_CHECK2.match(out[j + 3]).group(1) != body:
                continue
            inc = out[j - 1].strip()
            if inc != f"{var} = {var} + {step_v}":
                continue
            ind = a1.group(1)
            step_txt = "" if step == "1" else f" STEP {step}"
            body_lines = ["  " + l if not l.startswith("L_") else l for l in out[i + 2:j - 1]]
            new = out[:i - 3] + [f"{ind}FOR {var} = {start} TO {lim}{step_txt}   ' {lim_v}, {step_v}"]
            new += body_lines + [f"{ind}NEXT {var}"] + out[j + 4:]
            out = new
            changed = True
            break
    return out


COND = {"eq", "ne", "lt", "le", "gt", "ge", "mi", "pl", "cs", "cc", "hi", "ls", "vs", "vc", "t", "f"}


MAIN_START = 0x23C  # davor: Lader und DATA-Zeile

_NAME_RE = re.compile(r"\b((?:v|a)_[0-9a-f]+|SUB_[0-9a-f]{5})\b")


def apply_names(lines: list[str]) -> list[str]:
    from .names import NAMES, SUBS

    def rep(m):
        k = m.group(1)
        if k in NAMES:
            return NAMES[k][0]
        if k in SUBS:
            return SUBS[k][0]
        return k
    return [_NAME_RE.sub(rep, l) for l in lines]


def decompile(code: bytes, start=MAIN_START, end=None, passes=2, names=True) -> str:
    hints: dict = {}
    d = None
    for _ in range(passes):
        d = Decompiler(code, hints)
        lines = d.run(start, end)
        hints = dict(d.evidence)
    names = {2: "Ganzzahl %", 4: "Langwort/einfach", 6: "String $", 8: "doppelt #"}
    head = ["' Vermeer – decompiliert mit tools/vermeer/decompile.py",
            "' Automatisch erzeugt. Namen: v_XXX = Variable bei $XXX(a2), a_XXX = Feld,",
            "' SUB_XXXXX / L_XXXXX = Adresse im Spielcode (siehe program.lst).",
            "'", "' Felder und Elementtypen:"]
    for off, n in sorted(d.array_size.items()):
        head.append(f"'   a_{off:x}{d.array_type(off)}  ({names[n]})")
    head.append("")
    body = structure_subs(structure_for(tidy(lines)))
    if names:
        from .names import NAMES, SUBS
        head.append("' Benannte Variablen (Name ← Adressname: Bedeutung):")
        for k, (n, desc) in NAMES.items():
            head.append(f"'   {n:<16} ← {k:<7} {desc}")
        for k, (n, desc) in SUBS.items():
            head.append(f"'   {n:<16} ← {k} {desc}")
        head.append("")
        head = apply_names(head[:5]) + head[5:]
        body = apply_names(body)
    return "\n".join(head + body)
