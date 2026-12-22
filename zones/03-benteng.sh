# Zona 3 — Benteng Izin (permission, sudo, user & group)
ZNAME[3]="Benteng Izin"; ZICON[3]="🏰"; ZRANK[3]="Penjaga Gerbang"
ZDESC[3]="chmod, chown, sudo, user & group"
ZQ[3]="3.1 3.2 3.3 3.4 3.5"

q_3_1() {
  TITLE="Surat yang Terkunci"; XP=15; TYPE=flag
  story() { cat <<'EOF'
Di gerbang benteng ada surat atas NAMAMU sendiri. Tapi
saat dibuka: "Permission denied". Lho, punya sendiri
kok tidak boleh dibaca?
EOF
  }
  lesson() { cat <<'EOF'
Lihat izin dengan ls -l:

  -rw-r--r--  1 arief arief  120  surat.txt
  │└┬┘└┬┘└┬┘    └─┬─┘ └─┬─┘
  │ │  │  │     pemilik grup
  │ │  │  └─ others (orang lain)
  │ │  └──── group  (anggota grup)
  │ └─────── user   (pemilik)
  └───────── - = file, d = folder

  r = read (baca)   w = write (tulis)   x = execute

Mengubah izin dengan chmod:
  chmod u+r file    → user tambah read
  chmod g-w file    → group cabut write
  chmod o-rwx file  → others cabut semua
  chmod +x file     → semua tambah execute

Versi angka (r=4, w=2, x=1, dijumlah):
  chmod 644 file    → rw-r--r--  (file biasa)
  chmod 600 file    → rw-------  (rahasia, mis. key)
  chmod 755 file    → rwxr-xr-x  (script / folder)
EOF
  }
  task() { cat <<'EOF'
File ~/benteng/surat-terkunci.txt milikmu, tapi semua
izinnya dicabut (----------). Beri dirimu izin baca,
lalu baca flag-nya.
EOF
  }
  HINTS=(
    "ls -l ~/benteng — lihat kolom izinnya: ---------- artinya tidak ada yang boleh apa-apa."
    "Kamu pemiliknya, jadi kamu boleh mengubah izinnya dengan chmod."
    "chmod u+r ~/benteng/surat-terkunci.txt  lalu  cat ~/benteng/surat-terkunci.txt"
  )
  CHEAT=(
    "ls -l               # lihat izin"
    "chmod u+r file      # tambah izin baca untuk pemilik"
    "chmod 644 file      # rw-r--r-- file biasa"
    "chmod 600 file      # rw------- rahasia"
    "chmod 755 file      # rwxr-xr-x script/folder"
  )
  world() {
    local f; f=$(make_flag 3.1 izin)
    printf 'Surat untuk pemilik benteng.\nIzin dasar: r=4 w=2 x=1.\n%s\n' "$f" | put_p "$PH/benteng/surat-terkunci.txt" 000
    own_p "$PH/benteng"
  }
  debrief() { cat <<'EOF'
Error "Permission denied" adalah error paling sering di
server. Sekarang kamu tahu cara membacanya: ls -l dulu,
lihat siapa pemiliknya dan izinnya, baru perbaiki.
EOF
  }
}

q_3_2() {
  TITLE="Mantra Penjaga Gerbang"; XP=15; TYPE=flag
  story() { cat <<'EOF'
Penjaga gerbang memberimu gulungan mantra (sebuah
script). "Bacakan mantra ini dan gerbang terbuka."
Tapi saat kamu coba menjalankannya... ditolak.
EOF
  }
  lesson() { cat <<'EOF'
Script = file berisi kumpulan perintah. Baris pertama
yang diawali #! (shebang) menentukan siapa penerjemahnya:
  #!/bin/bash

Cara menjalankan script di folder sekarang:
  ./mantra.sh       ← ./ artinya "file di folder ini"

Kenapa harus ./ ? Demi keamanan, Linux tidak mencari
program di folder sekarang, hanya di folder di $PATH
(/usr/bin, /usr/local/bin, ...).

Agar bisa dijalankan, file butuh izin x (execute):
  chmod +x mantra.sh
  ./mantra.sh

Alternatif tanpa izin x:  bash mantra.sh
EOF
  }
  task() { cat <<'EOF'
Jalankan ~/benteng/mantra.sh DENGAN cara ./mantra.sh
(beri dulu izin execute). Mantra akan menampilkan flag.
EOF
  }
  HINTS=(
    "cd ~/benteng  lalu coba  ./mantra.sh  — baca pesan errornya."
    "Permission denied = belum punya izin x. Pakai chmod."
    "chmod +x mantra.sh  lalu  ./mantra.sh"
  )
  CHEAT=(
    "chmod +x script.sh  # izinkan dijalankan"
    "./script.sh         # jalankan dari folder ini"
    "bash script.sh      # jalankan tanpa izin x"
    "#!/bin/bash         # shebang di baris pertama"
  )
  world() {
    local f b; f=$(make_flag 3.2 mantra); b=$(printf '%s' "$f" | base64)
    put_p "$PH/benteng/mantra.sh" 644 <<EOF
#!/bin/bash
# Mantra pembuka gerbang benteng
echo "🔮 Membacakan mantra..."
sleep 1
echo "Gerbang bergetar dan terbuka!"
echo "Flag: \$(echo '$b' | base64 -d)"
EOF
  }
  debrief() { cat <<'EOF'
Setiap script deploy, script backup, dan script install
yang kamu download butuh chmod +x. Error "Permission
denied" saat menjalankan script = 90% lupa chmod +x.
EOF
  }
}

