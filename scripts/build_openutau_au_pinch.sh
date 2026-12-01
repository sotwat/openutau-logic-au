#!/bin/sh
set -eu

repo=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
source_dir=${OPENUTAU_SOURCE:?Set OPENUTAU_SOURCE to a checkout of OpenUtau 0.1.576.}
official_app=${OPENUTAU_OFFICIAL_APP:-/Applications/OpenUtau.app}
output_app=${OPENUTAU_PINCH_APP:?Set OPENUTAU_PINCH_APP to a new .app path.}
dotnet=${DOTNET:-dotnet}
patch="$repo/patches/openutau-piano-roll-pinch-0.1.576.patch"

if [[ ! -d "$official_app" && -d "/Applications/OpenUtau AU.app" ]]; then
    official_app="/Applications/OpenUtau AU.app"
fi

test "$(uname -m)" = arm64 || { echo 'Build on Apple Silicon.' >&2; exit 1; }
test "$(git -C "$source_dir" rev-parse HEAD)" = bc194b6fe4897427a73066390b286e11205fd10f || {
    echo 'Expected official OpenUtau 0.1.576 source.' >&2
    exit 1
}
test ! -e "$output_app" || { echo "Output already exists: $output_app" >&2; exit 1; }
official_hash=$(shasum -a 256 "$official_app/Contents/MacOS/OpenUtau.dll" | awk '{print $1}')
test "$official_hash" = fd81ab35c3691715da0feaa8308dd534552df79e1e48ed012a95ea5add644855 || \
test "$official_hash" = 4a74a2357a16d34f1da2ceedefd71b312ad25307aacb19b076dcb455ae9b5e68 || \
test "$official_hash" = 4e0d79277bd042561ada984b177d9c65f35703b6890c923a19e335db59cb2400 || \
test "$official_hash" = 1b3fa0bf68160970f6f83d3233efdca52269538ff7c9780cedb0688de3125875 || \
test "$official_hash" = 622343e85d8728445b990ce4053b1883f471f25d263f8b0f82340151614b5451 || \
test "$official_hash" = e44e2c12cf4686668a06153d4d191397a935b1598fed50bda9161aadb6d42e6c || \
test "$official_hash" = 721d280152da239995f4b5fcee4f734ae7ab31de2c4c358d8d5e3dfcf0c8a147 || \
test "$official_hash" = 7e02c12ad8746464dc44ab1bd84b3644d0d4835fc88c68a8c3c4d97392f3b20c || \
test "$official_hash" = 776f6f024570b3569c5a4049080451f706c923272819ed5bf67b84bc72ef6ea3 || \
test "$official_hash" = 6cd1778d136f9fb58e6c05fda0e84abdca0527b4a765a08a662e90fabb5285a2 || \
test "$official_hash" = d782462ac40fdec5bc4c203e22952798d98f94ea42eef864ac4284aa1861b7b8 || \
test "$official_hash" = d977ed29622347b1def191d9f238dad1de85a13671bcc228273d8d76a3b3870f || \
test "$official_hash" = 5bd2f3649105154c0f2fcf6cfa9ef5303362078aea371d4d2761ba5dcdc40365 || \
test "$official_hash" = 9374fd22464424c4c998e9c754eba2da61d49f7872c3450608df0ef80578079e || {
    echo 'Expected official or current OpenUtau AU 0.1.576 app.' >&2
    exit 1
}

if git -C "$source_dir" apply --check "$patch" 2>/dev/null; then
    git -C "$source_dir" apply "$patch"
elif ! git -C "$source_dir" apply --reverse --check "$patch" 2>/dev/null; then
    echo 'Source differs from the expected patch state.' >&2
    exit 1
fi

guide_patch="$repo/patches/openutau-logic-guide-0.1.576.patch"
if git -C "$source_dir" apply --check "$guide_patch" 2>/dev/null; then
    git -C "$source_dir" apply "$guide_patch"
elif ! git -C "$source_dir" apply --reverse --check "$guide_patch" 2>/dev/null; then
    echo 'Source differs from the expected Logic guide patch state.' >&2
    exit 1
fi

shortcut_patch="$repo/patches/openutau-keyboard-shortcuts-0.1.576.patch"
if git -C "$source_dir" apply --check "$shortcut_patch" 2>/dev/null; then
    git -C "$source_dir" apply "$shortcut_patch"
elif ! git -C "$source_dir" apply --reverse --check "$shortcut_patch" 2>/dev/null; then
    echo 'Source differs from the expected keyboard shortcuts patch state.' >&2
    exit 1
fi

