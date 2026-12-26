#!/usr/bin/env python3
"""Build the GitHub Pages site and the list of published diagram URLs.

Reads *.drawio sources and the rendered files in dist/ (from render_drawio.sh),
then writes:
  site/            -> static gallery deployed to GitHub Pages
  dist/urls.json   -> machine-readable published URLs
  dist/urls.md     -> human-readable published URLs (also attached to releases)
"""

from __future__ import annotations

import html
import json
import os
import shutil
import subprocess
from pathlib import Path
from urllib.parse import quote

ROOT = Path(__file__).resolve().parent.parent
DIST = ROOT / "dist"
SITE = ROOT / "site"

GOOGLE_DOC_URL = (
    "https://docs.google.com/document/d/"
    "1LDUe_ncnxcZkQGERO5jH1Na-3qLiQbGUKqeaiOKMdJk/edit?usp=sharing"
)


def repo_slug() -> str:
    slug = os.environ.get("GITHUB_REPOSITORY", "").strip()
    if slug:
        return slug
    remote = subprocess.run(
        ["git", "remote", "get-url", "origin"],
        cwd=ROOT,
        capture_output=True,
        text=True,
        check=False,
    ).stdout.strip()
    # git@github.com:Owner/Repo.git or https://github.com/Owner/Repo.git
    slug = remote.split(":", 1)[-1] if remote.startswith("git@") else remote.replace("https://", "").replace("http://", "")
    slug = slug.removesuffix(".git").strip("/")
    return slug or "Godogaga/SRS"


def encoded_path(rel: Path) -> str:
    return "/".join(quote(part) for part in rel.parts)


def drawio_viewer_url(raw_url: str, title: str) -> str:
    """draw.io chromeless viewer loading the .drawio file from a public URL."""
    return (
        "https://app.diagrams.net/?chrome=0&lightbox=1&nav=1&edit=_blank"
        f"&title={quote(title)}#U{quote(raw_url, safe='')}"
    )


