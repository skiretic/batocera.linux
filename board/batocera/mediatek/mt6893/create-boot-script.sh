#!/bin/bash
# This file is part of The Batocera Linux Distribution (https://batocera.org).
# Copyright (c) 2026 The Batocera Team.
#
# The Batocera Linux Distribution is free software: you can redistribute it
# and/or modify it under the terms of the GNU Lesser General Public License
# as published by the Free Software Foundation, either version 3 of the
# License, or (at your option) any later version.
#
# The Batocera Linux Distribution is distributed in the hope that it will be
# useful, but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU Lesser
# General Public License for more details.
#
# You should have received a copy of the GNU Lesser General Public License
# along with The Batocera Linux Distribution. If not, see
# <https://www.gnu.org/licenses/>.
#
# YOU MUST RETAIN THE LICENSE AND COPYRIGHT NOTICES ABOVE IN ANY
# REDISTRIBUTED VERSION OF THIS FILE.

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
cp "${BOARD_DIR}/boot/boot/README-boot_a.txt" "${BATOCERA_BINARIES_DIR}/boot/boot/" || exit 1

# The stock LK boots boot_a only: an Android v2 boot image with the kernel
# (initrd built in), an empty ramdisk and the stock dtb section LK overlays.
# The stock dtb is the device's own data and is never part of this tree.
if [ -z "${MT6893_STOCK_DTB}" ] || [ ! -f "${MT6893_STOCK_DTB}" ]; then
    echo "*** MT6893_STOCK_DTB not set or missing: no boot_a.img built (see boot/boot/README-boot_a.txt) ***" >&2
    exit 0
fi

echo "*** Building the boot_a image ***"
BOOTIMG="${BATOCERA_BINARIES_DIR}/boot/boot/boot_a.img"
BOOTIMG_PARTS="${BUILD_DIR}/mt6893-boot_a"
rm -rf "${BOOTIMG_PARTS}" && mkdir -p "${BOOTIMG_PARTS}" || exit 1
gzip -9 -n -c "${BINARIES_DIR}/Image" > "${BOOTIMG_PARTS}/kernel.gz" || exit 1
# empty ramdisk (a newc trailer): the initrd is built into the kernel
{ printf '070701'
  for f in 0 0 0 0 1 0 0 0 0 0 0 b 0; do printf '%08X' "0x${f}"; done
  printf 'TRAILER!!!\000\000\000\000'; } | gzip -9 -n -c > "${BOOTIMG_PARTS}/ramdisk.gz" || exit 1
"${HOST_DIR}/bin/python3" "${HOST_DIR}/usr/bin/mkbootimg.py" --header_version 2 \
    --kernel "${BOOTIMG_PARTS}/kernel.gz" --ramdisk "${BOOTIMG_PARTS}/ramdisk.gz" --dtb "${MT6893_STOCK_DTB}" \
    --cmdline "bootopt=64S3,32N2,64N2 buildvariant=userdebug" --pagesize 2048 --base 0 \
    --kernel_offset 0x40080000 --ramdisk_offset 0x51100000 --tags_offset 0x47c80000 --dtb_offset 0x47c80000 \
    --os_version 12.0.0 --os_patch_level 2023-08 --output "${BOOTIMG}" || exit 1

KSIZE=$(od -An -t u4 -j 8 -N 4 "${BOOTIMG}" | tr -d ' ')
RSIZE=$(od -An -t u4 -j 16 -N 4 "${BOOTIMG}" | tr -d ' ')
echo "boot_a.img: kernel ${KSIZE} + ramdisk ${RSIZE} = $((KSIZE + RSIZE)) bytes (max ${BOOTIMG_MAX})"
if [ $((KSIZE + RSIZE)) -gt ${BOOTIMG_MAX} ]; then
    echo "boot_a.img is over the LK limit" >&2
    exit 1
fi
(cd "${BATOCERA_BINARIES_DIR}/boot/boot" && sha256sum boot_a.img > boot_a.img.sha256) || exit 1

exit 0
