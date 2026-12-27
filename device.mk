# ======================================== #
# Kat_Nekosby was here!					   #
# Project crDroid 11.17 initial bringup    #
# Device: Motorola Moto G Power 5G (2024)  #
# Codename: Cancunn    | SKU: XT2415-1     #
# Current File: device.mk				   #
# ======================================== #

# Inherit Lineage common SEPolicy configuration
$(call inherit-product, device/lineage/sepolicy/common/sepolicy.mk)

# Installs gsi keys into ramdisk, to boot a developer GSI with verified boot.
$(call inherit-product, $(SRC_TARGET_DIR)/product/developer_gsi_keys.mk)

# Dalvik VM Configuration
$(call inherit-product, frameworks/native/build/phone-xhdpi-6144-dalvik-heap.mk)

# Inherit virtual_ab_ota product
$(call inherit-product, $(SRC_TARGET_DIR)/product/virtual_ab_ota/launch_with_vendor_ramdisk.mk)

# Allow userspace reboots
$(call inherit-product, $(SRC_TARGET_DIR)/product/userspace_reboot.mk)

# Add vendor log tags
include $(LOCAL_PATH)/configs/properties/vendor_log_tags.mk

# A/B
AB_OTA_UPDATER := true

PRODUCT_PACKAGES += \
    update_engine \
    update_engine_sideload \
    update_verifier \
    otapreopt_script \
    checkpoint_gc

PRODUCT_PACKAGES_DEBUG += \
    update_engine_client

PRODUCT_PACKAGES += \
    create_pl_dev \
    create_pl_dev.recovery

AB_OTA_POSTINSTALL_CONFIG += \
    RUN_POSTINSTALL_system=true \
    POSTINSTALL_PATH_system=system/bin/otapreopt_script \
    FILESYSTEM_TYPE_system=$(BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE) \
    POSTINSTALL_OPTIONAL_system=true

AB_OTA_POSTINSTALL_CONFIG += \
    RUN_POSTINSTALL_vendor=true \
    POSTINSTALL_PATH_vendor=bin/checkpoint_gc \
    FILESYSTEM_TYPE_vendor=$(BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE) \
    POSTINSTALL_OPTIONAL_vendor=true

# Audio
$(call soong_config_set,android_hardware_audio,run_64bit,true)
TARGET_EXCLUDES_AUDIOFX := true

PRODUCT_PACKAGES += \
    android.hardware.audio.effect@7.0-impl \
    android.hardware.audio.service \
    android.hardware.soundtrigger@2.3-impl

PRODUCT_PACKAGES +=\
    android.hardware.audio.common-util \
    android.hardware.audio.common@7.0.vendor \
    android.hardware.audio.common@7.0-util.vendor \
    android.hardware.audio@7.0-util.vendor \
    android.hardware.audio@7.0.vendor \
    android.hardware.soundtrigger@2.0.vendor

PRODUCT_PACKAGES += \
    audio.primary.default \
    audio.r_submix.default \
    audio.bluetooth.default \
    audio.usb.default

PRODUCT_PACKAGES += \
    audio_policy.stub \
    libalsautils \
    libaudiopreprocessing \
    libopus.vendor \
    libnbaio_mono \
    audioclient-types-aidl-cpp.vendor \
    libaudiofoundation.vendor \
    libtinycompress

PRODUCT_PACKAGES += \
    BesLoudness \
    MtkInCallService
    # DolbyManager

PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/audio/audio_device.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_device.xml \
    $(LOCAL_PATH)/configs/audio/audio_effects.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_effects.xml \
    $(LOCAL_PATH)/configs/audio/audio_em.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_em.xml \
    $(LOCAL_PATH)/configs/audio/audio_policy.conf:$(TARGET_COPY_OUT_VENDOR)/etc/audio_policy.conf \
    $(LOCAL_PATH)/configs/audio/audio_policy_configuration.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_policy_configuration.xml \
    $(LOCAL_PATH)/configs/audio/audio_policy_configuration_bluetooth_legacy_hal.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_policy_configuration_bluetooth_legacy_hal.xml \
    $(LOCAL_PATH)/configs/audio/audio_policy_volumes.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_policy_volumes.xml \
    $(LOCAL_PATH)/configs/audio/bluetooth_offload_audio_policy_configuration.xml:$(TARGET_COPY_OUT_VENDOR)/etc/bluetooth_offload_audio_policy_configuration.xml \
    $(LOCAL_PATH)/configs/audio/usb_audio_accessory_only_policy_configuration.xml:$(TARGET_COPY_OUT_VENDOR)/etc/usb_audio_accessory_only_policy_configuration.xml \
    $(LOCAL_PATH)/configs/audio/usb_audio_policy_configuration.xml:$(TARGET_COPY_OUT_VENDOR)/etc/usb_audio_policy_configuration.xml

PRODUCT_COPY_FILES += \
    frameworks/av/services/audiopolicy/config/a2dp_audio_policy_configuration_7_0.xml:$(TARGET_COPY_OUT_VENDOR)/etc/a2dp_audio_policy_configuration.xml \
    frameworks/av/services/audiopolicy/config/bluetooth_audio_policy_configuration_7_0.xml:$(TARGET_COPY_OUT_VENDOR)/etc/bluetooth_audio_policy_configuration.xml \
    frameworks/av/services/audiopolicy/config/default_volume_tables.xml:$(TARGET_COPY_OUT_VENDOR)/etc/default_volume_tables.xml \
    frameworks/av/services/audiopolicy/config/r_submix_audio_policy_configuration.xml:$(TARGET_COPY_OUT_VENDOR)/etc/r_submix_audio_policy_configuration.xml

# Bluetooth
PRODUCT_PACKAGES += \
    android.hardware.bluetooth.audio-impl \
    libbluetooth_audio_session \
    android.hardware.bluetooth@1.1.vendor

# Boot
PRODUCT_PACKAGES += \
    com.android.hardware.boot \
    android.hardware.boot-service.default_recovery \
    android.hardware.boot@1.2-service

# Camera
PRODUCT_PACKAGES += \
    android.hardware.camera.common@1.0.vendor \
    android.hardware.camera.device@3.6.vendor \
    android.hardware.camera.provider@2.6.vendor

PRODUCT_PACKAGES += \
    libexif.vendor \
    libexpat.vendor \
    libpng.vendor \
    libziparchive.vendor

PRODUCT_PACKAGES += \
    libcamera2ndk_vendor

# Cgroup
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/task_profiles.json:$(TARGET_COPY_OUT_VENDOR)/etc/task_profiles.json

# Dex-pre-opt exclusions
$(call add-product-dex-preopt-module-config,MotoSignatureApp,disable)

# Display
PRODUCT_PACKAGES += \
    android.frameworks.displayservice@1.0.vendor \
    android.hardware.graphics.allocator@2.0.vendor \
    android.hardware.graphics.allocator@3.0.vendor \
    android.hardware.graphics.allocator@4.0.vendor \
    libhwc2on1adapter \
    libhwc2onfbadapter

PRODUCT_PACKAGES += \
    libdrm.vendor \
    libion.vendor \
    libui.vendor \

PRODUCT_PACKAGES += \
    android.hardware.graphics.composer@2.3-service

# DRM
PRODUCT_PACKAGES += \
    android.hardware.drm-service.clearkey \
    android.hardware.drm@1.4.vendor

# Dynamic Partitions
PRODUCT_USE_DYNAMIC_PARTITIONS := true

# Enforce generic ramdisk allow list
$(call inherit-product, $(SRC_TARGET_DIR)/product/generic_ramdisk.mk)

# Enable project quotas and casefolding for emulated storage without sdcardfs
$(call inherit-product, $(SRC_TARGET_DIR)/product/emulated_storage.mk)

