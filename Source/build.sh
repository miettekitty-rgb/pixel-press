set -e
cd "$(dirname "$0")"
a="../像素编辑部.app/Contents"
mkdir -p "$a/MacOS" "$a/Resources"
cp index.html "$a/Resources/"
echo '<plist version="1.0"><dict><key>CFBundleExecutable</key><string>Studio</string><key>CFBundleIdentifier</key><string>app.pixelpress.studio</string><key>CFBundlePackageType</key><string>APPL</string><key>CFBundleName</key><string>像素编辑部</string></dict></plist>' > "$a/Info.plist"
swiftc -module-cache-path "${TMPDIR}/PixelSwift" main.swift -o "$a/MacOS/Studio"
codesign --force -s - "../像素编辑部.app"
