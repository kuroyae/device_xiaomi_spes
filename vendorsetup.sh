# ROM source patches

color="\033[0;32m"
end="\033[0m"

echo -e "${color}Applying patches${end}"
sleep 1

# Remove pixel headers to avoid conflicts
rm -rf hardware/google/pixel/kernel_headers/Android.bp

# Remove hardware/arrow/compat to avoid conflicts
rm -rf hardware/arrow/compat/Android.bp

# Clone kernel/vendortree/xiaomi-hardware (idempotent: co san thi khong clone lai,
# de chay lai build.sh khong loi "already exists and is not an empty directory")
echo -e "${color}Setup kernel,vendor,xiaomi-hardware tree ${end}"
[ -d kernel/xiaomi/spes ] || git clone --depth=1 https://github.com/kuroyam1/kernel_xiaomi_spes.git -b main kernel/xiaomi/spes
[ -d vendor/xiaomi/spes ] || git clone --depth=1 https://github.com/kuroyam1/vendor_xiaomi_spes.git -b 13.0 vendor/xiaomi/spes
[ -d hardware/xiaomi ] || git clone --depth=1 https://github.com/ArrowOS-Devices/android_hardware_xiaomi.git -b arrow-13.1 hardware/xiaomi
[ -d vendor/gapps ] || git clone --depth=1 https://gitlab.com/arrowos-project/android_vendor_gapps.git -b arrow-13.1 vendor/gapps
