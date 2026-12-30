# Hackintosh — MSI B550M PRO-VDH / Ryzen 5 5600XT / RX 6600 — macOS Sequoia 15.8.1

Публичная обезличенная версия проекта: **OpenCore 1.0.8 EFI** и подробное описание сборки Hackintosh на это железо. В репозитории нет реальных SMBIOS-данных, паролей и личных путей — только рабочие настройки и заглушки, которые нужно заменить своими.

- **SMBIOS:** `iMacPro1,1` (серийник, MLB, UUID и ROM в `config.plist` заменены на заглушки).
- **Wi-Fi MT7922** — нативный драйвер `AirportMtkWlan.kext` v2.4.3 (ветка Sequoia, Darwin 24.x), без HeliPort и «эмуляции Ethernet». WPA2-Personal проверен на MT7922.
- **Bluetooth MT7922** — `SimpleMtkBtFw.kext` + `SimpleMtkBtPatcher.kext` + `BlueToolFixup.kext`.
- **Ethernet RTL8111**, **звук ALC897**, **AMD RX 6600** — настроены.
- **USB-маппинг** — `USBMap.kext` для контроллеров `PTXH` (`02:00.0`) и `XHC0` (`2f:00.3`), Bluetooth на внутреннем порту `HS07`.
- **OpenCanopy-меню** — графическое меню с тёмным фоном и плитками macOS / Linux, тема `Custom\FlatTile180`.
- **Linux рядом с macOS** — Limine остаётся на ESP и запускается из меню OpenCore; fallback `EFI/BOOT/BOOTX64.EFI` — официальный OpenCore bootstrap.

