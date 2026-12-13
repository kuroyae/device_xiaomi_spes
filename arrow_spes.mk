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

# Trim junk GApps shipped by the Arrow gapps vendor.
# NOTE: Arrow stock apps (ExactCalculator/GameSpace/OmniJaws/ParallelSpace/
# Seedvault/SimpleCalendar/SimpleGallery) are NOT trimmed here -
# PRODUCT_PACKAGES_REMOVE does not strip them from the built ROM (verified).
# They are removed in vendorsetup.sh instead.
PRODUCT_PACKAGES_REMOVE += \
    AndroidAutoStub \
    CalculatorGoogle \
    CalendarGoogle \
    DeviceIntelligenceNetworkPrebuilt \
    DevicePersonalizationPrebuiltPixel2020 \
    DuckDuckGo \
    FilesPrebuilt \
    Gmail2 \
    GoogleContacts \
    GoogleDialer \
    GoogleFeedback \
    GoogleLocationHistory \
    GooglePrintRecommendationService \
    GoogleRestore \
    Messages \
    SpeechServicesByGoogle \
    Turbo \
    Velvet \
    Wellbeing \
    talkback

# Product Specifics
PRODUCT_NAME := arrow_spes
PRODUCT_DEVICE := spes
PRODUCT_BRAND := Redmi
PRODUCT_MODEL := Redmi Note 11
PRODUCT_MANUFACTURER := Xiaomi

PRODUCT_GMS_CLIENTID_BASE := android-xiaomi

DEVICE_MAINTAINER := kuroyam1

# Overlay
DEVICE_PACKAGE_OVERLAYS += $(LOCAL_PATH)/overlay-lineage

# Fingerprint
BUILD_FINGERPRINT := "Redmi/spes/spes:13/TKQ1.221114.001/V816.0.11.0.TGKMIXM:user/release-keys"
