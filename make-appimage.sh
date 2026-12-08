#!/usr/bin/env bash
set -euo pipefail

cd -- "$(dirname -- "${BASH_SOURCE[0]}")"
repo_dir=$PWD
ARCH=$(uname -m)
if [[ "$ARCH" != x86_64 ]]; then
    echo "adbLink's upstream Linux tool bundle requires x86-64." >&2
    exit 1
fi

source_tag=${1:?Usage: ./make-appimage.sh <upstream-release-tag> [expected-commit]}
source_commit=${2:-}
if [[ ! "$source_tag" =~ ^v?[0-9]+(\.[0-9]+)+$ ]]; then
    echo "Unsupported upstream version tag: $source_tag" >&2
    exit 1
fi
VERSION=${source_tag#v}
export ARCH VERSION

build_root=$(mktemp -d)
trap 'rm -rf -- "$build_root"' EXIT
source_dir="$build_root/source"
build_dir="$build_root/build"
stage="$build_root/stage"
export APPDIR="$build_root/AppDir"
export OUTPATH="$repo_dir/dist"
export OUTNAME="adblink-${VERSION}-anylinux-${ARCH}.AppImage"
export APPNAME=adblink MAIN_BIN=adblink
export DESKTOP="$repo_dir/adblink.desktop"
export STRACE_MODE=0 DEPLOY_QT=1

git clone --branch "$source_tag" --depth 1 https://github.com/Jocala/adblink.git "$source_dir"
if [[ -n "$source_commit" && "$(git -C "$source_dir" rev-parse HEAD)" != "$source_commit" ]]; then
    echo "Unexpected commit for adbLink $source_tag." >&2
    exit 1
fi

cmake -S "$source_dir" -B "$build_dir" -G Ninja \
    -DCMAKE_BUILD_TYPE=Release -DCMAKE_PREFIX_PATH=/usr \
    -DOPENSSL_ROOT_DIR=/usr -DOPENSSL_USE_STATIC_LIBS=OFF
cmake --build "$build_dir" --parallel "${BUILD_JOBS:-2}"
QT_QPA_PLATFORM=offscreen ctest --test-dir "$build_dir" --output-on-failure
cmake --install "$build_dir" --prefix "$stage"

export ICON="$stage/adblink.png"
helpers=(adb aapt busybox fastboot)
helper_paths=()
for helper in "${helpers[@]}"; do
    helper_paths+=("$stage/adbfiles/$helper")
done

# Some platform-tools binaries resolve libc++ relative to their upstream location.
# Expose that directory during dependency scanning as well.
(
    export LD_LIBRARY_PATH="$stage/adbfiles/lib64"
    quick-sharun "$stage/adblink" "${helper_paths[@]}" \
        /usr/lib/qt6/plugins/sqldrivers/libqsqlite.so \
        /usr/lib/libssl.so /usr/lib/libcrypto.so
)

# Qt resolves the application directory from the executable inside the bundle.
cp -a "$stage/adbfiles" "$APPDIR/shared/bin/"
for helper in "${helpers[@]}"; do
    test -x "$APPDIR/bin/$helper"
    ln -sfn "../../../bin/$helper" "$APPDIR/shared/bin/adbfiles/$helper"
done
ln -s ../shared/bin/adbfiles "$APPDIR/bin/adbfiles"

install -Dm644 "$source_dir/license.txt" "$APPDIR/share/licenses/adblink/license.txt"

mkdir -p "$OUTPATH"
env -u GITHUB_REPOSITORY quick-sharun --make-appimage
appimage="$OUTPATH/$OUTNAME"
test -x "$appimage"

# Exercise the packaged adb launcher and check that the GUI creates its database.
"$APPDIR/shared/bin/adbfiles/adb" version
export HOME="$build_root/test-home"
mkdir -p "$HOME"
status=0
xvfb-run -a timeout --kill-after=5s 20s "$appimage" --appimage-extract-and-run || status=$?
if [[ "$status" != 124 || ! -s "$HOME/.jocala/adblink.db" ]]; then
    echo "Packaged adbLink failed its startup check (exit $status)." >&2
    exit 1
fi

source_archive="adblink-${VERSION}-source.tar.gz"
git -C "$source_dir" archive --format=tar.gz --prefix="adblink-${VERSION}/" \
    --output="$OUTPATH/$source_archive" HEAD
(
    cd "$OUTPATH"
    sha256sum "$OUTNAME" "$source_archive" > SHA256SUMS
)
