#!/usr/bin/env bash
# Render every .drawio diagram in the repository to PNG, SVG and PDF.
# Output goes to dist/ (gitignored) and is later published to GitHub Pages and Releases.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="${RENDER_OUT:-$ROOT/dist}"
DRAWIO_BIN="${DRAWIO_BIN:-drawio}"
# Electron requires --no-sandbox in most CI containers / root shells.
DRAWIO_EXTRA_ARGS="${DRAWIO_EXTRA_ARGS:---no-sandbox --disable-update}"

if ! command -v "$DRAWIO_BIN" >/dev/null 2>&1; then
  echo "error: '$DRAWIO_BIN' not found. Install draw.io Desktop (https://github.com/jgraph/drawio-desktop/releases)." >&2
  exit 1
fi

mkdir -p "$OUT"
export DRAWIO_DISABLE_UPDATE=true

RUN_PREFIX=()
if [[ -z "${DISPLAY:-}" ]] && command -v xvfb-run >/dev/null 2>&1; then
  RUN_PREFIX=(xvfb-run -a)
fi

count=0
while IFS= read -r -d '' file; do
  rel="${file#"$ROOT"/}"
  base="${rel%.drawio}"
  # Mirror subdirectories under dist/ if any.
  mkdir -p "$OUT/$(dirname "$base")"
  echo "==> Rendering $rel"

  # shellcheck disable=SC2086
  "${RUN_PREFIX[@]}" "$DRAWIO_BIN" $DRAWIO_EXTRA_ARGS \
    --export --format png  --scale 2 --border 10 --embed-diagram \
    --output "$OUT/$base.png" "$file"

  # shellcheck disable=SC2086
  "${RUN_PREFIX[@]}" "$DRAWIO_BIN" $DRAWIO_EXTRA_ARGS \
    --export --format svg  --border 10 --embed-diagram \
    --output "$OUT/$base.svg" "$file"

  # shellcheck disable=SC2086
  "${RUN_PREFIX[@]}" "$DRAWIO_BIN" $DRAWIO_EXTRA_ARGS \
    --export --format pdf  --crop --border 10 --embed-diagram \
    --output "$OUT/$base.pdf" "$file"

  count=$((count + 1))
done < <(find "$ROOT" -path "$ROOT/.git" -prune -o -path "$ROOT/dist" -prune -o -path "$ROOT/site" -prune -o -path "$ROOT/release" -prune -o -type f -name '*.drawio' -print0 | sort -z)

if [[ "$count" -eq 0 ]]; then
  echo "error: no .drawio files found" >&2
  exit 1
fi

echo "Rendered $count diagram(s) into $OUT"
