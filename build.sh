#!/bin/zsh
set -euo pipefail

project_dir="${0:A:h}"
app_dir="$project_dir/dist/abcz.app"
contents_dir="$app_dir/Contents"
macos_dir="$contents_dir/MacOS"
resources_dir="$contents_dir/Resources"
icon_source="$project_dir/Assets/AppIcon-1024.png"
icon_work_dir="$(mktemp -d)"
iconset_dir="$icon_work_dir/AppIcon.iconset"
icns_builder="$icon_work_dir/make_icns"
trap 'rm -rf "$icon_work_dir"' EXIT

mkdir -p "$macos_dir" "$resources_dir" "$iconset_dir"
cp "$project_dir/Info.plist" "$contents_dir/Info.plist"

make_icon() {
  local size="$1"
  local filename="$2"
  sips -z "$size" "$size" "$icon_source" --out "$iconset_dir/$filename" >/dev/null
}

make_icon 16 icon_16x16.png
make_icon 32 icon_16x16@2x.png
make_icon 32 icon_32x32.png
make_icon 64 icon_32x32@2x.png
make_icon 128 icon_128x128.png
make_icon 256 icon_128x128@2x.png
make_icon 256 icon_256x256.png
make_icon 512 icon_256x256@2x.png
make_icon 512 icon_512x512.png
make_icon 1024 icon_512x512@2x.png
xcrun clang -O2 "$project_dir/Tools/make_icns.c" -o "$icns_builder"
"$icns_builder" "$resources_dir/AppIcon.icns" \
  icp4 "$iconset_dir/icon_16x16.png" \
  icp5 "$iconset_dir/icon_32x32.png" \
  icp6 "$iconset_dir/icon_32x32@2x.png" \
  ic07 "$iconset_dir/icon_128x128.png" \
  ic08 "$iconset_dir/icon_256x256.png" \
  ic09 "$iconset_dir/icon_512x512.png" \
  ic10 "$iconset_dir/icon_512x512@2x.png"

xcrun swiftc \
  -O \
  "$project_dir/Sources/main.swift" \
  -o "$macos_dir/abcz" \
  -framework AppKit \
  -framework ApplicationServices \
  -framework Carbon

codesign --force --deep --sign - "$app_dir"
echo "$app_dir"
