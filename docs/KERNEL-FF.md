# Kernel fast-forward experiment — v5.10.4 → v5.10.276

## Result

**It builds.** `make Image modules` returns 0.

- `arch/riscv/boot/Image` — 9.1 MB
- `kernelrelease` — `5.10.276-5.10.276-ff1+`
- `soph_tpu.ko` — builds against the new kernel, matching vermagic
- `CONFIG_ION_CVITEK=y`
- All 10 Debian patches (mailbox, remoteproc, rpmsg, pwm, wdt, rtc, saradc,
  cooling, aic8800) apply cleanly with `--3way`

The 2,043-file vendor multimedia stack needed **zero source changes**.

## Method

```
git merge-tree --write-tree -X ours --merge-base=v5.10.4 HEAD v5.10.276
```

`-X ours` resolves overlapping hunks in favour of the vendor, then the tree is
materialised and the Debian patch set is applied on top.

## Numbers

| Metric | Value |
|---|---|
| Vendor delta vs v5.10.4 | 2,043 files, +530,999 / −3,343 |
| Stable releases merged | 272 |
| Merge-tree conflict entries | 29 (27 content + 2 structural) |
| With `-X ours` | 2 (tools/testing/selftests/bpf only) |
| Build-blocking errors after merge | 4, in 3 files |
| **Integration fixes** | **6 files, +21 / −8** |

## Integration fixes

Full diff: [`kernel-ff-fixes.patch`](kernel-ff-fixes.patch)

1. **`arch/riscv/include/asm/thread_info.h`** — both sides claimed flag bit 9
   (`TIF_NOTIFY_SIGNAL` upstream, `TIF_UPROBE` vendor). Set
   `TIF_NOTIFY_SIGNAL=9`, moved `TIF_UPROBE=10`, added `_TIF_NOTIFY_SIGNAL`
   to `_TIF_WORK_MASK`.
2. **`kernel/module.c`** — `elf_header_check()` was renamed upstream to
   `elf_validity_check()`.
3. **`include/linux/mmc/card.h`** — restore `MMC_QUIRK_BROKEN_SD_DISCARD`
   (bit 14), used by `drivers/mmc/core/card.h`.
4. **`include/linux/netdevice.h`** — restore `gifconf_func_t` /
   `register_gifconf()`; the vendor's `dev_ifconf` still uses them even though
   upstream removed the API.
5. **`net/core/dev_ioctl.c`** — keep the vendor file, but size the hwaddr
   copies with `sa_data_min` because the merged `sockaddr` now uses a
   flexible-array `sa_data`.
6. **`drivers/staging/android/ion/ion.c`** — `ksys_close()` was removed
   upstream; use `close_fd()`.

## What this says

The hard part is **not** the vendor drivers. It is the handful of core APIs
CVITEK backported into their 5.10 tree (a `set_fs` revival, the newer
`dev_ifconf`, the flexible-array `sockaddr`). Six files, +21 lines.

That makes the fast-forward a real, bounded project rather than a rewrite.

## Not yet done

- **Boot test.** Requires a second card or a serial adapter: a bad kernel means
  no SSH on the board, and the only recovery is UART0.
- DTB with the 64 MB ION carveout must be rebuilt from this tree.
- Install `Image` + `modules` + DTB, then re-run `nn_runner`.

## Caveat

`5.10.276` is the final 5.10.y release. 5.10 LTS ends Dec 2026, so this lands
you current as of end-of-life, not supported afterwards.
