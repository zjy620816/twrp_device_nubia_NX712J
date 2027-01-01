#
# SPDX-License-Identifier: Apache-2.0
#

DEVICE_PATH := device/nubia/NX712J

# Inherit from device.mk configuration
$(call inherit-product, $(DEVICE_PATH)/device.mk)

# Release name
PRODUCT_RELEASE_NAME := NX712J

# Device identifier (must come after all inclusions)
PRODUCT_DEVICE := NX712J
PRODUCT_NAME := twrp_NX712J
PRODUCT_BRAND := nubia
PRODUCT_MODEL := NX712J
PRODUCT_MANUFACTURER := nubia

# Assert
TARGET_OTA_ASSERT_DEVICE := NX712J,PQ82A11

# Theme
TW_STATUS_ICONS_ALIGN := center
TW_Y_OFFSET := 100
TW_H_OFFSET := -100
