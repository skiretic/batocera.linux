Retroid Pocket 4 Pro: boot_a.img

The handheld's own bootloader (LK) starts the Android boot image in the
boot_a partition of its internal storage, not a file on this card. Batocera's
kernel reaches the handheld only when boot_a.img is written to boot_a, and
again after every update that changes the kernel.

boot_a.img holds the kernel, an empty ramdisk and the device tree section
that LK expects, copied from the handheld's stock boot image. That section is
the device's own data, so the build makes boot_a.img only when it is given
one: MT6893_STOCK_DTB=<path to the stock dtb> in the build environment.
Without it, this directory has no boot_a.img.

boot_a.img.sha256 holds its checksum.
