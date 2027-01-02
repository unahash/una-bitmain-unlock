# Bitmain `.bmu` Firmware Format & `update-daemon` Vulnerability

This document covers the newer Bitmain firmware format (`.bmu`) used by S19+, S21, L7, E9, K7, KS5 and other post-2020 devices. Unlike the `.tar.gz` format (see [FIRMWARE_TABLE.md](../firmware/FIRMWARE_TABLE.md)), `.bmu` uses a binary container with a dual signature chain and is **not** exploitable via the `upgrade.cgi` / `runme.sh` trick.

## `.bmu` container format

A single `.bmu` file has this layout:

| Offset | Size | Field |
|--------|------|-------|
| 0 | 1 | magic (`0x26` = 38) |
| 2 | 8 | miner type hash (FarmHash64 of model string) |
| 11 | 2 | content bitmask (bit count = file count) |
| 22 | 2 | `miner.pem` length (big-endian) |
| 24 | N | `miner.pem` (PEM public key, 2048-bit) |
| 1048 | 256 | `miner.pem.sig` (RSA-2048 signature by root) |
| 1304 | 1 | file count |
| 1309+ | 5×N | file table: `[code][size:4]` per file |
| 2048 | … | file contents (concatenated) |
| … | 256×N | per-file signatures |
| end | 256 | `bmu.sig` (signature of the whole header+files) |

### File codes

| Code | Name |
|------|------|
| 0 | `BOOT.bin` |
| 1 | `devicetree.dtb` |
| 2 | `uImage` |
| 3 | `minerfs.image.gz` |
| 4 | `update.image.gz` |
| 5 | `crl.tar.gz` |
| 6 | `miner.btm.tar.gz` |
| 7 | `reserve` |
| 9 | `datafile` |

### Merge `.bmu`

A merge file starts with magic `0xABABABAB` and contains multiple single `.bmu` files, each with model/hardware/chip metadata. The web UI's JavaScript picks the right one; tools like BTC Tools need the file unpacked first.

## Signature chain

The update flow (`/etc/init.d/Update.sh` + `/usr/bin/FileParser`) verifies:

1. `miner.pem.sig` → verified against `/etc/bitmain.pub` (root key)
2. each file `.sig` → verified against `miner.pem`
3. `crl.sig`, `miner.btm.sig` → verified against `/etc/bitmain.pub` (root)
4. `bmu.sig` → verified against `miner.pem`

```
bitmain.pub (root)
    ├── miner.pem.sig  →  miner.pem
    │                        ├── BOOT.bin.sig, uImage.sig, ...
    │                        └── bmu.sig
    ├── crl.sig        →  crl
    └── miner.btm.sig  →  miner.btm
```

### Why `.bmu` is not exploitable via signature

`miner.pem` is a key we *could* generate ourselves, but `miner.pem.sig` must be signed by Bitmain's root private key (`bitmain.pub`). Without that private key, a modified `.bmu` fails the first check. This is fundamentally different from `.tar.gz`, where `runme.sh` is executed as shell *before* any signature check.

## `update-daemon` command injection (RT-2026-002)

The actual bypass for `.bmu` devices is a **separate** vulnerability in the update service, not the firmware format itself.

### Summary

- **Component**: `/usr/sbin/update-daemon`, started at boot as root, listening on a loopback-only TCP socket. The same binary is also its client. The stock web update flow is its normal user.
- **Root cause** (CWE-78, CWE-306): the handler reads up to 1024 bytes, appends them to the stock update script's path, and passes the result to `system()` as root, with **no peer authentication or filtering**.
- **Impact**: anyone who can log in to the miner (even a limited account) can run arbitrary commands as root.

### Affected / fixed

| Model | Builds | Result |
|-------|--------|--------|
| S19 Pro, S19j Pro | 2022-12-26 (CVITEK, Zynq, BeagleBone) | **Affected** |
| S19j Pro+ | 2023-06-28 (CVITEK, Zynq) | **Affected** |
| S19 Pro Hydro | 2023-03-08 | **Affected** |
| S21 (Amlogic) | 2024-02-02 | **Affected** |
| S21 (Amlogic) | 2024-04-02 through FR-1.12 | Fixed |
| S21 Pro, S21+, S21 XP, Imm., Hyd. | 2024-03-28 through FR-1.38 | Fixed |
| S19k Pro (Amlogic, CVITEK, Zynq) | 2025-01-15 through FR-1.28 | Fixed |
| S23e U2H | FR-1.8 | Fixed |
| S23 Hyd., U3S23H | 2026 builds | Unknown (encrypted) |

