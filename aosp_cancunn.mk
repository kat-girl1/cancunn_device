# Kat Nekosby Was Here!
# aosp_cancun.mk

$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)

$(call inherit-product, device/motorola/cancunn/device.mk)

$(call inherit-product, vendor/lineage/config/common_full_phone.mk)
# 12/25/2026 23:36 > Added as part of switching AOSP to Stock APN
# PRODUCT_PACKAGES := $(filter-out apns-conf.xml,$(PRODUCT_PACKAGES))

PRODUCT_PACKAGES += \
    moto-telephony

TARGET_BOOT_ANIMATION_RES := 1080

PRODUCT_NAME := aosp_cancunn
PRODUCT_DEVICE := cancunn
PRODUCT_MANUFACTURER := motorola
PRODUCT_BRAND := motorola
PRODUCT_MODEL := moto g power 5G - 2024

PRODUCT_SYSTEM_NAME := cancunn_g_sys

PRODUCT_GMS_CLIENTID_BASE := android-motorola

# PRODUCT_BUILD_PROP_OVERRIDES += \
#	DeviceName=cancunn \
#	BuildDesc="cancunn_g_sys-user 15V1UDS35M.26-14-6-2-11/72bc release-keys" \
#	BuildFingerprint=motorola/cancunn_g_sys/cancunn:15/V1UDS35M.26-14-6-2-11/72bc9:user/release-keys

# BUILD_FINGERPRINT := motorola/cancunn_g_sys/cancunn:15/V1UDS35M.26-14-6-2-11/72bc9:user/release-keys

# PRODUCT_BUILD_PROP_OVERRIDES += \
    # TARGET_PRODUCT=cancunn_g_sys \
	# PRIVATE_BUILD_DESC="cancunn_g_sys-user 15 V1UDS35H.26-14-6-2-11 27ec35b-72bc9 release-keys"

# BUILD_FINGERPRINT := motorola/cancunn_g_sys/cancunn:15/V1UDS35H.26-14-6-2-11/27ec35b-72bc9:user/release-keys

    # PRIVATE_BUILD_DESC="cancunn_g_sys-user 14 U1UDS34M.16-92-4 b5240e release-keys"

# BUILD_FINGERPRINT := motorola/cancunn_g_sys/cancunn:14/U1UDS34M.16-92-4/b5240e:user/release-keys
