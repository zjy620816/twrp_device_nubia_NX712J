#
# SPDX-License-Identifier: Apache-2.0
#

# Base product configuration for TWRP minimal manifest (twrp-14.1)
$(call inherit-product, $(SRC_TARGET_DIR)/product/base.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit_only.mk)

# Virtual A/B (NX712J uses VAB with vendor_boot)
$(call inherit-product, $(SRC_TARGET_DIR)/product/virtual_ab_ota.mk)
$(call inherit-product, $(SRC_TARGET_DIR)/product/virtual_ab_ota/compression.mk)

# Emulated storage (/data/media -> /sdcard)
$(call inherit-product, $(SRC_TARGET_DIR)/product/emulated_storage.mk)

# TWRP common configuration
$(call inherit-product, vendor/twrp/config/common.mk)

# Device shipping API level (device launched with Android 13)
PRODUCT_SHIPPING_API_LEVEL := 33
PRODUCT_TARGET_VNDK_VERSION := 33

# Dynamic partitions (super)
PRODUCT_USE_DYNAMIC_PARTITIONS := true

# recovery.img is ramdisk-only on NX712J (the GKI kernel lives in boot.img), so
# there is no kernel in our recovery build to extract configs/release from.
# Disable the OTA kernel VINTF requirement check to avoid check_vintf_all
# trying to parse TARGET_PREBUILT_KERNEL (the empty placeholder).
PRODUCT_OTA_ENFORCE_VINTF_KERNEL_REQUIREMENTS := false
