# Zona 9 — Istana Otomasi (scripting, otomasi backup, hardening, BOSS)
ZNAME[9]="Istana Otomasi"; ZICON[9]="👑"; ZRANK[9]="SYSADMIN SEJATI"
ZDESC[9]="bash script, backup otomatis, hardening, BOSS"
ZQ[9]="9.1 9.2 9.3 9.4"

q_9_1() {
  TITLE="Mantra Pemeriksa Kerajaan"; XP=40; TYPE=cek
  story() { cat <<'EOF'
Raja ingin laporan kesehatan kerajaan setiap pagi:
disk, memori, dan apakah layanan penting hidup. Kamu
bosan mengetik perintah yang sama tiap hari. Saatnya
menulis MANTRA sendiri.
EOF
  }
  lesson() { cat <<'EOF'
Bash script = perintah-perintah yang kamu kenal,
disusun dalam file:

  #!/bin/bash
  # cek-server.sh — laporan kesehatan server

  DISK=$(df -h / | awk 'NR==2 {print $5}')
  RAM=$(free -m | awk 'NR==2 {print $7}')

  echo "=== Laporan $(hostname) — $(date '+%F %T') ==="
  echo "Disk terpakai: $DISK"
  echo "RAM tersedia : $RAM MB"

  for svc in nginx kota-app mariadb; do
    status=$(systemctl is-active "$svc")
    echo "$svc: $status"
  done

  if [ "$(systemctl is-active nginx)" != "active" ]; then
    echo "PERINGATAN: nginx mati!"
    exit 1
  fi

Konsep:
  VAR=nilai        (tanpa spasi di sekitar =)
  $(perintah)      → ambil output perintah
  "$VAR"           → selalu pakai kutip
  for x in a b c; do ...; done
  if [ kondisi ]; then ...; fi
  exit 0 = sukses, exit 1 = gagal
EOF
  }
  task() { cat <<'EOF'
Tulis script ~/istana/cek-server.sh (bisa dijalankan
dengan ./cek-server.sh) yang menampilkan:
  • persentase disk terpakai untuk /, contoh: Disk: 23%
    (harus ada kata "Disk" dan angka%)
  • RAM tersedia dalam MB (ada kata "RAM" dan angka)
  • status nginx, kota-app, dan mariadb, dengan format:
      nginx: active
      kota-app: active
      mariadb: active
Lalu: quest cek
EOF
  }
  HINTS=(
    "mkdir -p ~/istana && nano ~/istana/cek-server.sh — mulai dari contoh di 'quest belajar'."
    "chmod +x ~/istana/cek-server.sh && ~/istana/cek-server.sh — lihat outputnya, sesuaikan."
    "Formatnya harus persis 'nginx: active' — pakai echo \"\$svc: \$(systemctl is-active \$svc)\" di dalam for."
  )
  CHEAT=(
    'VAR=$(perintah)                     # simpan output'
    'for s in a b; do echo "$s"; done'
    'if [ "$x" != "ok" ]; then ...; fi'
    "df -h / | awk 'NR==2 {print \$5}'   # % disk"
    "free -m | awk 'NR==2 {print \$7}'   # RAM tersedia"
  )
  check() {
    local s=$PH/istana/cek-server.sh out
    need "Script ada" test -f "$s"
    need "Script executable (chmod +x)" test -x "$s"
    out=$(runuser -l "$P" -c "$s" 2>/dev/null)
    need "Menampilkan Disk + persen" bash -c 'echo "$0" | grep -Eiq "disk.*[0-9]+%"' "$out"
    need "Menampilkan RAM + angka" bash -c 'echo "$0" | grep -Eiq "ram.*[0-9]+"' "$out"
    need "Baris 'nginx: active'" bash -c 'echo "$0" | grep -Eq "nginx: *active"' "$out"
    need "Baris 'kota-app: active'" bash -c 'echo "$0" | grep -Eq "kota-app: *active"' "$out"
    need "Baris 'mariadb: active'" bash -c 'echo "$0" | grep -Eq "mariadb: *active"' "$out"
  }
  debrief() { cat <<'EOF'
Kamu baru saja mengotomatisasi pekerjaanmu sendiri.
Itu pola pikir sysadmin sejati: "Kalau aku mengetik
hal yang sama 3 kali, buat script."
EOF
  }
}

