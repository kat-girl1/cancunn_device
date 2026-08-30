#!/bin/bash
#
# SPDX-FileCopyrightText: 2016 The CyanogenMod Project
# SPDX-FileCopyrightText: 2017-2024 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

#=========================================================
# Kat_Nekosby Was Here!
# Fucking Ch-Ch-Ch-Ch-Changes. Turn and face the screen.
# 23:42 08/22/26: Added import: "vendor/motorola/cancunn"
# 23:49 08/22/26: Changed import "device/motorola/cancunn"
# 00:29 08/23/26: Added import: "hardware/mediatek/libmtkperf_client"
# 13:46 08/23/26: Changed Import: "hardware/mediatek"
# 13:52 08/23/26: Re-added import: "hardware/mediatek/libmtkperf_client"
# 20:30 08/23/26: Commented out lib_android_keymaster...
# 21:19 08/23/26: Uncommented out lib_android_keymaster...
# 23:36 08/23/26: Updated Case Section for KeyMaster
#=========================================================

set -e

DEVICE=cancunn
VENDOR=motorola

# Load extract_utils and do some sanity checks
MY_DIR="${BASH_SOURCE%/*}"
if [[ ! -d "${MY_DIR}" ]]; then MY_DIR="${PWD}"; fi

ANDROID_ROOT="${MY_DIR}/../../.."

HELPER="${ANDROID_ROOT}/tools/extract-utils/extract_utils.sh"
if [ ! -f "${HELPER}" ]; then
    echo "Unable to find helper script at ${HELPER}"
    exit 1
fi
source "${HELPER}"

function vendor_imports() {
    cat <<EOF >>"$1"
        "vendor/motorola/cancunn-ims",
        "vendor/motorola/cancunn-motcamera",
        "device/motorola/cancunn",
        "hardware/mediatek",
        "hardware/mediatek/libmtkperf_client",
EOF
}

# Fix up libraries which have both system and vendor variants.
#
# AOSP provides these modules, but the stock Motorola vendor
# implementation must be treated as a distinct vendor dependency.
function lib_to_package_fixup_vendor_variants() {
    local LIB="$1"
    local PARTITION="$2"

    if [ "${PARTITION}" != "vendor" ]; then
        return 1
    fi

    case "${LIB}" in
        libkeymint)
            echo "libkeymint_vendor"
            return 0
            ;;
        lib_android_keymaster_keymint_utils)
            echo "lib_android_keymaster_keymint_utils_vendor"
            return 0
            ;;
        libkeymaster_messages)
            echo "libkeymaster_messages_vendor"
            return 0
            ;;
        libkeymaster_portable)
            echo "libkeymaster_portable_vendor"
            return 0
            ;;
        libpuresoftkeymasterdevice)
            echo "libpuresoftkeymasterdevice_vendor"
            return 0
            ;;
        *)
            return 1
            ;;
    esac
}

# Initialize the helper
setup_vendor "${DEVICE}" "${VENDOR}" "${ANDROID_ROOT}"

# Warning headers and guards
write_headers

function lib_to_package_fixup() {
    lib_to_package_fixup_clang_rt_ubsan_standalone "$1" ||
        lib_to_package_fixup_proto_3_9_1 "$1" ||
        lib_to_package_fixup_vendor_variants "$@" ||
        {
            case "$1" in
                libTBaseProvisioning)
                    return 0
                    ;;
                *)
                    return 1
                    ;;
            esac
        }
}

TARGET_ENABLE_CHECKELF=true
write_makefiles "${MY_DIR}/proprietary-files.txt" true

# Finish
write_footers
