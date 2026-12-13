#!/bin/bash
set -euo pipefail

if [[ $# -gt 1 || ($# -eq 1 && $1 != --directory-only) ]]; then
    echo "Usage: $0 [--directory-only]" >&2
    exit 2
fi

cd -- "$(dirname -- "$0")"
version=$(sed -nE 's/^#define[[:space:]]+VERSION[[:space:]]+"([^"]+)".*/\1/p' src/compiler/util.h)
if [[ -z $version ]]; then
    echo 'Could not read the AQB version from src/compiler/util.h' >&2
    exit 1
fi
workdir=$PWD/target/m68k-amigaos/dist
distribution=$workdir/aqb
archive=$workdir/aqb-$version.lha
lha=${LHA:-lha}
if [[ $# -eq 0 ]] && ! command -v "$lha" >/dev/null; then
    echo "LHA writer '$lha' is missing. Use --directory-only to prepare the installation tree." >&2
    exit 1
fi

rm -rf -- "$distribution"
mkdir -p "$distribution"/{lib,examples/bench,examples/demo,tutorial,help}

cp target/m68k-amigaos/bin/aqb README.guide LICENSE "$distribution/"
cp CHANGELOG.md "$distribution/CHANGELOG"
cp src/lib/startup.o "$distribution/lib/"
for module in _brt _aqb IFFSupport AnimSupport GadToolsSupport IntuiSupport Collections OSGadTools; do
    cp "src/lib/$module/$module.sym" "src/lib/$module/$module.a" "$distribution/lib/"
done
for module in OSDevices OSExec OSGraphics OSHardware OSIntuition OSUtility; do
    cp "src/lib/$module/$module.sym" "$distribution/lib/"
done

icons=dist/amiga/Icons
cp "$icons/aqb_topdir.info" "$workdir/aqb.info"
cp "$icons"/{aqb,examples,README.guide,CHANGELOG,tutorial}.info "$distribution/"
cp "$icons"/{bench,demo}.info "$distribution/examples/"

for subdir in examples/bench examples/demo tutorial; do
    for example in "$subdir"/*.bas; do
        name=${example##*/}
        case "$example" in examples/demo/fplot*|examples/demo/banana*) continue ;; esac
        cp "$example" "$distribution/$subdir/"
        if [[ -f $icons/$name.info ]]; then
            cp "$icons/$name.info" "$distribution/$subdir/"
        fi
    done
done

cp help/*.guide "$distribution/help/"
for subdir in examples/demo tutorial; do
    cp -R "dist/amiga/Fonts" "dist/amiga/8svx" "dist/amiga/imgs" "$distribution/$subdir/"
done

if [[ -n ${SOURCE_DATE_EPOCH:-} ]]; then
    find "$distribution" "$workdir/aqb.info" -exec touch -d "@$SOURCE_DATE_EPOCH" {} +
fi

echo "$distribution created."
if [[ $# -eq 0 ]]; then
    rm -f -- "$archive"
    (cd -- "$workdir" && "$lha" az "$archive" aqb.info aqb)
    echo "$archive created."
fi
