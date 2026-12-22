#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
COMMIT="a7feccf54eadf6a54bebbf90ff1b4f327716c9ec"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
SRC="$TMP/duckstation"

echo "Fetching pinned RSDuck source $COMMIT"
git clone --quiet --filter=blob:none --no-checkout https://github.com/RSDuck/duckstation.git "$SRC"
git -C "$SRC" fetch --quiet --depth 1 origin "$COMMIT"
git -C "$SRC" checkout --quiet --detach FETCH_HEAD

apply_patch() {
    local patch="$ROOT/patches/$1"
    local -a patch_flags=(--whitespace=nowarn)
    if [ "$1" = "duckstation-greystation-branding.patch" ]; then
        patch_flags+=(--unidiff-zero)
    fi
    echo "Checking and applying $1"
    if [ "$1" = "duckstation-greystation-disc-home.patch" ] || [ "$1" = "duckstation-greystation-media-detect.patch" ]; then
        if ! (cd "$SRC" && patch --verbose --fuzz=0 -p1 < "$patch"); then
            if [ "$1" = "duckstation-greystation-disc-home.patch" ]; then
                echo "--- fullscreen_ui.cpp around initialization target ---"
                nl -ba "$SRC/src/core/fullscreen_ui.cpp" | sed -n '630,660p'
            else
                echo "--- cd_image.h around media-state declaration ---"
                nl -ba "$SRC/src/util/cd_image.h" | sed -n '232,250p'
                echo "--- cd_image_device.cpp around SCSI sense target ---"
                nl -ba "$SRC/src/util/cd_image_device.cpp" | sed -n '1455,1525p'
                echo "--- cd_image_device.cpp around media-state insertion target ---"
                nl -ba "$SRC/src/util/cd_image_device.cpp" | sed -n '1685,1735p'
            fi
            return 1
        fi
    elif ! git -C "$SRC" apply --verbose "${patch_flags[@]}" "$patch"; then
        if [ "$1" = "duckstation-greystation-branding.patch" ]; then
            echo "--- fullscreen_ui.cpp around branding target ---"
            nl -ba "$SRC/src/core/fullscreen_ui.cpp" | sed -n '910,928p'
            echo "--- ps4_nogui_platform.cpp around notification target ---"
            nl -ba "$SRC/src/duckstation-nogui/ps4_nogui_platform.cpp" | sed -n '24,36p'
        elif [ "$1" = "duckstation-greystation-disc-home.patch" ]; then
            echo "--- fullscreen_ui.cpp around initialization target ---"
            nl -ba "$SRC/src/core/fullscreen_ui.cpp" | sed -n '630,660p'
            echo "--- fullscreen_ui.cpp around first declaration target ---"
            nl -ba "$SRC/src/core/fullscreen_ui.cpp" | sed -n '295,320p'
        fi
        return 1
    fi
}

apply_patch duckstation-ps4.patch
apply_patch duckstation-ps4-cd.patch
apply_patch duckstation-greystation-media-detect.patch
apply_patch duckstation-greystation-branding.patch
apply_patch duckstation-greystation-disc-home.patch

echo "Checking resulting source diff"
git -C "$SRC" diff --check

echo "Checking shell script syntax"
bash -n "$ROOT/setup-everything.sh"
bash -n "$ROOT/scripts/prepare-source.sh"
bash -n "$ROOT/scripts/package-duckstation.sh"
bash -n "$ROOT/scripts/make-pkg.sh"

echo "Checking Python script syntax"
python3 -m py_compile "$ROOT"/scripts/*.py

echo "Checking GreyStation-specific invariants"
grep -Fq 'CDImage::GetDeviceMediaState' "$SRC/src/util/cd_image_device.cpp"
grep -Fq '"/dev/cd1"' "$SRC/src/core/fullscreen_ui.cpp"
grep -Fq 'GRYS00001' "$ROOT/scripts/package-duckstation.sh"
! grep -Fq 'devices.front()' "$ROOT/patches/duckstation-greystation-media-detect.patch"

echo "Remaining product-name references in visible UI sources:"
grep -n "DuckStation" "$SRC/src/core/fullscreen_ui.cpp" "$SRC/src/duckstation-nogui/ps4_nogui_platform.cpp" || true

echo "Reversing the applied patch stack in reverse order"
(cd "$SRC" && patch --silent --reverse -p1 < "$ROOT/patches/duckstation-greystation-disc-home.patch")
git -C "$SRC" apply --unidiff-zero --reverse "$ROOT/patches/duckstation-greystation-branding.patch"
git -C "$SRC" apply --reverse "$ROOT/patches/duckstation-greystation-media-detect.patch"
git -C "$SRC" apply --reverse "$ROOT/patches/duckstation-ps4-cd.patch"
git -C "$SRC" apply --reverse "$ROOT/patches/duckstation-ps4.patch"
git -C "$SRC" diff --exit-code

echo "Patch stack and build-script syntax checks passed."
