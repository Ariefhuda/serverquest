# Zona 4 — Menara Mesin (proses, service, log, disk, cron)
ZNAME[4]="Menara Mesin"; ZICON[4]="⚙ "; ZRANK[4]="Montir Mesin"
ZDESC[4]="proses, systemd, journalctl, disk, cron"
ZQ[4]="4.1 4.2 4.3 4.4 4.5"

q_4_1() {
  TITLE="Monster Pemakan CPU"; XP=20; TYPE=cek
  story() { cat <<'EOF'
Mesin-mesin di menara berjalan lambat. Teknisi curiga
ada MONSTER yang menggerogoti tenaga mesin. Ia
menyamar sebagai proses bernama "monster-rakus".
EOF
  }
  lesson() { cat <<'EOF'
Setiap program yang berjalan = PROSES, punya nomor PID.

Melihat proses:
  ps aux                 → semua proses (snapshot)
  ps aux | grep nama     → cari proses tertentu
  pgrep -a nama          → cari PID by nama
  top  (atau htop)       → monitor live:
       P = urut CPU, M = urut RAM, q = keluar

Kolom penting di ps aux:
  USER  PID  %CPU  %MEM  ...  COMMAND

Menghentikan proses:
  kill PID       → minta berhenti baik-baik (SIGTERM)
  kill -9 PID    → paksa mati (SIGKILL) — pilihan
                   TERAKHIR, data bisa rusak
  pkill nama     → kill berdasarkan nama

Proses milik root hanya bisa di-kill dengan sudo.
EOF
  }
  task() { cat <<'EOF'
1. Buka top atau htop, lihat siapa yang makan CPU.
   (keluar dengan q)
2. Temukan PID proses monster-rakus.
3. Hentikan dia! (dia milik root lho)
Lalu: quest cek
EOF
  }
  HINTS=(
    "htop lalu tekan F6/P untuk urut CPU — atau: ps aux | grep monster"
    "Kolom kedua di ps aux adalah PID. Proses milik root butuh sudo untuk di-kill."
    "sudo kill <PID>   (atau: sudo pkill monster-rakus)"
  )
  CHEAT=(
    "ps aux | grep nama  # cari proses"
    "pgrep -a nama       # PID + perintah"
    "top / htop          # monitor live (q keluar)"
    "kill PID            # hentikan baik-baik"
    "kill -9 PID         # paksa (terakhir!)"
    "sudo pkill nama     # kill by nama"
  )
  world() {
    cat > /usr/local/sbin/monster-rakus <<'EOF'
#!/usr/bin/python3
# monster pemakan CPU (Server Quest)
import time
while True:
    s = sum(i*i for i in range(40000))
    time.sleep(0.04)
EOF
    chmod 755 /usr/local/sbin/monster-rakus
  }
  on_start() {
    pkill -x monster-rakus 2>/dev/null
    setsid nohup /usr/local/sbin/monster-rakus >/dev/null 2>&1 < /dev/null &
  }
  check() {
    need_sh "Monster-rakus sudah tidak berjalan" "! pgrep -x monster-rakus"
  }
  debrief() { cat <<'EOF'
"Server lemot!" → langkah pertama selalu: top/htop.
Lihat siapa yang makan CPU/RAM. Tapi ingat: di server
produksi, jangan asal kill — cari tahu dulu itu proses
apa dan milik siapa.
EOF
  }
}

