#!/bin/zsh

set -euo pipefail

readonly SCRIPT_DIR="${0:A:h}"
readonly PROJECT_DIR="${SCRIPT_DIR:h}"
readonly PROJECT_NAME="PasteEasy"
readonly SCHEME_NAME="PasteEasy"
readonly APP_NAME="Paste Easy.app"
readonly INSTALL_DIR="/Applications"
readonly INSTALL_PATH="${INSTALL_DIR}/${APP_NAME}"
readonly DERIVED_DATA_DIR="/tmp/PasteEasyUpdate"
readonly APP_PATH="${DERIVED_DATA_DIR}/Build/Products/Release/${APP_NAME}"
readonly ENTITLEMENTS_PATH="${PROJECT_DIR}/PasteEasy/PasteEasy.entitlements"

print_step() {
    print ""
    print "==> $1"
}

fail() {
    print -u2 "错误：$1"
    exit 1
}

command -v xcodebuild >/dev/null 2>&1 || fail "找不到 xcodebuild，请先安装 Xcode。"
command -v codesign >/dev/null 2>&1 || fail "找不到 codesign。"
command -v ditto >/dev/null 2>&1 || fail "找不到 ditto。"

[[ -d "${PROJECT_DIR}/${PROJECT_NAME}.xcodeproj" ]] || fail "找不到 ${PROJECT_NAME}.xcodeproj。"
[[ -f "${ENTITLEMENTS_PATH}" ]] || fail "找不到签名配置：${ENTITLEMENTS_PATH}。"

cd "${PROJECT_DIR}"

print_step "退出正在运行的 ${APP_NAME}"
if pgrep -x "Paste Easy" >/dev/null 2>&1; then
    killall "Paste Easy" 2>/dev/null || true
fi

print_step "清理临时构建目录"
rm -rf "${DERIVED_DATA_DIR}"

print_step "构建 Release 双架构版本"
xcodebuild \
    -project "${PROJECT_NAME}.xcodeproj" \
    -scheme "${SCHEME_NAME}" \
    -configuration Release \
    -derivedDataPath "${DERIVED_DATA_DIR}" \
    ENABLE_DEBUG_DYLIB=NO \
    CODE_SIGNING_ALLOWED=NO \
    build

[[ -d "${APP_PATH}" ]] || fail "构建完成，但找不到应用：${APP_PATH}。"

print_step "添加本机 ad-hoc 签名"
codesign \
    --force \
    --deep \
    --sign - \
    --identifier com.eric.pasteeasy \
    --entitlements "${ENTITLEMENTS_PATH}" \
    "${APP_PATH}"

print_step "验证应用签名"
codesign --verify --deep --strict --verbose=2 "${APP_PATH}"

print_step "覆盖安装到 ${INSTALL_PATH}"
ditto "${APP_PATH}" "${INSTALL_PATH}"

print_step "删除临时构建目录，避免 Launchpad 出现重复图标"
rm -rf "${DERIVED_DATA_DIR}"

print_step "启动已安装版本"
open "${INSTALL_PATH}"

print ""
print "更新完成：${INSTALL_PATH}"
print "如果自动粘贴失效，请到“系统设置 > 隐私与安全性 > 辅助功能”重新确认 Paste Easy 权限。"
