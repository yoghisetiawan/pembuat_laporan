#!/bin/bash
# Membangun APK bertanda tangan. Jalankan dari folder android-app:  ./build.sh
# Prasyarat: JDK 17 + Android SDK (lihat ~/.bubblewrap/config.json) dan signing.properties.
set -euo pipefail
cd "$(dirname "$0")"
export BUBBLEWRAP_KEYSTORE_PASSWORD=$(grep '^storePassword=' signing.properties | cut -d= -f2)
export BUBBLEWRAP_KEY_PASSWORD=$(grep '^keyPassword=' signing.properties | cut -d= -f2)

npx -y @bubblewrap/cli@latest update --skipVersionUpgrade < /dev/null

# CATATAN: twa-manifest.json harus memakai "enableSiteSettingsShortcut": true. Bila false,
# manifest tidak mendeklarasikan ManageDataLauncherActivity padahal kode pustaka tetap
# memanggilnya, dan aplikasi crash saat dibuka ("Component class ... does not exist").
# Minify/R8 juga dimatikan sebagai pengaman: R8 pernah menyamarkan nama kelas pustaka.
# 'bubblewrap update' menimpa build.gradle, jadi patch ini dijalankan setelahnya.
sed -i '' 's/minifyEnabled true/minifyEnabled false/' app/build.gradle
grep -n "minifyEnabled" app/build.gradle

npx -y @bubblewrap/cli@latest build --skipPwaValidation < /dev/null
echo "Selesai: $(pwd)/app-release-signed.apk"
