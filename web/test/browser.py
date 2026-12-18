"""Klicktest im echten Browser (Chromium, headless).
python3 test/browser.py "wait:3;click:320,190;wait:2;shot:a" """
import sys, time
from playwright.sync_api import sync_playwright
steps = sys.argv[1] if len(sys.argv) > 1 else "wait:3;shot:start"
import os
url = "file:///home/claude/vermeer/web/dist/" + os.environ.get("PAGE", "vermeer/index.html")
SW, SH = map(float, os.environ.get("NATIVE", "640,204").split(","))
with sync_playwright() as p:
    b = p.chromium.launch()
    pg = b.new_page(viewport={"width": 1100, "height": 900})
    errs = []
    pg.on("console", lambda m: errs.append(m.text) if m.type in ("error", "warning") else None)
    pg.on("pageerror", lambda e: errs.append(str(e)))
    pg.goto(url)
    box = pg.locator("#screen").bounding_box()
    def at(x, y):
        return box["x"] + x / SW * box["width"], box["y"] + y / SH * box["height"]
    for st in steps.split(";"):
        if not st: continue
        kind, _, arg = st.partition(":")
        if kind == "wait": time.sleep(float(arg))
        elif kind == "click":
            x, y = map(float, arg.split(","))
            pg.mouse.move(*at(x, y)); time.sleep(0.15); pg.mouse.down(); time.sleep(0.15); pg.mouse.up(); time.sleep(0.2)
        elif kind == "type":
            pg.keyboard.type(arg, delay=120)
        elif kind == "key":
            pg.keyboard.press(arg); time.sleep(0.2)
        elif kind == "shot":
            pg.locator("#screen").screenshot(path=f"/home/claude/vermeer/web/build/shots/b_{arg}.png")
        elif kind == "page":
            pg.screenshot(path=f"/home/claude/vermeer/web/build/shots/page_{arg}.png", full_page=True)
    print("Status:", pg.locator("#status").inner_text())
    print("Konsole:", errs[:10])
    b.close()
