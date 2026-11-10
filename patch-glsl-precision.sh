#!/bin/bash

# Swap GLSL "mediump" -> "highp  " so dynamic lighting, dynamic shadows
# and deep shadows will render correctly on mobile GPUs

INPUT="${1:?input apk required}"
OUTPUT="${2:-${INPUT%.apk}_patched.apk}"

unzip -o $INPUT 'lib/**' -d apk_so

perl -pi -e 's/mediump/highp  /g' apk_so/lib/*/libCore.so

cp $INPUT repacked.apk
cd apk_so

if command -v zip >/dev/null 2>&1; then
    zip -r -X ../repacked.apk lib/*/libCore.so
else
    7z u -tzip ../repacked.apk "lib/*/libCore.so"
fi

cd ..
zipalign -f -p 4 repacked.apk aligned.apk

if command -v apksigner >/dev/null 2>&1; then
    APKSIGNER=apksigner
else
    APKSIGNER=apksigner.bat
fi
"$APKSIGNER" sign --ks ./certs/android_certificate.p12 --ks-pass env:KS_PASS --out $OUTPUT aligned.apk

rm repacked.apk
rm aligned.apk
rm -rf apk_so
