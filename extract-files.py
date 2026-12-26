#!/usr/bin/env -S PYTHONPATH=../../../tools/extract-utils python3
#
# Kat_Nekosby Was Here!
# 09/12/26 21:37 > Begin conversion from shell to python extraction
# 09/13/26 21:26 > Removed second addition of araebi_shim for vulkan 32
# 09/13/26 21:33 > Added vendor/lib/libh264dec_se.ca7.so to aerabi_shim
# 09/16/26 20:36 > Removed libIMGegl.so from aerabi_shim
# 09/19/26 15:34 > Removed from libutils-v32 'vendor/lib64/hw/mt6855/android.hardware.camera.provider@2.6-impl-mediatek.so',
# 09/19/26 19:03 > Removed Sensors from libshim_sensors.so fixup
# 09/19/26 21:08 > Added new sensor fixup
# 09/23/26 22:53 > Added libutils-v32 to mtkfusionrild (match Evolution-X cancunf)
# 09/26/26 19:42 > Removed replace libutils with libutils-v32 from 5 fixups
# 09/26/26 21:39 > Testing libutils-v34 for PQ
# 09/26/26 22:45 > Bring back v32 fixes
# 09/27/26 16:46 > Try libutils-v34 for PQ again, replaced libsensorndkbridge.so to android.hardware.sensors@1.0-convert-shared.so
# 09/28/26 22:00 > Disable libutils fixup
# 09/28/26 23:13 > Restore libutils fixup to -v31
# 09/28/26 23:49 > Set Everything to libutils-v31? Cause why the fuck not?!
# 09/29/26 19:12 > The build used to boot to system when everything was v32
# 09/29/26 23:20 > Comment out ril v32 fixup. Try for boot!
# 10/03/26 00:41 > mtkfuionrild needs v32 fixup in A16, not 14-15
#
# Convert to Android 15
# 10/06/26 19:41 > Welcome to the new age
# 10/06/26 21:31 > Add 'hardware/motorola' to imports
# 10/07/26 00:22 > Shim camera
# 10/07/26 > Consolidate device, IMS, and MotoCamera extraction
# 10/10/26 16:53 > Shim libsysenv.so
# 10/11/26 11:59 > Adjust shim for hwcomposer
#
# Camera Bring Up
# 12/25/2026 18:29 
#
# SPDX-FileCopyrightText: 2024 The LineageOS Project
# SPDX-License-Identifier: Apache-2.0
#

from extract_utils.fixups_blob import (
    BlobFixupCtx,
    File,
    blob_fixup,
    blob_fixups_user_type,
)
from extract_utils.fixups_lib import (
    lib_fixups,
    lib_fixups_user_type,
)
from extract_utils.main import (
    ExtractUtils,
    ExtractUtilsModule,
)
from extract_utils.tools import (
    patchelf_version_path_map,
)
from extract_utils.utils import (
    remove_dir_contents,
    run_cmd,
)

import re
import subprocess
import shutil
from pathlib import Path


#
# Namespace imports
#
namespace_imports = [
    'hardware/mediatek',
    'hardware/mediatek/libmtkperf_client',
    'vendor/motorola/cancunn-ims',
    'vendor/motorola/cancunn-motcamera',
    'device/motorola/cancunn',
    'hardware/motorola',
]


#
# Existing lib fixups
#
lib_fixups: lib_fixups_user_type = {
    **lib_fixups,
}


#
# IMS lib fixups
#
# The legacy IMS extractor mapped:
#
#   vendor.mediatek.hardware.videotelephony@1.0
#       -> vendor.mediatek.hardware.videotelephony@1.0_vendor
#
# This preserves that behavior using the native Python extract-utils API.
#
def lib_fixup_videotelephony(
    lib: str,
    *args,
    **kwargs,
):
    if lib == 'vendor.mediatek.hardware.videotelephony@1.0':
        return f'{lib}_vendor'

    return lib


ims_lib_fixups: lib_fixups_user_type = {
    **lib_fixups,
    'vendor.mediatek.hardware.videotelephony@1.0':
        lib_fixup_videotelephony,
}


#
# Custom blob fixup helpers
#

def remove_needed_if_present(
    lib: str,
    ctx: BlobFixupCtx,
    file: File,
    file_path: str,
    *args,
    **kwargs,
):
    needed = run_cmd([
        patchelf_version_path_map['0_9'],
        '--print-needed',
        file_path,
    ])

    if f'{lib}' in needed.splitlines():
        run_cmd([
            patchelf_version_path_map['0_9'],
            '--remove-needed',
            lib,
            file_path,
        ])