### Fix

The fixed handler (S21 build 202404021047, function `0x10cac`) checks the path exists with `access(F_OK)`, rejects any byte outside `[A-Za-z0-9_./-]`, then calls `system()`.

### Who uses it

Third-party firmware installers (ePIC UMC OS, LuxOS, Braiins OS, VNISH) all use this mechanism to gain root and replace stock firmware. Bitmain fixed it quietly in spring 2024.

## PoC: `una-bmu-unlock.sh`

A proof-of-concept script that enables SSH (dropbear) on S19/S21 devices via the authenticated web-CGI command injection.

```bash
./bmu/una-bmu-unlock.sh <miner-ip> [password]
```

It authenticates to the web UI (default `root`/`root`), then injects a newline into `/api/setPlatform` (or `/api/checkUrl` on older builds) to run a dropbear-start command as root, and finally verifies port 22 is open.

**Note**: this is the *web-CGI* injection path (newline injection in `setPlatform`/`checkUrl`), which is a different bug from the `update-daemon` loopback injection described above. Both are authenticated (require the web login), and both are fixed in newer firmware. The script is a PoC — test on hardware you own.

## Firmware downgrade (to reach a vulnerable build)

The injection paths above are fixed in firmware built after ~April 2024. To use them on a newer device, you first downgrade to an older (still signed) stock build. Downgrade is possible because older builds are also signed by Bitmain — the blocker is **anti-rollback**, not the signature.

### What decides whether you can downgrade

Two things: the **control board** and the **build date** of the installed firmware.

| Control board | Models | Downgrade route |
|---------------|--------|-----------------|
| Zynq / Xilinx | S9, S17, S19 Pro | SD card |
| BeagleBone | S19j | SD card |
| CVitek | S19j Pro+ | SD card |
| Amlogic | S19j Pro, S19 XP, S21, T21, L9 | micro-USB/OTG; UART after Sept 2025 |

### By build date

| Installed build | Downgrade |
|-----------------|-----------|
| Before March 2024 | Direct via web UI or SD |
| March–November 2024 | SD card (anti-rollback blocks web) |
| September 2025+ (Amlogic, FR 1.20+) | SD blocked → UART unlock first |

### SD-card downgrade (Zynq / BeagleBone / CVitek)

1. Download the stock recovery image for your exact model + board.
2. Format an SD card (≤16 GB) to FAT32, copy the image contents to its root.
3. Power off the miner, insert the SD card, power on.
4. Wait for the green LED to stay on (usually < 1 minute).
5. Power off, remove the SD card, power on.

### Amlogic downgrade (micro-USB / OTG)

Amlogic boards have no SD slot; they use a USB drive via an OTG adapter on the micro-USB port. Same procedure as above, but with a USB drive.

### Amlogic UART unlock (FR 1.20+, September 2025+)

Newer Amlogic firmware closes the micro-USB port. To reopen it:

1. Connect a USB-UART adapter (CP2102 etc.) to the board's UART pins: `GND→GND`, `RXD→TX`, `TXD→RX`, baud 115200.
2. Power on, short the `JP2` jumper, release it at the first boot line, press space to enter U-Boot ENV.
3. Run:
   ```
   setenv bitmain_usb_switch 1
   saveenv
   ```
4. Reboot — the micro-USB port is open again, and SD/USB downgrade works.

### After downgrade

Once on a pre-April-2024 build, the injection paths (`setPlatform`/`checkUrl`, `update-daemon`) work again, and you can enable SSH or install third-party firmware.

> **Warning**: downgrade can brick the device if the wrong board image is used. Always keep the recovery image for your exact model + board ready, and follow the vendor's procedure.

## References

- [RT-2026-002: Bitmain Antminer: the security hole third-party firmware relied on](https://redteam.256foundation.org/advisories/RT-2026-002)
- [RT-2026-003: factory system logins](https://redteam.256foundation.org/advisories/RT-2026-003)
- [BitmainFirmwareUnpacker](https://github.com/VladTheJunior/BitmainFirmwareUnpacker) — community tool for unpacking `.bmu`
- [Antminer-Firmware-Internals](https://github.com/HashSource/Antminer-Firmware-Internals) — `.bmu` internals
- [D-Central firmware lock tracker](https://d-central.tech/asic-firmware-lock-tracker)

## Disclaimer

This document is for research and interoperability. The `update-daemon` vulnerability is fixed in current firmware; use vendor installers for third-party firmware. Everything here is provided "as is", without warranty.
