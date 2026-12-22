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

apply_git_patch() {
  local name="$1"
  local -a flags=(--whitespace=nowarn)
  [ "$name" != "duckstation-greystation-branding.patch" ] || flags+=(--unidiff-zero)
  echo "Checking and applying $name"
  git -C "$SRC" apply --verbose "${flags[@]}" "$ROOT/patches/$name"
}

apply_git_patch duckstation-ps4.patch
apply_git_patch duckstation-ps4-cd.patch
apply_git_patch duckstation-greystation-media-detect.patch
apply_git_patch duckstation-greystation-branding.patch

echo "Checking and applying duckstation-greystation-disc-home.patch"
patch --dry-run --batch -p1 -d "$SRC" < "$ROOT/patches/duckstation-greystation-disc-home.patch"
patch --batch -p1 -d "$SRC" < "$ROOT/patches/duckstation-greystation-disc-home.patch"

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
grep -Fq 'GRYS00001' "$ROOT/scripts/package-duckstation.sh"
! grep -Fq 'devices.front()' "$ROOT/patches/duckstation-greystation-media-detect.patch"

echo "Remaining product-name references in visible UI sources:"
grep -n "DuckStation" "$SRC/src/core/fullscreen_ui.cpp" "$SRC/src/duckstation-nogui/ps4_nogui_platform.cpp" || true

echo "Reversing applied patches in reverse order"
patch --batch -R -p1 -d "$SRC" < "$ROOT/patches/duckstation-greystation-disc-home.patch"
git -C "$SRC" apply --unidiff-zero --reverse "$ROOT/patches/duckstation-greystation-branding.patch"
git -C "$SRC" apply --reverse "$ROOT/patches/duckstation-greystation-media-detect.patch"
git -C "$SRC" apply --reverse "$ROOT/patches/duckstation-ps4-cd.patch"
git -C "$SRC" apply --reverse "$ROOT/patches/duckstation-ps4.patch"
git -C "$SRC" diff --exit-code
echo "GreyStation DISC home patch stack checks passed."