q_3_3() {
  TITLE="Arsip Sang Raja (sudo)"; XP=20; TYPE=flag
  story() { cat <<'EOF'
Di menara benteng ada arsip milik Raja (root). Hanya
raja yang boleh membacanya. Untungnya, kamu tercatat
sebagai abdi kepercayaan raja...
EOF
  }
  lesson() { cat <<'EOF'
root = superuser, bisa melakukan APA SAJA (termasuk
menghancurkan server dalam 1 perintah).

sudo = "lakukan ini sebagai root", sekali saja:
  sudo cat /etc/shadow
  sudo apt install nginx
  sudo systemctl restart nginx

• Password yang diminta = password AKUNMU sendiri
• sudo -l         → apa saja yang boleh aku lakukan?
• sudo -i         → jadi root terus (hati-hati!)
• exit            → keluar dari mode root

Aturan emas:
  1. Pakai sudo HANYA kalau memang perlu.
  2. Baca ulang perintah sebelum Enter.
  3. JANGAN pernah: sudo rm -rf /  (menghapus semuanya)
  4. Semua sudo tercatat di log (auth.log). Admin tahu.
EOF
  }
  task() { cat <<'EOF'
Arsip ada di /opt/benteng/arsip-raja.txt — hanya root
yang boleh membacanya.
1. Coba baca biasa dulu, lihat errornya.
2. Baca dengan hak root. Ambil flag-nya.
EOF
  }
  HINTS=(
    "ls -l /opt/benteng/ — pemiliknya root, izinnya rw------- (600)."
    "Tambahkan sudo di depan perintah. Password = password akunmu."
    "sudo cat /opt/benteng/arsip-raja.txt"
  )
  CHEAT=(
    "sudo perintah       # jalankan sebagai root"
    "sudo -l             # cek hak sudo-ku"
    "sudo -i             # jadi root (exit untuk keluar)"
    "sudo !!             # ulang perintah terakhir pakai sudo"
  )
  world() {
    local f; f=$(make_flag 3.3 raja)
    mkdir -p /opt/benteng
    printf 'ARSIP RAJA — RAHASIA NEGARA\nHanya root yang boleh membaca ini.\n%s\n' "$f" > /opt/benteng/arsip-raja.txt
    chown root:root /opt/benteng/arsip-raja.txt; chmod 600 /opt/benteng/arsip-raja.txt
  }
  debrief() { cat <<'EOF'
Trik praktis: lupa sudo? Ketik  sudo !!  untuk mengulang
perintah terakhir dengan sudo. Di PSI nanti, kamu
mungkin dapat akses sudo — itu kepercayaan besar.
EOF
  }
}

