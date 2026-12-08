#!/bin/zsh
# 사용법:
#   ./build.sh               앱 빌드 (build/Maccordion.app)
#   ./build.sh run           빌드 후 실행
#   ./build.sh release       배포용 zip (dist/Maccordion-<버전>.zip, Apple Silicon 전용: 뚜껑 각도 센서가 있는 맥북만 지원)
#   ./build.sh test          Core 자체 테스트
#   ./build.sh logo          Resources/LogoSource.png → Logo.png(투명 배경) → AppIcon.icns
#   ./build.sh angle         뚜껑 각도 실시간 확인 (M1 도구)
#   ./build.sh angle --csv   각도를 CSV로 출력 (녹화용: ./build.sh angle --csv > samples.csv)
set -euo pipefail
cd "$(dirname "$0")"

VERSION="${VERSION:-0.2.0}"
BUNDLE_ID="${BUNDLE_ID:-app.maccordion.mac}"
TARGET="$(uname -m)-apple-macos14"
CORE=(Sources/Core/**/*.swift)
APP=build/Maccordion.app
mkdir -p .build

build_app() {
    rm -rf "$APP"
    mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
    # iCloud가 동기화하며 소스 파일을 건드리면 swiftc가 "modified during the build"로 멈추므로,
    # 소스를 iCloud 밖으로 복사해서 컴파일한다.
    local src="$HOME/Library/Caches/Maccordion-build/src"
    rm -rf "$src"
    mkdir -p "$src"
    rsync -a Sources Vendor "$src/"
    swiftc -O -target "$TARGET" -module-name Maccordion \
        "$src"/Sources/Core/**/*.swift "$src"/Sources/App/*.swift "$src"/Vendor/LighthouseSDK/*.swift \
        -o "$APP/Contents/MacOS/Maccordion"
    cp Resources/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"
    cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key><string>Maccordion</string>
    <key>CFBundleIconFile</key><string>AppIcon</string>
    <key>CFBundleIdentifier</key><string>$BUNDLE_ID</string>
    <key>CFBundleName</key><string>맥코디언</string>
    <key>CFBundleDisplayName</key><string>맥코디언</string>
    <key>CFBundlePackageType</key><string>APPL</string>
    <key>CFBundleShortVersionString</key><string>$VERSION</string>
    <key>CFBundleVersion</key><string>2</string>
    <key>LSMinimumSystemVersion</key><string>14.0</string>
    <key>NSHighResolutionCapable</key><true/>
</dict>
</plist>
PLIST
    xattr -cr "$APP"
    codesign --force --sign - "$APP" >/dev/null
    echo "빌드 완료: $APP"
}

make_logo() {
    swiftc -O Tools/remove_background.swift -o .build/remove_background
    swiftc -O Tools/make_icon.swift -o .build/make_icon
    .build/remove_background Resources/LogoSource.png Resources/Logo.png
    .build/make_icon Resources/Logo.png .build/icon_1024.png
    local set=.build/AppIcon.iconset
    rm -rf $set && mkdir -p $set
    for s in 16 32 128 256 512; do
        sips -z $s $s .build/icon_1024.png --out $set/icon_${s}x${s}.png >/dev/null
        sips -z $((s * 2)) $((s * 2)) .build/icon_1024.png --out $set/icon_${s}x${s}@2x.png >/dev/null
    done
    iconutil -c icns $set -o Resources/AppIcon.icns
    echo "로고 완료: Resources/Logo.png, Resources/AppIcon.icns"
}

case "${1:-}" in
    logo)
        make_logo
        ;;
    test)
        swiftc -O -target "$TARGET" "${CORE[@]}" Tests/main.swift -o .build/selftest
        exec .build/selftest
        ;;
    angle)
        swiftc -O -target "$TARGET" "${CORE[@]}" Sources/Tools/lidangle/main.swift -o .build/lidangle
        shift
        exec .build/lidangle "$@"
        ;;
    release)
        TARGET="arm64-apple-macos14"
        # iCloud 폴더 안에서는 서명 직전에 확장 속성이 다시 붙어 실패할 수 있어서, 바깥 임시 폴더에 만든다
        STAGE="$(mktemp -d)"
        trap 'rm -rf "$STAGE"' EXIT
        APP="$STAGE/Maccordion.app"
        build_app
        codesign --verify --strict "$STAGE/Maccordion.app"
        mkdir -p dist
        ZIP="dist/Maccordion-$VERSION.zip"
        rm -f "$ZIP"
        ditto -c -k --keepParent "$STAGE/Maccordion.app" "$ZIP"
        echo "배포 파일: $ZIP"
        shasum -a 256 "$ZIP"
        ;;
    run)
        build_app
        open "$APP"
        ;;
    "")
        build_app
        ;;
    *)
        echo "사용법: ./build.sh [run | test | logo | angle [--csv]]"
        exit 1
        ;;
esac