q_9_2() {
  TITLE="Penjaga Malam (Backup Otomatis)"; XP=50; TYPE=cek
  story() { cat <<'EOF'
Backup manual itu bagus... sampai kamu lupa. Dan kamu
PASTI akan lupa. Raja memerintahkan penjaga malam yang
tidak pernah tidur: script backup yang jalan sendiri
setiap jam 2 pagi.
EOF
  }
  lesson() { cat <<'EOF'
Script backup produksi (simpan sebagai root):
/usr/local/bin/backup-kota.sh

  #!/bin/bash
  set -euo pipefail          # berhenti kalau ada error
  TUJUAN=/srv/backup/$(date +%F)
  mkdir -p "$TUJUAN"

  # 1. database
  mysqldump kotaku | gzip > "$TUJUAN/kotaku.sql.gz"
  # 2. file website
  tar czf "$TUJUAN/www-kotaku.tar.gz" -C /var/www kotaku
  # 3. hapus backup lebih dari 7 hari
  find /srv/backup -mindepth 1 -maxdepth 1 -type d \
       -mtime +7 -exec rm -rf {} +

  echo "$(date '+%F %T') backup OK" >> /var/log/backup-kota.log

Jadwalkan di cron ROOT (karena butuh akses penuh):
  sudo crontab -e
  0 2 * * * /usr/local/bin/backup-kota.sh

tar:
  tar czf arsip.tar.gz folder   → bungkus + kompres
  tar tzf arsip.tar.gz          → lihat isi
  tar xzf arsip.tar.gz          → bongkar
EOF
  }
  task() { cat <<'EOF'
1. Buat /usr/local/bin/backup-kota.sh (milik root,
   executable) yang membuat folder
   /srv/backup/YYYY-MM-DD/ berisi:
     • kotaku.sql.gz      (dump database kotaku)
     • www-kotaku.tar.gz  (isi /var/www/kotaku)
   dan menghapus backup lebih dari 7 hari.
2. Jalankan sekali dengan sudo untuk mengetes.
3. Jadwalkan di crontab ROOT setiap hari jam 02:00.
Lalu: quest cek  (pemeriksa akan menjalankan scriptmu)
EOF
  }
  HINTS=(
    "sudo nano /usr/local/bin/backup-kota.sh — salin dari 'quest belajar', lalu sudo chmod +x."
    "Tes: sudo /usr/local/bin/backup-kota.sh && sudo ls -lh /srv/backup/\$(date +%F)/"
    "sudo crontab -e  → tambahkan:  0 2 * * * /usr/local/bin/backup-kota.sh   → cek: sudo crontab -l"
  )
  CHEAT=(
    "set -euo pipefail                # script berhenti saat error"
    "tar czf a.tar.gz -C /induk folder"
    "find /srv/backup -mindepth 1 -maxdepth 1 -mtime +7 -exec rm -rf {} +"
    "sudo crontab -e  →  0 2 * * * /usr/local/bin/backup-kota.sh"
  )
  check() {
    local s=/usr/local/bin/backup-kota.sh d
    d=/srv/backup/$(date +%F)
    need "Script ada & executable" test -x $s
    need_sh "Script milik root" "[ \"\$(stat -c %U $s)\" = root ]"
    rm -rf "$d"
    need "Script berjalan sukses (exit 0)" bash -c "$s"
    need_sh "Menghasilkan $d/kotaku.sql.gz yang valid" "gzip -t $d/kotaku.sql.gz && zcat $d/kotaku.sql.gz | grep -q 'CREATE TABLE'"
    need_sh "Menghasilkan $d/www-kotaku.tar.gz berisi index.html" "tar tzf $d/www-kotaku.tar.gz | grep -q 'index.html'"
    need_sh "Cron root jam 02:00 untuk backup-kota.sh" "crontab -l -u root 2>/dev/null | grep -v '^#' | grep -Eq '^0 +2 +\* +\* +\* +.*backup-kota\.sh'"
  }
  debrief() { cat <<'EOF'
Script backup + cron + rotasi 7 hari = sistem backup
yang tetap jalan walau kamu sedang liburan. Ini persis
tugas yang sering diberikan ke anak magang di tim server.
EOF
  }
}