q_3_4() {
  TITLE="Merekrut Pasukan Baru"; XP=25; TYPE=cek
  story() { cat <<'EOF'
Benteng butuh penjaga baru. Raja memerintahkan: "Rekrut
seorang prajurit, bentuk pasukan penjaga, dan masukkan
kau dan prajurit itu ke pasukan."
EOF
  }
  lesson() { cat <<'EOF'
Membuat user:
  sudo useradd -m -s /bin/bash budi
    -m → buatkan folder rumah /home/budi
    -s → shell yang dipakai
  sudo passwd budi            → set password-nya
  (versi interaktif: sudo adduser budi)

Grup = kumpulan user yang berbagi izin:
  sudo groupadd developer     → buat grup
  sudo usermod -aG developer budi
       -a = APPEND (tambah)  -G = grup tambahan
  ⚠  Lupa -a → user DIKELUARKAN dari grup lain!

Cek:
  id budi          → uid, grup-grupnya
  groups budi
  getent group developer

Data user tersimpan di /etc/passwd, grup di /etc/group.
Grup baru berlaku setelah login ulang (atau: newgrp).
EOF
  }
  task() { cat <<'EOF'
1. Buat user "prajurit" dengan folder rumah dan
   shell /bin/bash
2. Beri prajurit password (bebas, tapi ingat!)
3. Buat grup "penjaga"
4. Masukkan prajurit DAN dirimu ke grup penjaga
Lalu: quest cek
EOF
  }
  HINTS=(
    "sudo useradd -m -s /bin/bash prajurit  lalu  sudo passwd prajurit"
    "sudo groupadd penjaga"
    "sudo usermod -aG penjaga prajurit  dan  sudo usermod -aG penjaga \$USER   — cek: getent group penjaga"
  )
  CHEAT=(
    "sudo useradd -m -s /bin/bash NAMA  # user baru"
    "sudo passwd NAMA                   # set password"
    "sudo groupadd GRUP                 # grup baru"
    "sudo usermod -aG GRUP NAMA         # tambah ke grup (-a!)"
    "id NAMA ; getent group GRUP        # cek"
    "sudo userdel -r NAMA               # hapus user + rumahnya"
  )
  check() {
    need "User prajurit ada" id prajurit
    need "Folder /home/prajurit ada" test -d /home/prajurit
    need_sh "Shell prajurit = /bin/bash" "getent passwd prajurit | cut -d: -f7 | grep -qx /bin/bash"
    need_sh "prajurit sudah punya password" "getent shadow prajurit | cut -d: -f2 | grep -qv '^[!*]'"
    need "Grup penjaga ada" getent group penjaga
    need_sh "prajurit anggota penjaga" "id -nG prajurit | tr ' ' '\n' | grep -qx penjaga"
    need_sh "$P anggota penjaga" "id -nG '$P' | tr ' ' '\n' | grep -qx penjaga"
  }
  debrief() { cat <<'EOF'
Di PSI, setiap staf/developer biasanya dapat akun
sendiri (bukan berbagi root!) dan dimasukkan ke grup
sesuai perannya. Itu yang barusan kamu lakukan.
EOF
  }
}

q_3_5() {
  TITLE="Gudang Senjata Bersama"; XP=25; TYPE=cek
  story() { cat <<'EOF'
Pasukan penjaga butuh gudang senjata bersama. Semua
anggota penjaga boleh menyimpan dan mengambil barang,
orang luar tidak boleh mengintip sama sekali.
EOF
  }
  lesson() { cat <<'EOF'
Mengubah pemilik:
  sudo chown budi file          → ganti pemilik
  sudo chown budi:developer dir → pemilik + grup
  sudo chgrp developer dir      → ganti grup saja
  sudo chown -R ...             → rekursif (isi folder)

Folder bersama untuk satu grup:
  sudo mkdir /srv/proyek
  sudo chown root:developer /srv/proyek
  sudo chmod 2770 /srv/proyek
            │└┬┘
            │ └ 770 = rwx untuk user & grup, others nol
            └── 2 = SETGID: file baru di dalamnya
                otomatis ikut grup folder (developer)

Bertindak sebagai user lain (untuk tes):
  sudo -u budi touch /srv/proyek/coba.txt
EOF
  }
  task() { cat <<'EOF'
1. Buat folder /srv/gudang
2. Pemilik: root, grup: penjaga
3. Izin 2770 (grup bisa semua + setgid, others nol)
4. Sebagai prajurit, buat file
   /srv/gudang/daftar-senjata.txt
   (pakai sudo -u prajurit ...)
Lalu: quest cek
EOF
  }
  HINTS=(
    "sudo mkdir /srv/gudang  lalu  sudo chown root:penjaga /srv/gudang"
    "sudo chmod 2770 /srv/gudang   — cek: ls -ld /srv/gudang (harus drwxrws---)"
    "sudo -u prajurit touch /srv/gudang/daftar-senjata.txt   lalu  sudo ls -l /srv/gudang"
  )
  CHEAT=(
    "sudo chown user:grup path      # ganti pemilik & grup"
    "sudo chown -R user:grup dir    # rekursif"
    "sudo chmod 2770 dir            # folder tim (setgid)"
    "ls -ld dir                     # izin folder itu sendiri"
    "sudo -u user perintah          # jalankan sebagai user lain"
  )
  check() {
    local d=/srv/gudang
    need "Folder /srv/gudang ada" test -d $d
    need_sh "Pemilik = root" "[ \"\$(stat -c %U $d)\" = root ]"
    need_sh "Grup = penjaga" "[ \"\$(stat -c %G $d)\" = penjaga ]"
    need_sh "Izin = 2770 (drwxrws---)" "[ \"\$(stat -c %a $d)\" = 2770 ]"
    need_sh "daftar-senjata.txt dibuat oleh prajurit" "[ \"\$(stat -c %U $d/daftar-senjata.txt)\" = prajurit ]"
    need_sh "File otomatis ikut grup penjaga (efek setgid)" "[ \"\$(stat -c %G $d/daftar-senjata.txt)\" = penjaga ]"
  }
  debrief() { cat <<'EOF'
Folder /var/www yang dikelola beberapa developer, folder
upload bersama — semuanya pakai pola chown + 2770 ini.

🏰 Benteng Izin takluk! Berikutnya: Menara Mesin.
EOF
  }
}
