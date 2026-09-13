#!/bin/bash
#
# Kat Nekosby Was Here!
#
# SPDX-FileCopyrightText: 2016 The CyanogenMod Project
# SPDX-FileCopyrightText: 2017-2024 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

set -e

DEVICE=cancunn
VENDOR=motorola

# Stock firmware extraction source
STOCK_TREE="${HOME}/android/stock-tree-cancunn"

# Load extract_utils and do sanity checks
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
# Map blob dependency names to Soong module names
#
function lib_to_package_fixup() {
    lib_to_package_fixup_clang_rt_ubsan_standalone "$1" && return 0
    lib_to_package_fixup_proto_3_9_1 "$1" && return 0
    return 1
}


#
# Extraction options
#
CLEAN_VENDOR=true

KANG=
SECTION=
SRC=

while [ "${#}" -gt 0 ]; do
    case "${1}" in
        -n|--no-cleanup)
            CLEAN_VENDOR=false
            ;;

        -k|--kang)
            KANG="--kang"
            ;;

        -s|--section)
            SECTION="${2}"
            shift
            CLEAN_VENDOR=false
            ;;

        *)
            SRC="${1}"
            ;;
    esac

    shift
done


#
# Default source is stock-tree-cancunn
#
if [ -z "${SRC}" ]; then
    SRC="${STOCK_TREE}"
fi


if [ ! -d "${SRC}" ] && [ "${SRC}" != "adb" ]; then
    echo "ERROR: Source does not exist:"
    echo "  ${SRC}"
    exit 1
fi

