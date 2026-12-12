#!/usr/bin/env bash
# Exporta el juego a web.
#   exportar.sh <carpeta del repo> <carpeta de salida> <canal: estable|prueba> <rama> <commit>
# Antes de exportar escribe en game/build_info.gd qué versión es (se ve en una esquina del
# juego). En las versiones de prueba quita la app instalable (PWA) para que su caché no se
# mezcle con la de la versión estable.
set -euo pipefail
SRC=$1 OUT=$2 CHANNEL=$3 BRANCH=$4 SHA=$5
GODOT=${GODOT:-godot}
GAME="$SRC/game"
SHORT=${SHA:0:7}
DATE=$(TZ=Europe/Madrid date '+%d/%m %H:%M')
SAFE_BRANCH=$(printf '%s' "$BRANCH" | tr -d '"\\|')

if [ -f "$GAME/build_info.gd" ]; then
  sed -i \
    -e "s|^const CHANNEL := .*|const CHANNEL := \"$CHANNEL\"|" \
    -e "s|^const BRANCH := .*|const BRANCH := \"$SAFE_BRANCH\"|" \
    -e "s|^const COMMIT := .*|const COMMIT := \"$SHORT\"|" \
    -e "s|^const DATE := .*|const DATE := \"$DATE\"|" \
    "$GAME/build_info.gd"
fi
if [ "$CHANNEL" != "estable" ]; then
  sed -i 's/^progressive_web_app\/enabled=true/progressive_web_app\/enabled=false/' "$GAME/export_presets.cfg"
fi

"$GODOT" --headless --path "$GAME" --import
mkdir -p "$OUT"
# Los archivos llevan el commit en el nombre: así el navegador (sobre todo el del móvil)
# nunca sirve el juego de una versión anterior desde su caché.
NAME="juego-$SHORT"
"$GODOT" --headless --path "$GAME" --export-release "Web" "$(realpath "$OUT")/$NAME.html"
test -f "$OUT/$NAME.html"
cp "$OUT/$NAME.html" "$OUT/index.html"
printf '%s\n%s\n%s\n' "$SAFE_BRANCH" "$SHORT" "$DATE" > "$OUT/version.txt"