def remove_vts_lines(
    ctx: BlobFixupCtx,
    file: File,
    file_path: str,
    *args,
    **kwargs,
):
    with open(file_path, 'r', encoding='utf-8') as f:
        lines = f.readlines()

    output = []

    for line in lines:
        if 'vts' in line:
            break
        output.append(line)

    with open(file_path, 'w', encoding='utf-8') as f:
        f.writelines(output)


def patch_libmtkcam_featurepolicy(
    ctx: BlobFixupCtx,
    file: File,
    file_path: str,
    *args,
    **kwargs,
):
    with open(file_path, 'rb+') as f:
        f.seek(0x3e828)
        f.write(b'\x28\x02\x80\x52')

        f.seek(0x3e8f4)
        f.write(b'\x28\x02\x80\x52')

def patch_libmtk_ril(
    ctx: BlobFixupCtx,
    file: File,
    file_path: str,
    *args,
    **kwargs,
):
    with open(file_path, 'rb+') as f:
        # Patch 1: 0x32ce98: cbz x4, 0x32ceec (a40200b4) -> b 0x32ceec (15000014)
        f.seek(0x32ce98)
        orig1 = f.read(4)
        assert orig1 == b'\xa4\x02\x00\xb4', f'Unexpected bytes at 0x32ce98: {orig1.hex()}'
        f.seek(0x32ce98)
        f.write(b'\x15\x00\x00\x14')

        # Patch 2: 0x32cee8: cbnz x4, 0x32ce9c (a4fdffb5) -> nop (1f2003d5)
        f.seek(0x32cee8)
        orig2 = f.read(4)
        assert orig2 == b'\xa4\xfd\xff\xb5', f'Unexpected bytes at 0x32cee8: {orig2.hex()}'
        f.seek(0x32cee8)
        f.write(b'\x1f\x20\x03\xd5')