function blob_fixup {
    case "$1" in

        vendor/lib/libtpa.so)
            [ "$2" = "" ] && return 0

            "${PATCHELF}" --replace-needed \
                "android.hardware.security.keymint-V1-ndk_platform.so" \
                "android.hardware.security.keymint-V1-ndk.so" \
                "${2}"

            if readelf -d "${2}" | grep -q "Shared library: \[libkeymint.so\]"; then
                "${PATCHELF}" --remove-needed \
                    "libkeymint.so" \
                    "${2}"
            fi
            ;;


        vendor/etc/init/android.hardware.neuralnetworks-shim-service-mtk.rc)
            [ "$2" = "" ] && return 0
            sed -i 's/start/enable/' "${2}"
            ;;


        vendor/etc/vintf/manifest/manifest_media_c2_V1_2_default.xml)
            [ "$2" = "" ] && return 0
            sed -i 's/1.1/1.2/' "${2}"
            ;;


        vendor/bin/hw/android.hardware.media.c2@1.2-mediatek \
        |vendor/bin/hw/android.hardware.media.c2@1.2-mediatek-64b)

            [ "$2" = "" ] && return 0

            "${PATCHELF}" --replace-needed \
                "libavservices_minijail_vendor.so" \
                "libavservices_minijail.so" \
                "${2}"

            grep -q "libstagefright_foundation-v33.so" "${2}" || \
                "${PATCHELF}" --add-needed \
                "libstagefright_foundation-v33.so" \
                "${2}"
            ;;


        vendor/bin/hw/android.hardware.security.keymint-service.trustonic)

            [ "$2" = "" ] && return 0

            "${PATCHELF}" --replace-needed \
                "android.hardware.security.keymint-V1-ndk_platform.so" \
                "android.hardware.security.keymint-V1-ndk.so" \
                "${2}"

            "${PATCHELF}" --replace-needed \
                "android.hardware.security.secureclock-V1-ndk_platform.so" \
                "android.hardware.security.secureclock-V1-ndk.so" \
                "${2}"

            "${PATCHELF}" --replace-needed \
                "android.hardware.security.sharedsecret-V1-ndk_platform.so" \
                "android.hardware.security.sharedsecret-V1-ndk.so" \
                "${2}"

            grep -q \
                "android.hardware.security.rkp-V1-ndk.so" "${2}" || \
                "${PATCHELF}" --add-needed \
                "android.hardware.security.rkp-V1-ndk.so" \
                "${2}"
            ;;


        # 09/12/26 18:00 Commented Section Out > Do any of these need libutils-v32
        # vendor/lib*/hw/mt6855/vendor.mediatek.hardware.pq@2.15-impl.so \
        # |vendor/lib64/mt6855/libmtkcam_stdutils.so \
        # |vendor/lib64/hw/mt6855/android.hardware.camera.provider@2.6-impl-mediatek.so \
        # |vendor/lib64/hw/android.hardware.thermal@2.0-impl.so)

            # [ "$2" = "" ] && return 0

            # "${PATCHELF}" --replace-needed \
                # "libutils.so" \
                # "libutils-v32.so" \
                # "${2}"
            # ;;


        vendor/lib64/mt6855/libmnl.so)

            [ "$2" = "" ] && return 0

            grep -q "libcutils.so" <(
                "${PATCHELF}" --print-needed "${2}"
            ) || \
                "${PATCHELF}" --add-needed \
                "libcutils.so" \
                "${2}"
            ;;


        vendor/lib*/hw/audio.primary.mediatek.so)

            [ "$2" = "" ] && return 0

            "${PATCHELF}" --replace-needed \
                "libutils.so" \
                "libutils-v32.so" \
                "${2}"

            grep -q "libstagefright_foundation-v33.so" "${2}" || \
                "${PATCHELF}" --add-needed \
                "libstagefright_foundation-v33.so" \
                "${2}"
            ;;


        vendor/bin/mnld \
        |vendor/lib64/hw/android.hardware.sensors@2.X-subhal-mediatek.so \
        |vendor/lib64/mt6855/libcam.utils.sensorprovider.so)

            [ "$2" = "" ] && return 0

            grep -q "libshim_sensors.so" "${2}" || \
                "${PATCHELF}" --add-needed \
                "libshim_sensors.so" \
                "${2}"
            ;;


        vendor/lib64/libwifi-hal-mtk.so)

            [ "$2" = "" ] && return 0

            "${PATCHELF}" --set-soname \
                "libwifi-hal-mtk.so" \
                "${2}"
            ;;


        vendor/lib*/libnir_neon_driver_ndk.mtk.vndk.so)

            [ "$2" = "" ] && return 0

            "${PATCHELF}" --set-soname \
                "libnir_neon_driver_ndk.mtk.vndk.so" \
                "${2}"
            ;;


        vendor/lib*/libspeech_enh_lib.so)

            [ "$2" = "" ] && return 0

            "${PATCHELF}" --set-soname \
                "libspeech_enh_lib.so" \
                "${2}"
            ;;


        vendor/lib64/libdlbdsservice.so \
        |vendor/lib64/libcodec2_soft_ddpdec.so \
        |vendor/lib*/soundfx/libswdap.so \
        |vendor/lib*/soundfx/libdlbvol.so \
        |vendor/lib64/libcodec2_soft_ac4dec.so)

            [ "$2" = "" ] && return 0

            grep -q "libstagefright_foundation-v33.so" "${2}" || \
                "${PATCHELF}" --add-needed \
                "libstagefright_foundation-v33.so" \
                "${2}"
            ;;
                vendor/etc/dolby/dax-default.xml)

            [ "$2" = "" ] && return 0

            sed -i \
                's|volume-leveler-enable value="true"|volume-leveler-enable value="false"|g' \
                "${2}"
            ;;


        vendor/lib64/libmtkcam_featurepolicy.so)

            [ "$2" = "" ] && return 0

            # evaluateCaptureConfiguration()

            printf '\x28\x02\x80\x52' | \
                dd of="${2}" bs=1 seek=$((0x3e828)) count=4 conv=notrunc

            printf '\x28\x02\x80\x52' | \
                dd of="${2}" bs=1 seek=$((0x3e8f4)) count=4 conv=notrunc
            ;;


        vendor/etc/init/android.hardware.bluetooth@1.1-service-mediatek.rc)

            [ "$2" = "" ] && return 0

            sed -i '/vts/Q' "${2}"
            ;;


        vendor/lib64/sensors.moto.so)

            [ "$2" = "" ] && return 0

            "${PATCHELF}" --replace-needed \
                "libutils.so" \
                "libutils-v32.so" \
                "${2}"
            ;;


        system_ext/lib64/libsource.so)

            [ "$2" = "" ] && return 0

            grep -q "libui_shim.so" "${2}" || \
                "${PATCHELF}" --add-needed \
                "libui_shim.so" \
                "${2}"
            ;;


        vendor/lib64/hw/android.hardware.gnss-impl-mediatek.so \
        |vendor/bin/hw/android.hardware.gnss-service.mediatek)

            [ "$2" = "" ] && return 0

            "${PATCHELF}" --replace-needed \
                "android.hardware.gnss-V1-ndk_platform.so" \
                "android.hardware.gnss-V1-ndk.so" \
                "${2}"
            ;;


        vendor/bin/hw/android.hardware.memtrack-service.mediatek)

            [ "$2" = "" ] && return 0

            "${PATCHELF}" --replace-needed \
                "android.hardware.memtrack-V1-ndk_platform.so" \
                "android.hardware.memtrack-V1-ndk.so" \
                "${2}"
            ;;


        vendor/lib64/android.hardware.power-service-mediatek.so)

            [ "$2" = "" ] && return 0

            "${PATCHELF}" --replace-needed \
                "android.hardware.power-V2-ndk_platform.so" \
                "android.hardware.power-V4-ndk.so" \
                "${2}"
            ;;


        vendor/lib/hw/gatekeeper.default.so)

            [ "$2" = "" ] && return 0

            "${PATCHELF}" --set-soname \
                "gatekeeper.default.so" \
                "${2}"
            ;;


        vendor/lib/hw/gatekeeper.trustonic.so)

            [ "$2" = "" ] && return 0

            "${PATCHELF}" --set-soname \
                "gatekeeper.trustonic.so" \
                "${2}"
            ;;


        vendor/lib64/mt6855/lib3a.flash.so \
        |vendor/lib64/mt6855/lib3a.sensors.color.so \
        |vendor/lib64/mt6855/lib3a.sensors.flicker.so \
        |vendor/lib64/lib3a.ae.pipe.so \
        |vendor/lib64/mt6855/lib3a.ae.stat.so)

            [ "$2" = "" ] && return 0

            if ! "${PATCHELF}" --print-needed "${2}" | grep -qx "liblog.so"; then
                "${PATCHELF}" --add-needed \
                    "liblog.so" \
                    "${2}"
            fi
            ;;


        #
        # MTK HWC needs LIBNATIVEWINDOW compatibility shim
        #
        vendor/lib64/hw/hwcomposer.mtk_common.so)

            [ "$2" = "" ] && return 0

            if ! "${PATCHELF}" --print-needed "${2}" | \
                grep -Fxq "libnativewindow_shim.so"; then

                "${PATCHELF}" --add-needed \
                    "libnativewindow_shim.so" \
                    "${2}"
            fi
            ;;

        #
        # MTK Vulkan needs missing LIBNATIVEWINDOW symbols
        #
        vendor/lib/hw/mt6855/vulkan.mtk.so)

            [ "$2" = "" ] && return 0

            if ! "${PATCHELF}" --print-needed "${2}" | \
                grep -Fxq "libnativewindow_shim.so"; then

                "${PATCHELF}" --add-needed \
                    "libnativewindow_shim.so" \
                    "${2}"
            fi

            if ! "${PATCHELF}" --print-needed "${2}" | \
                grep -Fxq "libc_aeabi_shim.so"; then

                "${PATCHELF}" --add-needed \
                "libc_aeabi_shim.so" \
                "${2}"
            fi
            ;;

        # lib64 vulkan shim
        vendor/lib64/hw/mt6855/vulkan.mtk.so)
            [ "$2" = "" ] && return 0

            if ! "${PATCHELF}" --print-needed "${2}" | \
                grep -Fxq "libnativewindow_shim.so"; then

                "${PATCHELF}" --add-needed \
                    "libnativewindow_shim.so" \
                    "${2}"
            fi
            ;;
        #
        # ARM EABI compatibility shim
        #
        # Old MTK/Moto blobs reference legacy ARM helper symbols:
        #   __aeabi_idiv
        #   __aeabi_uidiv
        #   __aeabi_d2ulz
        #
        # Inject shim dependency during extraction.
        #
        vendor/lib/libh264dec_*.ca7.so \
        |vendor/lib/libhevce_sb.ca7.android.so \
        |vendor/lib/libHEVCdec_sa.ca7.android.so \
        |vendor/lib/libvp8enc_sa.ca7.so \
        |vendor/lib/mt6855/libIMGegl.so \
        |vendor/lib/mt6855/lib3a.ae.so \
        |vendor/lib/mt6855/lib3a.awb.core.so \
        |vendor/lib/mt6855/libusc.so \
        |vendor/lib/mt6855/libsrv_um.so \
        |vendor/lib/mt6855/libgpudataproducer.so \
        |vendor/lib/hw/mt6855/gralloc.rogue.so \
        |vendor/lib/hw/mt6855/vulkan.mtk.so \
        |vendor/lib/egl/mt6855/libGLESv2_mtk.so \
        |vendor/lib/egl/mt6855/libGLESv1_CM_mtk.so \
        |vendor/lib/libvp9dec_sa.ca7.so \
        |vendor/lib/libh264enc_sa.ca7.so \
        |vendor/lib/libmp4enc_sa.ca7.so \
        |vendor/lib/libmp4enc_xa.ca7.so \
        |vendor/lib/libvp8dec_sa.ca7.so \
        |vendor/lib/libthha.so \
        |vendor/lib/libvcodec_oal.so)

            [ "$2" = "" ] && return 0

            if ! "${PATCHELF}" --print-needed "${2}" | \
                grep -Fxq "libc_aeabi_shim.so"; then

                "${PATCHELF}" --add-needed \
                    "libc_aeabi_shim.so" \
                    "${2}"
            fi
            ;;


        *)
            return 1
            ;;
    esac

    return 0
}


function blob_fixup_dry() {
    blob_fixup "$1" ""
}


#
# Initialize extraction helper
#
setup_vendor \
    "${DEVICE}" \
    "${VENDOR}" \
    "${ANDROID_ROOT}" \
    false \
    "${CLEAN_VENDOR}"


#
# Extract blobs
#
extract \
    "${MY_DIR}/proprietary-files.txt" \
    "${SRC}" \
    "${KANG}" \
    --section "${SECTION}"


echo
echo "======================================"
echo " Extraction complete"
echo " Source:"
echo "   ${SRC}"
echo
echo " Next step:"
echo "   ./setup-makefiles.sh"
echo "======================================"
"${MY_DIR}/setup-makefiles.sh"