# Fastboot
PRODUCT_PACKAGES += \
    android.hardware.fastboot@1.1-impl-mock \
    fastbootd

# ADB root (userdebug/eng only)
ifneq ($(TARGET_BUILD_VARIANT),user)
PRODUCT_PACKAGES += \
    adb_root
endif

PRODUCT_NOT_DEBUGGABLE_IN_USERDEBUG := false

# Fingerprint
PRODUCT_PACKAGES += \
    android.hardware.biometrics.fingerprint@2.1.vendor
# 	android.hardware.biometrics.fingerprint@1.0.vendor
# PRODUCT_PACKAGES -= android.hardware.biometrics.fingerprint@1.0.vendor

# Gatekeeper
# 09/17/26 22:27 > Uncommented gatekeeper impl and service
PRODUCT_PACKAGES += \
    android.hardware.gatekeeper@1.0.vendor \
    android.hardware.gatekeeper@1.0-impl \
    android.hardware.gatekeeper@1.0-service

PRODUCT_PACKAGES += \
    libgatekeeper.vendor

# GNSS
PRODUCT_PACKAGES += \
    android.hardware.gnss-V1-ndk.vendor \
    android.hardware.gnss@1.1.vendor \
    android.hardware.gnss@2.1.vendor \
    android.hardware.gnss.measurement_corrections@1.1.vendor \
    android.hardware.gnss.visibility_control@1.0.vendor

PRODUCT_PACKAGES += \
    libcurl.vendor

# Health
PRODUCT_PACKAGES += \
    android.hardware.health-service.mediatek \
    android.hardware.health-service.mediatek-recovery

# HIDL
PRODUCT_PACKAGES += \
    libhidltransport \
    libhwbinder

PRODUCT_PACKAGES += \
    android.hidl.allocator@1.0.vendor \
    libhidltransport.vendor \
    libhidlmemory.vendor \
    libhwbinder.vendor

PRODUCT_PACKAGES += \
    libflatbuffers-cpp.vendor \
    libruy.vendor \
    libpcap.vendor

# IMS
PRODUCT_BOOT_JARS += \
	moto-core_services \
	moto-telephony \
    mtk-telephony-common \
    mtk-moto-telephony-ext

PRODUCT_PACKAGES += \
	moto-core_services \
	moto-telephony \
    mtk-telephony-common \
    mtk-moto-telephony-ext

# 09/14/26 20:50 > Added moto_telephony
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/permissions/privapp-permissions-com.mediatek.ims.xml:$(TARGET_COPY_OUT_SYSTEM_EXT)/etc/permissions/privapp-permissions-com.mediatek.ims.xml \
	$(LOCAL_PATH)/configs/permissions/moto-telephony.xml:$(TARGET_COPY_OUT_SYSTEM)/etc/permissions/moto-telephony.xml \
    $(LOCAL_PATH)/configs/permissions/privapp-permissions-cancunn.xml:$(TARGET_COPY_OUT_PRODUCT)/etc/permissions/privapp-permissions-cancunn.xml

# CXP carrier script (patched to route retus/tracfone to OP12)
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/init/vendor.mmi.cxp.sh:$(TARGET_COPY_OUT_VENDOR)/bin/vendor.mmi.cxp.sh

# Install Stock-15 APN to vendor/etc
# Trying to outwit AOSP's weaksauce APN
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/apns/apns-conf.xml:$(TARGET_COPY_OUT_VENDOR)/etc/apns-conf.xml

# Keylayouts
PRODUCT_COPY_FILES += \
    $(call find-copy-subdir-files,*,$(LOCAL_PATH)/configs/idc/,$(TARGET_COPY_OUT_VENDOR)/usr/idc) \
    $(call find-copy-subdir-files,*,$(LOCAL_PATH)/configs/keylayout/,$(TARGET_COPY_OUT_VENDOR)/usr/keylayout)

