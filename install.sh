#!/usr/bin/env bash
# ╔══════════════════════════════════════════════╗
# ║  SERVER QUEST — installer                    ║
# ╚══════════════════════════════════════════════╝
# Pakai:
#   sudo ./install.sh [NAMA_PEMAIN] [TARGET_YYYY-MM-DD]
# atau langsung dari internet:
#   curl -fsSL https://raw.githubusercontent.com/Ariefhuda/serverquest/main/install.sh | sudo bash
#   curl -fsSL .../install.sh | sudo bash -s -- budi 2027-01-31
#
# ⚠  Jalankan di server/VM/container KHUSUS latihan (Ubuntu 22.04/24.04
#    atau Debian 12). Quest-nya memasang nginx, MariaDB, Docker, firewall,
#    dan mengubah config SSH — jangan di laptop/server produksi.
set -euo pipefail

REPO_URL="${SQ_REPO:-https://github.com/Ariefhuda/serverquest.git}"
PLAYER="${1:-petualang}"
TARGET="${2:-}"
DEST=/opt/serverquest
VAR=/var/lib/serverquest

c() { printf '\e[36m%s\e[0m\n' "$*"; }
die() { printf '\e[31m✗ %s\e[0m\n' "$*" >&2; exit 1; }

[ "$(id -u)" -eq 0 ] || die "Jalankan sebagai root: sudo $0 $*"
command -v apt-get >/dev/null || die "Butuh distro berbasis Debian/Ubuntu (apt)."
[ -d /run/systemd/system ] || die "Butuh systemd (VM, LXC, atau WSL dengan systemd aktif). Container Docker biasa tidak bisa."
[[ "$PLAYER" =~ ^[a-z_][a-z0-9_-]{0,30}$ ]] || die "Nama pemain tidak valid: $PLAYER (huruf kecil, angka, - atau _)"
if [ -n "$TARGET" ]; then date -d "$TARGET" >/dev/null 2>&1 || die "Tanggal target tidak valid: $TARGET (format YYYY-MM-DD)"; fi

c "▶ Memasang paket dasar..."
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
apt-get install -y -qq sudo curl git python3 jq rsync cron tree zip unzip \
  dnsutils iputils-ping iproute2 openssh-server nano less bash-completion >/dev/null

# Ambil file game: dari folder ini kalau ada, kalau tidak clone dari GitHub
SRC="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd || true)"
if [ -z "$SRC" ] || [ ! -f "$SRC/engine" ] || [ ! -d "$SRC/zones" ]; then
  c "▶ Mengunduh Server Quest dari $REPO_URL ..."
  SRC=$(mktemp -d)
  trap 'rm -rf "$SRC"' EXIT
  git clone -q --depth 1 "$REPO_URL" "$SRC"
fi

c "▶ Menyalin game ke $DEST ..."
mkdir -p "$DEST/zones"
install -m 755 "$SRC/engine" "$DEST/engine"
install -m 644 "$SRC/lib.sh" "$SRC/banner.txt" "$DEST/"
rm -f "$DEST"/zones/*.sh
install -m 644 "$SRC"/zones/*.sh "$DEST/zones/"
chown -R root:root "$DEST"; chmod 755 "$DEST" "$DEST/zones"

c "▶ Menyiapkan pemain: $PLAYER ..."
NEW_USER=0
if ! id "$PLAYER" >/dev/null 2>&1; then
  useradd -m -s /bin/bash -c "Petualang Server Quest" "$PLAYER"; NEW_USER=1
fi
echo "$PLAYER:mulai123" | chpasswd
usermod -aG sudo "$PLAYER"

mkdir -p "$VAR/state" "$VAR/flags"
chmod 755 "$VAR"; chmod 700 "$VAR/state" "$VAR/flags"
echo "$PLAYER" > "$VAR/player"; chmod 644 "$VAR/player"
getent shadow "$PLAYER" | cut -d: -f2 > "$VAR/initial_hash"; chmod 600 "$VAR/initial_hash"

if [ -n "$TARGET" ]; then echo "SQ_TARGET=\"$TARGET\"" > /etc/serverquest.conf
else : > /etc/serverquest.conf; fi
chmod 644 /etc/serverquest.conf

cat > /usr/local/bin/quest <<'W'
#!/bin/bash
exec sudo -n /opt/serverquest/engine "$@"
W
chmod 755 /usr/local/bin/quest
ln -sf /usr/local/bin/quest /usr/local/bin/q

cat > /etc/sudoers.d/serverquest <<EOF
$PLAYER ALL=(root) NOPASSWD: $DEST/engine
Defaults!$DEST/engine env_keep += "SQ_FORCE_COLOR"
EOF
chmod 440 /etc/sudoers.d/serverquest
visudo -cq || { rm -f /etc/sudoers.d/serverquest; die "sudoers tidak valid"; }

[ -d /etc/pve ] || touch /etc/.pve-ignore.hosts 2>/dev/null || true   # LXC Proxmox: jangan timpa /etc/hosts
systemctl enable --now cron >/dev/null 2>&1 || true
systemctl enable --now ssh  >/dev/null 2>&1 || true

cat > /etc/profile.d/zz-serverquest.sh <<'PF'
alias q=quest
complete -W "misi hint cek jawab peta daftar pilih belajar catatan sertifikat bantuan" quest q 2>/dev/null
if [ -n "$PS1" ] && [ -z "$SQ_SHOWN" ] && [ "$(id -un)" = "$(cat /var/lib/serverquest/player 2>/dev/null)" ]; then
  export SQ_SHOWN=1
  printf '\e[36m'; cat /opt/serverquest/banner.txt; printf '\e[0m'
  quest
fi
PF
chmod -x /etc/update-motd.d/10-help-text /etc/update-motd.d/50-motd-news 2>/dev/null || true

c "▶ Membangun dunia..."
"$DEST/engine" --build-world

echo
printf '\e[32m✓ Server Quest terpasang!\e[0m\n'
cat <<EOF

  Pemain   : $PLAYER
  Password : mulai123   (quest pertama menyuruhmu menggantinya)

  Mulai main:
    su - $PLAYER          # dari mesin ini
    ssh $PLAYER@<IP-ini>  # dari komputer lain

  Lalu ketik:  quest   (atau  q)
EOF
[ "$NEW_USER" -eq 1 ] || echo "  (User $PLAYER sudah ada sebelumnya; password-nya direset ke mulai123.)"
