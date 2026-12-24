#
# Copyright (C) 2022 The LineageOS Project
#
# SPDX-License-Identifier: Apache-2.0
#

# Inherit from those products. Most specific first.
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/full_base_telephony.mk)

# Inherit from spes/spesn device
$(call inherit-product, device/xiaomi/spes/device.mk)

# Inherit some common Evolution X stuff. This is common_full_phone.mk with a
# smaller Google package set.
WITH_GMS := true
$(call inherit-product, vendor/lineage/config/common_mobile_full.mk)
$(call inherit-product, vendor/lineage/config/telephony.mk)
$(call inherit-product, $(LOCAL_PATH)/gms_spes.mk)

PRODUCT_PRODUCT_PROPERTIES += \
    ro.support_one_handed_mode?=true

PRODUCT_PACKAGES += \
    RemovePackages

TARGET_BOOT_ANIMATION_RES := 1080

# Product Specifics
PRODUCT_NAME := lineage_spes
PRODUCT_DEVICE := spes
PRODUCT_BRAND := Redmi
PRODUCT_MODEL := Redmi Note 11
PRODUCT_MANUFACTURER := Xiaomi

# Match the product name in the fingerprint
PRODUCT_SYSTEM_NAME := spes
PRODUCT_BUILD_PROP_OVERRIDES += TARGET_PRODUCT=spes

PRODUCT_GMS_CLIENTID_BASE := android-xiaomi

# Evolution X
EVO_BUILD_TYPE := Unofficial
TARGET_HAS_UDFPS := false

# Overlay
DEVICE_PACKAGE_OVERLAYS += $(LOCAL_PATH)/overlay-lineage

# Fingerprint
BUILD_FINGERPRINT := "Redmi/spes/spes:13/TKQ1.221114.001/V816.0.11.0.TGKMIXM:user/release-keys"