q_4_2() {
  TITLE="Gerbang yang Tak Dijaga"; XP=20; TYPE=cek
  story() { cat <<'EOF'
Penjaga gerbang menara ternyata "tertidur" — service-
nya mati. Lebih parah: setiap kali menara restart, ia
tidak ikut bangun.
EOF
  }
  lesson() { cat <<'EOF'
SERVICE = program yang jalan terus di belakang layar
(nginx, mysql, ssh). Di Ubuntu dikelola oleh systemd
dengan perintah systemctl:

  systemctl status nginx      → kondisi + log terakhir
  sudo systemctl start nginx  → nyalakan sekarang
  sudo systemctl stop nginx   → matikan
  sudo systemctl restart nginx→ matikan lalu nyalakan
  sudo systemctl reload nginx → baca ulang config
                                 (tanpa putus koneksi)
  sudo systemctl enable nginx → ikut nyala saat boot
  sudo systemctl disable nginx→ tidak ikut saat boot
  sudo systemctl enable --now nginx → enable + start

PENTING: start ≠ enable!
  start  = nyala SEKARANG
  enable = nyala OTOMATIS setelah reboot
EOF
  }
  task() { cat <<'EOF'
Service bernama penjaga-gerbang sedang mati dan tidak
di-enable.
1. Cek statusnya.
2. Nyalakan sekarang DAN pastikan ikut nyala saat boot.
Lalu: quest cek
EOF
  }
  HINTS=(
    "systemctl status penjaga-gerbang  — perhatikan 'Active:' dan 'Loaded: ... disabled'."
    "Dua hal: start (sekarang) dan enable (saat boot). Butuh sudo."
    "sudo systemctl enable --now penjaga-gerbang"
  )
  CHEAT=(
    "systemctl status X             # cek"
    "sudo systemctl start|stop|restart X"
    "sudo systemctl reload X        # baca ulang config"
    "sudo systemctl enable --now X  # nyala + auto saat boot"
    "systemctl list-units --type=service --state=running"
  )
  world() {
    cat > /usr/local/bin/penjaga-gerbang <<'EOF'
#!/bin/bash
echo "Penjaga gerbang mulai berjaga."
while true; do echo "Gerbang aman. $(date +%T)"; sleep 60; done
EOF
    chmod 755 /usr/local/bin/penjaga-gerbang
    cat > /etc/systemd/system/penjaga-gerbang.service <<'EOF'
[Unit]
Description=Penjaga Gerbang Menara (Server Quest)

[Service]
ExecStart=/usr/local/bin/penjaga-gerbang
Restart=on-failure

[Install]
WantedBy=multi-user.target
EOF
    systemctl daemon-reload
  }
  check() {
    need "penjaga-gerbang aktif (running)" systemctl is-active penjaga-gerbang
    need "penjaga-gerbang enabled (ikut saat boot)" systemctl is-enabled penjaga-gerbang
  }
  debrief() { cat <<'EOF'
Kesalahan klasik admin baru: start service tapi lupa
enable. Server di-reboot tengah malam → website mati →
telepon berdering jam 3 pagi. Sekarang kamu tidak akan
mengulanginya. 😉
EOF
  }
}

