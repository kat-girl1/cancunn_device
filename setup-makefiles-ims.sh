
#!/bin/bash
#
# SPDX-FileCopyrightText: 2016 The CyanogenMod Project
# SPDX-FileCopyrightText: 2017-2024 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

set -e

DEVICE=cancunn-ims
VENDOR=motorola

# Load extract_utils and do some sanity checks
MY_DIR="${BASH_SOURCE%/*}"
if [[ ! -d "${MY_DIR}" ]]; then MY_DIR="${PWD}"; fi

ANDROID_ROOT="${MY_DIR}/../../.."

HELPER="${ANDROID_ROOT}/tools/extract-utils-legacy/extract_utils.sh"
if [ ! -f "${HELPER}" ]; then
    echo "Unable to find helper script at ${HELPER}"
    exit 1
fi
source "${HELPER}"

function lib_to_package_fixup_vendor_variants() {
    if [ "$2" != "vendor" ]; then
        return 1
    fi

    case "$1" in
        vendor.mediatek.hardware.videotelephony@1.0)
            echo "${1}_vendor"
            ;;
        *)
            return 1
            ;;
    esac
}

function lib_to_package_fixup() {
    lib_to_package_fixup_clang_rt_ubsan_standalone "$1" ||
        lib_to_package_fixup_proto_3_9_1 "$1" ||
        lib_to_package_fixup_vendor_variants "$@"
}

function vendor_imports() {
    cat <<EOF >>"$1"
        "vendor/motorola/cancunn",
EOF
}

# Initialize the helper
setup_vendor "${DEVICE}" "${VENDOR}" "${ANDROID_ROOT}"

# Warning headers and guards
write_headers

TARGET_ENABLE_CHECKELF=true

write_makefiles "${MY_DIR}/proprietary-files-ims.txt" true

# Generated Android.bp
IMS_BP="${ANDROID_ROOT}/vendor/motorola/${DEVICE}/Android.bp"

#
# Fix ArcSoft shared libraries that extract-utils incorrectly
# generates as android_app_import modules because they are located
# underneath priv-app directories.
#
function fix_arcsoft_library() {
    local MODULE="$1"
    local LIB="$2"
    local PARTITION="$3"
    local SUBDIR="$4"

    local OLD_BLOCK
    local NEW_BLOCK

    OLD_BLOCK=$(cat <<EOF
android_app_import {
	name: "${MODULE}",
	owner: "${VENDOR}",
	apk: "proprietary/${PARTITION}/${SUBDIR}/${LIB}",
	certificate: "platform",
	dex_preopt: {
		enabled: false,
	},
	privileged: true,
	${PARTITION}_specific: true,
}
EOF
)

    NEW_BLOCK=$(cat <<EOF
cc_prebuilt_library_shared {
	name: "${MODULE}",
	owner: "${VENDOR}",
	strip: {
		none: true,
	},
	target: {
		android_arm64: {
			srcs: ["proprietary/${PARTITION}/${SUBDIR}/${LIB}"],
		},
	},
	compile_multilib: "64",
	check_elf_files: false,
}
EOF
)

    python3 - "$IMS_BP" "$OLD_BLOCK" "$NEW_BLOCK" <<'PY'
import sys

path = sys.argv[1]
old = sys.argv[2]
new = sys.argv[3]

with open(path, "r", encoding="utf-8") as f:
    data = f.read()

if old not in data:
    print(
        "ERROR: expected generated ArcSoft android_app_import "
        "block was not found."
    )
    sys.exit(1)

data = data.replace(old, new, 1)

with open(path, "w", encoding="utf-8") as f:
    f.write(data)
PY
}

fix_arcsoft_library \
    "libarcsoft-lib" \
    "libarcsoft-lib.so" \
    "product" \
    "priv-app/MotoFaceUnlockArcSoft/lib/arm64"

fix_arcsoft_library \
    "libarcsoft_faceid" \
    "libarcsoft_faceid.so" \
    "product" \
    "priv-app/MotoFaceUnlockArcSoft/lib/arm64"

fix_arcsoft_library \
    "libarcsoft_aec_luma_calc_bm" \
    "libarcsoft_aec_luma_calc_bm.so" \
    "system_ext" \
    "priv-app/CQATest/lib/arm64"

fix_arcsoft_library \
    "libarcsoft_aec_luma_calculation" \
    "libarcsoft_aec_luma_calculation.so" \
    "system_ext" \
    "priv-app/CQATest/lib/arm64"

# Finish
write_footers
