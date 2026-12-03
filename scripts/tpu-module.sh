#!/bin/bash
# Build the SG2002 TPU module against the Debian kernel tree.
# Runs inside ghcr.io/fishwaldo/sophgo-sg200x-debian:master
set -euo pipefail

export ARCH=riscv
export CROSS_COMPILE=/host-tools/gcc/riscv64-linux-musl-x86_64/bin/riscv64-unknown-linux-musl-
export BOARD=licheervnano

mkdir -p /build /output

if [ ! -d /build/kernel/.git ]; then
  git clone -b sg200x-dev --depth 7 https://github.com/sophgo/linux_5.10.git /build/kernel
  git -C /build/kernel checkout 8b8fbf8
fi

cd /build/kernel
for p in /configs/common/patches/linux/*.patch; do
  git apply --ignore-whitespace "$p"
done
cp "/configs/${BOARD}/linux/defconfig" "arch/riscv/configs/${BOARD}_defconfig"
make -j"$(nproc)" "${BOARD}_defconfig"
make -j"$(nproc)" modules_prepare

if [ ! -d /build/osdrv/.git ]; then
  git clone --filter=blob:none --sparse https://github.com/sipeed/LicheeRV-Nano-Build.git /build/osdrv
  git -C /build/osdrv sparse-checkout set \
    osdrv/interdrv/v2/tpu \
    osdrv/interdrv/v2/include \
    osdrv/interdrv/v2/Makefile.interdrv.param
fi

cd /build/osdrv/osdrv/interdrv/v2/tpu
make -j"$(nproc)" KERNEL_DIR=/build/kernel CHIP_CODE=mars

cp -v soph_tpu.ko /output/
modinfo /output/soph_tpu.ko | sed -n '1,12p'
