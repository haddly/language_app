#!/usr/bin/env bash
# Builds the Android app from the HTML pages in the repository root.
#   ./build.sh          build dist/Deutsch-lernen.apk
#   ./build.sh install  build and install on a phone connected over USB
set -euo pipefail

cd "$(dirname "$0")"
SDK="${ANDROID_HOME:-$HOME/Library/Android/sdk}"
BUILD_TOOLS="$SDK/build-tools/35.0.0"
ANDROID_JAR="$SDK/platforms/android-35/android.jar"
PAGES=(Artikel-Trainer.html Idiom-Trainer.html german-idioms.html geolino-redewendungen-a-z.html)
KEYSTORE="signing/release.keystore"
KEYSTORE_PASS_FILE="signing/password.txt"
APK="dist/Deutsch-lernen.apk"

rm -rf build && mkdir -p build/assets build/gen build/classes dist

cp assets-src/index.html build/assets/
for page in "${PAGES[@]}"; do
  cp "../$page" build/assets/
done

"$BUILD_TOOLS/aapt2" compile --dir res -o build/res.zip
"$BUILD_TOOLS/aapt2" link -I "$ANDROID_JAR" --manifest AndroidManifest.xml -A build/assets \
  --java build/gen --version-code "$(date +%y%m%d%H)" --replace-version \
  -o build/unsigned.apk build/res.zip

javac -source 17 -target 17 -Xlint:-options -encoding UTF-8 -classpath "$ANDROID_JAR" -d build/classes \
  $(find src build/gen -name '*.java')
"$BUILD_TOOLS/d8" --release --min-api 24 --lib "$ANDROID_JAR" --output build $(find build/classes -name '*.class')
(cd build && zip -q unsigned.apk classes.dex)

# The same key must sign every build, or Android refuses the update (and a reinstall wipes your progress).
if [ ! -f "$KEYSTORE" ]; then
  mkdir -p signing
  openssl rand -base64 24 > "$KEYSTORE_PASS_FILE"
  keytool -genkeypair -keystore "$KEYSTORE" -storepass:file "$KEYSTORE_PASS_FILE" -alias app \
    -keyalg RSA -keysize 2048 -validity 36500 -dname "CN=Deutsch lernen" >/dev/null
fi

"$BUILD_TOOLS/zipalign" -p -f 4 build/unsigned.apk build/aligned.apk
"$BUILD_TOOLS/apksigner" sign --ks "$KEYSTORE" --ks-pass "file:$KEYSTORE_PASS_FILE" --ks-key-alias app --v4-signing-enabled false \
  --out "$APK" build/aligned.apk
"$BUILD_TOOLS/apksigner" verify "$APK"
echo "Built $APK"

if [ "${1:-}" = "install" ]; then
  "$SDK/platform-tools/adb" install -r "$APK"
fi
