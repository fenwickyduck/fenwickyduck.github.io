#!/usr/bin/env python3
"""Compile content/**/*.typ into Hugo HTML pages in .build/content/.

Each page is compiled with Typst's HTML export; the metadata set by
typst/post.typ becomes JSON front matter. Typst's MathML stylesheet is saved
as .build/assets/mathml.css for head.html.

    python3 scripts/typst.py          # compile once
    python3 scripts/typst.py --watch  # recompile on change
"""

import json
import os
import re
import subprocess
import sys
import time
import xml.etree.ElementTree as ET
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CONTENT = ROOT / "content"
BUILD = ROOT / ".build"
PAGES = BUILD / "content"
MATHML_CSS = BUILD / "assets" / "mathml.css"
TOC_DEPTH = 3

MATH = re.compile(r"<math[\s>].*?</math>", re.S)

# Brackets only stretch around content this tall, as in Typst.
TALL = {"mtable", "mfrac", "msqrt", "mroot", "munder", "munderover"}

# Combining accents → spacing forms, which browsers don't stretch.
ACCENTS = {
    "̂": "ˆ", "̃": "˜", "̇": "˙", "̈": "¨", "́": "´",
    "̀": "`", "̆": "˘", "̌": "ˇ", "⃗": "→",
}


def is_tall(el: ET.Element) -> bool:
    return any(e.tag in TALL or (e.tag == "mover" and e.get("accent") != "true") for e in el.iter())


def tidy_mathml(math: str) -> str:
    """Stop browsers stretching brackets around flat content and accents across their base."""
    try:
        root = ET.fromstring(math)
    except ET.ParseError:
        return math
    for row in root.iter("mrow"):
        kids = list(row)
        if len(kids) >= 2 and kids[0].tag == "mo" and kids[-1].tag == "mo" and not any(is_tall(k) for k in kids[1:-1]):
            for mo in (kids[0], kids[-1]):
                mo.set("stretchy", "false")
    for over in root.iter("mover"):
        kids = list(over)
        if (over.get("accent") == "true" and len(kids) == 2 and kids[0].tag in ("mi", "mn")
                and len(kids[0].text or "") == 1 and kids[1].tag == "mo" and kids[1].text in ACCENTS):
            kids[1].text = ACCENTS[kids[1].text]
            kids[1].set("stretchy", "false")
    return ET.tostring(root, encoding="unicode", short_empty_elements=True)


def recolour(svg: str, prefix: str) -> str:
    """Make ids unique on the page, and let black follow the text colour."""
    svg = re.sub(r'\bid="([^"]+)"', rf'id="{prefix}-\1"', svg)
    svg = re.sub(r'href="#([^"]+)"', rf'href="#{prefix}-\1"', svg)
    svg = re.sub(r"url\(#([^)]+)\)", rf"url(#{prefix}-\1)", svg)
    return re.sub(r'(fill|stroke)="#000000"', r'\1="currentColor"', svg)


def slugify(html: str) -> str:
    text = re.sub(r"<[^>]+>|&[a-z]+;|&#\d+;", "", html)
    return re.sub(r"[^\w]+", "-", text.lower()).strip("-") or "section"


def toc_html(headings: list[tuple[int, str, str]]) -> str:
    out, stack = [], []
    for level, hid, title in headings:
        while stack and stack[-1] > level:
            out.append("</li></ul>")
            stack.pop()
        if stack and stack[-1] == level:
            out.append("</li>")
        else:
            out.append("<ul>")
            stack.append(level)
        out.append(f'<li><a href="#{hid}">{title}</a>')
    out.append("</li></ul>" * len(stack))
    return '<nav aria-label="Table of contents"><p><b>Contents</b></p>' + "".join(out) + "</nav>"