#
# Main device blob fixups
#
blob_fixups: blob_fixups_user_type = {

    #
    # KeyMint
    #
    'vendor/lib/libtpa.so':
        blob_fixup()
        .replace_needed(
            'android.hardware.security.keymint-V1-ndk_platform.so',
            'android.hardware.security.keymint-V1-ndk.so',
        )
        .call(remove_needed_if_present, 'libkeymint.so'),


    #
    # Neural Networks shim service
    #
    'vendor/etc/init/android.hardware.neuralnetworks-shim-service-mtk.rc':
        blob_fixup()
        .regex_replace(r'start', 'enable'),


    #
    # Media C2 manifest
    #
    'vendor/etc/vintf/manifest/manifest_media_c2_V1_2_default.xml':
        blob_fixup()
        .regex_replace(r'1\.1', '1.2'),


    #
    # Media C2 service
    #
    (
        'vendor/bin/hw/android.hardware.media.c2@1.2-mediatek',
        'vendor/bin/hw/android.hardware.media.c2@1.2-mediatek-64b',
    ):
        blob_fixup()
        .replace_needed(
            'libavservices_minijail_vendor.so',
            'libavservices_minijail.so',
        )
        .add_needed('libstagefright_foundation-v33.so'),


    #
    # Trustonic KeyMint
    #
    'vendor/bin/hw/android.hardware.security.keymint-service.trustonic':
        blob_fixup()
        .replace_needed(
            'android.hardware.security.keymint-V1-ndk_platform.so',
            'android.hardware.security.keymint-V1-ndk.so',
        )
        .replace_needed(
            'android.hardware.security.secureclock-V1-ndk_platform.so',
            'android.hardware.security.secureclock-V1-ndk.so',
        )
        .replace_needed(
            'android.hardware.security.sharedsecret-V1-ndk_platform.so',
            'android.hardware.security.sharedsecret-V1-ndk.so',
        )
        .add_needed('android.hardware.security.rkp-V1-ndk.so'),


    #
    # MediaTek MNL
    #
    'vendor/lib64/mt6855/libmnl.so':
        blob_fixup()
        .add_needed('libcutils.so'),


    #
    # MediaTek audio
    #
    (
        'vendor/lib/hw/audio.primary.mediatek.so',
        'vendor/lib64/hw/audio.primary.mediatek.so',
    ):
        blob_fixup()
        .replace_needed('libutils.so', 'libutils-v32.so')
        .add_needed('libstagefright_foundation-v33.so'),


    #
    # WiFi HAL SONAME
    #
    'vendor/lib64/libwifi-hal-mtk.so':
        blob_fixup()
        .fix_soname(),


    #
    # NIR driver SONAME
    #
    (
        'vendor/lib/libnir_neon_driver_ndk.mtk.vndk.so',
        'vendor/lib64/libnir_neon_driver_ndk.mtk.vndk.so',
    ):
        blob_fixup()
        .fix_soname(),


    #
    # Speech enhancement SONAME
    #
    (
        'vendor/lib/libspeech_enh_lib.so',
        'vendor/lib64/libspeech_enh_lib.so',
    ):
        blob_fixup()
        .fix_soname(),


    #
    # Dolby / codec dependencies
    #
    (
        'vendor/lib64/libdlbdsservice.so',
        'vendor/lib64/libcodec2_soft_ddpdec.so',
        'vendor/lib/soundfx/libswdap.so',
        'vendor/lib64/soundfx/libswdap.so',
        'vendor/lib/soundfx/libdlbvol.so',
        'vendor/lib64/soundfx/libdlbvol.so',
        'vendor/lib64/libcodec2_soft_ac4dec.so',
    ):
        blob_fixup()
        .add_needed('libstagefright_foundation-v33.so'),


    #
    # Dolby configuration
    #
    'vendor/etc/dolby/dax-default.xml':
        blob_fixup()
        .regex_replace(
            r'volume-leveler-enable value="true"',
            'volume-leveler-enable value="false"',
        ),


    #
    # Bluetooth
    #
    'vendor/etc/init/android.hardware.bluetooth@1.1-service-mediatek.rc':
        blob_fixup()
        .call(remove_vts_lines),


    #
    # Sensors / camera compatibility
    #
    (
        'vendor/lib64/hw/sensors.moto.so',
    ):
        blob_fixup()
        .replace_needed('libutils.so', 'libutils-v32.so'),


    (
        'vendor/bin/mnld',
        'vendor/lib64/hw/android.hardware.sensors@2.X-subhal-mediatek.so',
        'vendor/lib64/mt6855/libcam.utils.sensorprovider.so',
    ):
        blob_fixup()
        .add_needed('android.hardware.sensors@1.0-convert-shared.so'),


    #
    # system_ext source library
    #
    'system_ext/lib64/libsource.so':
        blob_fixup()
        .add_needed('libui_shim.so'),


    #
    # GNSS
    #
    (
        'vendor/lib64/hw/android.hardware.gnss-impl-mediatek.so',
        'vendor/bin/hw/android.hardware.gnss-service.mediatek',
    ):
        blob_fixup()
        .replace_needed(
            'android.hardware.gnss-V1-ndk_platform.so',
            'android.hardware.gnss-V1-ndk.so',
        ),


    #
    # Memtrack
    #
    'vendor/bin/hw/android.hardware.memtrack-service.mediatek':
        blob_fixup()
        .replace_needed(
            'android.hardware.memtrack-V1-ndk_platform.so',
            'android.hardware.memtrack-V1-ndk.so',
        ),


    #
    # Gatekeeper
    #
    'vendor/lib/hw/gatekeeper.default.so':
        blob_fixup()
        .fix_soname(),

    'vendor/lib/hw/gatekeeper.trustonic.so':
        blob_fixup()
        .fix_soname(),


    #
    # 3A libraries
    #
    (
        'vendor/lib64/mt6855/lib3a.flash.so',
        'vendor/lib64/mt6855/lib3a.sensors.color.so',
        'vendor/lib64/mt6855/lib3a.sensors.flicker.so',
        'vendor/lib64/lib3a.ae.pipe.so',
        'vendor/lib64/mt6855/lib3a.ae.stat.so',
    ):
        blob_fixup()
        .add_needed('liblog.so'),

    #
    # Camera / HWC Processgroup compatibility
    #
    'vendor/lib64/mt6855/libcam.hal3a.v3.so':
        blob_fixup()
        .add_needed('libprocessgroup_shim.so'),


    #
    # MTK HWC needs LIBNATIVEWINDOW and processgroup compatibility shims
    #
    'vendor/lib64/hw/hwcomposer.mtk_common.so':
        blob_fixup()
        .add_needed('libprocessgroup_shim.so')
        .add_needed('libnativewindow_shim.so'),

    (
        'vendor/lib64/mt6855/libmtkcam_device3_app.so',
        'vendor/bin/hw/mt6855/camerahalserver',
        'vendor/lib64/hw/mt6855/android.hardware.camera.provider@2.6-impl-mediatek.so',
        'vendor/lib64/mt6855/libmtkcam_device3_hal.so',
    ):
            blob_fixup()
            .replace_needed('libutils.so', 'libutils-v32.so'),

    #
    # MTK Vulkan 32-bit
    #
    'vendor/lib/hw/mt6855/vulkan.mtk.so':
        blob_fixup()
        .add_needed('libc_aeabi_shim.so')
        .add_needed('libnativewindow_shim.so'),


    #
    # MTK Vulkan 64-bit
    #
    'vendor/lib64/hw/mt6855/vulkan.mtk.so':
        blob_fixup()
        .add_needed('libnativewindow_shim.so'),


    #
    # libmtkcam_featurepolicy binary patch
    #
    'vendor/lib64/libmtkcam_featurepolicy.so':
        blob_fixup()
        .call(patch_libmtkcam_featurepolicy),

    #
    # libmtk-ril binary patch (force 4-arg AT+EAPNACT without dnn= TrafficDescriptor)
    #
    'vendor/lib64/libmtk-ril.so':
        blob_fixup()
        .call(patch_libmtk_ril),


    #
    # MTKFUSIONRILD
    #
    # 'vendor/bin/hw/mtkfusionrild':
    #     blob_fixup()
    #     .add_needed('libutils-v32.so'),

    #
    # libsysenv needs some shimmin'
    #
    (
        'vendor/lib/libsysenv.so',
        'vendor/lib64/libsysenv.so',
        'vendor/lib64/libstfactory-vendor.so',
    ):
        blob_fixup()
        .add_needed('libbase_shim.so'),
        
    #
    # MTK PQ compatibility
    #
    (
        'vendor/lib64/mt6855/libmtkcam_stdutils.so',
        'vendor/lib64/hw/mt6855/vendor.mediatek.hardware.pq@2.15-impl.so',
    ):
        blob_fixup()
        .replace_needed('libutils.so', 'libutils-v32.so'),

}  # fmt: skip


