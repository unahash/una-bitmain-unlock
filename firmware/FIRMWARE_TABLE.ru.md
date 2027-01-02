# Прошивки и патчи Bitmain Antminer

Открытие SSH доступа для Bitmain Antminer через RCE-уязвимость `upgrade.cgi`.

## Как работает

`upgrade.cgi` проверяет `runme.sh.sig` против root-ключа устройства (`/etc/bitmain-pub.pem`), затем выполняет `sh runme.sh`. Эксплойт заменяет `runme.sh` на PEM-кодированный публичный ключ (валидный shell), а `runme.sh.sig` — на соответствующую root-подпись.

## Патчи

| Патч | Тип ключа | Root-группа | Механизм |
|-------|----------|------------|-----------|
| `pre2019` | нет подписи | — | `runme.sh` = обычный скрипт |
| `post_upgrade_2048` | 2048-bit RSA | z15e | `runme.sh` → `cert.pem` (symlink) |
| `post_upgrade_4096` | 4096-bit RSA | по семейству | `runme.sh` → `cert.pem` (реальный файл) |

## Root-группы (для `post_upgrade_4096`)

4096-bit `cert.pem` одинаковый для всех устройств, но `cert.pem.sig` (root-подпись) различается по семействам.

| Root-группа | cert.pem.sig | Устройства |
|------------|--------------|---------|
| `zseries` (по умолч.) | `38db2136` | Z9, Z9 mini, Z11, Z11e, Z11j, Z15, B7, D5, DR3, DR5, L3+, L3++, S11, S15, S9-Hydro, S9 SE, S9k, T15, T9+ |
| `s17plus` | `44406b54` | S17+ |
| `s17e` | `46d7607d` | S17e |
| `t17` | `69e149d1` | T17 |
| `t17plus` | `0608e787` | T17+ |
| `t17e` | `7f98b616` | T17e |
| `k5` | `c4e6f847` | K5 |

## Прошивки и патчи

### Z-серия (Equihash)

| Модель | Файл | Дата | Ключ | Патч |
|-------|------|------|----------|-------|
| Z9 | ANTMINER-Z9-NAND-500M-201809132338.tar.gz | 2018-09 | нет подписи | pre2019 |
| Z9 mini | ANTMINER-Z9-Mini-NAND-500M-201808311812.tar.gz | 2018-08 | нет подписи | pre2019 |
| Z9 | ANTMINER-Z9-fixed-500M-201905171645.tar.gz | 2019-05 | 4096-bit | post_upgrade_4096 zseries |
| Z9 mini | ANTMINER-Z9-Mini-fixed-500M-201905171644.tar.gz | 2019-05 | 4096-bit | post_upgrade_4096 zseries |
| Z11 | ANTMINER-Z11-fixed-718M-201910241109_4392.tar.gz | 2019-10 | 4096-bit | post_upgrade_4096 zseries |
| Z11e | Antminer-Z11e-fixed-718M-201910231107_4364.tar.gz | 2019-10 | 4096-bit | post_upgrade_4096 zseries |
| Z11j | Antminer-Z11j-fixed-718M-201910241111_4394.tar.gz | 2019-10 | 4096-bit | post_upgrade_4096 zseries |
| Z15 | ANTMINER-Z15-user-800M-202007031139_6134.tar.gz | 2020-07 | 4096-bit | post_upgrade_4096 zseries |
| Z15j | Antminer-Z15j-user-release-202012141801.tar.gz | 2020-12 | 2048-bit | post_upgrade_2048 |
| Z15e | Antminer-Z15e-user-release-202101121616.tar.gz | 2021-01 | 2048-bit | post_upgrade_2048 |
| Z15 Hydro | z15-hydro-20200703.tar.gz | 2020-07 | нет подписи | pre2019 |

### S-серия (SHA256)

| Модель | Ключ | Патч |
|-------|----------|-------|
| S9 | нет подписи | pre2019 |
| S9i | нет подписи | pre2019 |
| S9j | нет подписи | pre2019 |
| S9k | 4096-bit | post_upgrade_4096 zseries |
| S9 SE | 4096-bit | post_upgrade_4096 zseries |
| S9-Hydro | 4096-bit | post_upgrade_4096 zseries |
| S11 | 4096-bit | post_upgrade_4096 zseries |
| S15 | 4096-bit | post_upgrade_4096 zseries |
| S17 (2019, fileinfo) | 4096-bit | post_upgrade_4096 zseries |
| S17 Pro (fileinfo) | 4096-bit | post_upgrade_4096 zseries |
| S17+ | 4096-bit | post_upgrade_4096 s17plus |
| S17e | 4096-bit | post_upgrade_4096 s17e |

### T-серия (SHA256)

| Модель | Ключ | Патч |
|-------|----------|-------|
| T9 | нет подписи | pre2019 |
| T9+ | 4096-bit | post_upgrade_4096 zseries |
| T15 | 4096-bit | post_upgrade_4096 zseries |
| T17 | 4096-bit | post_upgrade_4096 t17 |
| T17+ | 4096-bit | post_upgrade_4096 t17plus |
| T17e | 4096-bit | post_upgrade_4096 t17e |

### L-серия (Scrypt)

| Модель | Ключ | Патч |
|-------|----------|-------|
| L3 | нет подписи | pre2019 |
| L3+ | 4096-bit | post_upgrade_4096 zseries |
| L3++ | 4096-bit | post_upgrade_4096 zseries |

### D-серия (X11/Dash)

| Модель | Ключ | Патч |
|-------|----------|-------|
| D3 (fileinfo) | 4096-bit | post_upgrade_4096 zseries |
| D5 | 4096-bit | post_upgrade_4096 zseries |

### DR-серия (Decred)

| Модель | Ключ | Патч |
|-------|----------|-------|
| DR3 | 4096-bit | post_upgrade_4096 zseries |
| DR5 | 4096-bit | post_upgrade_4096 zseries |

### Прочие

| Модель | Ключ | Патч |
|-------|----------|-------|
| B7 | 4096-bit | post_upgrade_4096 zseries |
| K5 | 4096-bit | post_upgrade_4096 k5 |
| A3 (fileinfo) | 4096-bit | post_upgrade_4096 zseries |
| X3 (fileinfo) | 4096-bit | post_upgrade_4096 zseries |
| V9 | нет подписи | pre2019 |
| B3 | нет подписи | pre2019 |
| E3 | нет подписи | pre2019 |
| C1 | нет подписи | pre2019 |
| R4 | нет подписи | pre2019 |
| S4/S5/S7 | нет подписи | pre2019 |

## Примечания

- Все патчи открывают SSH на порту **22**
- `.bmu` файлы (S19+, S21, L7, E9, K7, KS5 и т.д.) используют другой механизм обновления, не `upgrade.cgi`. См. [bmu/README.ru.md](../bmu/README.ru.md).
- `assets-product.bitmain.com.cn` — официальные Bitmain
- `cdn.miners.tools` — зеркало miners.tools
