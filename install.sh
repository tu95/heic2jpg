#!/bin/bash
# Install / uninstall the native right-click service "HEIC转JPG".
#
#   ./install.sh          # build, install to ~/Applications, register service
#   ./install.sh uninstall
set -euo pipefail
cd "$(dirname "$0")"

APP_NAME=HEIC2JPG
BUNDLE_ID=com.local.heic2jpg
APP_DIR="$HOME/Applications/$APP_NAME.app"
AGENT_DIR="$HOME/Library/LaunchAgents"
AGENT_PLIST="$AGENT_DIR/$BUNDLE_ID.plist"
LSREGISTER="/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister"
PBS="/System/Library/CoreServices/pbs"

case "${1:-install}" in

  install)
    ./build.sh

    rm -rf "$APP_DIR"
    cp -R "build/$APP_NAME.app" "$APP_DIR"

    # Let LaunchServices know about the app so its service shows up.
    "$LSREGISTER" -f "$APP_DIR"
    "$PBS" -update 2>/dev/null || true

    # Clean up the resident-agent setup from older versions (if any).
    launchctl bootout "gui/$(id -u)" "$AGENT_PLIST" 2>/dev/null || true
    rm -f "$AGENT_PLIST"
    pkill -x "$APP_NAME" 2>/dev/null || true

    echo
    echo "✅ 安装完成（按需启动，无后台常驻）"
    echo "用法：在 Finder 中右键任意 HEIC 文件 → 快速操作 → HEIC转JPG"
    echo "转换后的 .jpg 与源文件同目录同名（源文件保留）。"
    echo "如果右键菜单里暂时没出现，注销重登一次即可。"
    ;;

  uninstall)
    launchctl bootout "gui/$(id -u)" "$AGENT_PLIST" 2>/dev/null || true
    rm -f "$AGENT_PLIST"
    rm -rf "$APP_DIR"
    "$LSREGISTER" -u "$APP_DIR" 2>/dev/null || true
    pkill -x "$APP_NAME" 2>/dev/null || true
    echo "已卸载 HEIC转JPG 服务"
    ;;

  *)
    echo "用法: ./install.sh [install|uninstall]"
    exit 1
    ;;
esac