> ⚠️ **Перед первой загрузкой замените заглушки SMBIOS.** В `EFI/OC/config.plist` стоят нули вместо серийного номера, MLB, UUID и ROM. С таким конфигом macOS может запуститься, но iServices/App Store работать не будут, а конфиг не предназначен для постоянного использования. Инструкция — в разделе [«SMBIOS»](#3-smbios-обязательно-замените-заглушки). Никогда не коммитьте свои реальные значения в публичный репозиторий.

---

## Содержание

1. [Что в репозитории](#1-что-в-репозитории)
2. [Железо](#2-железо)
3. [SMBIOS: обязательно замените заглушки](#3-smbios-обязательно-замените-заглушки)
4. [Настройки BIOS](#4-настройки-bios)
5. [Установочная флешка](#5-установочная-флешка)
6. [Установка macOS](#6-установка-macos)
7. [Перенос EFI на внутренний диск и Linux/Limine](#7-перенос-efi-на-внутренний-диск-и-linuxlimine)
8. [Меню OpenCanopy](#8-меню-opencanopy)
9. [Wi-Fi MT7922](#9-wi-fi-mt7922)
10. [Bluetooth MT7922](#10-bluetooth-mt7922)
11. [Ethernet, звук и USBMap](#11-ethernet-звук-и-usbmap)
12. [Boot-args, SIP и Secure Boot](#12-boot-args-sip-и-secure-boot)
13. [iServices (App Store, iMessage, FaceTime)](#13-iservices-app-store-imessage-facetime)
14. [Русский язык установщика](#14-русский-язык-установщика)
15. [Troubleshooting](#15-troubleshooting)
16. [Что внутри EFI](#16-что-внутри-efi)
17. [Обновления, ограничения и приватность](#17-обновления-ограничения-и-приватность)
18. [Благодарности и лицензии](#18-благодарности-и-лицензии)

---

## 1. Что в репозитории

| Файл / папка | Назначение |
|---|---|
| `EFI/` | Актуальный OpenCore 1.0.8 EFI для macOS Sequoia 15.x: `BOOT/`, `OC/config.plist`, ACPI, драйверы, kexts, Resources |
| `EFI-OC-1.0.8-Sequoia-MSI-B550M.zip` | Тот же Sequoia EFI в архиве + `README.md` и `CREDITS.md` (удобно переносить на флешку) |
| `EFI-OC-1.0.8-Sonoma-MSI-B550M.zip` | Старый вариант EFI для macOS 14 Sonoma (Darwin 23) с `AirportMtwlm.kext`; оставлен для совместимости, **не используйте его на Sequoia** |
| `install-opencore-to-esp.sh` | Установка/обновление OpenCore на внутренний ESP Linux-диска с сохранением Limine |
| `README.md` | Это описание |
| `CREDITS.md` | Источники и лицензии сторонних компонентов |

В публичной версии **нет**:

- реальных SMBIOS-значений (serial, MLB, UUID, ROM);
- старых копий `config.plist.bak-*` и бэкапов EFI;
- личных путей, имён пользователей, паролей Wi-Fi и других персональных данных;
- образов Apple (`InstallAssistant.pkg`, `BaseSystem.dmg`) — их нужно получить самостоятельно.

---

## 2. Железо

| Компонент | Модель / ID |
|---|---|
| CPU | AMD Ryzen 5 5600XT, 6 ядер / 12 потоков |
| Материнская плата | MSI B550M PRO-VDH (MS-7C95), проверено на BIOS 2.J0 |
| RAM | 16 GB |
| GPU | AMD Radeon RX 6600 (Navi 23), `1002:73FF` |
| Аудио | Realtek ALC897, `10EC:0897` |
| LAN | Realtek RTL8111, `10EC:8168` |
| Wi-Fi | MediaTek MT7922 (TP-Link Wi-Fi 6 PCIe), `14C3:7922` |
| Bluetooth | MT7922 USB, `13D3:3610` |
| Накопители | SSD с GPT (ESP + Linux + APFS-раздел под macOS) и, при необходимости, отдельный HDD для данных |
| SMBIOS | `iMacPro1,1` |

> Разметка дисков у всех своя. Главное правило: **стирать только раздел, который вы специально отвели под macOS**, и не трогать ESP, Linux-раздел и диск с данными. Сделайте резервную копию важных файлов до установки.

---

## 3. SMBIOS: обязательно замените заглушки

В публичном `EFI/OC/config.plist` в `PlatformInfo → Generic` стоят заглушки:

| Ключ | Значение в репозитории | Примечание |
|---|---|---|
| `SystemProductName` | `iMacPro1,1` | Модель оставлена как в оригинальной сборке |
| `SystemSerialNumber` | `000000000000` | 12 символов, заглушка |
| `MLB` | `00000000000000000` | 17 символов, заглушка |
| `SystemUUID` | `00000000-0000-0000-0000-000000000000` | Заглушка |
| `ROM` | 6 нулевых байт (`AAAAAAAA` в XML) | Заглушка |

Порядок действий:

1. Скачайте [GenSMBIOS](https://github.com/corpnewt/GenSMBIOS) (нужен Python 3) или возьмите `macserial` из состава [OpenCorePkg](https://github.com/acidanthera/OpenCorePkg).
2. Сгенерируйте новые данные для модели **iMacPro1,1** — например, в GenSMBIOS выберите пункт 3 и введите `iMacPro1,1`. Сохраните `Serial` и `Board Serial` (это `SystemSerialNumber` и `MLB`).
3. `SystemUUID` можно сгенерировать командой `uuidgen` или взять `SmUUID` из GenSMBIOS.
4. `ROM` — это 6 байт (тип Data). В качестве ROM обычно берут MAC-адрес встроенной сетевой карты (6 байт) или случайные 6 байт. В `ProperTree` это редактируется как hex-данные.
5. Откройте `EFI/OC/config.plist` в [ProperTree](https://github.com/corpnewt/ProperTree) и замените только значения `PlatformInfo → Generic`: `SystemSerialNumber`, `MLB`, `SystemUUID`, `ROM`. Не меняйте `SystemProductName` на другую модель без необходимости: USBMap и патчи рассчитаны на `iMacPro1,1`.
6. Проверьте конфиг утилитой `ocvalidate` из **OpenCorePkg 1.0.8**:
   ```bash
   ./Utilities/ocvalidate/ocvalidate EFI/OC/config.plist
   ```
   Валидатор не должен выдавать ошибок. Предупреждения, не относящиеся к вашей конфигурации, разбирайте отдельно.
7. Не выкладывайте получившийся `config.plist` в публичный доступ и не прикладывайте его к issue/логам.

`install-opencore-to-esp.sh` специально проверяет наличие заглушек и не устанавливает такой конфиг без `FORCE=1`.

---

## 4. Настройки BIOS

Вход в BIOS: **Del** при включении. Переключение на расширенный режим: **F7**.

### Settings → Advanced → PCI Subsystem Settings
- **Above 4G Decoding** → `Enabled`
- **Re-Size BAR Support** → `Disabled` (с ReBAR macOS может не загрузиться или дать чёрный экран)
- **SR-IOV** → `Disabled` (если пункт есть)

### Settings → Advanced → Integrated Peripherals
- **SATA Mode** → `AHCI`
- **XHCI Hand-off** → `Enabled`
- **Legacy USB Support** → `Enabled`

### Settings → Advanced → AMD CBS / North Bridge
- **IOMMU** → `Enabled` или `Auto` (в `config.plist` стоит `DisableIoMapper=true`, этого достаточно)
- **SVM** можно оставить как есть — на macOS не влияет

### Settings → Boot
- **CSM** → `Disabled` (только UEFI)
- **Fast Boot** → `Disabled`
- **Boot Mode** → `UEFI`

### Settings → Security
- **Secure Boot** → `Disabled` (если пункта нет — `Setup Mode` / удалить ключи)
- **Security Device Support / TPM** → `Disabled`
- **Wake Up Event by** → `BIOS` (по желанию)

Сохраните настройки: **F10** → Yes. Если обновляли BIOS, проверьте параметры заново — обновление обычно сбрасывает настройки.

---

## 5. Установочная флешка

Флешка в этот репозиторий не входит. Понадобится USB-накопитель минимум на 16 ГБ (удобнее 32 ГБ). Установщик можно собрать полностью на Linux, без Mac.

Ориентировочная структура флешки:

```text
GPT:
├─ ESP (FAT32, 1–1,5 ГБ, метка "EFI")
│  ├─ EFI/BOOT/BOOTx64.efi        ← OpenCore 1.0.8 из этого репозитория
│  ├─ EFI/OC/...                  ← config.plist (с вашим SMBIOS), kexts, ACPI, drivers
│  └─ com.apple.recovery.boot/    ← опционально: резервная recovery
│     ├─ BaseSystem.dmg
│     └─ BaseSystem.chunklist
└─ HFS+ том "Install macOS Sequoia"
   ├─ Install macOS Sequoia.app
   │  └─ Contents/SharedSupport/SharedSupport.dmg   ← полный InstallAssistant.pkg
   ├─ System/Library/CoreServices/boot.efi
   ├─ .IAPhysicalMedia
   └─ ...
```

Как это собиралось (проверенный способ):

1. **Установщик:** `InstallAssistant.pkg` для macOS Sequoia 15.8.1 (24H32) с Apple CDN (`swcdn.apple.com`).
2. **Recovery-образ:** `BaseSystem.dmg` и `BaseSystem.chunklist` через `macrecovery.py` из [OpenCorePkg](https://github.com/acidanthera/OpenCorePkg) с board-id `Mac-7BA5B2D9E42DDD94` (iMacPro1,1). В оригинальной сборке использовалась recovery 15.6.1 — она проверена на этом железе и Wi-Fi в ней работал.
3. **Сборка флешки:** [slickstick](https://github.com/mjevange/slickstick), сценарий `build_intel_full`: GPT-разметка (ESP + HFS+), восстановление BaseSystem на HFS+, установка приложения `Install macOS Sequoia.app`.
4. **Важно:** `SharedSupport.dmg` должен быть **целым** `InstallAssistant.pkg`, а не внутренним DMG из него. Иначе установщик ругается примерно на `pkgdmg is missing a footer`.
5. Создаются маркеры `.IAPhysicalMedia` и выполняется `bless` для `boot.efi`.
6. В ESP флешки скопируйте `EFI/` из этого проекта (предварительно прописав свой SMBIOS в `config.plist`) и при желании положите `com.apple.recovery.boot` рядом с `EFI`.

> Размеры файлов и точные команды зависят от версии установщика и утилит. Если вы собираете флешку вручную, сверяйтесь с документацией OpenCore и slickstick.

---

## 6. Установка macOS

1. Вставьте флешку, включите ПК, нажмите **F11** (Boot Menu).
2. Выберите **UEFI: <название флешки>** — именно UEFI-загрузку, не Legacy.
3. В меню OpenCore выберите **Install macOS Sequoia**. Если пункта нет — выберите **macOS Base System (dmg)** (резервная recovery).
4. В `config.plist` **нет** флага `-v`, поэтому загрузка тихая. Если что-то не стартует, временно добавьте `-v` в `boot-args` и смотрите последние строки на экране.
5. В установщике откройте **Disk Utility** → меню **View → Show All Devices**.
6. Выберите **только тот раздел**, который вы отвели под macOS (в оригинальной сборке это был отдельный APFS-раздел около 200 ГБ), и отформатируйте его:
   - Name: `Macintosh HD` (или любое)
   - Format: **APFS**
   - Scheme: **GUID Partition Map**
7. Закройте Disk Utility → **Install macOS Sequoia** → выберите этот раздел → установка. Интернет не нужен, всё берётся с флешки.
8. Будет несколько перезагрузок. Каждый раз в OpenCore выбирайте **macOS Installer** или **macOS** (обычно пункт выбирается сам).
9. После завершения настройки создайте пользователя.

> ⚠️ **Не стирайте весь диск**, если на нём есть Linux, ESP или другие разделы. Стирайте только предназначенный для macOS раздел. Диск с данными также не трогайте.

### После установки

Пока macOS загружается с флешки, EFI лежит только на флешке. Чтобы загружаться с внутреннего диска и сохранить Linux, перенесите OpenCore на внутренний ESP — см. следующий раздел.

---

## 7. Перенос EFI на внутренний диск и Linux/Limine

### Как устроена загрузка

- Внутренний ESP: `/boot/EFI/OC/` — OpenCore 1.0.8.
- Fallback-путь UEFI: `/boot/EFI/BOOT/BOOTX64.EFI` — **OpenCore bootstrap** (официальный `BOOTx64.efi`), а не Limine. Если UEFI-запись `OpenCore` в NVRAM пропадёт, прошивка всё равно загрузит fallback `UEFI OS` → `\EFI\BOOT\BOOTX64.EFI` (OpenCore).
- Limine остаётся на месте: `/boot/EFI/limine/limine_x64.efi`, его конфиг `/boot/limine.conf` не изменяется.
- В меню OpenCore Linux запускается через `Misc → BlessOverride` = `\EFI\limine\limine_x64.efi`.
- Чтобы пункт назывался понятно, рядом с Limine лежат:
  - `.contentDetails` = `Linux (Limine)`
  - `.contentFlavour` = `Linux`
- В `config.plist` включены `LauncherOption=Full` и `RequestBootVarRouting=true` (через `UEFI → Quirks`).

### Способ 1 — из Linux (скриптом)

ESP должен быть смонтирован в `/boot` (тогда EFI лежит в `/boot/EFI`). Если у вас другой путь — задайте `ESP_MOUNT`.

```bash
# 1. Впишите свой SMBIOS в EFI/OC/config.plist
# 2. Установите OpenCore на ESP (скрипт сделает бэкап старого OC)
sudo ./install-opencore-to-esp.sh

# Если ESP смонтирован не в /boot:
sudo ESP_MOUNT=/efi ./install-opencore-to-esp.sh
```

Что делает скрипт:

- копирует `EFI/OC` из проекта в `EFI/OC` на ESP, предварительно сохранив старую версию в `EFI/OC.bak.<дата>`;
- удаляет `config.plist.bak-*` с ESP (бэкапы конфига остаются только в проекте);
- сохраняет Limine и при необходимости копирует старый Limine bootstrap в `EFI/limine/BOOTX64-limine-orig.efi`;
- ставит официальный OpenCore `BOOTx64.efi` в `EFI/BOOT/BOOTX64.EFI`;
- прописывает подписи `.contentDetails` / `.contentFlavour` для Limine;
- определяет диск и раздел ESP через `findmnt`/`lsblk` и добавляет запись `OpenCore` в NVRAM через `efibootmgr` (если запись с таким путём уже есть — не дублирует);
- не меняет `limine.conf` и разделы диска.

Если в `config.plist` всё ещё стоят заглушки SMBIOS, скрипт остановится. Обойти проверку можно только осознанно: `sudo FORCE=1 ./install-opencore-to-esp.sh`.

Проверка после установки:

```bash
sudo ls -l /boot/EFI/BOOT/BOOTX64.EFI /boot/EFI/limine/limine_x64.efi /boot/limine.conf
sudo cat /boot/EFI/limine/.contentDetails
```

### Способ 2 — вручную из macOS

1. Смонтируйте EFI внутреннего диска:
   ```bash
   diskutil list
   sudo diskutil mount disk0s1
   ```
2. Скопируйте `EFI/OC` с флешки, **не затирая** `EFI/limine`, `limine.conf` и не удаляя OpenCore bootstrap в `EFI/BOOT/BOOTX64.EFI`:
   ```bash
   cp -R /Volumes/EFI_USB/EFI/OC /Volumes/EFI/
   ```
3. Если на внутреннем ESP в `EFI/BOOT/BOOTX64.EFI` всё ещё лежит Limine — сначала сохраните его в `EFI/limine/`, затем положите туда `EFI/BOOT/BOOTx64.efi` от OpenCore.
4. Перезагрузитесь: в меню OpenCore должны быть macOS и Linux (Limine).

---

## 8. Меню OpenCanopy

В `EFI/OC/config.plist` включено графическое меню:

| Параметр | Значение | Что даёт |
|---|---|---|
| `Misc → Boot → PickerMode` | `External` | Меню рисует OpenCanopy, а не встроенный текстовый picker |
| `PickerVariant` | `Custom\FlatTile180` | Тема из `EFI/OC/Resources/Image/Custom/FlatTile180` |
| `PickerAttributes` | `145` | Иконки томов + управление указателем + flavour-иконки |
| `HideAuxiliary` | `true` | В главном меню только macOS и Linux; Recovery/Reset NVRAM/инструменты скрыты |
| `ShowPicker` | `true` | Показывать меню при загрузке |
| `Timeout` | `15` | Через 15 секунд грузится пункт по умолчанию |
| `OpenCanopy.efi` | включён в `UEFI → Drivers` | Драйвер графического меню |

- Тема лежит в `EFI/OC/Resources/Image/Custom/FlatTile180`: плиточные иконки **FlatTile 180** из OpenCanopyIcons (CC0, см. `LICENSE.txt` внутри папки) и собственный фон `Background.icns` (тёмно-синий космос с аврора-полосами; в `ic07` — 1920×1080, в `ic13` — 3840×2160 для HiDPI).
- В меню видны **macOS** (плитка с яблоком) и **Linux (Limine)** (плитка с Tux). `Recovery`, `Reset NVRAM` и инструменты скрыты — нажмите **Space**, чтобы их показать.
- Управление: стрелки или мышь — выбор; **Enter** — загрузка; **Ctrl+Enter** — сделать пункт основным; **Space** — показать скрытые пункты.
- Для корректной иконки Linux у Limine на ESP должны быть файлы `.contentFlavour` = `Linux` и `.contentDetails` = `Linux (Limine)`.

---

## 9. Wi-Fi MT7922

- Драйвер: `AirportMtkWlan.kext` **v2.4.3** (`com.flxxxxddd.AirportMtkWlan`, `IOPCIMatch 0x792214c3`), сборка под Sequoia.
- В `config.plist` для него стоят `MinKernel=24.0.0`, `MaxKernel=24.99.99` — то есть macOS 15.x.
- В меню-баре появляется **штатный значок Wi-Fi**. Никаких HeliPort, SimpleMtkWlan и «виртуального Ethernet» нет.
- Сеть выбирается через меню Wi-Fi, как на реальном Mac.
- В `DeviceProperties` для Wi-Fi прописан `built-in`, чтобы интерфейс вёл себя штатно, даже если Ethernet не подключён.
- WPA2-Personal на MT7922 проверен: подключение, DHCP и трафик работают.

### Ограничения драйвера

- Нет 6 ГГц (только 2.4 и 5 ГГц).
- Нет TX A-MPDU — скорость может быть ниже, чем в Windows/Linux.
- Список сетей может не обновляться, пока вы подключены к одной сети (кеш-скан). Отключитесь — список обновится.
- Sleep/Wake с Wi-Fi не тестировался; если после сна сеть пропала — перезагрузка.

### Если значка Wi-Fi нет

```bash
kmutil showloaded --list-only | grep -i mtkwlan
sudo dmesg | grep -i mtk
log show --last 2m --predicate 'process == "kernel"' | grep -i mtk
system_profiler SPAirPortDataType
```

- Убедитесь, что загружена именно **Sequoia 15.x** (Darwin 24), а не Sonoma.
- Проверьте, что `AirportMtkWlan` включён в `config.plist`, а `MinKernel`/`MaxKernel` соответствуют 24.x.
- На Sequoia не должно быть одновременно `AirportMtwlm` (он для Darwin 23) — в актуальном EFI его нет.
- Убедитесь, что нет второй копии драйвера в `/Library/Extensions` (должна быть ровно одна — в EFI).
- Если драйвер загружен, но сетей нет — выключите и включите Wi-Fi в меню-баре.

---

## 10. Bluetooth MT7922

В `config.plist` включены:

1. `Lilu.kext`
2. `BlueToolFixup.kext` — патч для macOS 12+
3. `SimpleMtkBtFw.kext` — загружает прошивку в MT7922
4. `SimpleMtkBtPatcher.kext` — патчер для MediaTek Bluetooth

Прошивка загружается при старте, Bluetooth может появиться не сразу, а через 10–30 секунд. После первого включения иногда нужна ещё одна перезагрузка.

> На момент сборки Bluetooth на Sequoia не был проверен до конца. Если не заработает — начните с диагностики ниже. Устройства (мышь, клавиатура, наушники) обычно работают; AirDrop/Continuity/Handoff на сторонних картах могут работать частично или не работать.

### Проверка

```bash
system_profiler SPBluetoothDataType
ioreg -l | grep -i bluetooth
ioreg -p IOUSB -l | grep -i 3610
```

### Если Bluetooth не работает

- Перезагрузитесь ещё раз (прошивка должна подняться).
- Проверьте, что USB-устройство `13D3:3610` видно в `ioreg`.
- В `USBMap.kext` порт `HS07` (порт 11 на `PTXH`) помечен как internal. Не переставляйте Bluetooth на другой USB-порт без пересборки карты.
- Не добавляйте одновременно другие драйверы MT7922/Intel Bluetooth.

---

## 11. Ethernet, звук и USBMap

### Ethernet

- `RealtekRTL8111.kext` — работает из коробки.
- В `DeviceProperties` прописан `built-in` для пути:
  `PciRoot(0x0)/Pci(0x1,0x2)/Pci(0x0,0x2)/Pci(0x9,0x0)/Pci(0x0,0x0)`
- Если Ethernet не появился: проверьте кабель, `ifconfig`, и не занят ли порт другим kext.

### Звук

- Стоит **layout-id 12** для ALC897:
  `PciRoot(0x0)/Pci(0x8,0x1)/Pci(0x0,0x4)` → `layout-id` = `DAAAAA==` (12).
- Если звука нет, попробуйте по очереди layout **11, 66, 69, 98**:
  - 11 → `CwAAAA==`
  - 66 → `QgAAAA==`
  - 69 → `RQAAAA==`
  - 98 → `YgAAAA==`
- Альтернатива — добавить в `boot-args` `alcid=12` (или другой номер), AppleALC подхватит.
- HDMI/DisplayPort-звук идёт через WhateverGreen; `agdpmod=pikera` уже стоит.

### USBMap

`EFI/OC/Kexts/USBMap.kext` (модель `iMacPro1,1`) содержит два personalities:

- `iMacPro1,1-PTXH` → `pcidebug 2:0:0` (чипсетный XHCI `02:00.0`): включены `HS01–HS02`, `HS04–HS07`, `HS10`, `SS04`; `HS07`/`HS10` помечены internal (Bluetooth/внутренние).
- `iMacPro1,1-XHC0` → `pcidebug 47:0:3` (CPU XHCI `2f:00.3`): включены `HS01–HS04` и `SS01–SS04`.

`XhciPortLimit=false` — используется именно эта карта портов. Если меняете плату/порты/корпус или SMBIOS, карту портов нужно пересобрать (например, через USBToolBox/USBMap) и проверить, что Bluetooth остаётся на internal-порту.

---

## 12. Boot-args, SIP и Secure Boot

В публичном `config.plist` сейчас:

```text
boot-args = keepsyms=1 debug=0x100 agdpmod=pikera
csr-active-config = AQAAAA==   (0x1)
SecureBootModel = Disabled
```

- `-v` (verbose) **не включён**. Если понадобится отладка, временно добавьте `-v` в начало `boot-args`.
- `debug=0x100` — дополнительная отладка. После успешной настройки можно убрать.
- `agdpmod=pikera` — **обязателен** для RX 6600 (Navi 23), иначе возможен чёрный экран после загрузки.
- `csr-active-config=0x1` и `SecureBootModel=Disabled` нужны, потому что `AirportMtkWlan` и `SimpleMtkBtFw` — сторонние/неподписанные kexts. Не включайте полный SIP и Secure Boot, иначе Wi-Fi/Bluetooth отвалятся.

После того как всё заработает, можно заменить `boot-args` на:

```text
keepsyms=1 agdpmod=pikera
```

(или только `agdpmod=pikera`). После изменения NVRAM-параметров делайте **Reset NVRAM** в меню OpenCore (Space → Reset NVRAM).

---

## 13. iServices (App Store, iMessage, FaceTime)

- SMBIOS: `iMacPro1,1` — **со своими** новыми Serial/MLB/UUID/ROM (см. раздел 3). Не используйте чужие значения и не меняйте модель без необходимости.
- Для iServices нужен **en0 built-in**. На реальном `iMacPro1,1` оба интерфейса built-in: Ethernet — `en0`, Wi-Fi — `en1`. Здесь так же: `built-in` прописан и для Ethernet, и для Wi-Fi:
  - Ethernet: `PciRoot(0x0)/Pci(0x1,0x2)/Pci(0x0,0x2)/Pci(0x9,0x0)/Pci(0x0,0x0)`
  - Wi-Fi: `PciRoot(0x0)/Pci(0x1,0x2)/Pci(0x0,0x2)/Pci(0x7,0x0)/Pci(0x0,0x0)`
- Если вы вообще без Ethernet (только Wi-Fi), macOS сделает `en0` из Wi-Fi — это нормально и для iServices тоже подходит.
- Проверьте, кто именно `en0`:
  ```bash
  networksetup -listallhardwareports
  ifconfig en0
  ```
- Если App Store/iMessage не пускает: войдите сначала в App Store, затем в iMessage; попробуйте Reset NVRAM и повторите. Не делайте десятки попыток подряд — Apple может временно заблокировать.
- Убедитесь, что серийник/MLB не используются в других Hackintosh и вы не публиковали их.

---

## 14. Русский язык установщика

По умолчанию стоит `en-US:0`. Чтобы установщик был на русском:

В `config.plist` → `NVRAM` → `Add` → `7C436110-AB2A-4BBB-A880-FE41995C9F82`:

- `prev-lang:kbd` = `ru-RU:252` (тип **String**)

Затем **Reset NVRAM** перед загрузкой установщика (или измените язык в самом установщике — обычно он есть в меню).

---

## 15. Troubleshooting

| Симптом | Что делать |
|---|---|
| Нет меню OpenCore, сразу BIOS/Windows | CSM = Disabled, Secure Boot = Disabled, флешка FAT32, в корне `EFI/BOOT/BOOTx64.efi` |
| Нет пункта «Install macOS Sequoia» | Выберите «macOS Base System (dmg)» (резервная recovery); проверьте, что `OpenHfsPlus.efi` включён в config |
| Чёрный экран после выбора macOS | Проверьте `agdpmod=pikera`, Above 4G = Enabled, Re-Size BAR = Disabled, CSM = Disabled |
| Зависание на `[EB\|#LOG:EXITBS:START]` | Обычно BIOS/quirks: Secure Boot, CSM, ReBAR, IOMMU |
| Kernel panic на старте | AMD-патчи рассчитаны на **6 ядер**; не меняйте replacements. Проверьте, что CPU — 5600XT (6C/12T) |
| «Still waiting for root device» | Попробуйте USB 2.0-порт; проверьте USBMap; не используйте USB 3.0-хаб |
| Wi-Fi нет | Sequoia 15.x? `kmutil showloaded --list-only \| grep -i mtkwlan`; `log show --last 2m --predicate 'process == "kernel"' \| grep -i mtk`; нет ли конфликтующих kexts |
| Wi-Fi есть, но сетей не видно | Выключить/включить Wi-Fi в меню-баре; сеть должна быть 2.4 или 5 ГГц (6 ГГц не поддерживается) |
| Wi-Fi подключился, но без интернета | Renew DHCP Lease / toggle Wi-Fi / reboot / статический IP |
| Bluetooth нет | Перезагрузка, проверка USB-порта HS07, `system_profiler SPBluetoothDataType` |
| Звука нет | layout 12 → 11 → 66 → 69 → 98; `alcid=` |
| Не работает iMessage/App Store | Свой SMBIOS, en0 built-in, Reset NVRAM, вход по порядку |
| macOS перестала грузиться после обновления | Загрузитесь с флешки (OpenCore), проверьте kexts/патчи; при необходимости откатитесь |

Сброс NVRAM: в меню OpenCore нажмите **Space**, выберите **Reset NVRAM**, подтвердите.

---

## 16. Что внутри EFI

```text
EFI/
├── BOOT/
│   ├── BOOTx64.efi            ← OpenCore 1.0.8 bootstrap (fallback UEFI OS)
│   ├── .contentFlavour        ← OpenCore
│   └── .contentVisibility     ← Disabled
└── OC/
    ├── OpenCore.efi
    ├── config.plist           ← с заглушками SMBIOS
    ├── .contentFlavour
    ├── .contentVisibility
    ├── ACPI/
    │   ├── SSDT-CPUR.aml
    │   ├── SSDT-EC.aml
    │   ├── SSDT-GPRW.aml
    │   ├── SSDT-SBUS-MCHC.aml
    │   ├── SSDT-USBW.aml
    │   └── SSDT-USBX.aml
    ├── Drivers/
    │   ├── AudioDxe.efi
    │   ├── OpenCanopy.efi
    │   ├── OpenHfsPlus.efi
    │   ├── OpenRuntime.efi
    │   └── ResetNvramEntry.efi
    ├── Kexts/
    │   ├── Lilu.kext
    │   ├── VirtualSMC.kext
    │   ├── WhateverGreen.kext
    │   ├── AppleALC.kext
    │   ├── AppleMCEReporterDisabler.kext
    │   ├── RestrictEvents.kext
    │   ├── RealtekRTL8111.kext
    │   ├── AirportMtkWlan.kext      ← Sequoia 15.x (Darwin 24)
    │   ├── BlueToolFixup.kext
    │   ├── SimpleMtkBtFw.kext
    │   ├── SimpleMtkBtPatcher.kext
    │   ├── USBMap.kext
    │   ├── AMDRyzenCPUPowerManagement.kext
    │   ├── SMCAMDProcessor.kext
    │   ├── HibernationFixup.kext
    │   └── USBWakeFixup.kext
    ├── Resources/
    │   ├── Audio/OCEFIAudio_VoiceOver_Boot.mp3
    │   ├── Font/Font_1x.*, Font_2x.*
    │   ├── Image/Acidanthera/…     ← стандартные темы
    │   ├── Image/Custom/FlatTile180/ ← плиточные иконки + Background.icns + LICENSE.txt
    │   └── Label/…
    └── Tools/                       ← пусто
```

На внутреннем ESP дополнительно остаются `EFI/limine/` и `/boot/limine.conf` — в сам репозиторий они не входят, потому что относятся к конкретной Linux-установке. Скрипт `install-opencore-to-esp.sh` их не удаляет.

Ключевые особенности `config.plist`:

- `OpenCore 1.0.8`, `MacOS 15.x` (Darwin 24.x);
- AMD-патчи ядра (25 патчей, активные под 6-ядерный Ryzen 5 5600XT);
- `DisableIoMapper=true`, `ProvideCurrentCpuInfo=true`, `XhciPortLimit=false`;
- `SecureBootModel=Disabled`, `Vault=Optional`, `ScanPolicy=0`;
- `Misc → Boot`: `LauncherOption=Full`, `PickerMode=External`, `PickerVariant=Custom\FlatTile180`, `PickerAttributes=145`, `HideAuxiliary=true`, `Timeout=15`;
- `Misc → BlessOverride`: `\EFI\limine\limine_x64.efi`;
- `UEFI → Quirks`: `RequestBootVarRouting=true`, `ResizeUsePciRbIo=true`.

---

## 17. Обновления, ограничения и приватность

- **macOS Sequoia 15.x** поддерживается (`AirportMtkWlan`, Darwin 24.x). Обновления в пределах 15.x можно ставить, но держите загрузочную флешку под рукой.
- **macOS Tahoe 26** с этим EFI не поддерживается для Wi-Fi: `AirportMtkWlan` не рассчитан на Darwin 25. Не обновляйтесь на 26 без нового драйвера.
- **Sonoma-архив** (`EFI-OC-1.0.8-Sonoma-MSI-B550M.zip`) — историческая версия для macOS 14: `AirportMtwlm.kext`, стандартное меню `Auto`, `-v` в `boot-args`. Для Sequoia используйте `EFI/` или Sequoia-архив.
- **FileVault** не включайте сразу: сначала убедитесь, что Wi-Fi, Bluetooth, звук и сеть работают стабильно. При проблемах с загрузкой FileVault потребует ввод пароля в OpenCore.
- **OpenCore 1.0.8** и kexts актуальны на момент сборки. Если обновляете OpenCore — заново прогоняйте `ocvalidate` и проверяйте схему `config.plist`; при обновлении kexts проверяйте совместимость с вашей версией macOS.
- **USBMap** привязан к `iMacPro1,1` и конкретным контроллерам/портам платы. При смене платы или SMBIOS пересобирайте карту портов.
- **Публикация своего конфига:** перед `git commit` проверьте, что в `config.plist` нет ваших `SystemSerialNumber`, `MLB`, `SystemUUID`, `ROM`, а в README/логах — личных путей, MAC-адресов и паролей. Если данные уже попали в публичную историю Git, простого удаления файла недостаточно — историю нужно переписать или пересоздать репозиторий.

---

## 18. Благодарности и лицензии

Проект использует OpenCore 1.0.8 и сторонние kexts/темы. **Полный список всех репозиториев-источников — в [CREDITS.md](CREDITS.md)**: там по таблицам расписано, что именно взято из OpenCorePkg, OcBinaryData, Acidanthera kexts, Arxusion/AirportMtkWlan, laobamac/SimpleMtkBtFw, Mieze/RTL8111, naveenkrdy/Misc, osy/USBWakeFixup, Dortania, AMD_Vanilla, SSDTTime, OpenCanopyIcons, GenSMBIOS, ProperTree и slickstick.

Все сторонние компоненты распространяются под своими лицензиями; тему `FlatTile180` смотрите в `EFI/OC/Resources/Image/Custom/FlatTile180/LICENSE.txt` (CC0).

Удачной установки!
