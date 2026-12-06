ifeq ($(BR2_PACKAGE_BATOCERA_TARGET_MT6893),y)

# The stock LK only boots an Android boot image and hands the kernel its own
# device tree, so the initrd is built into the kernel (CONFIG_INITRAMFS_SOURCE)
LINUX_DEPENDENCIES += batocera-initramfs

endif
