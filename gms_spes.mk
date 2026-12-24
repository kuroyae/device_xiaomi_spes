# Trimmed Google package set, based on vendor/gms/gms_pico.mk.
# Google Dialer, Contacts and Messages are left out so that they do not
# override the AOSP apps, which are the framework defaults.

PRODUCT_PACKAGES += \
    quick_tap

# product/app
PRODUCT_PACKAGES += \
    Chrome \
    Chrome-Stub \
    LatinIMEGooglePrebuilt \
    MarkupGoogle_v2 \
    PixelThemesStub \
    PixelThemesStub2022_and_newer \
    PrebuiltDeskClockGoogle_76003530 \
    SoundPickerPrebuilt \
    TrichromeLibrary \
    TrichromeLibrary-Stub \
    WebViewGoogle \
    WebViewGoogle-Stub

# product/priv-app
# SafetyHubPrebuilt is config_emergency_dialer_package.
PRODUCT_PACKAGES += \
    ConfigUpdater \
    GoogleOneTimeInitializer \
    PartnerSetupPrebuilt \
    Phonesky \
    SafetyHubPrebuilt \
    SettingsIntelligenceGooglePrebuilt \
    SetupWizardPrebuilt

# system
PRODUCT_PACKAGES += \
    DocumentsUIGoogle \
    GoogleExtShared \
    TagGoogle

# system_ext
PRODUCT_PACKAGES += \
    EmergencyInfoGoogleNoUi \
    GoogleServicesFramework \
    NexusLauncherRelease \
    QuickAccessWallet \
    SetupWizardPixelPrebuilt \
    WallpaperPickerGoogleRelease

# PrebuiltGmsCore
PRODUCT_PACKAGES += \
    PrebuiltGmsCoreSc \
    PrebuiltGmsCoreSc_AdsDynamite.uncompressed \
    PrebuiltGmsCoreSc_CronetDynamite.uncompressed \
    PrebuiltGmsCoreSc_DynamiteLoader.uncompressed \
    PrebuiltGmsCoreSc_DynamiteModulesA \
    PrebuiltGmsCoreSc_DynamiteModulesC \
    PrebuiltGmsCoreSc_GoogleCertificates \
    PrebuiltGmsCoreSc_MapsDynamite \
    PrebuiltGmsCoreSc_MeasurementDynamite \
    AndroidPlatformServices \
    MlkitBarcodeUIPrebuilt \
    VisionBarcodePrebuilt

$(call inherit-product, vendor/gms/product/blobs/product_blobs.mk)
$(call inherit-product, vendor/gms/system/blobs/system_blobs.mk)
$(call inherit-product, vendor/gms/system_ext/blobs/system-ext_blobs.mk)
