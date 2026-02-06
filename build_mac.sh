#!/bin/bash
# Build CookieForge cho macOS (M1 / Intel) → file .app + .dmg
# Cách dùng:
#   ./build_mac.sh           # build cho chip hiện tại (M1 → arm64, Intel → x86_64)

set -e
cd "$(dirname "$0")"

# Tránh lỗi "macOS 26 or later required, have instead 16" khi chạy app 
export MACOSX_DEPLOYMENT_TARGET=12.0

# Ưu tiên Python từ python.org để Tcl/Tk ổn định hơn cho GUI CustomTkinter 
if [ -x "/Library/Frameworks/Python.framework/Versions/Current/bin/python3" ]; then
  PYTHON="/Library/Frameworks/Python.framework/Versions/Current/bin/python3"
  echo "Dùng Python: $PYTHON"
else
  PYTHON="python3"
fi

# Cài đặt các thư viện cần thiết trước khi build
echo "Đang kiểm tra và cài đặt thư viện..."
$PYTHON -m pip install pyinstaller customtkinter tkinterdnd2 selenium webdriver-manager

APP_NAME="CookieForge"
ARCH="${ARCH:-$(uname -m)}"
if [ "$ARCH" = "arm64" ]; then
  SUFFIX="arm64"
elif [ "$ARCH" = "x86_64" ] || [ "$ARCH" = "i386" ]; then
  SUFFIX="x86_64"
else
  SUFFIX="$ARCH"
fi
DMG_NAME="CookieForge-${SUFFIX}.dmg"

echo "=== Build $APP_NAME cho $ARCH ==="
echo ""

# Build .app bằng PyInstaller (onedir = .app bundle trên macOS) 
# Loại bỏ tiktok_scraper_core và thêm cookie_forge_core vào hidden-import
$PYTHON -m PyInstaller --noconfirm \
  --onedir \
  --windowed \
  --name "$APP_NAME" \
  --collect-all customtkinter \
  --collect-data customtkinter \
  --collect-all tkinterdnd2 \
  --hidden-import cookie_forge_core \
  --hidden-import tkinterdnd2 \
  --hidden-import _tkinter \
  cookie_forge_gui.py

APP_PATH="dist/${APP_NAME}.app"
if [ ! -d "$APP_PATH" ]; then
  echo "Lỗi: Không thấy $APP_PATH"
  exit 1
fi

echo ""
echo "=== Tạo file .dmg ==="
# Xóa .dmg cũ nếu có 
rm -f "dist/$DMG_NAME"
hdiutil create -volname "$APP_NAME" \
  -srcfolder "$APP_PATH" \
  -ov -format UDZO \
  "dist/$DMG_NAME"

echo ""
echo "Xong. File .dmg: dist/$DMG_NAME"
echo "Đưa file đó vào Releases (nhớ ghi rõ M1 hay Intel trong tên)."
echo ""