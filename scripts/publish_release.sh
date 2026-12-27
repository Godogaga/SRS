#!/usr/bin/env bash
# Create a NEW timestamped GitHub Release containing every rendered format,
# every diagram source, and a ZIP with the whole repository + generated site.
# Existing releases are never modified.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

if ! command -v gh >/dev/null 2>&1; then
  echo "error: GitHub CLI 'gh' is required (https://cli.github.com/)" >&2
  exit 1
fi

# Explicit $1 wins; pushed v* tags keep their name; otherwise generate a unique
# UTC date+time tag so every trigger creates a fresh release.
if [[ -n "${1:-}" ]]; then
  TAG="$1"
elif [[ "${GITHUB_REF_TYPE:-}" == "tag" && -n "${GITHUB_REF_NAME:-}" ]]; then
  TAG="$GITHUB_REF_NAME"
else
  BASE_TAG="diagrams-$(date -u +%Y%m%d-%H%M%S)"
  TAG="$BASE_TAG"
  n=2
  while gh release view "$TAG" >/dev/null 2>&1 || git rev-parse --verify "refs/tags/$TAG" >/dev/null 2>&1; do
    TAG="${BASE_TAG}-$n"
    n=$((n + 1))
  done
fi

OUT="$ROOT/release"
mkdir -p "$OUT"

# Full archive: tracked repository files + generated dist/ and site/.
ZIP="$OUT/SRS-${TAG}-everything.zip"
rm -f "$ZIP"
{
  git ls-files -z
  find dist site -type f -print0 2>/dev/null || true
} | sort -zu | python3 -c '
import sys, zipfile
tag = sys.argv[1]
out = sys.argv[2]
names = [n for n in sys.stdin.buffer.read().split(b"\0") if n]
with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as zf:
    for n in names:
        p = n.decode("utf-8", "surrogateescape")
        zf.write(p, arcname=p)
' "$TAG" "$ZIP"

# Release notes: one line per diagram (name + draw.io edit link), then changelog.md link.
# changelog.md itself lists the current changes and is attached to this release.
NOTES="$OUT/NOTES.md"
CHANGELOG="$OUT/changelog.md"
PREV_TAG="$(gh release list --limit 1 --json tagName --jq '.[0].tagName // empty' 2>/dev/null || true)"
REPO_SLUG="${GITHUB_REPOSITORY:-Godogaga/SRS}"
python3 - "$REPO_SLUG" "$TAG" "$PREV_TAG" "$NOTES" "$CHANGELOG" <<'PY'
import json
import subprocess
import sys
from datetime import datetime, timezone
from pathlib import Path
from urllib.parse import quote

repo, tag, prev_tag, notes_path, changelog_path = sys.argv[1:6]
raw_base = f"https://raw.githubusercontent.com/{repo}/main"

edit_urls = {}
urls_file = Path("dist/urls.json")
if urls_file.is_file():
    data = json.loads(urls_file.read_text(encoding="utf-8"))
    edit_urls = {d["file"]: d["view_url"] for d in data.get("diagrams", [])}

diagrams = sorted(
    p for p in Path(".").rglob("*.drawio")
    if not any(part in {".git", "dist", "site", "release"} for part in p.parts)
)
notes = ["## SRS Diagrams", ""]
for p in diagrams:
    url = edit_urls.get(p.name)
    if not url:
        raw = f"{raw_base}/{p.as_posix()}"
        url = (
            "https://app.diagrams.net/?chrome=0&lightbox=1&nav=1&edit=_blank"
            f"&title={quote(p.name)}#U{quote(raw, safe='')}"
        )
    notes.append(f"- {p.name} — [Edit in draw.io]({url})")
notes.extend([
    "",
    f"[Changelog](https://github.com/{repo}/releases/download/{quote(tag, safe='')}/changelog.md)",
    "",
])
Path(notes_path).write_text("\n".join(notes), encoding="utf-8")

cl = [
    f"# Changelog — {tag}",
    "",
    f"Generated (UTC): {datetime.now(timezone.utc).strftime('%Y-%m-%d %H:%M:%S')}",
    "",
]
if prev_tag:
    has_tag = subprocess.run(
        ["git", "rev-parse", "--verify", f"refs/tags/{prev_tag}"],
        capture_output=True, check=False,
    ).returncode == 0
    if not has_tag:
        subprocess.run(["git", "fetch", "--tags", "--quiet", "origin"], check=False)
    log = subprocess.run(
        ["git", "log", "--oneline", f"{prev_tag}..HEAD"],
        capture_output=True, text=True, check=False,
    ).stdout.strip()
    cl.append(f"## Changes since {prev_tag}")
else:
    log = ""
    cl.append("## Changes")
cl.extend([log if log else "- No new commits.", ""])
Path(changelog_path).write_text("\n".join(cl), encoding="utf-8")
PY

# Stage every rendered file, diagram source, README, static image and the full ZIP.
# GitHub's release upload API can mangle non-ASCII filenames (especially with spaces),
# so assets are uploaded with ASCII-safe names and keep their Arabic display labels.
STAGE="$OUT/assets"
rm -rf "$STAGE"
mkdir -p "$STAGE"
{
  printf '%s\0' "$ZIP" "$CHANGELOG" "README.md"
  if [[ -f UseCaseDiagram.jpg ]]; then printf '%s\0' "UseCaseDiagram.jpg"; fi
  find dist -maxdepth 3 -type f -print0 2>/dev/null || true
  find . -path './.git' -prune -o -path './dist' -prune -o -path './site' -prune -o -path './release' -prune -o -type f -name '*.drawio' -print0
} | sort -zu | python3 -c '
import os, shutil, sys
stage = sys.argv[1]
mapping = {"الدفع الالكتروني": "electronic-payment", "تفصيل": "tafseel"}
used = set()
for raw in sys.stdin.buffer.read().split(b"\0"):
    if not raw:
        continue
    src = raw.decode("utf-8", "surrogateescape")
    base = os.path.basename(src)
    stem, dot, ext = base.rpartition(".")
    if not dot:
        stem, ext = base, ""
    ascii_stem = mapping.get(stem)
    if not ascii_stem:
        ascii_stem = "".join(c if c.isascii() and (c.isalnum() or c in "-_") else "_" for c in stem).strip("_") or "diagram"
    suffix = ("." + ext) if ext else ""
    name = ascii_stem + suffix
    i = 2
    while name in used:
        name = f"{ascii_stem}-{i}" + suffix
        i += 1
    used.add(name)
    dst = os.path.join(stage, name)
    shutil.copy2(src, dst)
    label = "" if base.isascii() else base
    print(dst + "\t" + label)
' "$STAGE" > "$OUT/assets.tsv"

ASSETS=()
while IFS=$'\t' read -r path label; do
  if [[ -n "$label" ]]; then
    ASSETS+=("$path#$label")
  else
    ASSETS+=("$path")
  fi
done < "$OUT/assets.tsv"

TITLE="SRS Diagrams ($TAG)"
echo "==> Creating new release $TAG"
gh release create "$TAG" --title "$TITLE" --notes-file "$NOTES"
echo "==> Uploading ${#ASSETS[@]} assets"
gh release upload "$TAG" "${ASSETS[@]}"
echo "Published ${#ASSETS[@]} assets to release $TAG"