lyrics_patch="$repo/patches/openutau-direct-lyrics-0.1.576.patch"
if git -C "$source_dir" apply --check "$lyrics_patch" 2>/dev/null; then
    git -C "$source_dir" apply "$lyrics_patch"
elif ! git -C "$source_dir" apply --reverse --check "$lyrics_patch" 2>/dev/null; then
    echo 'Source differs from the expected direct lyrics patch state.' >&2
    exit 1
fi

technique_patch="$repo/patches/openutau-vocal-techniques-0.1.576.patch"
if git -C "$source_dir" apply --check "$technique_patch" 2>/dev/null; then
    git -C "$source_dir" apply "$technique_patch"
elif ! git -C "$source_dir" apply --reverse --check "$technique_patch" 2>/dev/null; then
    echo 'Source differs from the expected vocal techniques patch state.' >&2
    exit 1
fi

preview_patch="$repo/patches/openutau-note-move-preview-0.1.576.patch"
if git -C "$source_dir" apply --check "$preview_patch" 2>/dev/null; then
    git -C "$source_dir" apply "$preview_patch"
elif ! git -C "$source_dir" apply --reverse --check "$preview_patch" 2>/dev/null; then
    echo 'Source differs from the expected note move preview patch state.' >&2
    exit 1
fi

gain_patch="$repo/patches/openutau-note-gain-0.1.576.patch"
if git -C "$source_dir" apply --check "$gain_patch" 2>/dev/null; then
    git -C "$source_dir" apply "$gain_patch"
elif ! git -C "$source_dir" apply --reverse --check "$gain_patch" 2>/dev/null; then
    echo 'Source differs from the expected note gain patch state.' >&2
    exit 1
fi

untuned_patch="$repo/patches/openutau-untuned-ust-0.1.576.patch"
if git -C "$source_dir" apply --check "$untuned_patch" 2>/dev/null; then
    git -C "$source_dir" apply "$untuned_patch"
elif ! git -C "$source_dir" apply --reverse --check "$untuned_patch" 2>/dev/null; then
    echo 'Source differs from the expected untuned UST export patch state.' >&2
    exit 1
fi

finder_patch="$repo/patches/openutau-finder-open-0.1.576.patch"
if git -C "$source_dir" apply --check "$finder_patch" 2>/dev/null; then
    git -C "$source_dir" apply "$finder_patch"
elif ! git -C "$source_dir" apply --reverse --check "$finder_patch" 2>/dev/null; then
    echo 'Source differs from the expected Finder activation patch state.' >&2
    exit 1
fi

track_pinch_patch="$repo/patches/openutau-track-pinch-0.1.576.patch"
if git -C "$source_dir" apply --check "$track_pinch_patch" 2>/dev/null; then
    git -C "$source_dir" apply "$track_pinch_patch"
elif ! git -C "$source_dir" apply --reverse --check "$track_pinch_patch" 2>/dev/null; then
    echo 'Source differs from the expected track pinch patch state.' >&2
    exit 1
fi

autotune_patch="$repo/patches/openutau-autotuning-0.1.576.patch"
if git -C "$source_dir" apply --check "$autotune_patch" 2>/dev/null; then
    git -C "$source_dir" apply "$autotune_patch"
elif ! git -C "$source_dir" apply --reverse --check "$autotune_patch" 2>/dev/null; then
    echo 'Source differs from the expected automatic tuning patch state.' >&2
    exit 1
fi

pinch_axis_lock_patch="$repo/patches/openutau-pinch-axis-lock-0.1.576.patch"
if git -C "$source_dir" apply --check "$pinch_axis_lock_patch" 2>/dev/null; then
    git -C "$source_dir" apply "$pinch_axis_lock_patch"
elif ! git -C "$source_dir" apply --reverse --check "$pinch_axis_lock_patch" 2>/dev/null; then
    echo 'Source differs from the expected pinch axis lock patch state.' >&2
    exit 1
fi

audio_pitch_patch="$repo/patches/openutau-audio-pitch-transfer-0.1.576.patch"
if git -C "$source_dir" apply --check "$audio_pitch_patch" 2>/dev/null; then
    git -C "$source_dir" apply "$audio_pitch_patch"
elif ! git -C "$source_dir" apply --reverse --check "$audio_pitch_patch" 2>/dev/null; then
    echo 'Source differs from the expected audio pitch transfer patch state.' >&2
    exit 1
fi

utauv_pitch_patch="$repo/patches/openutau-utauv-autopitch-0.1.576.patch"
if git -C "$source_dir" apply --check "$utauv_pitch_patch" 2>/dev/null; then
    git -C "$source_dir" apply "$utauv_pitch_patch"
elif ! git -C "$source_dir" apply --reverse --check "$utauv_pitch_patch" 2>/dev/null; then
    echo 'Source differs from the expected UtauV Auto Pitch patch state.' >&2
    exit 1
