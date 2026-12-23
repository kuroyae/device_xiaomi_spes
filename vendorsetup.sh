# ROM source patches

color="\033[0;32m"
end="\033[0m"

echo -e "${color}Applying patches${end}"
sleep 1

# Remove pixel headers to avoid conflicts
rm -rf hardware/google/pixel/kernel_headers/Android.bp

# Remove hardware/arrow/compat to avoid conflicts
rm -rf hardware/arrow/compat/Android.bp

# Drop Arrow stock apps: PRODUCT_PACKAGES_REMOVE in arrow_spes.mk does not
# strip these (they survived into the built ROM), because vendor/arrow adds
# them in config/packages.mk. Remove the names there and delete the sources
# so they are neither built nor installed.
if [ -f vendor/arrow/config/packages.mk ]; then
    sed -i -E '/^[[:space:]]*(ExactCalculator|GameSpace|OmniJaws|ParallelSpace|Seedvault|SimpleCalendar|SimpleGallery)([[:space:]]|\\|$)/d' vendor/arrow/config/packages.mk
fi
rm -rf packages/apps/ExactCalculator packages/apps/GameSpace packages/apps/ParallelSpace packages/apps/Seedvault packages/apps/SimpleCalendar packages/apps/SimpleGallery packages/services/OmniJaws

# Clone kernel/vendortree/xiaomi-hardware (idempotent: co san thi khong clone lai,
# de chay lai build.sh khong loi "already exists and is not an empty directory")
echo -e "${color}Setup kernel,vendor,xiaomi-hardware tree ${end}"
[ -d kernel/xiaomi/spes ] || git clone --depth=1 --recurse-submodules --no-shallow-submodules https://github.com/kuroyam1/kernel_xiaomi_spes.git -b main kernel/xiaomi/spes
[ -d vendor/xiaomi/spes ] || git clone --depth=1 https://github.com/kuroyam1/vendor_xiaomi_spes.git -b 13.0 vendor/xiaomi/spes
[ -d hardware/xiaomi ] || git clone --depth=1 https://github.com/ArrowOS-Devices/android_hardware_xiaomi.git -b arrow-13.1 hardware/xiaomi
[ -d vendor/gapps ] || git clone --depth=1 https://gitlab.com/arrowos-project/android_vendor_gapps.git -b arrow-13.1 vendor/gapps

# The unused Dolby tree references libbase_shim, absent on this branch.
if [ -d vendor/lunaris/dolby ]; then
    touch vendor/lunaris/dolby/.find-ignore
fi

# Apply the GApps changes once, including after a fresh repo sync.
spes_patch="$PWD/device/xiaomi/spes/patches/arrow-gapps.patch"
if ! git -C vendor/gapps apply --reverse --check "$spes_patch" 2>/dev/null; then
    git -C vendor/gapps apply "$spes_patch" || return 1
fi
unset spes_patch
