LOCAL_PATH := $(call my-dir)

# Drops ROM apps through module overrides. Do not list Google replacements
# here: an overridden module still hides the AOSP app that it replaces.
include $(CLEAR_VARS)
LOCAL_MODULE := RemovePackages
LOCAL_MODULE_CLASS := APPS
LOCAL_MODULE_TAGS := optional
LOCAL_OVERRIDES_PACKAGES := \
    AudioFX \
    BasicDreams \
    BuiltInPrintService \
    Etar \
    EvoEgg \
    ExactCalculator \
    Gallery2 \
    GameSpace \
    HotwordEnrollmentOKGoogleHEXAGON_WIDEBAND \
    HotwordEnrollmentXGoogleHEXAGON_WIDEBAND \
    Jelly \
    PhotoTable \
    PrintRecommendationService \
    Profiles \
    Recorder \
    Seedvault
LOCAL_UNINSTALLABLE_MODULE := true
LOCAL_CERTIFICATE := PRESIGNED
LOCAL_SRC_FILES := /dev/null
include $(BUILD_PREBUILT)
