# Enable the SG2002 NPU (TPU) on this Debian image

Status: experimental. This branch is the starting point, not a guarantee.

## What was wrong

The image intentionally ships without the vendor TPU stack:

- `configs/licheervnano/memmap.py` had `ION_SIZE = 0` — no contiguous pool.
- `configs/licheervnano/linux/defconfig` never enables the TPU driver.
- The TPU driver is **not** in `sophgo/linux_5.10`. It is an out-of-tree module
  in the vendor SDK: `osdrv/interdrv/v2/tpu` (`soph_tpu.ko`, HAL dir
  `mars` for SG2002).

## What this branch changes

- `ION_SIZE = 64 * SIZE_1M` — gives the runtime a carveout pool.
  (The defconfig already has `CONFIG_ION_CMA_HEAP=y`, so a `cma=` cmdline
  may be enough for a quick test before rebuilding the image.)
- Adds `scripts/tpu-module.sh` — builds `soph_tpu.ko` against the Debian
  kernel tree inside the builder container.

## Userspace

`nn_runner` on the stock image is **statically linked**, so it runs on a
glibc Debian rootfs unchanged. Only custom-op plugins use `dlopen`, and those
need musl shared objects. Base models do not.

## Build

    docker run --privileged --rm \
      -v "$PWD/configs:/configs" \
      -v "$PWD/scripts:/builder" \
      -v "$PWD/out:/output" \
      ghcr.io/fishwaldo/sophgo-sg200x-debian:master \
      /builder/tpu-module.sh

## Known unknowns

- vermagic must match the running kernel (`CONFIG_LOCALVERSION`).
- whether the runtime uses the carveout heap or the CMA heap.
- whether `soph_tpu.ko` needs the C906L RTOS firmware at runtime.
- the device-tree node `cvitek,tpu` must exist in the Debian DTB.
