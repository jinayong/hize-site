#!/bin/sh
# mg-styles skill: get the "15 Motion Design Styles" library ready, then print its path.
#   sh setup.sh          download the library (first run), install its npm + soundtrack Python packages,
#                        check ffmpeg and Chrome, and print LIB=<path> (plus MG_CHROME / MG_GPU_ARGS to use)
#   sh setup.sh fonts    put the HIZE brand fonts (Geist, Geist Mono, Noto Sans KR; all SIL OFL, from npm)
#                        into $LIB/assets/fonts/hize/ with a hize-fonts.css that declares them
# MG_STYLES_HOME = where the library lives (default ~/mg-styles-15). Source: github.com/Vincentwei1021/mg-styles-15 (MIT).
set -e
REPO=https://github.com/Vincentwei1021/mg-styles-15.git
LIB=${MG_STYLES_HOME:-$HOME/mg-styles-15}

# 1. The library: a shallow, sparse clone without the finished films (videos/) and README images (docs/), ~140 MB
if [ ! -f "$LIB/harness/render.mjs" ]; then
  [ -e "$LIB" ] && [ -n "$(ls -A "$LIB" 2>/dev/null)" ] && { echo "✗ $LIB exists but is not mg-styles-15. Set MG_STYLES_HOME to another folder."; exit 1; }
  command -v git >/dev/null || { echo "✗ git is needed to download the library"; exit 1; }
  echo "↓ downloading mg-styles-15 into $LIB"
  GIT_LFS_SKIP_SMUDGE=1 git clone --quiet --depth 1 --filter=blob:none --sparse "$REPO" "$LIB" || { rm -rf "$LIB"; echo "✗ download failed (offline?)"; exit 1; }
  git -C "$LIB" sparse-checkout set --no-cone '/*' '!/videos/' '!/docs/'
fi
LIB=$(cd "$LIB" && pwd -P)
cd "$LIB"

case "$1" in
  fonts)
    D=$LIB/assets/fonts/hize
    if [ -f "$D/hize-fonts.css" ]; then echo "✓ HIZE fonts already in $D"; else
      command -v npm >/dev/null || { echo "✗ npm is needed to fetch the fonts"; exit 1; }
      tmp=$(mktemp -d); mkdir -p "$D"
      (cd "$tmp" && npm pack --silent geist@1 @expo-google-fonts/noto-sans-kr@0.4 >/dev/null)
      for f in "$tmp"/*.tgz; do tar xzf "$f" -C "$tmp" && mv "$tmp/package" "${f%.tgz}" && rm "$f"; done
      G=$(ls -d "$tmp"/geist-*/dist/fonts); K=$(ls -d "$tmp"/expo-google-fonts-noto-sans-kr-*)
      css=$tmp/hize-fonts.css; : > "$css"   # moved into place only once every font is copied
      face() { printf "@font-face{font-family:'%s';src:url('/assets/fonts/hize/%s') format('truetype');font-weight:%s;font-style:normal;font-display:block}\n" "$1" "$2" "$3" >> "$css"; }
      for w in Regular:400 Medium:500 SemiBold:600 Bold:700 Black:900; do
        cp "$G/geist-sans/Geist-${w%:*}.ttf" "$D/"; face Geist "Geist-${w%:*}.ttf" "${w#*:}"
      done
      for w in Regular:400 Medium:500; do
        cp "$G/geist-mono/GeistMono-${w%:*}.ttf" "$D/"; face 'Geist Mono' "GeistMono-${w%:*}.ttf" "${w#*:}"
      done
      for w in 400Regular:400 500Medium:500 700Bold:700 900Black:900; do
        cp "$K/${w%:*}/NotoSansKR_${w%:*}.ttf" "$D/"; face 'Noto Sans KR' "NotoSansKR_${w%:*}.ttf" "${w#*:}"
      done
      mv "$css" "$D/hize-fonts.css"; rm -rf "$tmp"
      echo "✓ HIZE fonts in $D (link /assets/fonts/hize/hize-fonts.css from the film's page)"
    fi
    echo "LIB=$LIB"; exit 0 ;;
  "") ;;
  *) echo "usage: sh setup.sh [fonts]"; exit 1 ;;
esac

# 2. Packages: npm for the renderer and the films, a venv with the soundtrack packages (pinned in requirements.txt)
command -v npm >/dev/null || { echo "✗ npm not found: install Node 22.12+ first"; exit 1; }
[ -d node_modules/puppeteer-core ] || npm install --no-audit --no-fund --loglevel=error
if [ ! -x .venv/bin/python ]; then
  if command -v uv >/dev/null; then uv venv --quiet --python 3.12 .venv; else python3 -m venv .venv; fi
fi
if ! .venv/bin/python -c 'import numpy, scipy, soundfile, numba, pedalboard, pyloudnorm, librosa' 2>/dev/null; then
  echo "… installing the soundtrack packages (a few minutes the first time)"
  grep -E '^(numpy|scipy|soundfile|numba|pedalboard|pyloudnorm|matplotlib|librosa)==' requirements.txt > .venv/audio-requirements.txt
  if command -v uv >/dev/null; then uv pip install --quiet --python .venv/bin/python -r .venv/audio-requirements.txt
  else .venv/bin/python -m pip install --quiet --disable-pip-version-check -r .venv/audio-requirements.txt; fi
fi

# 3. Tools (report only): ffmpeg, a Chrome/Chromium for the renderer, and how to run WebGL without a GPU
command -v ffmpeg >/dev/null || echo "! missing: ffmpeg"
CHROME=${MG_CHROME:-}
if [ -z "$CHROME" ]; then
  for c in /opt/pw-browsers/chromium "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" \
           "$(command -v google-chrome 2>/dev/null)" "$(command -v chromium 2>/dev/null)"; do
    [ -n "$c" ] && [ -x "$c" ] && { CHROME=$c; break; }
  done
fi
[ -n "$CHROME" ] && echo "MG_CHROME=$CHROME" || echo "! missing: Chrome or Chromium (set MG_CHROME=<path>)"
if [ "$(uname)" = Linux ] && [ ! -e /dev/dri ]; then
  echo "MG_GPU_ARGS=--no-sandbox --use-gl=angle --use-angle=swiftshader --enable-unsafe-swiftshader   # no GPU: software WebGL, slow"
fi
[ -f assets/fonts/hize/hize-fonts.css ] || echo "· HIZE fonts not installed yet: sh setup.sh fonts"
echo "LIB=$LIB"