# Keymaster / Keymint
PRODUCT_PACKAGES += \
    android.hardware.security.keymint-V1-ndk.vendor \
    android.hardware.security.secureclock-V1-ndk.vendor \
    android.hardware.security.sharedsecret-V1-ndk.vendor \
    android.hardware.security.rkp-V1-ndk.vendor \
	libnetutils.vendor
	# Culled in the battle between Motorola and AOSP
    # libkeymaster_messages.vendor \
    # libkeymaster_portable.vendor \
    # libpuresoftkeymasterdevice.vendor
	# libkeymint.vendor

# Keystore
PRODUCT_PACKAGES += \
    android.hardware.hardware_keystore.xml \
    android.system.wifi.keystore@1.0.vendor \
    libcppbor_external.vendor \
    libkeystore-wifi-hidl \
    libkeystore-engine-wifi-hidl

# Attempt to Remove AOSP Keystore 2
PRODUCT_PACKAGES -= keystore2

# Light
PRODUCT_PACKAGES += \
    android.hardware.lights-service.cancunn

# Media
PRODUCT_PACKAGES += \
    android.hardware.media.c2@1.2.vendor \
    libcodec2_hidl@1.2.vendor \
    libavservices_minijail.vendor \
    libstagefright_softomx_plugin.vendor \
    libsfplugin_ccodec_utils.vendor \
    libcodec2_soft_common.vendor

PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/media/media_codecs_c2.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_codecs_c2.xml \
    $(LOCAL_PATH)/configs/media/media_codecs_c2_shim1.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_codecs_c2_shim1.xml \
    $(LOCAL_PATH)/configs/media/media_codecs_performance.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_codecs_performance.xml \
    $(LOCAL_PATH)/configs/media/media_codecs_performance_c2.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_codecs_performance_c2.xml \
    $(LOCAL_PATH)/configs/media/media_codecs_performance_c2_shim1.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_codecs_performance_c2_shim1.xml \
    $(LOCAL_PATH)/configs/media/media_codecs_shim1.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_codecs_shim1.xml \
    $(LOCAL_PATH)/configs/media/media_profiles.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_profiles.xml \
    $(LOCAL_PATH)/configs/media/media_profiles_V1_0.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_profiles_V1_0.xml \
    $(LOCAL_PATH)/configs/media/media_profiles_vendor.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_profiles_vendor.xml \
	$(LOCAL_PATH)/configs/media/media_codecs_c2_dolby_audio.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_codecs_c2_dolby_audio.xml \
	$(LOCAL_PATH)/configs/media/media_codecs_dolby_audio.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_codecs_dolby_audio.xml
PRODUCT_COPY_FILES += \
    frameworks/av/media/libstagefright/data/media_codecs_google_audio.xml:$(TARGET_COPY_OUT_VENDOR)/etc/media_codecs_google_audio.xml

# MotoActions
PRODUCT_PACKAGES += \
	MotoActions

# Motorola
PRODUCT_PACKAGES += \
    CarrierSettingsExt

# NFC
PRODUCT_PACKAGES += \
    android.hardware.nfc@1.2-service.st

PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/permissions/sku_b/unavail.android.hardware.nfc.hce.xml:$(TARGET_COPY_OUT_ODM)/etc/permissions/sku_b/unavail.android.hardware.nfc.hce.xml \
    $(LOCAL_PATH)/configs/permissions/sku_b/unavail.android.hardware.nfc.uicc.xml:$(TARGET_COPY_OUT_ODM)/etc/permissions/sku_b/unavail.android.hardware.nfc.uicc.xml \
    $(LOCAL_PATH)/configs/permissions/sku_b/unavail.android.hardware.nfc.xml:$(TARGET_COPY_OUT_ODM)/etc/permissions/sku_b/unavail.android.hardware.nfc.xml \
    $(LOCAL_PATH)/configs/permissions/sku_d/unavail.android.hardware.nfc.hce.xml:$(TARGET_COPY_OUT_ODM)/etc/permissions/sku_d/unavail.android.hardware.nfc.hce.xml \
    $(LOCAL_PATH)/configs/permissions/sku_d/unavail.android.hardware.nfc.uicc.xml:$(TARGET_COPY_OUT_ODM)/etc/permissions/sku_d/unavail.android.hardware.nfc.uicc.xml \
    $(LOCAL_PATH)/configs/permissions/sku_d/unavail.android.hardware.nfc.xml:$(TARGET_COPY_OUT_ODM)/etc/permissions/sku_d/unavail.android.hardware.nfc.xml

