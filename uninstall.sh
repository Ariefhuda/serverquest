#!/usr/bin/env bash
# Hapus Server Quest (game-nya saja). Paket yang kamu pasang saat main
# (nginx, mariadb, docker, dll) dan user pemain TIDAK dihapus.
#   sudo ./uninstall.sh            → hapus game + progres
#   sudo ./uninstall.sh --reset    → hapus progres saja, mulai dari quest 1
set -euo pipefail
[ "$(id -u)" -eq 0 ] || { echo "Jalankan sebagai root: sudo $0 $*"; exit 1; }
VAR=/var/lib/serverquest

if [ "${1:-}" = "--reset" ]; then
  rm -rf "$VAR/state" "$VAR/flags" "$VAR"/answer_* "$VAR"/port_*
  mkdir -p "$VAR/state" "$VAR/flags"; chmod 700 "$VAR/state" "$VAR/flags"
  /opt/serverquest/engine --build-world
  echo "Progres direset. Selamat berpetualang lagi!"
  exit 0
fi

rm -rf /opt/serverquest "$VAR"
rm -f /usr/local/bin/quest /usr/local/bin/q /etc/sudoers.d/serverquest \
      /etc/profile.d/zz-serverquest.sh /etc/serverquest.conf
echo "Server Quest dihapus. User pemain & paket lain dibiarkan."
