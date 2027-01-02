# UNA Bitmain Unlock

SSH unlock for Bitmain Antminer via `upgrade.cgi` RCE exploit.

## What it does

This repository provides firmware upgrade archives that **open SSH access** on Bitmain Antminer devices during the upgrade process. Nothing else is modified.

All patches open SSH on port **22**.

## Disclaimer

- This repository **only opens the SSH port**. It does not modify firmware, change settings, or install any software.
- The exploit uses an RCE vulnerability in Bitmain's `upgrade.cgi`.
- **Use at your own risk.** Everything used in this repository is provided "as is", without warranty of any kind.
- Uploading a modified firmware archive may void your warranty.

## Supported devices

| Patch | Devices |
|-------|---------|
| `pre2019` | S9, S9i, S9j, V9, T9, L3, S4/S5/S7, C1, R4, E3, B3, Z9 2018, Z9 mini 2018, Z15 Hydro |
| `post_upgrade_2048` | Z15e, Z15j |
| `post_upgrade_4096` | Z9/Z11/Z15, B7, D5, DR3, DR5, L3+, L3++, S11, S15, S9-Hydro, S9 SE, S9k, T15, T9+, S17, S17 Pro, D3, A3, X3, S17+, S17e, T17, T17+, T17e, K5 |

See [firmware table](firmware/FIRMWARE_TABLE.md) / [таблица прошивок](firmware/FIRMWARE_TABLE.ru.md) for the full list.

> **Note**: Newer devices (S19+, S21, L7, E9, K7, KS5) use the `.bmu` format, which is **not** exploitable via `upgrade.cgi`. See [bmu/README.md](bmu/README.md) for the `.bmu` format and the `update-daemon` vulnerability.

## Usage

### 1. Determine your firmware type

Check the firmware version on your device (Web UI → System Info). Refer to the [firmware table](firmware/FIRMWARE_TABLE.md) to determine which patch and root group to use.

### 2. Build the upgrade archive

```bash
./build.sh pre2019                          # no signature (old devices)
./build.sh post_upgrade_2048                # 2048-bit RSA (Z15e, Z15j)
./build.sh post_upgrade_4096 zseries        # 4096-bit, Z-series root (default)
./build.sh post_upgrade_4096 s17plus        # 4096-bit, S17+ root
./build.sh post_upgrade_4096 s17e           # 4096-bit, S17e root
./build.sh post_upgrade_4096 t17            # 4096-bit, T17 root
./build.sh post_upgrade_4096 t17plus        # 4096-bit, T17+ root
./build.sh post_upgrade_4096 t17e           # 4096-bit, T17e root
./build.sh post_upgrade_4096 k5             # 4096-bit, K5 root
```

### 3. Upload via Web UI

1. Open your miner's Web UI (port 80)
2. Go to **Upgrade** page
3. Upload the generated `upgrade_*.tar.gz`
4. Wait for the upload to complete (it may hang for a while — this is normal)

### 4. Connect via SSH

```bash
ssh root@<miner-ip>
```

> **Note**: Older firmware may require legacy SSH algorithms:
> ```
> -o KexAlgorithms=+diffie-hellman-group14-sha1
> -o HostKeyAlgorithms=+ssh-rsa
> -o PubkeyAcceptedKeyTypes=+ssh-rsa
> ```

## Repository Structure

```
├── pre2019/                          # No signature (old devices)
├── post_upgrade_2048/                # 2048-bit RSA (Z15e, Z15j)
├── post_upgrade_4096/                # 4096-bit RSA (most devices)
├── keys/                             # Public keys + root signatures (cert.pem.sig)
├── firmware/
│   └── FIRMWARE_TABLE.md             # Device-to-patch mapping
├── bmu/                              # .bmu format + update-daemon (newer devices)
├── build.sh                          # Build upgrade archive
├── LICENSE                           # AGPL-3.0-only
├── README.md
└── README.ru.md
```

## License

[AGPL-3.0-only](LICENSE)
