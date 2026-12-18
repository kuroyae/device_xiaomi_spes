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

# Inherit some common ArrowOS stuff.
$(call inherit-product, vendor/arrow/config/common.mk)
TARGET_BOOT_ANIMATION_RES := 1080

# Use AOSP apps for calls, contacts and SMS.
PRODUCT_PACKAGES += Dialer Contacts messaging

include vendor/extra/product.mk

# Product Specifics
PRODUCT_NAME := arrow_spes
PRODUCT_DEVICE := spes
PRODUCT_BRAND := Redmi
PRODUCT_MODEL := Redmi Note 11
PRODUCT_MANUFACTURER := Xiaomi

PRODUCT_GMS_CLIENTID_BASE := android-xiaomi

DEVICE_MAINTAINER := kuroyam1

# Hardware Description
ro.ext.maintainer=kuroyam1
ro.ext.model=spes
ro.ext.processor=Snapdragon 680
ro.ext.battery=5000
ro.ext.camera.front=13 MP
ro.ext.camera.rear=50MP 8MP 2MP 2MP

ARROW_GAPPS := true
WITH_GMS := true

# Overlay
DEVICE_PACKAGE_OVERLAYS += $(LOCAL_PATH)/overlay-lineage

# Fingerprint
BUILD_FINGERPRINT := "Redmi/spes/spes:13/TKQ1.221114.001/V816.0.11.0.TGKMIXM:user/release-keys"
