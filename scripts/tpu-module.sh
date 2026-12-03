#!/bin/bash
# Build the SG2002 TPU module against the Debian kernel tree.
# Runs inside ghcr.io/fishwaldo/sophgo-sg200x-debian:master
set -euo pipefail

export ARCH=riscv
export CROSS_COMPILE=/host-tools/gcc/riscv64-linux-musl-x86_64/bin/riscv64-unknown-linux-musl-
export BOARD=licheervnano

mkdir -p /build /output

if [ ! -d /build/kernel/.git ]; then
  git clone -b sg200x-dev --depth 300 https://github.com/sophgo/linux_5.10.git /build/kernel
fi

cd /build/kernel
if ! git cat-file -e 8b8fbf8^{commit} 2>/dev/null; then
  git fetch --depth 1 origin 8b8fbf8 || git fetch --depth 500 origin sg200x-dev
fi
git checkout 8b8fbf8

for p in /configs/common/patches/linux/*.patch; do
  if git apply --check "$p" 2>/dev/null; then
    git apply --ignore-whitespace "$p"
  else
    echo "skip (already applied or conflict): $p"
  fi
done
cp "/configs/${BOARD}/linux/defconfig" "arch/riscv/configs/${BOARD}_defconfig"
make -j"$(nproc)" "${BOARD}_defconfig"

# Match the release image's vermagic: -<kernel commit date>-<KERNELREV>
LV=$(git log -1 --format=%at | xargs -I{} date -d @{} +-%Y%m%d-2)
sed -i "s/^CONFIG_LOCALVERSION=.*/CONFIG_LOCALVERSION=\"${LV}\"/" .config
echo "CONFIG_LOCALVERSION=${LV}"
make -j"$(nproc)" modules_prepare

if [ ! -d /build/osdrv/.git ]; then
  git clone --filter=blob:none --sparse https://github.com/sipeed/LicheeRV-Nano-Build.git /build/osdrv
fi
git -C /build/osdrv sparse-checkout set osdrv/interdrv/v2 || {
  git -C /build/osdrv sparse-checkout init --cone
  git -C /build/osdrv sparse-checkout set osdrv/interdrv/v2
}

cd /build/osdrv/osdrv/interdrv/v2/tpu
make -j"$(nproc)" KERNEL_DIR=/build/kernel CHIP_CODE=mars

cp -v soph_tpu.ko /output/
modinfo /output/soph_tpu.ko | sed -n '1,12p'