# Overlay
PRODUCT_PACKAGES += \
    BesLoudnessOverlayCancunn \
    FrameworksResOverlayCancunn \
    PowerOffAlarmOverlayCancunn \
    SettingsLibOverlayCancunn \
    SettingsOverlayCancunn \
    SettingsProviderOverlayCancunn \
    SystemUIOverlayCancunn \
    TelephonyOverlayCancunn \
    TetheringConfigResOverlayCancunn \
    WifiResOverlayCancunn \
    CarrierConfigOverlayCancunn
    # MotoCoreSettingsExtCancunnOverlay \
    # MotoFrameworkResOverlayDeviceConfigCancunn \
    # ConfigDisplayBlanksAfterDozeCancunn \
    # MotoWiFiSSIDOverlayDeviceConfigCancunn

PRODUCT_PACKAGE_OVERLAYS += $(LOCAL_PATH)/overlay

# Permissions
PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.audio.low_latency.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.audio.low_latency.xml \
    frameworks/native/data/etc/android.hardware.bluetooth_le.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.bluetooth_le.xml \
    frameworks/native/data/etc/android.hardware.camera.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.camera.xml \
    frameworks/native/data/etc/android.hardware.camera.flash-autofocus.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.camera.flash-autofocus.xml \
    frameworks/native/data/etc/android.hardware.camera.front.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.camera.front.xml \
    frameworks/native/data/etc/android.hardware.camera.full.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.camera.full.xml \
    frameworks/native/data/etc/android.hardware.camera.raw.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.camera.raw.xml \
    frameworks/native/data/etc/android.hardware.faketouch.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.faketouch.xml \
    frameworks/native/data/etc/android.hardware.fingerprint.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.fingerprint.xml \
    frameworks/native/data/etc/android.hardware.keystore.app_attest_key.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.keystore.app_attest_key.xml \
    frameworks/native/data/etc/android.hardware.location.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.location.xml \
    frameworks/native/data/etc/android.hardware.location.gps.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.location.gps.xml \
    frameworks/native/data/etc/android.hardware.opengles.aep.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.opengles.aep.xml \
    frameworks/native/data/etc/android.hardware.se.omapi.uicc.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.se.omapi.uicc.xml \
    frameworks/native/data/etc/android.hardware.sensor.accelerometer.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.sensor.accelerometer.xml \
    frameworks/native/data/etc/android.hardware.sensor.barometer.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.sensor.barometer.xml \
    frameworks/native/data/etc/android.hardware.sensor.compass.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.sensor.compass.xml \
    frameworks/native/data/etc/android.hardware.sensor.gyroscope.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.sensor.gyroscope.xml \
    frameworks/native/data/etc/android.hardware.sensor.light.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.sensor.light.xml \
    frameworks/native/data/etc/android.hardware.sensor.proximity.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.sensor.proximity.xml \
    frameworks/native/data/etc/android.hardware.sensor.stepcounter.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.sensor.stepcounter.xml \
    frameworks/native/data/etc/android.hardware.sensor.stepdetector.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.sensor.stepdetector.xml \
    frameworks/native/data/etc/android.hardware.telephony.cdma.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.telephony.cdma.xml \
    frameworks/native/data/etc/android.hardware.telephony.euicc.xml:$(TARGET_COPY_OUT_PRODUCT)/etc/permissions/android.hardware.telephony.euicc.xml \
    frameworks/native/data/etc/android.hardware.telephony.gsm.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.telephony.gsm.xml \
    frameworks/native/data/etc/android.hardware.telephony.ims.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.telephony.ims.xml \
    frameworks/native/data/etc/android.hardware.touchscreen.multitouch.distinct.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.touchscreen.multitouch.distinct.xml \
    frameworks/native/data/etc/android.hardware.touchscreen.multitouch.jazzhand.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.touchscreen.multitouch.jazzhand.xml \
    frameworks/native/data/etc/android.hardware.touchscreen.multitouch.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.touchscreen.multitouch.xml \
    frameworks/native/data/etc/android.hardware.touchscreen.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.touchscreen.xml \
    frameworks/native/data/etc/android.hardware.usb.accessory.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.usb.accessory.xml \
    frameworks/native/data/etc/android.hardware.usb.host.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.usb.host.xml \
    frameworks/native/data/etc/android.hardware.vulkan.compute-0.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.vulkan.compute.xml \
    frameworks/native/data/etc/android.hardware.vulkan.level-0.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.vulkan.level.xml \
    frameworks/native/data/etc/android.hardware.vulkan.version-1_1.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.vulkan.version.xml \
    frameworks/native/data/etc/android.hardware.wifi.direct.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.wifi.direct.xml \
    frameworks/native/data/etc/android.hardware.wifi.passpoint.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.wifi.passpoint.xml \
    frameworks/native/data/etc/android.hardware.wifi.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.wifi.xml \
    frameworks/native/data/etc/android.software.device_id_attestation.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.software.device_id_attestation.xml \
    frameworks/native/data/etc/android.software.ipsec_tunnels.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.software.ipsec_tunnels.xml \
    frameworks/native/data/etc/android.software.midi.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.software.midi.xml \
    frameworks/native/data/etc/android.software.opengles.deqp.level-2021-03-01.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.software.opengles.deqp.level.xml \
    frameworks/native/data/etc/android.software.sip.voip.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.software.sip.voip.xml \
    frameworks/native/data/etc/android.software.verified_boot.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.software.verified_boot.xml \
    frameworks/native/data/etc/android.software.vulkan.deqp.level-2021-03-01.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.software.vulkan.deqp.level.xml \
    frameworks/native/data/etc/handheld_core_hardware.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/handheld_core_hardware.xml

