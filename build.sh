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
archs="${ARCHS:-native}"
version="${VERSION:-}"
trap 'rm -rf "$icon_work_dir"' EXIT

mkdir -p "$macos_dir" "$resources_dir" "$iconset_dir"
cp "$project_dir/Info.plist" "$contents_dir/Info.plist"

if [[ -n "$version" ]]; then
  /usr/libexec/PlistBuddy -c "Set :CFBundleShortVersionString $version" "$contents_dir/Info.plist"
  /usr/libexec/PlistBuddy -c "Set :CFBundleVersion $version" "$contents_dir/Info.plist"
fi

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

compile_swift() {
  local output="$1"
  shift
  xcrun swiftc \
    -O \
    "$@" \
    "$project_dir/Sources/main.swift" \
    -o "$output" \
    -framework AppKit \
    -framework ApplicationServices \
    -framework Carbon
}

case "$archs" in
  native)
    compile_swift "$macos_dir/abcz"
    ;;
  arm64|x86_64)
    compile_swift "$macos_dir/abcz" -target "${archs}-apple-macos13"
    ;;
  universal)
    compile_swift "$icon_work_dir/abcz-arm64" -target arm64-apple-macos13
    compile_swift "$icon_work_dir/abcz-x86_64" -target x86_64-apple-macos13
    lipo -create \
      "$icon_work_dir/abcz-arm64" \
      "$icon_work_dir/abcz-x86_64" \
      -output "$macos_dir/abcz"
    ;;
  *)
    echo "unsupported ARCHS=$archs (use native, universal, arm64, or x86_64)" >&2
    exit 2
    ;;
esac

codesign --force --deep --sign - "$app_dir"
echo "$app_dir"
