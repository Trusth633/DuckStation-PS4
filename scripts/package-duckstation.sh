#!/usr/bin/env bash
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
source "$HERE/ps4-env.sh"
PSB="$PS4_BUILD_ROOT"
BUILD="$PSB/build/duckstation"
SRC="${DS_SRC:-$PSB/src/duckstation-nx}"
EBOOT="$BUILD/src/duckstation-nogui/duckstation-nogui_eboot/eboot.bin"
ELF="$BUILD/bin/duckstation-nogui"
RELEASE_VERSION="${GREYSTATION_VERSION:-1.0.1}"
[[ "$RELEASE_VERSION" =~ ^[0-9]{1,2}\.0\.[0-9]{1,2}$ ]] || { echo "GREYSTATION_VERSION must look like 1.0.1 (vMAJOR.0.PATCH)" >&2; exit 1; }
if [ -n "${DS_VERSION:-}" ]; then
    VERSION="$DS_VERSION"
else
    IFS=. read -r GS_MAJOR GS_MINOR GS_PATCH <<< "$RELEASE_VERSION"
    VERSION="$(printf '%02d.%02d' "$((10#$GS_MAJOR))" "$((10#$GS_PATCH))")"
fi

[ -f "$EBOOT" ] || { echo "missing $EBOOT: build first" >&2; exit 1; }
[ "$EBOOT" -nt "$ELF" ] || { echo "$EBOOT is older than the ELF: the last build failed" >&2; exit 1; }
[[ "$VERSION" =~ ^[0-9][0-9]\.[0-9][0-9]$ ]] || { echo "version must look like 01.00" >&2; exit 1; }
[ -d "$BUILD/pkgroot/resources" ] || { echo "no resources in $BUILD/pkgroot: build first" >&2; exit 1; }

STAGE="$PSB/build/duckstation-stage"
rm -rf "$STAGE"
mkdir -p "$STAGE/sce_sys"
cp "$EBOOT" "$STAGE/eboot.bin"
cp -r "$BUILD/pkgroot/resources" "$STAGE/resources"
python3 "$HERE/make-translations.py" "$SRC/src/duckstation-qt/translations" "$STAGE/resources/translations"
python3 "$HERE/make-art.py" "$STAGE/sce_sys"
echo "$VERSION" > "$STAGE/version.txt"
cp "$SRC/LICENSE" "$STAGE/LICENSE.txt" 2>/dev/null || true
cp /etc/ssl/certs/ca-certificates.crt "$STAGE/resources/cacert.pem"
find "$STAGE" -type d -empty -delete

PKG="$(SFO_STYLE=plain NO_RIGHT_SPRX=1 DOLPHIN_PS4_MODULES_DIR=/nonexistent "$HERE/make-pkg.sh" "$STAGE" GRYS00001 "GreyStation" "$VERSION" GREYSTATIONPS4 "$PSB/out" | tail -1)"
NAME="GreyStation-v$RELEASE_VERSION.pkg"
DEST="${PKG_OUT:-$HERE/../out}"
mkdir -p "$DEST"
mv -f "$PKG" "$DEST/$NAME" && sync

mkdir -p "$PSB/oelf"
cp "$BUILD/src/duckstation-nogui/duckstation-nogui_eboot/duckstation-nogui.oelf" "$PSB/oelf/greystation-v$RELEASE_VERSION.oelf" 2>/dev/null || true
cp "$ELF" "$PSB/oelf/greystation-v$RELEASE_VERSION.elf"
echo "package: $DEST/$NAME"