def compile_page(src: Path) -> tuple[str, str]:
    """Return (Hugo content file, Typst's MathML CSS)."""
    proc = subprocess.run(
        ["typst", "compile", "--features", "html", "--root", str(ROOT), "--format", "html", str(src), "-"],
        capture_output=True,
    )
    if proc.returncode != 0:
        raise RuntimeError(proc.stderr.decode(errors="replace"))
    warnings = [w for w in proc.stderr.decode(errors="replace").strip().split("\n\n")
                if w.strip() and "html export is under active development" not in w]
    if warnings:
        print(f"typst: warnings in {src.relative_to(ROOT)}:\n" + "\n\n".join(warnings), file=sys.stderr)
    html = proc.stdout.decode()
    style = re.search(r"<style>(.*?)</style>", html, re.S)
    body = re.search(r"<body>(.*)</body>", html, re.S).group(1)

    m = re.search(r'<script type="application/json" id="typst-meta">(.*?)</script>', body, re.S)
    if not m:
        raise RuntimeError('no metadata: start the file with #show: post.with(...) or index.with(...) from "/typst/post.typ"')
    meta = json.loads(m.group(1))
    body = body.replace(m.group(0), "", 1)
    toc = meta.pop("toc", False)

    if m := re.search(r'<p id="typst-subtitle">(.*?)</p>', body, re.S):
        meta["subtitle"] = MATH.sub(lambda m: tidy_mathml(m.group(0)), m.group(1))
        body = body.replace(m.group(0), "", 1)

    body = MATH.sub(lambda m: tidy_mathml(m.group(0)), body)
    n = iter(range(1, 10**6))
    body = re.sub(r"<svg[\s>].*?</svg>", lambda m: recolour(m.group(0), f"s{next(n)}"), body, flags=re.S)

    # Readable heading ids in place of Typst's loc-N (or none).
    ids, seen, headings = {}, set(), []

    def heading(m):
        tag, old, inner = m.group(1), m.group(2) or "", m.group(3)
        new = old
        if not old or re.fullmatch(r"loc-\d+", old):
            base = new = slugify(inner)
            k = 1
            while new in seen:
                k += 1
                new = f"{base}-{k}"
            if old:
                ids[old] = new
        seen.add(new)
        headings.append((int(tag[1]), new, inner))
        return f'<{tag} id="{new}">{inner}</{tag}>'

    body = re.sub(r'<(h[2-6])(?: id="([^"]+)")?>(.*?)</\1>', heading, body, flags=re.S)
    body = re.sub(r'href="#(loc-\d+)"', lambda m: f'href="#{ids.get(m.group(1), m.group(1))}"', body)
    shown = [h for h in headings if h[0] <= TOC_DEPTH]
    if toc and len(shown) >= 3:
        body = toc_html(shown) + body

    page = json.dumps(meta, indent=2, ensure_ascii=False) + "\n" + body + "\n"
    return page, style.group(1).strip() if style else ""


def write(path: Path, text: str):
    if not path.exists() or path.read_text() != text:
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text)


def build() -> bool:
    sources = sorted(CONTENT.rglob("*.typ"))
    wanted = {PAGES / s.relative_to(CONTENT).with_suffix(".html"): s for s in sources}
    styles: list[str] = []

    def run(item):
        dest, src = item
        try:
            page, style = compile_page(src)
        except RuntimeError as e:
            return f"typst: error in {src.relative_to(ROOT)}:\n{e}"
        write(dest, page)
        if style:
            styles.append(style)
        return None

    with ThreadPoolExecutor(os.cpu_count() or 4) as pool:
        errors = [e for e in pool.map(run, wanted.items()) if e]
    for e in errors:
        print(e, file=sys.stderr)

    if styles or not MATHML_CSS.exists():
        write(MATHML_CSS, styles[0] + "\n" if styles else "")
    for f in PAGES.rglob("*.html"):
        if f not in wanted:
            f.unlink()
    print(f"typst: compiled {len(sources) - len(errors)} of {len(sources)} pages")
    return not errors


def snapshot():
    files = [*CONTENT.rglob("*"), *(ROOT / "typst").rglob("*")]
    return {f: f.stat().st_mtime for f in files if f.is_file()}


def main():
    try:
        subprocess.run(["typst", "--version"], capture_output=True, check=True)
    except FileNotFoundError:
        sys.exit("typst not found on PATH: install it from https://github.com/typst/typst/releases")
    ok = build()
    if "--watch" not in sys.argv:
        sys.exit(0 if ok else 1)
    print("typst: watching for changes (Ctrl-C to stop)")
    seen = snapshot()
    try:
        while True:
            time.sleep(0.5)
            if (now := snapshot()) != seen:
                seen = now
                build()
    except KeyboardInterrupt:
        pass


if __name__ == "__main__":
    main()