q_4_3() {
  TITLE="Lonceng yang Rusak"; XP=30; TYPE=cek
  story() { cat <<'EOF'
Lonceng menara tidak mau berbunyi. Setiap kali
dinyalakan, ia langsung mati lagi. Mesin menyimpan
catatan kerusakannya... kalau kamu tahu cara membacanya.
EOF
  }
  lesson() { cat <<'EOF'
Service gagal? JANGAN menebak. Baca log-nya!

Alur troubleshooting (hafalkan!):
  1. systemctl status X       → apa kondisinya?
  2. journalctl -u X          → baca log lengkapnya
  3. perbaiki penyebabnya
  4. sudo systemctl restart X
  5. systemctl status X       → pastikan sudah hijau

journalctl = pembaca log systemd:
  journalctl -u nginx              → log service nginx
  journalctl -u nginx -n 30        → 30 baris terakhir
  journalctl -u nginx -f           → pantau live
  journalctl -u nginx --since "10 min ago"
  journalctl -p err -b             → semua error sejak boot
  journalctl -xe                   → error terbaru + penjelasan

Baca dari BAWAH ke atas — error terbaru di paling bawah.
EOF
  }
  task() { cat <<'EOF'
Service "lonceng" gagal terus.
1. Cek status dan baca log-nya dengan journalctl.
2. Temukan penyebabnya dan perbaiki (petunjuk: masalah
   ada di file config, butuh sudo untuk mengedit).
3. Restart dan pastikan statusnya active (running).
Lalu: quest cek
EOF
  }
  HINTS=(
    "systemctl status lonceng  lalu  journalctl -u lonceng -n 20"
    "Log bilang variabel SUARA tidak ditemukan di /etc/lonceng/lonceng.conf. Buka file itu: cat /etc/lonceng/lonceng.conf — ada typo?"
    "sudo nano /etc/lonceng/lonceng.conf  → ubah SAURA jadi SUARA, simpan, lalu  sudo systemctl restart lonceng"
  )
  CHEAT=(
    "systemctl status X        # 1. lihat kondisi"
    "journalctl -u X -n 50     # 2. baca log"
    "journalctl -u X -f        # pantau live"
    "journalctl -p err -b      # semua error sejak boot"
    "sudo systemctl restart X  # 4. restart setelah perbaiki"
  )
  world() {
    mkdir -p /etc/lonceng
    cat > /usr/local/bin/lonceng <<'EOF'
#!/bin/bash
CONF=/etc/lonceng/lonceng.conf
[ -f "$CONF" ] || { echo "ERROR: file config $CONF tidak ada"; exit 1; }
source "$CONF"
if [ -z "$SUARA" ]; then
  echo "ERROR: variabel SUARA tidak ditemukan di $CONF"
  echo "ERROR: periksa ejaan nama variabel di file config (baris ke-2?)"
  exit 1
fi
echo "Lonceng siap. Bunyi: $SUARA setiap ${JEDA:-60} detik"
while true; do echo "$SUARA!"; sleep "${JEDA:-60}"; done
EOF
    chmod 755 /usr/local/bin/lonceng
    cat > /etc/lonceng/lonceng.conf <<'EOF'
# Konfigurasi lonceng menara
SAURA=dentang
JEDA=60
EOF
    cat > /etc/systemd/system/lonceng.service <<'EOF'
[Unit]
Description=Lonceng Menara (Server Quest)

[Service]
ExecStart=/usr/local/bin/lonceng
Restart=on-failure
RestartSec=10

[Install]
WantedBy=multi-user.target
EOF
    systemctl daemon-reload
  }
  on_start() { systemctl enable lonceng; systemctl start lonceng; sleep 1; }
  check() {
    need_sh "Config punya SUARA=..." "grep -Eq '^SUARA=.+' /etc/lonceng/lonceng.conf"
    need "Service lonceng aktif (running)" systemctl is-active lonceng
  }
  debrief() { cat <<'EOF'
status → journalctl → perbaiki → restart → status.
Alur ini akan kamu pakai ratusan kali di PSI. Senior
akan lebih menghargai "aku sudah cek journalctl, error-
nya X" daripada "servicenya mati, kak".
EOF
  }
}

