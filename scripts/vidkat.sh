#!/bin/bash

set -e

# Дата для ALA
ALA_DATE="2025/05/02"

echo "[*] Створюю бекап pacman.conf та mirrorlist..."
sudo cp /etc/pacman.conf /etc/pacman.conf.bak
sudo cp /etc/pacman.d/mirrorlist /etc/pacman.d/mirrorlist.bak

echo "[*] Налаштовую Arch Linux Archive на дату $ALA_DATE..."
cat <<EOF | sudo tee /etc/pacman.d/mirrorlist
Server=https://archive.archlinux.org/repos/$ALA_DATE/\$repo/os/\$arch
EOF

echo "[*] Синхронізую базу пакетів..."
sudo pacman -Sy

echo "[*] Отримую список встановлених пакетів..."
installed_pkgs=$(pacman -Qnq)

echo "[*] Починаю даунгрейд..."
for pkg in $installed_pkgs; do
    echo "[-] Даунгрейд $pkg..."
    sudo pacman -S --noconfirm "$pkg"
done

echo "[*] Відновлюю mirrorlist..."
sudo mv /etc/pacman.d/mirrorlist.bak /etc/pacman.d/mirrorlist

echo "[*] Синхронізую базу знову..."
sudo pacman -Sy

echo "[✓] Даунгрейд завершено. Рекомендується перезавантажити систему."
