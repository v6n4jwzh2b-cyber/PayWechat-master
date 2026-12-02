#!/usr/bin/env bash
# 把 TLChat 打包成可被 TrollStore（巨魔）安装的 IPA。
# 必须在 macOS 上运行，需要 Xcode 和 CocoaPods。
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

APP_NAME="TLChat"
IPA_NAME="${IPA_NAME:-PayChat-TrollStore.ipa}"
BUNDLE_ID="${BUNDLE_ID:-com.paychat.trollstore}"
MIN_IOS="${MIN_IOS:-14.0}"
CONFIGURATION="${CONFIGURATION:-Release}"
BUILD_DIR="$ROOT_DIR/build/trollstore"
ARCHIVE_PATH="$BUILD_DIR/$APP_NAME.xcarchive"
PAYLOAD_DIR="$BUILD_DIR/Payload"
IPA_PATH="$BUILD_DIR/$IPA_NAME"

if [[ "$(uname -s)" != "Darwin" ]]; then
    echo "错误：此脚本必须在 macOS 上运行（需要 Xcode）。当前系统：$(uname -s)" >&2
    exit 1
fi

if ! command -v xcodebuild >/dev/null 2>&1; then
    echo "错误：未找到 xcodebuild，请安装 Xcode 后执行：sudo xcode-select -s /Applications/Xcode.app" >&2
    exit 1
fi

if ! command -v pod >/dev/null 2>&1; then
    echo "错误：未找到 CocoaPods，请先执行：sudo gem install cocoapods --no-document" >&2
    exit 1
fi

echo "==> 1/5 安装依赖"
if ! pod install --project-directory="$ROOT_DIR"; then
    echo "pod install 失败，尝试更新索引后重试..."
    pod install --project-directory="$ROOT_DIR" --repo-update
fi

echo "==> 2/5 清理旧产物"
rm -rf "$BUILD_DIR"
mkdir -p "$PAYLOAD_DIR"

echo "==> 3/5 build archive (configuration=${CONFIGURATION}, min iOS=${MIN_IOS}, unsigned)"
BUILD_LOG="$BUILD_DIR/xcodebuild.log"
set +e
xcodebuild \
    -workspace "$ROOT_DIR/TLChat.xcworkspace" \
    -scheme "$APP_NAME" \
    -configuration "$CONFIGURATION" \
    -destination 'generic/platform=iOS' \
    -archivePath "$ARCHIVE_PATH" \
    CLANG_ENABLE_MODULES=NO \
    CODE_SIGNING_ALLOWED=NO \
    CODE_SIGNING_REQUIRED=NO \
    CODE_SIGN_IDENTITY= \
    PRODUCT_BUNDLE_IDENTIFIER="$BUNDLE_ID" \
    IPHONEOS_DEPLOYMENT_TARGET="$MIN_IOS" \
    OTHER_LDFLAGS='$(inherited) -framework AddressBook -framework AddressBookUI -framework CoreData -framework CoreGraphics -framework QuartzCore -framework SystemConfiguration -framework MobileCoreServices -framework Security -framework AudioToolbox -framework AVFoundation -framework MapKit -framework CoreLocation -framework ImageIO -framework MediaPlayer -framework CoreMedia -framework CoreVideo -lz -lsqlite3' \
    archive 2>&1 | tee "$BUILD_LOG"
BUILD_STATUS=${PIPESTATUS[0]}
set -e

if [ "$BUILD_STATUS" -ne 0 ]; then
    echo ""
    echo "==> 编译失败，关键 error 行："
    grep -nE "error:|fatal error:" "$BUILD_LOG" | head -80 || true
    echo ""
    echo "==> 错误上下文（前 5 行 / 后 10 行）："
    grep -nE -B5 -A10 "error:|fatal error:" "$BUILD_LOG" | head -300 || true
    if [ -n "${GITHUB_STEP_SUMMARY:-}" ]; then
        {
            echo "### xcodebuild 编译错误"
            echo '```text'
            grep -nE -B5 -A10 "error:|fatal error:" "$BUILD_LOG" | head -300 || true
            echo '```'
        } >> "$GITHUB_STEP_SUMMARY"
    fi
    # 同时把前 10 条 error 写进 Actions 页面顶部的 Annotations，打开页面就能看到
    if [ -n "${GITHUB_ACTIONS:-}" ]; then
        grep -nE "error:|fatal error:" "$BUILD_LOG" | grep -v "^.*xcodebuild: error: " | head -10 | while IFS= read -r line; do
            msg="${line//%/%25}"
            msg="${msg//$'\r'/%0D}"
            msg="${msg//$'\n'/%0A}"
            msg="${msg//::/:}"
            echo "::error title=xcodebuild 编译错误::${msg}"
        done || true
    fi
    exit "$BUILD_STATUS"
fi

echo "==> 4/5 打包 IPA"
cp -R "$ARCHIVE_PATH/Products/Applications/$APP_NAME.app" "$PAYLOAD_DIR/$APP_NAME.app"

# TrollStore 安装时会自动重签名；有 ldid 时先做一次 fakesign，兼容性更好。
if command -v ldid >/dev/null 2>&1; then
    echo "使用 ldid 进行 fakesign"
    ldid -S "$PAYLOAD_DIR/$APP_NAME.app/$APP_NAME"
fi

(cd "$BUILD_DIR" && zip -qry "$IPA_PATH" Payload)

echo "==> 5/5 校验产物"
unzip -t "$IPA_PATH" >/dev/null

echo ""
echo "打包完成：$IPA_PATH"
echo "文件大小：$(du -h "$IPA_PATH" | cut -f1)"
echo "Bundle ID：$BUNDLE_ID"
echo "安装方式：把 IPA 传到 iPhone，用 TrollStore 打开并选择 Install。"
echo "也可使用巨魔 URL Scheme： apple-magnifier://install?url=<IPA直链>"
