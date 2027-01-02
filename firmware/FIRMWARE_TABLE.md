# Bitmain Antminer Firmware & Patches

SSH unlock for Bitmain Antminer via `upgrade.cgi` RCE exploit.

## How it works

`upgrade.cgi` verifies `runme.sh.sig` against the device's root key (`/etc/bitmain-pub.pem`), then executes `sh runme.sh`. The exploit replaces `runme.sh` with a PEM-encoded public key (valid shell), and `runme.sh.sig` with the matching root signature.

## Patches

| Patch | Key Type | Root group | Mechanism |
|-------|----------|------------|-----------|
| `pre2019` | No signature | — | `runme.sh` = plain script |
| `post_upgrade_2048` | 2048-bit RSA | z15e | `runme.sh` → `cert.pem` (symlink) |
| `post_upgrade_4096` | 4096-bit RSA | per-family | `runme.sh` → `cert.pem` (real file) |

## Root groups (for `post_upgrade_4096`)

The 4096-bit `cert.pem` is identical across all devices, but `cert.pem.sig` (root signature) differs per family.

| Root group | cert.pem.sig | Devices |
|------------|--------------|---------|
| `zseries` (default) | `38db2136` | Z9, Z9 mini, Z11, Z11e, Z11j, Z15, B7, D5, DR3, DR5, L3+, L3++, S11, S15, S9-Hydro, S9 SE, S9k, T15, T9+ |
| `s17plus` | `44406b54` | S17+ |
| `s17e` | `46d7607d` | S17e |
| `t17` | `69e149d1` | T17 |
| `t17plus` | `0608e787` | T17+ |
| `t17e` | `7f98b616` | T17e |
| `k5` | `c4e6f847` | K5 |

## Firmware and patches

### Z-series (Equihash)

| Model | File | Date | Key Type | Patch |
|-------|------|------|----------|-------|
| Z9 | ANTMINER-Z9-NAND-500M-201809132338.tar.gz | 2018-09 | No signature | pre2019 |
| Z9 mini | ANTMINER-Z9-Mini-NAND-500M-201808311812.tar.gz | 2018-08 | No signature | pre2019 |
| Z9 | ANTMINER-Z9-fixed-500M-201905171645.tar.gz | 2019-05 | 4096-bit | post_upgrade_4096 zseries |
| Z9 mini | ANTMINER-Z9-Mini-fixed-500M-201905171644.tar.gz | 2019-05 | 4096-bit | post_upgrade_4096 zseries |
| Z11 | ANTMINER-Z11-fixed-718M-201910241109_4392.tar.gz | 2019-10 | 4096-bit | post_upgrade_4096 zseries |
| Z11e | Antminer-Z11e-fixed-718M-201910231107_4364.tar.gz | 2019-10 | 4096-bit | post_upgrade_4096 zseries |
| Z11j | Antminer-Z11j-fixed-718M-201910241111_4394.tar.gz | 2019-10 | 4096-bit | post_upgrade_4096 zseries |
| Z15 | ANTMINER-Z15-user-800M-202007031139_6134.tar.gz | 2020-07 | 4096-bit | post_upgrade_4096 zseries |
| Z15j | Antminer-Z15j-user-release-202012141801.tar.gz | 2020-12 | 2048-bit | post_upgrade_2048 |
| Z15e | Antminer-Z15e-user-release-202101121616.tar.gz | 2021-01 | 2048-bit | post_upgrade_2048 |
| Z15 Hydro | z15-hydro-20200703.tar.gz | 2020-07 | No signature | pre2019 |

### S-series (SHA256)

| Model | Key Type | Patch |
|-------|----------|-------|
| S9 | No signature | pre2019 |
| S9i | No signature | pre2019 |
| S9j | No signature | pre2019 |
| S9k | 4096-bit | post_upgrade_4096 zseries |
| S9 SE | 4096-bit | post_upgrade_4096 zseries |
| S9-Hydro | 4096-bit | post_upgrade_4096 zseries |
| S11 | 4096-bit | post_upgrade_4096 zseries |
| S15 | 4096-bit | post_upgrade_4096 zseries |
| S17 (2019, fileinfo) | 4096-bit | post_upgrade_4096 zseries |
| S17 Pro (fileinfo) | 4096-bit | post_upgrade_4096 zseries |
| S17+ | 4096-bit | post_upgrade_4096 s17plus |
| S17e | 4096-bit | post_upgrade_4096 s17e |

### T-series (SHA256)

| Model | Key Type | Patch |
|-------|----------|-------|
| T9 | No signature | pre2019 |
| T9+ | 4096-bit | post_upgrade_4096 zseries |
| T15 | 4096-bit | post_upgrade_4096 zseries |
| T17 | 4096-bit | post_upgrade_4096 t17 |
| T17+ | 4096-bit | post_upgrade_4096 t17plus |
| T17e | 4096-bit | post_upgrade_4096 t17e |

### L-series (Scrypt)

| Model | Key Type | Patch |
|-------|----------|-------|
| L3 | No signature | pre2019 |
| L3+ | 4096-bit | post_upgrade_4096 zseries |
| L3++ | 4096-bit | post_upgrade_4096 zseries |

### D-series (X11/Dash)

| Model | Key Type | Patch |
|-------|----------|-------|
| D3 (fileinfo) | 4096-bit | post_upgrade_4096 zseries |
| D5 | 4096-bit | post_upgrade_4096 zseries |

### DR-series (Decred)

| Model | Key Type | Patch |
|-------|----------|-------|
| DR3 | 4096-bit | post_upgrade_4096 zseries |
| DR5 | 4096-bit | post_upgrade_4096 zseries |

### Other

| Model | Key Type | Patch |
|-------|----------|-------|
| B7 | 4096-bit | post_upgrade_4096 zseries |
| K5 | 4096-bit | post_upgrade_4096 k5 |
| A3 (fileinfo) | 4096-bit | post_upgrade_4096 zseries |
| X3 (fileinfo) | 4096-bit | post_upgrade_4096 zseries |
| V9 | No signature | pre2019 |
| B3 | No signature | pre2019 |
| E3 | No signature | pre2019 |
| C1 | No signature | pre2019 |
| R4 | No signature | pre2019 |
| S4/S5/S7 | No signature | pre2019 |

## Notes

- All patches open SSH on port **22**
- `.bmu` files (S19+, S21, L7, E9, K7, KS5, etc.) use a different update mechanism, not `upgrade.cgi`. See [bmu/README.md](../bmu/README.md).
- `assets-product.bitmain.com.cn` — official Bitmain
- `cdn.miners.tools` — miners.tools mirror
