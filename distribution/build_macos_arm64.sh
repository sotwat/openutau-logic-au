#!/bin/sh
set -eu

repo=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
app=${OPENUTAU_APP:-/Applications/OpenUtau AU.app}
version=0.1.576-one-click.14
expected_app_sha=532348dd2f01f0945a051d7d5484a1db4c35061c27bc4e5a8bb6606eef465113
expected_release_app_sha=f884222706d0cacd6e3bdc75fd281d631d55955aec38ad8015c1f95842b6bb16
expected_dll_sha=daba751e75f94524d2f81f33e7b3aa1c8b83fc191db949baed998947e512c4a3
expected_core_sha=d6973a5ca8d15170f3d4c227050f8ac0926e0c36cc1316d65afd66a81de963ca
expected_axis_sha=3916c65a4a9d838496e2cedc9a9846c090e61998043bff637e35709ef2d09b31
name="OpenUtau-Logic-AU-${version}-macos-arm64"

case "${1:-}" in
    "") bundle_singers=true ;;
    --without-singers) bundle_singers=false; name="$name-without-singers" ;;
    *) echo "Usage: $0 [--without-singers]" >&2; exit 2 ;;
esac

test -d "$app" || { echo "OpenUtau app not found: $app" >&2; exit 1; }
actual_app_sha=$(shasum -a 256 "$app/Contents/MacOS/OpenUtau" | awk '{print $1}')
test "$actual_app_sha" = "$expected_app_sha" ||
test "$actual_app_sha" = "$expected_release_app_sha" || {
    echo "Expected the verified OpenUtau AU $version (arm64); found a different executable." >&2
    exit 1
}
actual_dll_sha=$(shasum -a 256 "$app/Contents/MacOS/OpenUtau.dll" | awk '{print $1}')
test "$actual_dll_sha" = "$expected_dll_sha" || {
    echo "Expected the verified OpenUtau AU $version (arm64); found a different OpenUtau.dll." >&2
    exit 1
}
actual_core_sha=$(shasum -a 256 "$app/Contents/MacOS/OpenUtau.Core.dll" | awk '{print $1}')
test "$actual_core_sha" = "$expected_core_sha" || { echo "Vocal-technique core hash mismatch." >&2; exit 1; }
actual_axis_sha=$(shasum -a 256 "$app/Contents/MacOS/libOpenUtauPinchAxis.dylib" | awk '{print $1}')
test "$actual_axis_sha" = "$expected_axis_sha" || { echo "Pinch-axis helper hash mismatch." >&2; exit 1; }
(
    cd "$app/Contents/Resources/AutoTuning"
    shasum -a 256 -c "$repo/distribution/autotuning.sha256"
)
cmp "$repo/autotune/run.sh" "$app/Contents/Resources/AutoTuning/run.sh"
cmp "$repo/autotune/enu.py" "$app/Contents/Resources/AutoTuning/enu.py"
test "$(uname -m)" = arm64 || { echo 'Build on Apple Silicon.' >&2; exit 1; }

cmake -S "$repo" -B "$repo/build" -DCMAKE_BUILD_TYPE=Release
cmake --build "$repo/build" --target openutau-vst-bridge_auv2 openutau-bridge-relay -j 8
test "$(lipo -archs "$repo/build/assets/OpenUtau Bridge.component/Contents/MacOS/OpenUtau Bridge")" = arm64
test "$(lipo -archs "$repo/build/openutau-bridge-relay")" = arm64

mkdir -p "$repo/dist"
staging_root=$(mktemp -d "$repo/dist/.stage.XXXXXX")
trap 'rm -rf "$staging_root"' EXIT
stage="$staging_root/$name"
setup="$stage/セットアップ.app"
resources="$setup/Contents/Resources"
mkdir -p "$resources/payload" "$setup/Contents/MacOS"
cat > "$setup/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>moe.kakaru.openutau-logic-setup</string>
<key>CFBundleName</key><string>OpenUtau Logic Setup</string>
<key>CFBundleDisplayName</key><string>セットアップ</string>
<key>CFBundleExecutable</key><string>Setup</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>1.0.0</string>
<key>CFBundleVersion</key><string>1</string>
<key>LSMinimumSystemVersion</key><string>11.0</string>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
PLIST
clang -fobjc-arc -fblocks -arch arm64 -mmacosx-version-min=11.0 -framework Cocoa \
    "$repo/distribution/setup_macos.m" -o "$setup/Contents/MacOS/Setup"