# Apparently some 'Okay, Google" type shit
# PRODUCT_COPY_FILES += \
#    $(LOCAL_PATH)/configs/permissions/privapp-permissions-com.android.hotwordenrollment.xml:$(TARGET_COPY_OUT_PRODUCT)/etc/permissions/privapp-permissions-com.android.hotwordenrollment.xml

# Platform
TARGET_BOARD_PLATFORM := mt6855

# Power
PRODUCT_PACKAGES += \
   android.hardware.power-service.lineage-libperfmgr

PRODUCT_PACKAGES += \
    android.hardware.power@1.2.vendor \
    libmtkperf_client \
    libpowerhalwrap_vendor \
    vendor.mediatek.hardware.mtkpower@1.2-service.stub \
    vendor.mediatek.hardware.mtkpower@1.2.vendor
# Multiple Definitions >> libmtkperf_client_vendor

PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/powerhint.json:$(TARGET_COPY_OUT_VENDOR)/etc/powerhint.json

# Power Off Alarm
PRODUCT_PACKAGES += \
    PowerOffAlarm

# RIL?
BOARD_PROVIDES_LIBRIL := true

PRODUCT_PACKAGES += \
	ril_no_tbi_test \
	ril_free_trace

# Radio
PRODUCT_PACKAGES += \
    android.hardware.radio.config@1.3.vendor \
    android.hardware.radio@1.6.vendor