q_9_3() {
  TITLE="Tembok Istana (Hardening SSH)"; XP=40; TYPE=cek
  story() { cat <<'EOF'
Mata-mata melaporkan: ribuan bot mengetuk pintu SSH
istana setiap hari, mencoba login sebagai root dengan
password acak. Tembok istana harus diperkuat.
EOF
  }
  lesson() { cat <<'EOF'
Config SSH server: /etc/ssh/sshd_config
Cara rapi: buat file tambahan di
  /etc/ssh/sshd_config.d/99-istana.conf

Pengaturan keamanan penting:
  PermitRootLogin no          → root tidak boleh login
                                langsung (pakai sudo)
  MaxAuthTries 3              → maks 3x salah per koneksi
  PasswordAuthentication no   → HANYA SSH key
                                (⚠ hati-hati, lihat bawah)
  AllowUsers budi prajurit    → whitelist user

Terapkan:
  sudo sshd -t                → TES config dulu!
  sudo systemctl restart ssh

⚠  ATURAN NYAWA: saat mengubah SSH, JANGAN tutup sesi
   yang sedang terbuka. Buka terminal BARU dan coba
   login. Kalau gagal, perbaiki dari sesi lama. Kalau
   kamu menutup sesi dan config salah → terkunci di
   luar servermu sendiri!

Lihat percobaan login gagal:
  sudo journalctl -u ssh | grep -i "failed"
EOF
  }
  task() { cat <<'EOF'
Perkuat SSH server ini:
  • PermitRootLogin no
  • MaxAuthTries 3
(PasswordAuthentication biarkan — kamu masih login
 pakai password lewat jump host.)
Tes config, restart ssh, lalu coba login lagi dari
terminal BARU sebelum menutup yang lama.
Lalu: quest cek
EOF
  }
  HINTS=(
    "sudo nano /etc/ssh/sshd_config.d/99-istana.conf"
    "Isi dua baris:  PermitRootLogin no   dan   MaxAuthTries 3"
    "sudo sshd -t && sudo systemctl restart ssh  →  cek: sudo sshd -T | grep -Ei 'permitrootlogin|maxauthtries'"
  )
  CHEAT=(
    "/etc/ssh/sshd_config.d/99-x.conf   # config tambahan"
    "PermitRootLogin no ; MaxAuthTries 3"
    "sudo sshd -t                        # tes config"
    "sudo sshd -T | grep -i root         # config efektif"
    "sudo systemctl restart ssh          # (JANGAN tutup sesi lama)"
  )
  check() {
    need "Config sshd valid (sshd -t)" sshd -t
    need_sh "PermitRootLogin no" "sshd -T 2>/dev/null | grep -qx 'permitrootlogin no'"
    need_sh "MaxAuthTries 3" "sshd -T 2>/dev/null | grep -qx 'maxauthtries 3'"
    need_sh "SSH masih menerima koneksi (port 22 LISTEN)" "ss -tln | grep -q ':22 '"
  }
  debrief() { cat <<'EOF'
Kamu baru saja menutup salah satu celah paling sering
dieksploitasi di internet. Dan kamu belajar aturan
nyawa: jangan tutup sesi lama saat mengubah SSH.

Satu langkah lagi. Bersiaplah untuk BOSS. 👑
EOF
  }
}

