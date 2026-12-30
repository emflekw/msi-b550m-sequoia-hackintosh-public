#!/bin/bash
# Установка/обновление OpenCore на внутренний ESP Linux-диска
# с сохранением Limine и надёжным fallback через EFI/BOOT/BOOTX64.EFI.
#
# По умолчанию ESP смонтирован в /boot (EFI лежит в /boot/EFI).
# Другой путь можно задать переменной: sudo ESP_MOUNT=/efi ./install-opencore-to-esp.sh
set -e

HERE="$(cd "$(dirname "$0")" && pwd)"
SRC="$HERE/EFI"
MOUNT="${ESP_MOUNT:-/boot}"
DST="$MOUNT/EFI"

if [ "$(id -u)" -ne 0 ]; then
  echo "Запустите через sudo: sudo $0" >&2
  exit 1
fi

[ -d "$DST" ] || { echo "ESP не найден в $DST (проверьте ESP_MOUNT)" >&2; exit 1; }
[ -d "$SRC/OC" ] || { echo "Нет $SRC/OC" >&2; exit 1; }
[ -f "$SRC/BOOT/BOOTx64.efi" ] || { echo "Нет $SRC/BOOT/BOOTx64.efi" >&2; exit 1; }

# В публичном шаблоне SMBIOS заменён заглушками — не даём случайно
# установить такой конфиг, пока пользователь не впишет свои данные.
if grep -q '<string>000000000000</string>' "$SRC/OC/config.plist" \
   || grep -q '<string>00000000000000000</string>' "$SRC/OC/config.plist"; then
  echo "ВНИМАНИЕ: в EFI/OC/config.plist стоят placeholder-значения SMBIOS." >&2
  echo "Сгенерируйте свои SystemSerialNumber, MLB, SystemUUID и ROM (см. README)." >&2
  if [ "${FORCE:-0}" != "1" ]; then
    echo "Если всё же нужно продолжить: sudo FORCE=1 $0" >&2
    exit 1
  fi
  echo "FORCE=1 — продолжаю с заглушками SMBIOS." >&2
fi

echo "ESP: $(findmnt -no SOURCE --target "$MOUNT" 2>/dev/null || echo '?')  ->  $DST"

# Определяем диск и номер раздела ESP для efibootmgr (без жёсткого /dev/sda).
ESP_SRC="$(findmnt -no SOURCE --target "$MOUNT" 2>/dev/null || true)"
ESP_DISK=""
ESP_PART=""
if [ -n "$ESP_SRC" ] && [ -b "$ESP_SRC" ]; then
  pkn="$(lsblk -no PKNAME "$ESP_SRC" 2>/dev/null | head -n1 || true)"
  prt="$(lsblk -no PARTN "$ESP_SRC" 2>/dev/null | head -n1 || true)"
  if [ -n "$pkn" ] && [ -n "$prt" ]; then
    ESP_DISK="/dev/$pkn"
    ESP_PART="$prt"
  fi
fi

# Резервная копия старого OpenCore на ESP
if [ -d "$DST/OC" ]; then
  bak="$DST/OC.bak.$(date +%Y%m%d-%H%M%S)"
  echo "Сохраняю старый OC в $bak"
  cp -a "$DST/OC" "$bak"
fi
rm -rf "$DST/OC"
cp -a "$SRC/OC" "$DST/OC"
# Бэкапы конфига храним только в проекте, не на ESP
rm -f "$DST/OC"/config.plist.bak-*

# Limine не трогаем: бинарник остаётся в EFI/limine, конфиг — limine.conf в корне ESP.
mkdir -p "$DST/BOOT" "$DST/limine"
if [ -f "$DST/limine/limine_x64.efi" ] && [ ! -f "$DST/limine/BOOTX64-limine-orig.efi" ]; then
  cp -a "$DST/limine/limine_x64.efi" "$DST/limine/BOOTX64-limine-orig.efi"
fi

# Ставим официальный OpenCore bootstrap в fallback-путь UEFI.
# Если там ещё лежит Limine — сначала сохраняем его рядом с limine_x64.efi.
if [ -f "$DST/BOOT/BOOTX64.EFI" ] && ! cmp -s "$DST/BOOT/BOOTX64.EFI" "$SRC/BOOT/BOOTx64.efi"; then
  if [ ! -f "$DST/limine/BOOTX64-limine-orig.efi" ]; then
    cp -a "$DST/BOOT/BOOTX64.EFI" "$DST/limine/BOOTX64-limine-orig.efi"
  fi
fi
cp -f "$SRC/BOOT/BOOTx64.efi" "$DST/BOOT/BOOTX64.EFI"

# Подпись пункта Limine в меню OpenCore
printf 'Linux (Limine)' > "$DST/limine/.contentDetails"
printf 'Linux' > "$DST/limine/.contentFlavour"

sync

# Отдельная запись UEFI не обязательна (fallback BOOTX64.EFI уже OpenCore),
# но помогает выбрать OpenCore через F11 и не зависит от конкретного /dev/sdX.
if command -v efibootmgr >/dev/null 2>&1 && [ -n "$ESP_DISK" ] && [ -n "$ESP_PART" ] && [ -b "$ESP_DISK" ]; then
  if efibootmgr -v 2>/dev/null | grep -Fq '\EFI\OC\OpenCore.efi'; then
    echo "Запись OpenCore уже есть в NVRAM."
  else
    efibootmgr -c -d "$ESP_DISK" -p "$ESP_PART" -L "OpenCore" -l '\EFI\OC\OpenCore.efi' || true
  fi
  efibootmgr -v || true
fi

echo
echo "Готово: OpenCore стоит в $DST/OC и в fallback $DST/BOOT/BOOTX64.EFI."
echo "В меню OpenCore: macOS и Linux (Limine). Limine/limine.conf не изменены."