# Rootdir
PRODUCT_PACKAGES += \
    fstab.mt6855 \
	fstab.enableswap \
    init.mmi.chipset.rc \
    init.mmi.overlay.rc \
    init.mmi.rc \
    init_connectivity.rc \
    init.connectivity.common.rc \
    init.modem.rc \
    init.mt6855.rc \
    init.mt6855.power.rc \
    init.mt6855.usb.rc \
    init.cancunn.system.rc \
    init.mtkgki.rc \
    init.oem.hw.sh \
    init.project.rc \
    init.recovery.mt6855.rc \
    init.sensor_2_0.rc \
	ueventd.mt6855.rc
	# init.android.hardware.graphics.composer@2.1-service.rc \

PRODUCT_COPY_FILES += \
	$(LOCAL_PATH)/init/fstab.mt6855:$(TARGET_COPY_OUT_VENDOR_RAMDISK)/first_stage_ramdisk/fstab.mt6855 \
	$(LOCAL_PATH)/init/init.recovery.mt6855.rc:$(TARGET_COPY_OUT_RECOVERY)/root/init.recovery.mt6855.rc \
    $(LOCAL_PATH)/init/init.recovery.mt6855.rc:$(TARGET_COPY_OUT_VENDOR_RAMDISK)/init.recovery.mt6855.rc
	# $(LOCAL_PATH)/rootdir/etc/init.cancunn.composer.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/init.cancunn.composer.rc

# Motorola properties

PRODUCT_VENDOR_PROPERTIES += \
    ro.recovery.usb.vid=22B8 \
    ro.recovery.usb.fastboot.pid=2E80

PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/props/hardware.sku.XT2415-1.prop:$(TARGET_COPY_OUT_PRODUCT)/etc/motorola/props/hardware.sku.XT2415-1.prop \
    $(LOCAL_PATH)/props/hardware.sku.XT2415-3.prop:$(TARGET_COPY_OUT_PRODUCT)/etc/motorola/props/hardware.sku.XT2415-3.prop \
    $(LOCAL_PATH)/props/hardware.sku.XT2415-5.prop:$(TARGET_COPY_OUT_PRODUCT)/etc/motorola/props/hardware.sku.XT2415-5.prop \
    $(LOCAL_PATH)/props/hardware.sku.XT2415V.prop:$(TARGET_COPY_OUT_PRODUCT)/etc/motorola/props/hardware.sku.XT2415V.prop \
    $(LOCAL_PATH)/props/carrier.tmo.prop:$(TARGET_COPY_OUT_PRODUCT)/etc/motorola/props/carrier.tmo.prop \
    $(LOCAL_PATH)/props/carrier.tracfone.prop:$(TARGET_COPY_OUT_PRODUCT)/etc/motorola/props/carrier.tracfone.prop \
    $(LOCAL_PATH)/props/carrier.vzwpre.prop:$(TARGET_COPY_OUT_PRODUCT)/etc/motorola/props/carrier.vzwpre.prop \
    $(LOCAL_PATH)/props/carrier.vzw.prop:$(TARGET_COPY_OUT_PRODUCT)/etc/motorola/props/carrier.vzw.prop

# Sensors
# 09/19/26 19:33 > Commented everything, added multi-hal
# PRODUCT_PACKAGES += \
#     android.hardware.sensors@2.0-service.multihal

PRODUCT_PACKAGES += \
	android.hardware.sensors@2.1-service.cancunn-multihal \
	sensors.dynamic_sensor_hal \
    android.hardware.sensors@1.0.vendor \
    android.hardware.sensors@2.0-ScopedWakelock.vendor \
    android.hardware.sensors@2.1.vendor \
    android.frameworks.sensorservice@1.0.vendor

PRODUCT_PACKAGES += \
    libpower.vendor \
    libsensorndkbridge

# PRODUCT_PACKAGES += \
    # libshim_sensors