q_4_4() {
  TITLE="Menara Hampir Penuh!"; XP=25; TYPE=cek
  story() { cat <<'EOF'
Alarm berbunyi: gudang menara hampir penuh! Ada file
arsip lama berukuran raksasa tersembunyi di /var. Tapi
hati-hati — di sana juga ada database penting yang
TIDAK BOLEH dihapus.
EOF
  }
  lesson() { cat <<'EOF'
Disk penuh = website error, database crash, log
berhenti. Investigasi dengan:

  df -h                  → sisa ruang per partisi
  du -sh folder          → ukuran total sebuah folder
  du -sh /var/*          → ukuran tiap isi /var
  sudo du -h --max-depth=1 /var | sort -h
                         → urutkan dari kecil ke besar
  sudo find /var -type f -size +100M
                         → semua file > 100 MB
  ls -lh file            → ukuran file (human readable)

Biasanya pelakunya: log yang membengkak, backup lama,
file cache, upload yang menumpuk.

⚠  Sebelum hapus: TAHU itu file apa. Database aktif
   yang dihapus = bencana.
EOF
  }
  task() { cat <<'EOF'
1. Cek kondisi disk dengan df -h.
2. Cari file RAKSASA (lebih dari 100 MB) di dalam /var.
3. Hapus file ARSIP lama yang paling besar.
   JANGAN hapus file database!
Lalu: quest cek
EOF
  }
  HINTS=(
    "sudo find /var -type f -size +100M 2>/dev/null"
    "Akan ada 2 file: satu arsip lama (.bin di folder cache-lama), satu database (.db). Cek dengan ls -lh."
    "sudo rm /var/tmp/.cache-lama/backup-2019/arsip-raksasa.bin   (database.db biarkan!)"
  )
  CHEAT=(
    "df -h                             # sisa disk"
    "du -sh folder                     # ukuran folder"
    "sudo du -h --max-depth=1 /var | sort -h"
    "sudo find / -type f -size +100M 2>/dev/null"
    "ls -lh file                       # ukuran file"
  )
  on_start() {
    mkdir -p /var/tmp/.cache-lama/backup-2019 /var/lib/aplikasi-menara
    [ -f /var/tmp/.cache-lama/backup-2019/arsip-raksasa.bin ] || fallocate -l 400M /var/tmp/.cache-lama/backup-2019/arsip-raksasa.bin
    [ -f /var/lib/aplikasi-menara/database.db ] || fallocate -l 150M /var/lib/aplikasi-menara/database.db
  }
  check() {
    need "Arsip raksasa sudah dihapus" bash -c "[ ! -e /var/tmp/.cache-lama/backup-2019/arsip-raksasa.bin ]"
    need "Database TIDAK dihapus (aman!)" test -f /var/lib/aplikasi-menara/database.db
  }
  debrief() { cat <<'EOF'
"Disk penuh" adalah salah satu insiden paling sering di
server kampus. df -h → du → find -size → hapus dengan
yakin. Dan kamu tidak menghapus database. Hebat. 👏
EOF
  }
}

q_4_5() {
  TITLE="Detak Jantung Menara (cron)"; XP=25; TYPE=cek
  story() { cat <<'EOF'
Menara butuh detak jantung: setiap menit, mesin harus
mencatat bahwa ia masih hidup. Tanpa kamu harus
mengetik apa pun. Selamanya.
EOF
  }
  lesson() { cat <<'EOF'
cron = penjadwal tugas otomatis.

  crontab -e        → edit jadwalmu (pilih nano: 1)
  crontab -l        → lihat jadwalmu
  sudo crontab -e   → jadwal milik root

Format satu baris (5 kolom waktu + perintah):
  ┌───── menit (0-59)
  │ ┌─── jam (0-23)
  │ │ ┌─ tanggal (1-31)
  │ │ │ ┌ bulan (1-12)
  │ │ │ │ ┌ hari (0-7, 0/7=Minggu)
  * * * * *  perintah

Contoh:
  * * * * *     setiap menit
  */5 * * * *   setiap 5 menit
  0 2 * * *     setiap jam 02:00
  0 7 * * 1     setiap Senin jam 07:00

Tips: pakai PATH LENGKAP di cron
  (/home/kamu/file, bukan file saja).
Cek jadwal di crontab.guru (situs web).
EOF
  }
  task() { cat <<'EOF'
Buat cron job (milikmu sendiri, bukan root) yang SETIAP
MENIT menambahkan tanggal & jam ke file:
  ~/menara/detak.log
Petunjuk: perintah `date` menampilkan tanggal-jam,
dan >> menambahkan ke file.
Tunggu 1-2 menit, cek isinya, lalu: quest cek
EOF
  }
  HINTS=(
    "mkdir -p ~/menara  lalu  crontab -e  (pilih editor nano jika ditanya)"
    "Tambahkan satu baris di paling bawah: * * * * * date >> /home/$USER/menara/detak.log"
    "Simpan & keluar. Tunggu semenit, lalu: cat ~/menara/detak.log  — sudah ada isinya?"
  )
  CHEAT=(
    "crontab -e          # edit jadwal"
    "crontab -l          # lihat jadwal"
    "* * * * *   cmd     # tiap menit"
    "0 2 * * *   cmd     # tiap jam 2 pagi"
    "*/5 * * * * cmd     # tiap 5 menit"
  )
  check() {
    need_sh "Ada cron tiap menit yang menulis ke detak.log" "crontab -l -u '$P' 2>/dev/null | grep -v '^#' | grep -E '^\* \* \* \* \*' | grep -q 'detak.log'"
    need_sh "~/menara/detak.log terisi (cron benar-benar jalan)" "[ -s '$PH/menara/detak.log' ]"
    need_sh "detak.log diperbarui dalam 3 menit terakhir" "[ -n \"\$(find '$PH/menara/detak.log' -mmin -3)\" ]"
  }
  debrief() { cat <<'EOF'
Backup tiap malam, hapus log lama tiap minggu, renew
sertifikat SSL — semua pakai cron. Nanti di Istana kamu
akan membuat cron backup sungguhan.

(Detak jantung itu boleh kamu hapus: crontab -e, hapus
barisnya. Atau biarkan sebagai kenang-kenangan.)

⚙  Menara Mesin takluk! Berikutnya: Pelabuhan Jaringan.
EOF
  }
}
