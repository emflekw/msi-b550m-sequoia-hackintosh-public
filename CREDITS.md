# Источники, репозитории и лицензии

Ниже перечислены внешние проекты, файлы и наработки, использованные в этой сборке, и что именно взято из каждого репозитория. Проект не претендует на авторство сторонних kexts, драйверов, прошивок, иконок и документации — все они распространяются под своими лицензиями.

## 1. OpenCore 1.0.8 и ресурсы загрузчика

| Что использовано | Репозиторий / релиз |
|---|---|
| `OpenCore.efi`, `BOOTx64.efi`, `OpenRuntime.efi`, `OpenCanopy.efi`, `OpenHfsPlus.efi`, `AudioDxe.efi`, `ResetNvramEntry.efi` | [acidanthera/OpenCorePkg](https://github.com/acidanthera/OpenCorePkg), релиз [1.0.8](https://github.com/acidanthera/OpenCorePkg/releases/tag/1.0.8) (BSD-3-Clause) |
| `ocvalidate`, `macserial`, `macrecovery.py`, схема и примеры `config.plist`, ACPI-пример `SSDT-SBUS-MCHC.dsl` | [acidanthera/OpenCorePkg](https://github.com/acidanthera/OpenCorePkg) |
| Шрифты `Font_1x.*`, `Font_2x.*`, звук `OCEFIAudio_VoiceOver_Boot.mp3`, стандартные темы `Resources/Image/Acidanthera/{Chardonnay,GoldenGate,Syrah}`, файлы `Resources/Label/*` | [acidanthera/OcBinaryData](https://github.com/acidanthera/OcBinaryData) — бинарные ресурсы OpenCore (хеши файлов совпадают с ресурсами OpenCore 1.0.8) |

## 2. Kexts (актуальный EFI для Sequoia 15.x)

| Kext / версия | Репозиторий | Что взято |
|---|---|---|
| `Lilu.kext` 1.7.2 | [acidanthera/Lilu](https://github.com/acidanthera/Lilu) | Базовый kext-патчер, от него зависят другие kexts |
| `VirtualSMC.kext` 1.3.8 | [acidanthera/VirtualSMC](https://github.com/acidanthera/VirtualSMC) | Эмуляция SMC |
| `WhateverGreen.kext` 1.7.1 | [acidanthera/WhateverGreen](https://github.com/acidanthera/WhateverGreen) | Поддержка RX 6600 (Navi 23), HDMI/DP-звук, `agdpmod=pikera` |
| `AppleALC.kext` 1.9.8 | [acidanthera/AppleALC](https://github.com/acidanthera/AppleALC) | Звук ALC897, `layout-id=12` |
| `RestrictEvents.kext` 1.1.6 | [acidanthera/RestrictEvents](https://github.com/acidanthera/RestrictEvents) | Патчи событий/обновлений |
| `HibernationFixup.kext` 1.5.4 | [acidanthera/HibernationFixup](https://github.com/acidanthera/HibernationFixup) | Совместимость с гибернацией |
| `BlueToolFixup.kext` 2.7.2 | [acidanthera/BrcmPatchRAM](https://github.com/acidanthera/BrcmPatchRAM) | Патч Bluetooth для macOS 12+ |
| `AppleMCEReporterDisabler.kext` 1.2 | [naveenkrdy/Misc](https://github.com/naveenkrdy/Misc) (`Kexts/AppleMCEReporterDisabler.kext`), автор XLNC; зеркало: [вложение в acidanthera/bugtracker](https://github.com/acidanthera/bugtracker/files/3703498/AppleMCEReporterDisabler.kext.zip), рекомендованное [Dortania](https://github.com/dortania/OpenCore-Install-Guide) | Отключение `AppleIntelMCEReporter` на AMD; `Info.plist` совпадает с файлом из naveenkrdy/Misc |
| `RealtekRTL8111.kext` 3.0.0 | [Mieze/RTL8111_driver_for_OS_X](https://github.com/Mieze/RTL8111_driver_for_OS_X) | Драйвер Ethernet RTL8111 (автор Laura Müller / Mieze) |
| `USBMap.kext` 1.0 | [corpnewt/USBMap](https://github.com/corpnewt/USBMap) | Сгенерированная карта USB-портов для `iMacPro1,1`: `PTXH` (`02:00.0`) и `XHC0` (`2f:00.3`), Bluetooth на `HS07` |
| `AMDRyzenCPUPowerManagement.kext` 0.7.2, `SMCAMDProcessor.kext` 1.0.1 | [trulyspinach/SMCAMDProcessor](https://github.com/trulyspinach/SMCAMDProcessor) | Управление питанием и мониторинг AMD Ryzen (автор trulyspinach) |
| `USBWakeFixup.kext` 1.0 | [osy/USBWakeFixup](https://github.com/osy/USBWakeFixup) | Исправление пробуждения по USB (автор osy86) |
| `AirportMtkWlan.kext` 2.4.3 | [Arxusion/AirportMtkWlan](https://github.com/Arxusion/AirportMtkWlan), релиз [v2.4.3](https://github.com/Arxusion/AirportMtkWlan/releases/tag/v2.4.3) | Нативный Wi-Fi для MT7922 на Sequoia (Darwin 24); `Info.plist` совпадает с релизом v2.4.3 |
| `SimpleMtkBtFw.kext` 1.0.0, `SimpleMtkBtPatcher.kext` 1.0.0 | [laobamac/SimpleMtkBtFw](https://github.com/laobamac/SimpleMtkBtFw), релиз [1.0.0](https://github.com/laobamac/SimpleMtkBtFw/releases/tag/1.0.0) | Прошивка и патчер Bluetooth MediaTek MT7922; бинарники и `Info.plist` совпадают с release-архивом 1.0.0 |

### Upstream-проекты, на которых основан `AirportMtkWlan.kext`

По данным `CREDITS.md` репозитория [Arxusion/AirportMtkWlan](https://github.com/Arxusion/AirportMtkWlan/blob/main/CREDITS.md):

- [OpenIntelWireless/itlwm](https://github.com/OpenIntelWireless/itlwm) — оригинальный `AirportItlwm` / `net80211` (zxystd).
- [laobamac/itlwm](https://github.com/laobamac/itlwm) — наработки `AirportItlwm` для Sequoia/Tahoe.
- [laobamac/SimpleMtkWlan](https://github.com/laobamac/SimpleMtkWlan) — базовая реализация MediaTek HAL/WCL.
- [pengubow/SimpleMtkWlan](https://github.com/pengubow/SimpleMtkWlan) — адаптация `AirportMtkWlan` под MediaTek HAL.
- [flxxxxddd/SimpleMtkWlan](https://github.com/flxxxxddd/SimpleMtkWlan) — bring-up MT7921/RZ608 и сборки для Tahoe.
- [yusufcanyavic/YYavicWiFi](https://github.com/yusufcanyavic/YYavicWiFi) — RX BlockAck, HE TLVs и A-MSDU.
- [acidanthera/MacKernelSDK](https://github.com/acidanthera/MacKernelSDK) — SDK для сборки kexts.
- Также в коде используются наработки OpenBSD `mwx(4)` и Linux `mt76` (не GitHub-репозитории проекта).

### Upstream `SimpleMtkBtFw`

В `README` проекта [laobamac/SimpleMtkBtFw](https://github.com/laobamac/SimpleMtkBtFw) указаны:

- [OpenIntelWireless/IntelBluetoothFirmware](https://github.com/OpenIntelWireless/IntelBluetoothFirmware) — оригинальный фреймворк и подход к загрузке прошивок (zxystd и контрибьюторы).

## 3. ACPI (SSDT) и патчи

| Файл / патч | Репозиторий | Что взято |
|---|---|---|
| `SSDT-CPUR.aml` | [dortania/Getting-Started-With-ACPI](https://github.com/dortania/Getting-Started-With-ACPI) (`extra-files/compiled/SSDT-CPUR.aml`); исходник — [naveenkrdy/Misc](https://github.com/naveenkrdy/Misc) (`SSDTs/Source/SSDT-CPUR.dsl`) | Исправление описания CPU для B550; локальный файл побайтно совпадает с compiled-версией Dortania |
| `SSDT-EC.aml` | [corpnewt/SSDTTime](https://github.com/corpnewt/SSDTTime) | Сгенерированный SSDT для встроенного контроллера (OEM ID `CORP`, таблица `SsdtEC`) |
| `SSDT-USBX.aml` | [corpnewt/SSDTTime](https://github.com/corpnewt/SSDTTime) | Сгенерированные параметры питания USB (OEM ID `CORP`, таблица `SsdtUsbx`) |
| `SSDT-GPRW.aml` + ACPI-патч `GPRW` → `XPRW` | [dortania/OpenCore-Post-Install](https://github.com/dortania/OpenCore-Post-Install) (`extra-files/SSDT-GPRW.aml`, `extra-files/GPRW-Patch.plist`) | Исправление мгновенного пробуждения; локальный `.aml` побайтно совпадает с файлом из репозитория |
| `SSDT-USBW.aml` | [osy/USBWakeFixup](https://github.com/osy/USBWakeFixup) (`SSDT-USBW.dsl`) | Виртуальное устройство пробуждения USB; путь адаптирован под контроллер `PTXH` |
| `SSDT-SBUS-MCHC.aml` | [acidanthera/OpenCorePkg](https://github.com/acidanthera/OpenCorePkg) (`Docs/AcpiSamples/Source/SSDT-SBUS-MCHC.dsl`) | SMBus/MCHC-совместимость; скомпилировано из примера OpenCorePkg (OEM ID `ACDT`, таблица `MCHCSBUS`) |
| AMD-патчи ядра (25 записей в `Kernel → Patch`, часть выключена) | [AMD-OSX/AMD_Vanilla](https://github.com/AMD-OSX/AMD_Vanilla) (`patches.plist`) | Патчи `algrey`, `Visual`, `Shaneee`, `Zormeister`, `CaseySJ` и др. для 6-ядерного Ryzen 5 5600XT; не меняйте `Replace`/`Mask` без необходимости |

## 4. Тема OpenCanopy и фон

| Что использовано | Репозиторий |
|---|---|
| Иконки `EFI/OC/Resources/Image/Custom/FlatTile180/*.icns` | [blackosx/OpenCanopyIcons](https://github.com/blackosx/OpenCanopyIcons), путь [`Set5/FlatTile/FlatTile_180`](https://github.com/blackosx/OpenCanopyIcons/tree/master/Set5/FlatTile/FlatTile_180) — лицензия CC0 1.0 Universal (`LICENSE.txt` лежит в папке темы) |
| `Background.icns` (тёмно-синий фон с авророй, 1920×1080 и 3840×2160) | Собственный фон этого проекта, не из стороннего репозитория |

## 5. Инструменты и руководства

Эти проекты не поставляются в виде бинарников в EFI, но использовались при сборке/настройке или рекомендованы в README:

| Инструмент / руководство | Репозиторий | Назначение |
|---|---|---|
| GenSMBIOS | [corpnewt/GenSMBIOS](https://github.com/corpnewt/GenSMBIOS) | Генерация собственных `SystemSerialNumber`, `MLB`, `SystemUUID` для `iMacPro1,1` |
| ProperTree | [corpnewt/ProperTree](https://github.com/corpnewt/ProperTree) | Редактирование `config.plist` |
| SSDTTime | [corpnewt/SSDTTime](https://github.com/corpnewt/SSDTTime) | Генерация `SSDT-EC.aml` и `SSDT-USBX.aml` |
| USBMap | [corpnewt/USBMap](https://github.com/corpnewt/USBMap) | Создание `USBMap.kext` |
| USBToolBox | [USBToolBox/tool](https://github.com/USBToolBox/tool), [USBToolBox/kext](https://github.com/USBToolBox/kext) | Альтернативный инструмент для пересборки USB-карты (в этой сборке не использовался, упомянут в README) |
| OpenCore Install Guide (Dortania) | [dortania/OpenCore-Install-Guide](https://github.com/dortania/OpenCore-Install-Guide) | Руководство по OpenCore, AMD Zen, BIOS, quirk'ам и SMBIOS |
| Getting Started With ACPI (Dortania) | [dortania/Getting-Started-With-ACPI](https://github.com/dortania/Getting-Started-With-ACPI) | Руководство и compiled `SSDT-CPUR.aml` |
| OpenCore Post-Install (Dortania) | [dortania/OpenCore-Post-Install](https://github.com/dortania/OpenCore-Post-Install) | USB-маппинг, исправление instant wake (`SSDT-GPRW`) |
| slickstick | [mjevange/slickstick](https://github.com/mjevange/slickstick) | Сборка установочной флешки macOS на Linux (`build_intel_full`) |
| OpenCorePkg utilities | [acidanthera/OpenCorePkg](https://github.com/acidanthera/OpenCorePkg) | `ocvalidate`, `macserial`, `macrecovery.py` |
| AMD Vanilla | [AMD-OSX/AMD_Vanilla](https://github.com/AMD-OSX/AMD_Vanilla) | Актуальные AMD-патчи ядра |
| Limine | [limine-bootloader/limine](https://github.com/limine-bootloader/limine) | Загрузчик Linux на внутреннем ESP; в репозиторий не входит, но сохраняется скриптом и запускается из меню OpenCore через `BlessOverride` |

## 6. Старый Sonoma-архив

`EFI-OC-1.0.8-Sonoma-MSI-B550M.zip` — историческая сборка для macOS 14 (Darwin 23). В ней вместо `AirportMtkWlan` используется:

- `AirportMtwlm.kext` 1.0.0 (`com.nvme.AirportMtwlm`, автор в `Info.plist`: NVMe) — [HackSucks/mtwlm](https://github.com/HackSucks/mtwlm), релиз [v1.0.0](https://github.com/HackSucks/mtwlm/releases/tag/v1.0.0), ассет `AirportMtwlm-1.0.0-sonoma.zip` (GPL-2.0). Бинарник и `Info.plist` побайтно совпадают с этим релизом. Драйвер портирован с OpenBSD `mwx(4)`, вдохновлён [OpenIntelWireless/itlwm](https://github.com/OpenIntelWireless/itlwm) и в основном EFI для Sequoia не используется.

Остальные kexts, OpenCore, ACPI и ресурсы в Sonoma-архиве происходят из перечисленных выше репозиториев (версии могут отличаться от актуального Sequoia EFI).

## 7. Что сделано в рамках этого проекта

Без внешнего репозитория-источника:

- `EFI/OC/config.plist` — итоговая конфигурация OpenCore для MSI B550M PRO-VDH / Ryzen 5 5600XT / RX 6600 (с заглушками SMBIOS в публичной версии).
- `EFI/BOOT/.contentFlavour`, `EFI/BOOT/.contentVisibility`, `EFI/OC/.contentFlavour`, `EFI/OC/.contentVisibility`.
- `EFI/OC/Resources/Image/Custom/FlatTile180/Background.icns`.
- `install-opencore-to-esp.sh` — установка OpenCore на ESP с сохранением Limine и fallback `EFI/BOOT/BOOTX64.EFI`.
- `README.md`, `CREDITS.md`.

## 8. Лицензии

- OpenCorePkg — BSD-3-Clause.
- Lilu, VirtualSMC, WhateverGreen, AppleALC, RestrictEvents, HibernationFixup, BrcmPatchRAM — лицензии соответствующих проектов Acidanthera (в основном BSD/MIT-совместимые; уточняйте в репозиториях).
- `AirportMtkWlan`, `SimpleMtkBtFw` и `AirportMtwlm` — GPL (GPL-3.0 и GPL-2.0; см. LICENSE в соответствующих репозиториях); при распространении изменённых версий проверяйте требования GPL.
- `blackosx/OpenCanopyIcons`, набор `FlatTile_180` — CC0 1.0 Universal (текст лицензии находится в `EFI/OC/Resources/Image/Custom/FlatTile180/LICENSE.txt`).
- Остальные kexts и утилиты — под лицензиями их авторов; смотрите `Info.plist`, `LICENSE` и исходные репозитории.
- Бинарники сторонних проектов в этом репозитории не перелицензируются.
