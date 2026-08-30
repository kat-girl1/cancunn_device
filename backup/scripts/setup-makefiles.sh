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
# 19:03 08/25/26: Take out _vendor setups
# 20:51 08/27/26: Update lib_to_package_fixup() for libTBaseProvisioning
# 21:11 08/27/26: Revert lib_to_package_fixup()
# 22:39 08/28/26: Updated lib_to_package_fixup >> libc_bootstrap
# 23:00 08/28/26: Turns out the libc_bootstrap t'weren't an issue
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

# Initialize the helper
setup_vendor "${DEVICE}" "${VENDOR}" "${ANDROID_ROOT}"

# Warning headers and guards
write_headers

function lib_to_package_fixup() {
    lib_to_package_fixup_clang_rt_ubsan_standalone "$1" ||
        lib_to_package_fixup_proto_3_9_1 "$1"
}

function fix_libIMGegl() {
    local BP="${ANDROID_ROOT}/vendor/motorola/cancunn/Android.bp"
    local TMP="${BP}.tmp"

    awk '
    BEGIN { found = 0 }

    /^cc_prebuilt_library_shared \{/ {
        block = $0 "\n"
        while (getline) {
            block = block $0 "\n"
            if ($0 ~ /^}$/) break
        }

        if (block ~ /name: "libIMGegl"/) {
            found++

            if (found == 1) {
                print "cc_prebuilt_library_shared {"
                print "\tname: \"libIMGegl\","
                print "\towner: \"motorola\","
                print "\tstrip: {"
                print "\t\tnone: true,"
                print "\t},"
                print "\ttarget: {"
                print "\t\tandroid_arm: {"
                print "\t\t\tsrcs: [\"proprietary/vendor/lib/mt6855/libIMGegl.so\"],"
                print "\t\t\tshared_libs: [\"libsrv_um\", \"libPVRMtkutils\", \"libm\", \"libz\", \"libsync\", \"libged\", \"libgralloc_extra\", \"libhardware\", \"liblog\", \"libgpud\", \"libc\", ],"
                print "\t\t},"
                print "\t\tandroid_arm64: {"
                print "\t\t\tsrcs: [\"proprietary/vendor/lib64/mt6855/libIMGegl.so\"],"
                print "\t\t\tshared_libs: [\"libsrv_um\", \"libPVRMtkutils\", \"libm\", \"libz\", \"libsync\", \"libged\", \"libgralloc_extra\", \"libhardware\", \"liblog\", \"libgpud\", \"libc\", ],"
                print "\t\t},"
                print "\t},"
                print "\tcompile_multilib: \"both\","
                print "\tcheck_elf_files: false,"
                print "\trelative_install_path: \"mt6855\","
                print "\tprefer: true,"
                print "\tsoc_specific: true,"
                print "}"
            }

            next
        }

        printf "%s", block
        next
    }

    { print }
    ' "$BP" > "$TMP"

    mv "$TMP" "$BP"
}

TARGET_ENABLE_CHECKELF=true
write_makefiles "${MY_DIR}/proprietary-files.txt" true

fix_libIMGegl

# Finish
write_footers

echo "===== Makefiles have been setup. Yay!! ====="