if "$bundle_singers"; then
    ds_archive=${TOKINE_DS_ARCHIVE:-"$repo/build/singers/HanazonoTokineDS-v1.4.0.zip"}
    utau_archive=${TOKINE_UTAU_ARCHIVE:-"$HOME/Downloads/花園トキネ_声色切替_A4-D4-A3_20260925.zip"}
    cp "$ds_archive" "$resources/payload/tokine-ds.zip"
    cp "$utau_archive" "$resources/payload/tokine-utau.zip"
    (cd "$resources/payload" && shasum -a 256 -c "$repo/distribution/singers.sha256")
fi
ditto "$app" "$resources/payload/OpenUtau.app"
python3 "$repo/scripts/configure_macos_documents.py" "$resources/payload/OpenUtau.app"
sh "$repo/scripts/bundle_chiaki.sh" "$resources/payload/OpenUtau.app" "${CHIAKI_ARCHIVE:-$repo/build/vocoders/chiaki.oudep}"
codesign --force --deep --sign - --timestamp=none "$resources/payload/OpenUtau.app"
ditto "$repo/build/assets/OpenUtau Bridge.component" "$resources/payload/OpenUtau Bridge.component"
ditto "$repo/build/openutau-bridge-relay" "$resources/payload/openutau-bridge-relay"
codesign --force --deep --sign - --timestamp=none "$resources/payload/OpenUtau Bridge.component"
codesign --force --sign - --timestamp=none "$resources/payload/openutau-bridge-relay"
codesign --verify --deep --strict "$resources/payload/OpenUtau Bridge.component"
codesign --verify --strict "$resources/payload/openutau-bridge-relay"

ditto "$repo/distribution/install_macos_arm64.sh" "$resources/install.sh"
ditto "$repo/distribution/OPENUTAU_LICENSE.txt" "$stage/OPENUTAU_LICENSE.txt"
ditto "$repo/LICENSE" "$stage/BRIDGE_LICENSE.txt"
ditto "$repo/distribution/README.md" "$stage/README.md"
(
    cd "$resources"
    shasum -a 256 'payload/OpenUtau.app/Contents/MacOS/OpenUtau' \
        'payload/OpenUtau.app/Contents/MacOS/OpenUtau.dll' \
        'payload/OpenUtau.app/Contents/MacOS/OpenUtau.Core.dll' \
        'payload/OpenUtau.app/Contents/MacOS/libOpenUtauPinchAxis.dylib' \
        'payload/OpenUtau.app/Contents/MacOS/openutau-register-files' \
        'payload/OpenUtau.app/Contents/Info.plist' \
        'payload/OpenUtau Bridge.component/Contents/MacOS/OpenUtau Bridge' \
        'payload/openutau-bridge-relay' > SHA256SUMS
    if "$bundle_singers"; then
        shasum -a 256 payload/tokine-ds.zip payload/tokine-utau.zip >> SHA256SUMS
    fi
    find payload/OpenUtau.app/Contents/Resources/AutoTuning -type f -print0 |
        xargs -0 shasum -a 256 >> SHA256SUMS
)
codesign --force --sign - --timestamp=none "$setup"
codesign --verify --deep --strict "$setup"
(cd "$stage" && shasum -a 256 "セットアップ.app/Contents/MacOS/Setup" > SETUP-SHA256.txt)
ditto -c -k --sequesterRsrc --keepParent "$stage" "$repo/dist/$name.zip"
shasum -a 256 "$repo/dist/$name.zip"