q_9_4() {
  TITLE="BOSS: Hari Pertama Magang di PSI"; XP=100; TYPE=cek
  story() { cat <<'EOF'
Senin pagi, hari pertama magang. Kopi belum habis,
telepon berdering:

  "Dek, website kota MATI! Dosen-dosen sudah komplain
   di grup. Bisa cek sekarang? Kakak lagi rapat."

Tidak ada yang memberi tahu apa yang rusak. Hanya ada
kamu, terminal, dan semua yang sudah kamu pelajari.
EOF
  }
  lesson() { cat <<'EOF'
Tidak ada pelajaran baru. Semua yang kamu butuhkan
SUDAH kamu kuasai. Ini metode investigasi insiden:

  1. REPRODUKSI  → curl -i http://localhost/
                   curl -i http://localhost/api/health
     Apa status code-nya? (000? 403? 502?)
  2. LAPISAN DEPAN → systemctl status nginx
                     sudo nginx -t
  3. LAPISAN BELAKANG → systemctl status kota-app
                        journalctl -u kota-app -n 30
                        sudo ss -tulpn  (port berapa?)
  4. LOG          → sudo tail /var/log/nginx/error.log
  5. IZIN FILE    → ls -l /var/www/kotaku/
  6. PERBAIKI satu per satu, ULANGI langkah 1 setiap
     selesai memperbaiki sesuatu.

Ingat: bisa jadi ada LEBIH DARI SATU masalah.
EOF
  }
  task() { cat <<'EOF'
Kembalikan kota hidup:
  • http://localhost/            → website (200)
  • http://localhost/api/health  → aplikasi (ok)
Gunakan quest cek kapan saja untuk melihat progres.
Semangat, Dek! 💪
EOF
  }
  HINTS=(
    "Mulai dari: curl -i localhost/ dan systemctl status nginx. Nginx mati? Kenapa tidak mau start? → sudo nginx -t"
    "nginx -t menunjuk file & baris yang salah (ada ; yang hilang). Setelah nginx hidup: halaman utama 403? → ls -l /var/www/kotaku/ (izin index.html?)"
    "API 502? → systemctl status kota-app + sudo ss -tulpn: aplikasinya jalan di port berapa? Cek PORT di /etc/systemd/system/kota-app.service, perbaiki, lalu daemon-reload + restart."
  )
  CHEAT=(
    "curl -i URL                      # 1. reproduksi"
    "systemctl status X ; sudo nginx -t"
    "journalctl -u X -n 30            # log"
    "sudo ss -tulpn                   # port"
    "sudo tail /var/log/nginx/error.log"
    "ls -l ; sudo chmod 644 file      # izin"
  )
  on_start() {
    # 1) config nginx rusak (titik koma hilang) + nginx mati
    local f
    f=$(grep -Rl 'proxy_pass' /etc/nginx/sites-enabled/ 2>/dev/null | head -1)
    [ -n "$f" ] && f=$(readlink -f "$f") && sed -i '0,/proxy_pass \([^;]*\);/s//proxy_pass \1/' "$f"
    systemctl stop nginx
    # 2) aplikasi jalan di port yang salah
    if [ -f /etc/systemd/system/kota-app.service ]; then
      sed -i 's/PORT=3000/PORT=3999/' /etc/systemd/system/kota-app.service
      systemctl daemon-reload; systemctl restart kota-app
    fi
    # 3) izin halaman utama rusak
    chmod 600 /var/www/kotaku/index.html 2>/dev/null
    chown root:root /var/www/kotaku/index.html 2>/dev/null
  }
  check() {
    need "Config nginx valid" nginx -t
    need "nginx aktif" systemctl is-active nginx
    need "kota-app aktif" systemctl is-active kota-app
    need "http://localhost/ → 200" http_ok http://127.0.0.1/
    need "http://localhost/api/health → ok" http_has http://127.0.0.1/api/health '"ok"'
  }
  debrief() { cat <<'EOF'
Kamu menemukan dan memperbaiki TIGA masalah sekaligus:
  1. config nginx rusak → nginx -t
  2. izin file salah    → 403 → ls -l, chmod
  3. port aplikasi salah → 502 → ss -tulpn, systemd
Itu bukan latihan pemula lagi. Itu kerja sysadmin
sungguhan.
EOF
  }
}
