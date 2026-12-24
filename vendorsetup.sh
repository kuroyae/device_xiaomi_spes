# Setup for Evolution X 14 (udc). Safe to run more than once.

# This kernel header module conflicts with the device tree HALs.
rm -f hardware/google/pixel/kernel_headers/Android.bp

[ -d kernel/xiaomi/spes ] || git clone --depth=1 --recurse-submodules --shallow-submodules https://github.com/kuroyae/kernel_xiaomi_spes.git -b main kernel/xiaomi/spes
[ -d vendor/xiaomi/spes ] || git clone --depth=1 https://github.com/kuroyae/vendor_xiaomi_spes.git -b 13.0 vendor/xiaomi/spes
[ -d hardware/xiaomi ] || git clone --depth=1 https://github.com/LineageOS/android_hardware_xiaomi.git -b lineage-21 hardware/xiaomi

# vendor/lineage generates qti_kernel_headers, including the audio headers.
rm -f kernel/xiaomi/spes/Android.bp kernel/xiaomi/spes/techpack/audio/Android.bp

# A space in the version breaks the OTA package file name.
sed -i 's/^EVO_VERSION := 9.18 EOL$/EVO_VERSION := 9.18-EOL/' vendor/lineage/config/version.mk

# The IWLAN app waits for a HAL that this vendor image does not register, which
# leaves telephony without service on Android 14.
sed -i '/^    IWlanService \\$/d' vendor/xiaomi/spes/spes-vendor.mk

# libhidlbase dropped gBnConstructorMap in Android 14; the Goodix blob needs it.
goodix=vendor/xiaomi/spes/proprietary/vendor/lib64/libvendor.goodix.hardware.biometrics.fingerprint@2.1.so
if [ -f "$goodix" ] && ! grep -q libhidlbase_shim.so "$goodix"; then
    prebuilts/extract-tools/linux-x86/bin/patchelf-0_17_2 --add-needed libhidlbase_shim.so --output "$goodix.new" "$goodix" &&
        chmod --reference="$goodix" "$goodix.new" && mv "$goodix.new" "$goodix"
fi
unset goodix

# ROM hiding and the hide applist screen. patches/a_b.patch applies to a/b.
for patch in "$PWD"/device/xiaomi/spes/patches/*.patch; do
    project=$(basename "$patch" .patch | tr _ /)
    if git -C "$project" apply --reverse --check "$patch" 2>/dev/null; then
        continue
    elif git -C "$project" apply --check "$patch"; then
        git -C "$project" apply "$patch"
    else
        echo "spes: could not apply $patch" >&2
    fi
done
unset patch project
