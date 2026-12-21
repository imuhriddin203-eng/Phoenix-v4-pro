#!/usr/bin/env bash
set -e

echo "=== 1. Phoenix Paket va API Kalitlarni Sozlash ==="
find . -name "build.gradle*" -exec sed -i \
  -e 's/it\.octogram\.android/uz.phoenix.messenger/g' \
  -e 's/applicationIdSuffix "\.beta"//g' {} +

# BuildVars.java ichiga Secrets'dan API_ID va API_HASH joylash
BUILD_VARS=$(find . -name "BuildVars.java" | head -n 1)
if [ -n "$BUILD_VARS" ]; then
  sed -i "s/public static int APP_ID = .*/public static int APP_ID = ${TELEGRAM_API_ID};/" "$BUILD_VARS"
  sed -i "s/public static String APP_HASH = .*/public static String APP_HASH = \"${TELEGRAM_API_HASH}\";/" "$BUILD_VARS"
fi

# google-services.json ni barcha ehtimoliy paket nomlari bilan yaratish
cat << 'EOF' > TMessagesProj_App/google-services.json
{
  "project_info": {
    "project_number": "100000000000",
    "project_id": "phoenix-messenger",
    "storage_bucket": "phoenix-messenger.appspot.com"
  },
  "client": [
    {
      "client_info": {
        "mobilesdk_app_id": "1:100000000000:android:1111111111111111",
        "android_client_info": { "package_name": "uz.phoenix.messenger" }
      },
      "api_key": [{ "current_key": "AIzaSyDummyKeyForPhoenixBuild1234567890" }]
    },
    {
      "client_info": {
        "mobilesdk_app_id": "1:100000000000:android:2222222222222222",
        "android_client_info": { "package_name": "uz.phoenix.messenger.beta" }
      },
      "api_key": [{ "current_key": "AIzaSyDummyKeyForPhoenixBuild1234567890" }]
    },
    {
      "client_info": {
        "mobilesdk_app_id": "1:100000000000:android:3333333333333333",
        "android_client_info": { "package_name": "it.octogram.android" }
      },
      "api_key": [{ "current_key": "AIzaSyDummyKeyForPhoenixBuild1234567890" }]
    },
    {
      "client_info": {
        "mobilesdk_app_id": "1:100000000000:android:4444444444444444",
        "android_client_info": { "package_name": "it.octogram.android.beta" }
      },
      "api_key": [{ "current_key": "AIzaSyDummyKeyForPhoenixBuild1234567890" }]
    }
  ],
  "configuration_version": "1"
}
EOF

echo "=== 2. Barcha Asos Nomlarni Phoenix ga O'zgartirish ==="
find TMessagesProj/src/main/res -name "strings.xml" -exec sed -i \
  -e 's/>OctoGram</>Phoenix</g' \
  -e 's/>Telegram</>Phoenix</g' \
  -e 's/OctoGram/Phoenix/g' \
  -e 's/Telegram X/Phoenix/g' {} +

echo "=== 3. Phoenix Ikonkasini Barcha O'lchamlarga Kesib Joylash ==="
if [ -f "phoenix_logo.png" ]; then
  for dir in TMessagesProj/src/main/res/mipmap-*; do
    case "$dir" in
      *mdpi) SIZE=48 ;;
      *hdpi) SIZE=72 ;;
      *xhdpi) SIZE=96 ;;
      *xxhdpi) SIZE=144 ;;
      *xxxhdpi) SIZE=192 ;;
      *) SIZE=192 ;;
    esac
    convert phoenix_logo.png -resize "${SIZE}x${SIZE}" "$dir/ic_launcher.png"
    convert phoenix_logo.png -resize "${SIZE}x${SIZE}" "$dir/ic_launcher_round.png"
  done
  for fg in $(find TMessagesProj/src/main/res -name "ic_launcher_foreground.png"); do
    convert phoenix_logo.png -resize 432x432 "$fg"
  done
fi

echo "=== 4. Crystal Liquid Glass Temasini Integratsiya Qilish ==="
mkdir -p TMessagesProj/src/main/assets
cp PhoenixGlass.attheme TMessagesProj/src/main/assets/PhoenixGlass.attheme

THEME_JAVA=$(find TMessagesProj/src/main/java -name "Theme.java" | head -n 1)
if [ -n "$THEME_JAVA" ]; then
  sed -i 's/0xff17212b/0xff040A0E/gI' "$THEME_JAVA"
  sed -i 's/0xff0e1621/0xff071318/gI' "$THEME_JAVA"
  sed -i 's/0xff2b5278/0xff00A844/gI' "$THEME_JAVA"
  sed -i 's/0xff5288c1/0xff00FF66/gI' "$THEME_JAVA"
  sed -i 's/0xff64b5ef/0xff00FF66/gI' "$THEME_JAVA"
fi

echo "=== Phoenix Patch Muvaffaqiyatli Tugadi! ==="
