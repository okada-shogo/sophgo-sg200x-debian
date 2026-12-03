#!/bin/bash
# Build the licheervnano DTB with the 64M ION carveout from configs/licheervnano/memmap.py
set -euo pipefail

export ARCH=riscv
export CROSS_COMPILE=/host-tools/gcc/riscv64-linux-musl-x86_64/bin/riscv64-unknown-linux-musl-
D=/build/kernel/arch/riscv/boot/dts/cvitek

cd /build/kernel
cp /configs/common/dts/sg200x/*       "$D"/
cp /configs/common/dts/sg200x_riscv/* "$D"/
cp /configs/licheervnano/dts/*        "$D"/

python3 /builder/python/mmap_conv.py --type h \
  /configs/licheervnano/memmap.py "$D"/cvi_board_memmap.h

make -j"$(nproc)" dtbs

ls -l "$D"/*.dtb
cp "$D"/sg2002_licheervnano_sd.dtb /output/
