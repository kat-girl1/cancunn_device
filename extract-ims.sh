#!/bin/bash

STOCK=~/android/stock-tree-cancunn
OUT=~/android/device/motorola/cancunn/proprietary-files-ims.txt

cat > "$OUT" <<EOF
# IMS / VoLTE / Video Telephony
EOF

find "$STOCK" \
\( \
-name "*ims*" -o \
-name "*Ims*" -o \
-name "*volte*" -o \
-name "*rcs*" -o \
-name "*vt*" -o \
-name "*videotelephony*" \
\) \
-type f \
| grep -v -E '\.(odex|vdex|art)$' \
| sed "s#$STOCK/##" \
>> "$OUT"

sort -u "$OUT" -o "$OUT"

echo "Generated:"
echo "$OUT"
wc -l "$OUT"
