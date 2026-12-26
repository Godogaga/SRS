#!/usr/bin/env bash
# Create or update a GitHub Release containing every rendered format,
# every diagram source, and a ZIP with the whole repository + generated site.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

if ! command -v gh >/dev/null 2>&1; then
  echo "error: GitHub CLI 'gh' is required (https://cli.github.com/)" >&2
  exit 1
fi

if [[ "${GITHUB_REF_TYPE:-}" == "tag" && -n "${GITHUB_REF_NAME:-}" ]]; then
  TAG="${1:-$GITHUB_REF_NAME}"
else
  TAG="${1:-diagrams-latest}"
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

# Release notes: Google Doc, Pages gallery, and per-diagram draw.io links.
NOTES="$OUT/NOTES.md"
{
  echo "## SRS — نظام إدارة محل قطع الغيار"
  echo
  echo "- وثيقة SRS (Google Docs): https://docs.google.com/document/d/1LDUe_ncnxcZkQGERO5jH1Na-3qLiQbGUKqeaiOKMdJk/edit?usp=sharing"
  if [[ -f dist/urls.json ]]; then
    python3 -c '
import json
m = json.load(open("dist/urls.json", encoding="utf-8"))
print("- معرض المخططات (GitHub Pages): " + m["pages_url"])
'
  fi
  echo "- الأرشيف الكامل (المستودع + الصور + PDF + موقع النشر): \`$(basename "$ZIP")\`"
  echo
  if [[ -f dist/urls.md ]]; then
    cat dist/urls.md
  fi
} > "$NOTES"

# Upload every rendered file, every diagram source, README, static image, and the full ZIP.
ASSETS=("$ZIP" "README.md")
if [[ -f UseCaseDiagram.jpg ]]; then
  ASSETS+=("UseCaseDiagram.jpg")
fi
while IFS= read -r -d '' f; do
  ASSETS+=("$f")
done < <(find dist -maxdepth 3 -type f -print0 2>/dev/null | sort -z)
while IFS= read -r -d '' f; do
  ASSETS+=("$f")
done < <(find . -path './.git' -prune -o -path './dist' -prune -o -path './site' -prune -o -path './release' -prune -o -type f -name '*.drawio' -print0 | sort -z)

TITLE="SRS Diagrams ($TAG)"
if ! gh release view "$TAG" >/dev/null 2>&1; then
  echo "==> Creating release $TAG"
  gh release create "$TAG" --title "$TITLE" --notes-file "$NOTES"
else
  echo "==> Updating existing release $TAG"
  gh release edit "$TAG" --title "$TITLE" --notes-file "$NOTES"
fi
echo "==> Uploading ${#ASSETS[@]} assets"
gh release upload "$TAG" "${ASSETS[@]}" --clobber
echo "Published ${#ASSETS[@]} assets to release $TAG"