def main() -> None:
    owner, _, repo = repo_slug().partition("/")
    ref = os.environ.get("GITHUB_REF_NAME", "").strip() or "main"
    raw_base = f"https://raw.githubusercontent.com/{owner}/{repo}/{ref}"
    pages_base = os.environ.get(
        "PAGES_BASE_URL", f"https://{owner.lower()}.github.io/{repo}"
    ).rstrip("/")

    sources = sorted(ROOT.rglob("*.drawio"))
    sources = [
        p for p in sources
        if not any(part in {".git", "dist", "site", "release", "node_modules"} for part in p.parts)
    ]
    if not sources:
        raise SystemExit("No .drawio files found")

    if SITE.exists():
        shutil.rmtree(SITE)
    (SITE / "assets").mkdir(parents=True)
    (SITE / "diagrams").mkdir(parents=True)
    DIST.mkdir(parents=True, exist_ok=True)

    diagrams = []
    for src in sources:
        rel = src.relative_to(ROOT)
        base = rel.with_suffix("")
        name = src.stem
        raw_url = f"{raw_base}/{rel.as_posix()}"
        viewer_url = drawio_viewer_url(raw_url, src.name)

        # Copy source + rendered preview into the Pages site.
        site_source = SITE / "diagrams" / rel
        site_source.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(src, site_source)

        assets = {}
        for ext in ("png", "svg", "pdf"):
            rendered = DIST / base.with_suffix(f".{ext}")
            if rendered.is_file():
                dest = SITE / "assets" / base.with_suffix(f".{ext}")
                dest.parent.mkdir(parents=True, exist_ok=True)
                shutil.copy2(rendered, dest)
                assets[ext] = f"{pages_base}/assets/{encoded_path(base.with_suffix('.' + ext))}"

        diagrams.append({
            "name": name,
            "file": src.name,
            "rel": rel.as_posix(),
            "raw_url": f"{raw_base}/{encoded_path(rel)}",
            "view_url": viewer_url,
            "pages_source_url": f"{pages_base}/diagrams/{encoded_path(rel)}",
            "assets": assets,
            "preview": assets.get("png", ""),
        })

    # Include the existing static use-case image in the site gallery.
    usecase = ROOT / "UseCaseDiagram.jpg"
    if usecase.is_file():
        shutil.copy2(usecase, SITE / "assets" / usecase.name)

    manifest = {
        "repository": f"{owner}/{repo}",
        "ref": ref,
        "pages_url": pages_base + "/",
        "google_doc_url": GOOGLE_DOC_URL,
        "diagrams": diagrams,
    }
    (DIST / "urls.json").write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

    lines = [
        "# منشورات مخططات SRS / Published SRS Diagrams",
        "",
        f"- SRS (Google Docs): {GOOGLE_DOC_URL}",
        f"- Gallery (GitHub Pages): {pages_base}/",
        "",
    ]
    for d in diagrams:
        lines.extend([
            f"## {d['file']}",
            f"- View in draw.io: {d['view_url']}",
            f"- Source (.drawio): {d['raw_url']}",
        ])
        for ext, url in d["assets"].items():
            lines.append(f"- {ext.upper()}: {url}")
        lines.append("")
    (DIST / "urls.md").write_text("\n".join(lines), encoding="utf-8")
    shutil.copy2(DIST / "urls.md", SITE / "urls.txt")

    cards = []
    for d in diagrams:
        rel = Path(d["rel"])
        preview = (
            f'<a href="{html.escape(d["view_url"], quote=True)}">'
            f'<img src="assets/{encoded_path(rel.with_suffix(".png"))}" alt="{html.escape(d["name"])}">'
            '</a>'
            if "png" in d["assets"] else ""
        )
        links = [
            f'<a class="primary" href="{html.escape(d["view_url"], quote=True)}">عرض في draw.io</a>',
            f'<a href="diagrams/{encoded_path(rel)}">ملف .drawio</a>',
        ]
        for ext in ("png", "svg", "pdf"):
            if ext in d["assets"]:
                href = f"assets/{encoded_path(rel.with_suffix('.' + ext))}"
                links.append(f'<a href="{html.escape(href, quote=True)}">{ext.upper()}</a>')
        cards.append(
            '<article class="card">'
            f'<h2>{html.escape(d["name"])}</h2>'
            f'<div class="preview">{preview}</div>'
            f'<div class="links">{"".join(links)}</div>'
            '</article>'
        )

    usecase_card = ""
    if usecase.is_file():
        usecase_card = (
            '<article class="card">'
            '<h2>UseCaseDiagram.jpg</h2>'
            '<div class="preview"><img src="assets/UseCaseDiagram.jpg" alt="UseCaseDiagram"></div>'
            '<div class="links"><a href="assets/UseCaseDiagram.jpg">JPG</a></div>'
            '</article>'
        )

    site_html = f"""<!doctype html>
<html lang="ar" dir="rtl">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>SRS — نظام إدارة محل قطع الغيار</title>
  <style>
    body {{ font-family: system-ui, "Segoe UI", Tahoma, sans-serif; margin: 0; padding: 2rem; background: #f6f7f9; color: #1f2937; }}
    main {{ max-width: 1100px; margin: 0 auto; }}
    h1 {{ margin-bottom: .25rem; }}
    .sub {{ color: #6b7280; margin-top: 0; }}
    .doc {{ display: inline-block; margin: .5rem 0 1.5rem; padding: .6rem 1rem; background: #2563eb; color: #fff; border-radius: 8px; text-decoration: none; }}
    .grid {{ display: grid; grid-template-columns: repeat(auto-fit, minmax(320px, 1fr)); gap: 1.25rem; }}
    .card {{ background: #fff; border: 1px solid #e5e7eb; border-radius: 12px; padding: 1rem; box-shadow: 0 1px 3px #0001; }}
    .card h2 {{ font-size: 1.05rem; margin: 0 0 .75rem; }}
    .preview {{ background: #fafafa; border: 1px solid #f3f4f6; border-radius: 8px; padding: .5rem; overflow: auto; max-height: 520px; }}
    .preview img {{ max-width: 100%; display: block; margin: 0 auto; }}
    .links {{ display: flex; flex-wrap: wrap; gap: .5rem; margin-top: .75rem; }}
    .links a {{ padding: .35rem .7rem; border: 1px solid #d1d5db; border-radius: 6px; color: #1f2937; text-decoration: none; font-size: .9rem; }}
    .links a.primary {{ background: #2563eb; border-color: #2563eb; color: #fff; }}
    footer {{ margin-top: 2rem; color: #6b7280; font-size: .85rem; }}
  </style>
</head>
<body>
<main>
  <h1>SRS — نظام إدارة محل قطع الغيار</h1>
  <p class="sub">مخططات حالات الاستخدام وتدفقات العمليات بصيغة draw.io، مع صور وPDF جاهزة للعرض والتنزيل.</p>
  <a class="doc" href="{html.escape(GOOGLE_DOC_URL, quote=True)}">وثيقة SRS على Google Docs</a>
  <div class="grid">
    {''.join(cards)}
    {usecase_card}
  </div>
  <footer>Generated automatically by <code>scripts/build_site.py</code> · <a href="urls.txt">Published URLs</a></footer>
</main>
</body>
</html>
"""
    (SITE / "index.html").write_text(site_html, encoding="utf-8")

    print(f"Built site in {SITE} for {owner}/{repo} @ {ref}")
    print(f"Pages URL: {pages_base}/")
    print(f"URL manifest: {DIST / 'urls.md'}")


if __name__ == "__main__":
    main()