fi

coeiroink_patch="$repo/patches/openutau-coeiroink-0.1.576.patch"
if git -C "$source_dir" apply --check "$coeiroink_patch" 2>/dev/null; then
    git -C "$source_dir" apply "$coeiroink_patch"
elif ! git -C "$source_dir" apply --reverse --check "$coeiroink_patch" 2>/dev/null; then
    echo 'Source differs from the expected COEIROINK patch state.' >&2
    exit 1
fi

restraint_patch="$repo/patches/openutau-autopitch-restraint-0.1.576.patch"
if git -C "$source_dir" apply --check "$restraint_patch" 2>/dev/null; then
    git -C "$source_dir" apply "$restraint_patch"
elif ! git -C "$source_dir" apply --reverse --check "$restraint_patch" 2>/dev/null; then
    echo 'Source differs from the expected Auto Pitch restraint patch state.' >&2
    exit 1
fi

cache_recovery_patch="$repo/patches/openutau-diffsinger-cache-recovery-0.1.576.patch"
if git -C "$source_dir" apply --check "$cache_recovery_patch" 2>/dev/null; then
    git -C "$source_dir" apply "$cache_recovery_patch"
elif ! git -C "$source_dir" apply --reverse --check "$cache_recovery_patch" 2>/dev/null; then
    echo 'Source differs from the expected DiffSinger cache recovery patch state.' >&2
    exit 1
fi

discovery_patch="$repo/patches/openutau-logic-discovery-menus-0.1.576.patch"
if git -C "$source_dir" apply --ignore-space-change --check "$discovery_patch" 2>/dev/null; then
    git -C "$source_dir" apply --ignore-space-change "$discovery_patch"
elif ! git -C "$source_dir" apply --ignore-space-change --reverse --check "$discovery_patch" 2>/dev/null; then
    echo 'Unexpected DAW discovery or piano roll menu source.' >&2
    exit 1
fi

vocoder_patch="$repo/patches/openutau-vocoder-menu-0.1.576.patch"
if git -C "$source_dir" apply --ignore-space-change --check "$vocoder_patch"; then
    git -C "$source_dir" apply --ignore-space-change "$vocoder_patch"
else
    git -C "$source_dir" apply --ignore-space-change --reverse --check "$vocoder_patch"
fi

# Keep the bundled XML signature implementation on the fixed NuGet line.
# The official 0.1.576 source resolves 10.0.11, which is affected by the
# current NuGet advisories; apply this reproducible build-time override after
# the feature patches and before restore/build.
core_project="$source_dir/OpenUtau.Core/OpenUtau.Core.csproj"
if grep -q 'System.Security.Cryptography.Xml" Version="10.0.11"' "$core_project"; then
    sed -i '' 's/System.Security.Cryptography.Xml" Version="10.0.11"/System.Security.Cryptography.Xml" Version="10.0.13"/' "$core_project"
elif ! grep -q 'System.Security.Cryptography.Xml" Version="10.0.13"' "$core_project"; then
    echo 'OpenUtau.Core.csproj has an unexpected System.Security.Cryptography.Xml version.' >&2
    exit 1
fi

(
    cd "$source_dir"
    "$dotnet" publish OpenUtau -c Release -r osx-arm64 --self-contained true -m:1 \
        -p:Version=0.1.576 -p:AssemblyVersion=0.1.576 -p:FileVersion=0.1.576 \
        -p:RuntimeFrameworkVersion=10.0.13 \
        -v:quiet
)

ditto "$official_app" "$output_app"
ditto "$source_dir/OpenUtau/bin/Release/net10.0/osx-arm64/publish/." \
    "$output_app/Contents/MacOS/"
clang -dynamiclib -fobjc-arc -fblocks -framework AppKit -arch arm64 -mmacosx-version-min=12.0 \
    ${OPENUTAU_PINCH_DEBUG:+-DOPENUTAU_PINCH_DEBUG} \
    "$repo/native/openutau_pinch_axis.m" \
    -o "$output_app/Contents/MacOS/libOpenUtauPinchAxis.dylib"
python3 "$repo/scripts/configure_macos_documents.py" "$output_app"
"$repo/scripts/stage_macos_autotuning.sh" "$output_app"
clang -fobjc-arc -framework AppKit -framework CoreServices -arch arm64 -mmacosx-version-min=12.0 \
    "$repo/native/openutau_file_associations.m" -o "$output_app/Contents/MacOS/openutau-register-files"
codesign --force --deep --sign - "$output_app"
codesign --verify --deep --strict "$output_app"
echo "Built $output_app"
