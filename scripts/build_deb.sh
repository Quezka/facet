#!/usr/bin/env bash
# Wraps the Rust Facet binary (suite-rs crates/facet) into the `facet` .deb.
#   scripts/build_deb.sh <facet binary> <version> <out dir>
# Same layout as the Python builds (/opt/facet/Facet + /usr/bin/facet), so upgrades replace them in place and
# anything pointing at /opt/facet/Facet keeps working.
set -euo pipefail
bin=$1 version=$2 out=$3
here=$(cd "$(dirname "$0")/.." && pwd)
id=io.github.quezka.Facet
arch=$(dpkg --print-architecture)
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
install -Dm755 "$bin" "$stage/opt/facet/Facet"
mkdir -p "$stage/usr/bin"
ln -s /opt/facet/Facet "$stage/usr/bin/facet"
install -Dm644 "$here/packaging/$id.desktop" "$stage/usr/share/applications/$id.desktop"
install -Dm644 "$here/packaging/$id.metainfo.xml" "$stage/usr/share/metainfo/$id.metainfo.xml"
install -Dm644 "$here/packaging/$id.xml" "$stage/usr/share/mime/packages/$id.xml"
for svg in "$here"/packaging/icons/*.svg; do
  install -Dm644 "$svg" "$stage/usr/share/icons/hicolor/scalable/mimetypes/$(basename "$svg")"
done
install -Dm644 "$here/facet/assets/icon.svg" "$stage/usr/share/icons/hicolor/scalable/apps/$id.svg"
"$bin" --write-icon "$stage/icon.png"
install -Dm644 "$stage/icon.png" "$stage/usr/share/icons/hicolor/256x256/apps/$id.png"
rm "$stage/icon.png"
mkdir -p "$stage/usr/share/doc/facet"
cat > "$stage/usr/share/doc/facet/copyright" <<COPY
Format: https://www.debian.org/doc/packaging-manuals/copyright-format/1.0/
Upstream-Name: Facet
Source: https://github.com/Quezka/facet

Files: *
Copyright: $(date +%Y) Quezka <arsdom15@gmail.com>
License: GPL-3.0-or-later
 On Debian systems, the full text of the GNU General Public License version 3
 can be found in /usr/share/common-licenses/GPL-3.
COPY
size=$(du -sk "$stage/opt" "$stage/usr" | awk '{s+=$1} END {print s}')
mkdir -p "$stage/DEBIAN"
cat > "$stage/DEBIAN/control" <<CONTROL
Package: facet
Version: $version
Architecture: $arch
Maintainer: Quezka <arsdom15@gmail.com>
Installed-Size: $size
Depends: libc6, libxkbcommon0, libwayland-client0, libvulkan1 | libegl1, libdbus-1-3
Section: graphics
Priority: optional
Homepage: https://github.com/Quezka/facet
Description: a light 3D model viewer
 Facet opens STL, OBJ, PLY and 3MF models: turn them, cut them with a section
 plane, measure distances, angles and holes, and check a mesh before printing.
CONTROL
mkdir -p "$out"
dpkg-deb --root-owner-group -Zxz --build "$stage" "$out/facet_${version}_${arch}.deb"
