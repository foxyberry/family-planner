#!/bin/bash
# `make art-scenes` (spec A1 "Holiday scene", issue 023): the holiday scenes behind the home clock.
#   1. tools/crayon-art/scenes.js draws each scene's SVG (900 x 1032) into build/scenes/svg/;
#   2. the installed Google Chrome renders it at 1800 x 2064 (headless, as the board shots);
#   3. sips encodes HEIC quality 0.8, opaque, into build/scenes/holiday/<key>@2x.heic;
#   4. xcrun ba-package packs build/scenes/HolidayScenes.aar (Apple-hosted Background Assets pack).
# Debug builds bundle build/scenes/holiday/ (ios/Clients/HolidayScenesLive); without it the home
# shows no scene. build/ is git-ignored.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"
CHROME="${CHROME:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}"
[ -x "$CHROME" ] || { echo "art-scenes: Google Chrome not found (set CHROME=...)" >&2; exit 1; }

OUT="build/scenes"
rm -rf "$OUT"
mkdir -p "$OUT/svg" "$OUT/png" "$OUT/holiday"
# roughjs from package-lock.json (as `make art`); an install already there is reused.
[ -d tools/crayon-art/node_modules/roughjs ] || (cd tools/crayon-art && npm ci --no-audit --no-fund >/dev/null)
node tools/crayon-art/scenes.js tools/crayon-art "$OUT/svg"

for svg in "$OUT"/svg/*.svg; do
  key="$(basename "$svg" .svg)"
  html="$OUT/png/$key.html"
  # Paper behind the drawing, so the HEIC is opaque.
  printf '<html><body style="margin:0;background:#F6F2EA"><img src="../svg/%s.svg" width="900" height="1032"></body></html>\n' \
    "$key" > "$html"
  "$CHROME" --headless=new --disable-gpu --hide-scrollbars --force-device-scale-factor=2 \
    --window-size=900,1032 --screenshot="$ROOT/$OUT/png/$key.png" "file://$ROOT/$html" >/dev/null 2>&1
  sips -s format heic -s formatOptions 80 "$OUT/png/$key.png" --out "$OUT/holiday/$key@2x.heic" >/dev/null
  echo "art-scenes: $key $(sips -g pixelWidth -g pixelHeight "$OUT/holiday/$key@2x.heic" \
    | awk '/pixel/ {printf "%s ", $2}')$(( $(stat -f %z "$OUT/holiday/$key@2x.heic") / 1024 )) KB"
done

cat > "$OUT/Manifest.json" <<'JSON'
{
  "assetPackID": "HolidayScenes",
  "downloadPolicy": { "prefetch": { "installationEventTypes": ["firstInstallation", "subsequentUpdate"] } },
  "fileSelectors": [ { "directory": "build/scenes/holiday" } ],
  "platforms": ["iOS"]
}
JSON
xcrun ba-package package "$OUT/Manifest.json" -o "$OUT/HolidayScenes.aar" >/dev/null
echo "art-scenes: $OUT/HolidayScenes.aar $(( $(stat -f %z "$OUT/HolidayScenes.aar") / 1024 )) KB"