#
# IMS blob fixups
#
# These were previously in extract-files-ims.sh.
#
ims_blob_fixups: blob_fixups_user_type = {

    # IMS Patches
    'system_ext/priv-app/ImsService/ImsService.apk': blob_fixup()
        .apktool_patch('ims-patches'),


    #
    # ArcSoft base SONAME
    #
    (
        'system_ext/lib64/libarcsoftbase.so',
        'system_ext/lib/libarcsoftbase.so',
    ):
        blob_fixup()
        .fix_soname(),


    #
    # IMS source library
    #
    'system_ext/lib64/libsource.so':
        blob_fixup()
        .add_needed('libui_shim.so'),


    #
    # libnvram uses Android base APIs that require the A15
    # vendor compatibility shim.
    #
    (
        'vendor/lib/libnvram.so',
        'vendor/lib64/libnvram.so',
    ):
        blob_fixup()
        .add_needed('libbase_shim.so'),

}  # fmt: skip


#
# Device module
#
module = ExtractUtilsModule(
    'cancunn',
    'motorola',
    blob_fixups=blob_fixups,
    lib_fixups=lib_fixups,
    namespace_imports=namespace_imports,
)


#
# IMS module
#
ims_module = ExtractUtilsModule(
    'cancunn-ims',
    'motorola',
    device_rel_path='device/motorola/cancunn',
    blob_fixups=ims_blob_fixups,
    lib_fixups=ims_lib_fixups,
    namespace_imports=[
        'vendor/motorola/cancunn',
    ],
    skip_main_proprietary_file=True,
)

ims_module.add_proprietary_file('proprietary-files-ims.txt')


#
# MotoCamera module
#
motcamera_module = ExtractUtilsModule(
    'cancunn-motcamera',
    'motorola',
    device_rel_path='device/motorola/cancunn',
    lib_fixups=lib_fixups,
    namespace_imports=[
        'vendor/motorola/cancunn',
    ],
    skip_main_proprietary_file=True,
)

motcamera_module.add_proprietary_file('proprietary-files-motcamera.txt')

def copy_telephony_extensions():
    device_dir = Path(__file__).resolve().parent
    android_root = device_dir.parents[2]

    source = device_dir / 'telephony' / 'src'
    destination = android_root / 'frameworks/opt/telephony/src/java'

    if not source.is_dir():
        raise FileNotFoundError(f'Missing Motorola sources: {source}')

    java_files = list(source.rglob('*.java'))

    if not java_files:
        raise FileNotFoundError(f'No Java files found: {source}')
        
    destination.mkdir(parents=True, exist_ok=True)

    for src in java_files:
        relative = src.relative_to(source)
        dst = destination / relative

        dst.parent.mkdir(parents=True, exist_ok=True)
        
        if dst.exists() and dst.read_bytes() == src.read_bytes():
            print(f'[telephony] Already current: {relative}')
            continue

        shutil.copy2(src, dst)
        print(f'[telephony] Copied {relative}')
        
#
# Run all three extraction modules together.
#
if __name__ == '__main__':
    import sys
    import subprocess

    if len(sys.argv) == 1:
        sys.argv.append('/home/kat/android/stock-15')

    utils = ExtractUtils(
        module,
        [
            ims_module,
            motcamera_module,
        ],
    )

    copy_telephony_extensions()
    
    for module in [module, ims_module, motcamera_module]:
        remove_dir_contents(module.vendor_path)

    utils.run()
