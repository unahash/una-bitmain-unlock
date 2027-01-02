# UNA Bitmain Unlock

Открытие SSH доступа для Bitmain Antminer через RCE-уязвимость `upgrade.cgi`.

## Что делает

Репозиторий содержит архивы обновления прошивки, которые **открывают SSH доступ** на устройствах Bitmain Antminer во время процесса обновления. Ничего больше не изменяется.

Все патчи открывают SSH на порту **22**.

## Disclaimer

- Репозиторий **только открывает SSH порт**. Прошивка не модифицируется, настройки не меняются, никакого ПО не устанавливается.
- Эксплойт использует RCE-уязвимость в `upgrade.cgi` Bitmain.
- **Использование на ваш страх и риск.** Всё, что используется в этом репозитории, предоставляется «как есть», без каких-либо гарантий.
- Загрузка модифицированного архива прошивки может аннулировать гарантию.

## Поддерживаемые устройства

| Патч | Устройства |
|-------|---------|
| `pre2019` | S9, S9i, S9j, V9, T9, L3, S4/S5/S7, C1, R4, E3, B3, Z9 2018, Z9 mini 2018, Z15 Hydro |
| `post_upgrade_2048` | Z15e, Z15j |
| `post_upgrade_4096` | Z9/Z11/Z15, B7, D5, DR3, DR5, L3+, L3++, S11, S15, S9-Hydro, S9 SE, S9k, T15, T9+, S17, S17 Pro, D3, A3, X3, S17+, S17e, T17, T17+, T17e, K5 |

См. [таблицу прошивок](firmware/FIRMWARE_TABLE.md) / [firmware table](firmware/FIRMWARE_TABLE.ru.md) для полного списка.

> **Примечание**: Новые устройства (S19+, S21, L7, E9, K7, KS5) используют формат `.bmu`, который **не** эксплуатируется через `upgrade.cgi`. См. [bmu/README.ru.md](bmu/README.ru.md) о формате `.bmu` и уязвимости `update-daemon`.

## Использование

### 1. Определите тип прошивки

Проверьте версию прошивки на устройстве (Web UI → System Info). См. [таблицу прошивок](firmware/FIRMWARE_TABLE.md), чтобы определить подходящий патч и root-группу.

### 2. Соберите архив обновления

```bash
./build.sh pre2019                          # без подписи (старые устройства)
./build.sh post_upgrade_2048                # 2048-bit RSA (Z15e, Z15j)
./build.sh post_upgrade_4096 zseries        # 4096-bit, Z-series root (по умолч.)
./build.sh post_upgrade_4096 s17plus        # 4096-bit, S17+ root
./build.sh post_upgrade_4096 s17e           # 4096-bit, S17e root
./build.sh post_upgrade_4096 t17            # 4096-bit, T17 root
./build.sh post_upgrade_4096 t17plus        # 4096-bit, T17+ root
./build.sh post_upgrade_4096 t17e           # 4096-bit, T17e root
./build.sh post_upgrade_4096 k5             # 4096-bit, K5 root
```

### 3. Загрузите через Web UI

1. Откройте Web UI майнера (порт 80)
2. Перейдите на страницу **Upgrade**
3. Загрузите собранный `upgrade_*.tar.gz`
4. Дождитесь завершения загрузки (запрос может повиснуть на долгое время — это нормально)

### 4. Подключитесь по SSH

```bash
ssh root@<ip-майнера>
```

> **Примечание**: На старых прошивках могут потребоваться устаревшие SSH-алгоритмы:
> ```
> -o KexAlgorithms=+diffie-hellman-group14-sha1
> -o HostKeyAlgorithms=+ssh-rsa
> -o PubkeyAcceptedKeyTypes=+ssh-rsa
> ```

## Структура репозитория

```
├── pre2019/                          # Без подписи (старые устройства)
├── post_upgrade_2048/                # 2048-bit RSA (Z15e, Z15j)
├── post_upgrade_4096/                # 4096-bit RSA (большинство устройств)
├── keys/                             # Публичные ключи + root-подписи (cert.pem.sig)
├── firmware/
│   └── FIRMWARE_TABLE.md             # Таблица устройств и патчей
├── bmu/                              # Формат .bmu + update-daemon (новые устройства)
├── build.sh                          # Сборка архива обновления
├── LICENSE                           # AGPL-3.0-only
├── README.md
└── README.ru.md
```

## Лицензия

[AGPL-3.0-only](LICENSE)
