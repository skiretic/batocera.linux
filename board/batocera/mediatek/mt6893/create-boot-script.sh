#!/bin/bash

# HOST_DIR = host dir
# BOARD_DIR = board specific dir
# BUILD_DIR = base dir/build
# BINARIES_DIR = images dir
# TARGET_DIR = target dir
# BATOCERA_BINARIES_DIR = batocera binaries sub directory

HOST_DIR=$1
BOARD_DIR=$2
BUILD_DIR=$3
BINARIES_DIR=$4
TARGET_DIR=$5
BATOCERA_BINARIES_DIR=$6

# LK asserts when kernel_size + ramdisk_size exceeds 26 MiB; keep 1 MiB spare
BOOTIMG_MAX=$((25 * 1024 * 1024))

mkdir -p "${BATOCERA_BINARIES_DIR}/boot/boot" "${BATOCERA_BINARIES_DIR}/boot/dtbs" || exit 1

echo "*** Copying the Batocera base system files ***"
cp "${BINARIES_DIR}/rootfs.squashfs" "${BATOCERA_BINARIES_DIR}/boot/boot/batocera.update" || exit 1
cp "${BINARIES_DIR}/rufomaculata"    "${BATOCERA_BINARIES_DIR}/boot/boot/rufomaculata.update" || exit 1
cp "${BINARIES_DIR}"/*.dtb "${BATOCERA_BINARIES_DIR}/boot/dtbs/" || exit 1
mkdir -p "${BATOCERA_BINARIES_DIR}/boot/firmware" && cp "${BOARD_DIR}/boot/firmware/README.txt" "${BATOCERA_BINARIES_DIR}/boot/firmware/" || exit 1

# The stock LK boots boot_a only: an Android v2 boot image with the kernel
# (initrd built in), an empty ramdisk and the stock dtb section LK overlays.
# The stock dtb is the device's own data and is never part of this tree.
if [ -z "${MT6893_STOCK_DTB}" ] || [ ! -f "${MT6893_STOCK_DTB}" ]; then
    echo "*** MT6893_STOCK_DTB not set or missing: no boot_a.img built ***" >&2
    exit 0
fi

echo "*** Building the boot_a image ***"
BOOTIMG="${BATOCERA_BINARIES_DIR}/boot/boot/boot_a.img"
sh "${BOARD_DIR}/mkbootimg-rp4pro.sh" "${BINARIES_DIR}/Image" "${MT6893_STOCK_DTB}" "${BOOTIMG}" || exit 1

KSIZE=$(od -An -t u4 -j 8 -N 4 "${BOOTIMG}" | tr -d ' ')
RSIZE=$(od -An -t u4 -j 16 -N 4 "${BOOTIMG}" | tr -d ' ')
echo "boot_a.img: kernel ${KSIZE} + ramdisk ${RSIZE} = $((KSIZE + RSIZE)) bytes (max ${BOOTIMG_MAX})"
if [ $((KSIZE + RSIZE)) -gt ${BOOTIMG_MAX} ]; then
    echo "boot_a.img is over the LK limit" >&2
    exit 1
fi
(cd "${BATOCERA_BINARIES_DIR}/boot/boot" && sha256sum boot_a.img > boot_a.img.sha256) || exit 1

exit 0
