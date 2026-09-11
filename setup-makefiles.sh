#!/bin/bash
#
# SPDX-FileCopyrightText: 2016 The CyanogenMod Project
# SPDX-FileCopyrightText: 2017-2024 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

#
# Kat Nekosby Was Here!
#
# setup-makefiles.sh
#
# Purpose:
#   Generate Android.bp / vendor makefiles from extracted proprietary blobs.
#
# This script does NOT modify binaries.
# Binary fixups belong in extract-files.sh.
#

set -e


DEVICE=cancunn
VENDOR=motorola


echo "======================================"
echo " Setting Up Makefiles, Kat!"
echo "======================================"

#
# Locate helper
#
MY_DIR="${BASH_SOURCE%/*}"

if [[ ! -d "${MY_DIR}" ]]; then
    MY_DIR="${PWD}"
fi


ANDROID_ROOT="${MY_DIR}/../../.."


HELPER="${ANDROID_ROOT}/tools/extract-utils/extract_utils.sh"


if [ ! -f "${HELPER}" ]; then
    echo "Unable to find helper script at ${HELPER}"
    exit 1
fi


source "${HELPER}"



#
# Additional Android.bp imports
#
function vendor_imports() {
    cat <<EOF >>"$1"
        "vendor/motorola/cancunn-ims",
        "vendor/motorola/cancunn-motcamera",
        "device/motorola/cancunn",
        "hardware/mediatek",
        "hardware/mediatek/libmtkperf_client",
EOF
}



#
# Fix generated libIMGegl module
#
# MediaTek Rogue GPU blobs require:
#
#   - both arm and arm64 variants
#   - soc_specific
#   - relative_install_path mt6855
#   - check_elf_files disabled
#
function fix_libIMGegl() {

    local BP="${ANDROID_ROOT}/vendor/motorola/cancunn/Android.bp"
    local TMP="${BP}.tmp"


    awk '
    BEGIN {
        found = 0
    }


    /^cc_prebuilt_library_shared \{/ {

        block = $0 "\n"

        while (getline) {

            block = block $0 "\n"

            if ($0 ~ /^}$/)
                break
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
                print "\t\t\tshared_libs: ["
                print "\t\t\t\t\"libsrv_um\","
                print "\t\t\t\t\"libPVRMtkutils\","
                print "\t\t\t\t\"libm\","
                print "\t\t\t\t\"libz\","
                print "\t\t\t\t\"libsync\","
                print "\t\t\t\t\"libged\","
                print "\t\t\t\t\"libgralloc_extra\","
                print "\t\t\t\t\"libhardware\","
                print "\t\t\t\t\"liblog\","
                print "\t\t\t\t\"libgpud\","
                print "\t\t\t\t\"libc\","
                print "\t\t\t],"
                print "\t\t},"


                print "\t\tandroid_arm64: {"
                print "\t\t\tsrcs: [\"proprietary/vendor/lib64/mt6855/libIMGegl.so\"],"
                print "\t\t\tshared_libs: ["
                print "\t\t\t\t\"libsrv_um\","
                print "\t\t\t\t\"libPVRMtkutils\","
                print "\t\t\t\t\"libm\","
                print "\t\t\t\t\"libz\","
                print "\t\t\t\t\"libsync\","
                print "\t\t\t\t\"libged\","
                print "\t\t\t\t\"libgralloc_extra\","
                print "\t\t\t\t\"libhardware\","
                print "\t\t\t\t\"liblog\","
                print "\t\t\t\t\"libgpud\","
                print "\t\t\t\t\"libc\","
                print "\t\t\t],"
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


    {
        print
    }

    ' "${BP}" > "${TMP}"


    mv "${TMP}" "${BP}"
}


#
# Initialize helper
#
setup_vendor \
    "${DEVICE}" \
    "${VENDOR}" \
    "${ANDROID_ROOT}"


#
# Write headers
#
write_headers



#
# Generate makefiles
#
TARGET_ENABLE_CHECKELF=true

write_makefiles \
    "${MY_DIR}/proprietary-files.txt" \
    true



#
# Apply generated Android.bp adjustments
#
fix_libIMGegl


#
# Footer
#
write_footers


echo
echo "======================================"
echo " Makefiles generated successfully"
echo "======================================"
