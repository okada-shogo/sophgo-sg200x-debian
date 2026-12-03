# Kernel fast-forward experiment — v5.10.4 → v5.10.276

## Method

`git merge-tree --write-tree --merge-base=v5.10.4 HEAD v5.10.276`

- Vendor tree: `sophgo/linux_5.10` @ `8b8fbf8`, branch `sg200x-dev`
- Base: vanilla `v5.10.4` (the vendor's fork point)
- Target: `v5.10.276` (latest 5.10.y, LTS end)
- Nothing was checked out; the merge was computed in memory.

## Numbers

| Metric | Value |
|---|---|
| Vendor delta vs v5.10.4 | **2,043 files**, +530,999 / −3,343 |
| Stable releases merged | **272** |
| Conflict entries | **29** (27 content + 2 structural) |
| Conflict rate | ~1.4% of vendor-touched files |

## Conflicts

**arch/riscv (10)**
`Kconfig`, `Makefile`, `configs/defconfig`, `include/asm/pgtable-64.h`,
`include/asm/thread_info.h`, `kernel/entry.S`, `kernel/patch.c`,
`kernel/stacktrace.c`, `kernel/vdso/Makefile`, `mm/init.c`

**drivers/usb/dwc2 (5)**
`core_intr.c`, `gadget.c`, `hcd.c`, `hcd_queue.c`, `platform.c`

**net (4)**
`net/socket.c`, `net/core/dev_ioctl.c`, `net/ethtool/ioctl.c`,
`include/linux/netdevice.h`

**Everything else (8)**
`drivers/usb/gadget/udc/core.c`, `drivers/usb/host/xhci.c`,
`drivers/i2c/i2c-dev.c`, `drivers/mtd/mtdchar.c`,
`drivers/mtd/spi-nor/core.c`,
`drivers/net/ethernet/stmicro/stmmac/stmmac_platform.c`,
`include/linux/mmc/card.h`, `kernel/module.c`

## Reading

- Most are **mechanical**: CVITEK's C906 RISC-V changes vs upstream RISC-V
  fixes landing in 5.10.y.
- **dwc2 and net are the risky ones** — security backports land on code the
  vendor also modified, so each hunk needs a judgement call.
- The vendor's big additions (media/ISP, ION, TPU) produce **no conflicts at
  all**, because they are new files.

## What this does *not* tell you

Conflicts are only the textual part. The real test is a build: vendor drivers
calling APIs that changed inside 5.10.y will fail to compile (or silently
change behaviour) with no textual conflict. Expect a batch of build errors in
the multimedia stack before it links.

## Caveat

`5.10.276` is the final 5.10.y release; 5.10 LTS ends Dec 2026. This gets you
current as of end-of-life, not supported afterwards.

## Next steps

1. Merge and resolve the 29 — `arch/riscv` first, it's mostly mechanical.
2. `modules_prepare` + build the vendor `osdrv` set; fix API drift.
3. Boot and re-run `nn_runner` to confirm the NPU still works.