# PRODUCT_COPY_FILES += \
    # $(call find-copy-subdir-files,*,$(LOCAL_PATH)/configs/sensors/,$(TARGET_COPY_OUT_VENDOR)/etc/sensors)

# Shim?
PRODUCT_PACKAGES += \
    libc_aeabi_shim \
	libnativewindow_shim

# Shipping API level
PRODUCT_SHIPPING_API_LEVEL := 33

# Soong namespaces
PRODUCT_SOONG_NAMESPACES += \
    hardware/google/interfaces \
    hardware/google/pixel \
    hardware/mediatek \
    hardware/mediatek/libmtkperf_client \
    hardware/lineage/interfaces/power-libperfmgr \
	packages/apps/FMRadio/jni/fmr \
    $(LOCAL_PATH) \
	$(LOCAL_PATH)/app \
    $(LOCAL_PATH)/vndk \
	$(LOCAL_PATH)/shims/sensors \
	$(LOCAL_PATH)/shims/libnativewindow \
	$(LOCAL_PATH)/shims/aeabi \
	$(LOCAL_PATH)/prebuilts/framework \
	$(LOCAL_PATH)/lights \
	$(LOCAL_PATH)/init
	# $(LOCAL_PATH)/app/DolbyManager

# Thermal
PRODUCT_PACKAGES += \
	android.hardware.thermal-service.mediatek
	# 09/11/26 00:30 > Shift Direction to Mediatek Aidl
    # android.hardware.thermal@1.0-impl \
    # android.hardware.thermal@2.0.vendor \
    # android.hardware.thermal@2.0-service.mtk

PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/configs/thermal/thermal_info_config.json:$(TARGET_COPY_OUT_VENDOR)/etc/thermal_info_config.json

# USB
$(call soong_config_set,android_hardware_mediatek_usb,audio_accessory_supported,true)

# 09/10/2026 21:34 > Shifting gears toward the mediatek aidl build
PRODUCT_PACKAGES += \
	android.hardware.usb-service.mediatek \
	android.hardware.usb.gadget-service.mediatek
	# android.hardware.usb@1.2-service-mediatekv2

# Vibrator
TARGET_VIBRATOR_SUPPORTS_EFFECTS := true
PRODUCT_PACKAGES += \
    android.hardware.vibrator-service.mediatek

# VNDK
PRODUCT_PACKAGES += \
    vndservicemanager

# Not found in cancunn stock-files
PRODUCT_PACKAGES += \
	libutils-v32
	# libutils-v31
	# libstagefright_foundation-v33 \

PRODUCT_PACKAGES += \
    libui_shim

# Not found in cancunn stock-files
# PRODUCT_PACKAGES += \
#     libsqlite.vendor \
#     libunwindstack.vendor \
#     libutilscallstack.vendor

# Wifi
PRODUCT_PACKAGES += \
    android.hardware.wifi-service-lazy \

PRODUCT_PACKAGES += \
    hostapd \
    wpa_supplicant \
    android.hardware.wifi.supplicant@1.4.vendor \
    android.hardware.tetheroffload.config@1.0.vendor \
    android.hardware.tetheroffload.control@1.1.vendor

PRODUCT_PACKAGES += \
    libwifi-hal-wrapper

PRODUCT_COPY_FILES += \
    $(call find-copy-subdir-files,*,$(LOCAL_PATH)/configs/wifi/,$(TARGET_COPY_OUT_VENDOR)/etc/wifi)

# Proprietary File Inheritance
$(call inherit-product, vendor/motorola/cancunn/cancunn-vendor.mk)
$(call inherit-product, vendor/motorola/cancunn-motcamera/cancunn-motcamera-vendor.mk)
$(call inherit-product, vendor/motorola/cancunn-ims/cancunn-ims-vendor.mk)
$(call inherit-product-if-exists, vendor/microg/microg.mk)

# include hardware/mediatek/aidl/power-mediatek/Android.mk
