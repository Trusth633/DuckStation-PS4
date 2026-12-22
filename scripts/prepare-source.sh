#!/usr/bin/env bash
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
PSB="${PS4_BUILD_ROOT:-$HOME/dk64-build}"
SRC="${DS_SRC:-$PSB/src/duckstation-nx}"
REPO="https://github.com/RSDuck/duckstation.git"
BRANCH="switch-port"
COMMIT="a7feccf54eadf6a54bebbf90ff1b4f327716c9ec"
PATCH="$HERE/../patches/duckstation-ps4.patch"
CD_PATCH="$HERE/../patches/duckstation-ps4-cd.patch"
MEDIA_PATCH="$HERE/../patches/duckstation-greystation-media-detect.patch"
BRAND_PATCH="$HERE/../patches/duckstation-greystation-branding.patch"
UI_PATCH="$HERE/../patches/duckstation-greystation-disc-home.patch"

mkdir -p "$PSB/src"
if [ ! -d "$SRC/.git" ]; then
    rm -rf "$SRC"
    git clone -q --branch "$BRANCH" "$REPO" "$SRC"
fi
if [ "$(git -C "$SRC" rev-parse HEAD)" != "$COMMIT" ]; then
    git -C "$SRC" fetch -q origin "$BRANCH"
fi

# Always start from the pinned clean source. A failed prior patch application must
# never leave a partially modified cached tree for the next build.
git -C "$SRC" reset -q --hard "$COMMIT"
git -C "$SRC" clean -qfd

git -C "$SRC" apply --whitespace=nowarn "$PATCH"
echo "  GreyStation: PS4 patch applied"
git -C "$SRC" apply --whitespace=nowarn "$CD_PATCH"
echo "  GreyStation: PS4 physical CD patch applied"
git -C "$SRC" apply --whitespace=nowarn "$MEDIA_PATCH"
echo "  GreyStation: lightweight media detection patch applied"
git -C "$SRC" apply --unidiff-zero --whitespace=nowarn "$BRAND_PATCH"
echo "  GreyStation: product branding patch applied"
(cd "$SRC" && patch --silent -p1 < "$UI_PATCH")
echo "  GreyStation: disc-first launcher patch applied"
git -C "$SRC" diff --check

# The CD, media-detection, branding, and launcher patches can change independently of the main port patch.
# Check all five against the cached source; if any differs, rebuild the patched
# tree from the pinned upstream commit so patches are never layered incorrectly.
if git -C "$SRC" apply --reverse --check "$PATCH" 2>/dev/null &&
   git -C "$SRC" apply --reverse --check "$CD_PATCH" 2>/dev/null &&
   git -C "$SRC" apply --reverse --check "$MEDIA_PATCH" 2>/dev/null &&
   git -C "$SRC" apply --unidiff-zero --reverse --check "$BRAND_PATCH" 2>/dev/null &&
   (cd "$SRC" && patch --silent --reverse --dry-run -p1 < "$UI_PATCH") 2>/dev/null; then
    echo "  GreyStation: PS4, physical CD, media detection, branding, and launcher patches already applied"
else
    git -C "$SRC" reset -q --hard "$COMMIT"
    git -C "$SRC" clean -qfd
    git -C "$SRC" apply --whitespace=nowarn "$PATCH"
    echo "  GreyStation: PS4 patch applied"
    git -C "$SRC" apply --whitespace=nowarn "$CD_PATCH"
    echo "  GreyStation: PS4 physical CD patch applied"
    git -C "$SRC" apply --whitespace=nowarn "$MEDIA_PATCH"
    echo "  GreyStation: lightweight media detection patch applied"
    git -C "$SRC" apply --unidiff-zero --whitespace=nowarn "$BRAND_PATCH"
    echo "  GreyStation: product branding patch applied"
    (cd "$SRC" && patch --silent -p1 < "$UI_PATCH")
    echo "  GreyStation: disc-first launcher patch applied"
fi
