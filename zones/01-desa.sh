# Zona 1 — Desa Terminal (navigasi dasar)
ZNAME[1]="Desa Terminal"; ZICON[1]="🏘 "; ZRANK[1]="Penjelajah Terminal"
ZDESC[1]="navigasi, file, folder, mencari"
ZQ[1]="1.1 1.2 1.3 1.4 1.5 1.6 1.7"

q_1_1() {
  TITLE="Bangun di Desa Terminal"; XP=10; TYPE=flag
  story() { cat <<'EOF'
Kamu terbangun di sebuah desa tanpa jendela dan tanpa
tombol. Yang ada cuma kursor yang berkedip pelan...
Penduduk desa bilang: "Di sini kita bicara pakai TEKS.
Ada surat untukmu di rumahmu."
EOF
  }
  lesson() { cat <<'EOF'
Terminal = tempat kamu "ngobrol" dengan server lewat
teks. Pola perintah selalu begini:

   perintah  -opsi  argumen
   ls        -l     /home

Perintah pertama yang wajib hafal:
  whoami     → aku login sebagai siapa?
  hostname   → nama server ini apa?
  pwd        → aku sedang di folder mana?
               (print working directory)
  ls         → lihat isi folder (list)
  ls -l      → lihat detail: izin, pemilik, ukuran
  cat FILE   → tampilkan isi sebuah file

Jurus sakti keyboard:
  TAB        → lengkapi nama file otomatis
  ↑ / ↓      → ulang perintah sebelumnya
  Ctrl+C     → batalkan perintah yang macet
  Ctrl+L     → bersihkan layar (atau ketik: clear)
EOF
  }
  task() { cat <<'EOF'
1. Cari tahu kamu login sebagai siapa dan sedang di
   folder mana (whoami, pwd).
2. Lihat isi folder rumahmu.
3. Ada sebuah surat. Baca isinya — di dalamnya ada
   FLAG{...}. Kirim dengan:  quest jawab FLAG{...}
EOF
  }
  HINTS=(
    "Ketik ls lalu Enter untuk melihat file di folder sekarang."
    "Ada file bernama surat-pertama.txt. Pakai perintah cat untuk membacanya."
    "Ketik: cat surat-pertama.txt  (ketik 'cat su' lalu tekan TAB biar otomatis lengkap)"
  )
  CHEAT=(
    "whoami              # user yang sedang login"
    "hostname            # nama server"
    "pwd                 # posisi folder sekarang"
    "ls                  # isi folder"
    "ls -l               # isi folder + detail"
    "cat file.txt        # tampilkan isi file"
    "clear               # bersihkan layar (Ctrl+L)"
  )
  world() {
    local f; f=$(make_flag 1.1 desa)
    put_p "$PH/surat-pertama.txt" <<EOF
Halo, petualang!

Selamat datang di Desa Terminal. Kalau kamu bisa membaca
surat ini, berarti kamu sudah bisa 3 hal penting:
  - melihat isi folder (ls)
  - membaca file (cat)
  - dan tidak takut sama layar hitam :)

Ini flag pertamamu:

    $f

Kirim dengan:  quest jawab $f

Perjalananmu masih panjang: dari desa ini sampai ke
Istana Otomasi. Di ujung sana, kamu akan jadi sysadmin.

                                  — Tetua Desa
EOF
  }
  debrief() { cat <<'EOF'
whoami, pwd, ls — tiga perintah yang diketik sysadmin
setiap kali login ke server asing. Biasakan: "aku siapa,
aku di mana, ada apa di sini?" sebelum melakukan apa pun.
EOF
  }
}

q_1_2() {
  TITLE="Kunci Rumahmu Sendiri"; XP=10; TYPE=cek
  story() { cat <<'EOF'
Tetua Desa berbisik: "Password-mu itu masih password
bawaan. Semua orang tahu! Laptopmu pernah dicuri, kan?
Jangan sampai rumahmu di sini juga dibobol."
EOF
  }
  lesson() { cat <<'EOF'
Hal PERTAMA saat dapat akun baru di server: ganti
password bawaan.

  passwd        → ganti password akunmu sendiri

Alurnya:
  1. Ketik password LAMA (Current password)
  2. Ketik password BARU
  3. Ulangi password BARU

⚠  Waktu mengetik password, layar TIDAK menampilkan
   apa-apa (bahkan bintang * pun tidak). Itu normal!
   Ketik saja lalu Enter.

Password yang bagus: panjang > rumit.
  ✗ Arief2006      (nama + tahun, gampang ditebak)
  ✓ kopi-hujan-sepeda-medan   (4 kata acak)
EOF
  }
  task() { cat <<'EOF'
Ganti password akunmu (password awal: mulai123).
Pakai password yang kuat dan ingat baik-baik!
Lalu:  quest cek
EOF
  }
  HINTS=(
    "Perintahnya cuma satu kata: passwd"
    "Pertama ditanya password lama (mulai123), lalu password baru dua kali. Layar memang tidak menampilkan ketikan."
    "Kalau muncul 'BAD PASSWORD', password-mu terlalu pendek/mudah. Coba yang lebih panjang."
  )
  CHEAT=(
    "passwd              # ganti password sendiri"
    "sudo passwd USER    # (admin) ganti password user lain"
  )
  check() {
    need "Password sudah bukan password bawaan" bash -c "[ \"\$(getent shadow '$P' | cut -d: -f2)\" != \"\$(cat '$VAR/initial_hash')\" ]"
  }
  debrief() { cat <<'EOF'
Di dunia nyata, akun yang masih pakai password bawaan
adalah pintu masuk favorit peretas. Di PSI nanti, akun
baru = ganti password di menit pertama.
EOF
  }
}

q_1_3() {
  TITLE="Rahasia di Balik Layar"; XP=10; TYPE=flag
  story() { cat <<'EOF'
"Rumahmu menyimpan lebih banyak dari yang terlihat,"
kata seekor kucing yang entah dari mana bisa bicara.
"Beberapa barang sengaja disembunyikan."
EOF
  }
  lesson() { cat <<'EOF'
Di Linux, file yang namanya diawali titik (.) adalah
file TERSEMBUNYI. `ls` biasa tidak menampilkannya.

  ls -a        → tampilkan SEMUA, termasuk tersembunyi
  ls -la       → semua + detail (gabungan -l dan -a)

Contoh file tersembunyi penting:
  .bashrc      → pengaturan terminal kamu
  .ssh/        → kunci SSH (ingat key laptop yang dicuri!)
  .profile     → dijalankan saat login

Kamu juga akan melihat dua entri aneh:
  .   → folder ini sendiri
  ..  → folder di atasnya (induk)
EOF
  }
  task() { cat <<'EOF'
Ada file tersembunyi di folder rumahmu yang berisi
flag. Temukan dan baca!
EOF
  }
  HINTS=(
    "ls biasa tidak cukup. Tambahkan opsi untuk menampilkan 'all' (semua)."
    "Ketik: ls -a  — cari file yang diawali titik dan namanya mencurigakan."
    "cat .rahasia-desa"
  )
  CHEAT=(
    "ls -a               # tampilkan file tersembunyi (.namafile)"
    "ls -la              # semua + detail"
    "# .  = folder ini    .. = folder induk"
  )
  world() {
    local f; f=$(make_flag 1.3 tersembunyi)
    put_p "$PH/.rahasia-desa" <<EOF
Ssst... kamu menemukannya!
File yang diawali titik itu tersembunyi dari 'ls' biasa.

$f
EOF
  }
  debrief() { cat <<'EOF'
Banyak konfigurasi penting di server bersembunyi sebagai
dotfile (.env, .htaccess, .ssh). Waktu troubleshooting,
selalu pakai ls -la, bukan ls saja.
EOF
  }
}

q_1_4() {
  TITLE="Jalan Berliku ke Pasar"; XP=15; TYPE=flag
  story() { cat <<'EOF'
Di tengah desa ada papan petunjuk tua. Konon, siapa
yang mengikuti petunjuknya sampai habis akan menemukan
peta harta karun.
EOF
  }
  lesson() { cat <<'EOF'
Berpindah folder dengan cd (change directory):

  cd desa          → masuk ke folder "desa"
  cd ..            → naik satu tingkat (ke induk)
  cd ../..         → naik dua tingkat
  cd ~  atau  cd   → pulang ke folder rumah
  cd -             → kembali ke folder sebelumnya
  cd /etc          → lompat langsung (path absolut)

Dua jenis alamat (path):
  ABSOLUT → dimulai dari /  (akar), selalu sama
            contoh: /home/kamu/desa/pasar
  RELATIF → dihitung dari posisi sekarang
            contoh: desa/pasar  atau  ../pasar

~ adalah singkatan folder rumahmu (/home/namamu).

⌨  Tekan TAB terus-menerus waktu mengetik nama folder!
   Tekan TAB dua kali untuk lihat pilihan yang ada.
EOF
  }
  task() { cat <<'EOF'
Mulai dari folder ~/desa. Baca papan-petunjuk.txt dan
ikuti petunjuknya dari folder ke folder sampai kamu
menemukan flag.
Tips: pakai pwd kapan saja kalau bingung ada di mana.
EOF
  }
  HINTS=(
    "cd ~/desa  lalu  cat papan-petunjuk.txt"
    "Di setiap folder: ls dulu, lalu cat file petunjuknya. Kalau buntu, cd .. untuk mundur."
    "Jalurnya: ~/desa/pasar/lorong-kanan/toko-tua/laci — baca file di sana."
  )
  CHEAT=(
    "cd folder           # masuk folder"
    "cd ..               # naik satu tingkat"
    "cd ~   (atau cd)    # pulang ke rumah"
    "cd -                # balik ke folder sebelumnya"
    "cd /etc/nginx       # path absolut (dari /)"
    "pwd                 # cek posisi"
  )
  world() {
    local f; f=$(make_flag 1.4 penjelajah)
    local d=$PH/desa
    mkdir -p "$d/pasar/lorong-kiri" "$d/pasar/lorong-kanan/toko-tua/laci" "$d/pasar/lorong-kanan/toko-baru" "$d/sawah" "$d/sumur"
    put_p "$d/papan-petunjuk.txt" <<'EOF'
=== PAPAN PETUNJUK DESA ===
Harta karun ada di PASAR.
Masuk ke folder pasar, lalu baca petunjuk berikutnya.
(cd pasar)
EOF
    put_p "$d/sawah/catatan.txt" <<'EOF'
Cuma ada padi di sini. Kembali ke desa (cd ..) dan baca papan petunjuk.
EOF
    put_p "$d/sumur/catatan.txt" <<'EOF'
Sumurnya kering. Bukan di sini. (cd ..)
EOF
    put_p "$d/pasar/petunjuk.txt" <<'EOF'
Pasar punya dua lorong. Yang satu sepi, yang satu ada tokonya.
Coba lorong-kiri dulu. Kalau kosong, mundur (cd ..) dan coba yang lain.
EOF
    put_p "$d/pasar/lorong-kiri/catatan.txt" <<'EOF'
Lorong ini sepi... tidak ada toko.
Coba lorong sebelah:  cd ../lorong-kanan
(.. = naik satu tingkat, lalu masuk lorong-kanan)
EOF
    put_p "$d/pasar/lorong-kanan/petunjuk.txt" <<'EOF'
Ada dua toko. Toko baru isinya barang plastik.
Harta karun biasanya disimpan di toko TUA.
EOF
    put_p "$d/pasar/lorong-kanan/toko-baru/catatan.txt" <<'EOF'
Cuma ada ember plastik. Coba toko yang satunya. (cd ../toko-tua)
EOF
    put_p "$d/pasar/lorong-kanan/toko-tua/petunjuk.txt" <<'EOF'
Pemilik toko tua tersenyum: "Petanya kusimpan di laci."
EOF
    put_p "$d/pasar/lorong-kanan/toko-tua/laci/peta-harta.txt" <<EOF
Kamu menemukan peta harta karun!

$f

Bonus: coba ketik  pwd  — itulah path ABSOLUT tempat ini.
Lalu coba  cd ~  lalu  cat desa/pasar/lorong-kanan/toko-tua/laci/peta-harta.txt
(path relatif dari rumahmu) — sama-sama sampai!
EOF
    own_p "$d"
  }
  debrief() { cat <<'EOF'
Di server, config ada di path panjang seperti
/etc/nginx/sites-available/. Navigasi cepat dengan cd,
TAB, dan cd - akan menghemat waktumu berjam-jam.
EOF
  }
}

q_1_5() {
  TITLE="Rumah dengan Nama Nakal"; XP=15; TYPE=flag
  story() { cat <<'EOF'
Ada rumah aneh di ujung desa. Nama barang-barangnya
pakai spasi dan tanda minus. Banyak petualang gagal
membukanya karena terminal salah paham.
EOF
  }
  lesson() { cat <<'EOF'
Spasi memisahkan argumen. Jadi file "surat kakek.txt"
dianggap DUA file: "surat" dan "kakek.txt". Solusi:

  cat "surat kakek.txt"     → pakai tanda kutip
  cat surat\ kakek.txt      → escape spasi dengan \
  (TAB juga otomatis menambahkan \ untukmu)

File yang diawali tanda minus (-) dikira opsi:
  cat -rahasia.txt          ✗ dianggap opsi -r -a ...
  cat ./-rahasia.txt        ✓ ./ artinya "di folder ini"
  cat -- -rahasia.txt       ✓ -- artinya "opsi selesai"
EOF
  }
  task() { cat <<'EOF'
Di ~/desa/rumah-aneh ada dua bagian flag:
  • bagian 1 di file yang namanya pakai spasi
  • bagian 2 di file yang namanya diawali minus
Gabungkan keduanya jadi satu flag utuh.
EOF
  }
  HINTS=(
    "cd ~/desa/rumah-aneh lalu ls -l untuk melihat nama file yang tepat."
    "Bagian 1: cat \"surat dari kakek.txt\"   (pakai tanda kutip)"
    "Bagian 2: cat ./-bagian-kedua.txt   lalu gabungkan: bagian1 + bagian2 tanpa spasi"
  )
  CHEAT=(
    'cat "nama pakai spasi.txt"   # kutip untuk spasi'
    'cat nama\ pakai\ spasi.txt   # atau escape dengan \'
    "cat ./-file.txt             # file diawali minus"
    "rm -- -file.txt             # -- = akhir opsi"
  )
  world() {
    local f; f=$(make_flag 1.5 nakal)
    local p1=${f:0:12} p2=${f:12}
    local d=$PH/desa/rumah-aneh
    mkdir -p "$d"
    printf 'Bagian 1 dari flag:\n%s\n' "$p1" | put_p "$d/surat dari kakek.txt"
    printf 'Bagian 2 dari flag:\n%s\n' "$p2" | put_p "$d/-bagian-kedua.txt"
    echo "Ini cuma umpan. Flag ada di dua file lain." | put_p "$d/surat"
    own_p "$d"
  }
  debrief() { cat <<'EOF'
File dengan spasi sering muncul dari upload pengguna
Windows. Script yang lupa memberi tanda kutip bisa
menghapus file yang salah! Biasakan: "$variabel".
EOF
  }
}

q_1_6() {
  TITLE="Labirin Hutan Folder"; XP=20; TYPE=flag
  story() { cat <<'EOF'
Di belakang desa ada labirin ratusan folder. Di salah
satu sudutnya tersimpan KUNCI EMAS. Menelusurinya satu-
satu dengan cd bisa makan waktu seminggu...
EOF
  }
  lesson() { cat <<'EOF'
find = anjing pelacak di Linux. Pola dasarnya:

  find TEMPAT  KRITERIA

  find . -name "laporan.txt"     → cari nama persis
  find . -name "*.log"           → semua file .log
  find . -iname "*KUNCI*"        → abaikan besar/kecil
  find . -type d -name "backup"  → hanya folder (d)
  find . -type f -size +10M      → file > 10 MB
  find /var/log -mmin -30        → diubah 30 menit lalu

. artinya "mulai dari folder ini".
* adalah wildcard = "apa saja".

Tips: kalau hasilnya penuh "Permission denied", buang
error-nya:  find / -name x 2>/dev/null
EOF
  }
  task() { cat <<'EOF'
Di ~/desa/labirin ada ratusan folder. Cari file
bernama kunci-emas.txt (awas, banyak kunci palsu!)
lalu baca flag-nya.
EOF
  }
  HINTS=(
    "Jangan cd satu-satu. Pakai find mulai dari ~/desa/labirin."
    "find ~/desa/labirin -name \"kunci-emas.txt\""
    "Setelah ketemu path-nya, cat path/lengkap/kunci-emas.txt (salin path dari hasil find)."
  )
  CHEAT=(
    'find . -name "file.txt"        # cari nama persis'
    'find . -iname "*kata*"         # wildcard, abaikan kapital'
    "find . -type d -name backup    # cari folder"
    "find / -size +100M 2>/dev/null # file besar, buang error"
    "find /var/log -mmin -30        # diubah 30 menit terakhir"
  )
  world() {
    local f; f=$(make_flag 1.6 pelacak)
    local d=$PH/desa/labirin a b c
    for a in utara selatan timur barat; do
      for b in pohon-{1..6}; do
        for c in cabang-{1..5}; do mkdir -p "$d/$a/$b/$c"; done
      done
    done
    for a in utara timur barat selatan; do
      echo "Kunci palsu! Ini cuma kunci perak." > "$d/$a/pohon-2/cabang-3/kunci-perak.txt"
      echo "Kunci karatan. Bukan ini." > "$d/$a/pohon-5/cabang-1/kunci-besi.txt"
    done
    echo "Emas palsu (kunci-emas-palsu). Nama filenya beda, kan?" > "$d/utara/pohon-6/cabang-5/kunci-emas-palsu.txt"
    mkdir -p "$d/barat/pohon-4/cabang-2/lubang-rahasia"
    printf 'KUNCI EMAS ASLI!\n%s\n' "$f" > "$d/barat/pohon-4/cabang-2/lubang-rahasia/kunci-emas.txt"
    own_p "$d"
  }
  debrief() { cat <<'EOF'
"Config nginx-nya di mana ya?" → find / -name "*.conf"
"Log apa yang barusan berubah?" → find /var/log -mmin -5
find akan jadi teman setiamu di PSI.
EOF
  }
}

q_1_7() {
  TITLE="Bertanya pada Tetua (man & --help)"; XP=15; TYPE=jawab
  story() { cat <<'EOF'
Tetua Desa menutup bukunya: "Aku tidak akan selalu ada.
Sysadmin hebat bukan yang hafal semua perintah, tapi
yang tahu CARA MENCARI tahu."
EOF
  }
  lesson() { cat <<'EOF'
Tidak ada yang hafal semua opsi. Yang hebat tahu cara
membaca manual:

  ls --help          → ringkasan opsi (cepat)
  man ls             → manual lengkap
                       (↑↓ gulir, /kata cari, n berikutnya,
                        q keluar)
  ls --help | less   → kalau terlalu panjang, pakai less

Bonus jurus: saring bantuan dengan grep
  ls --help | grep size
  (| disebut "pipe", meneruskan output ke perintah lain —
   kamu akan mendalaminya di Zona 2)
EOF
  }
  task() { cat <<'EOF'
Kalau pakai `ls -l`, ukuran file tampil dalam byte
(mis. 4194304). Ada opsi `ls` yang menampilkan ukuran
dalam format mudah dibaca manusia (4.0M, 12K, 1.2G).

Opsi apa itu? Cari di ls --help atau man ls.
Jawab:  quest jawab -X   (X = huruf opsinya)
EOF
  }
  HINTS=(
    "Ketik: ls --help | less   lalu cari kata 'human' (ketik /human lalu Enter)."
    "Atau langsung: ls --help | grep human"
    "Opsinya -h (human-readable). Coba: ls -lh"
  )
  CHEAT=(
    "perintah --help     # bantuan singkat"
    "man perintah        # manual lengkap (q keluar, /cari)"
    "ls --help | grep X  # saring bantuan"
    "ls -lh              # ukuran mudah dibaca (K, M, G)"
  )
  answer() { printf '%s\n' "-h" "h" "--human-readable" "human-readable" "-lh"; }
  debrief() { cat <<'EOF'
Kamu baru saja belajar skill paling penting: mencari
jawaban sendiri. Waktu magang, `man` dan `--help` akan
menyelamatkanmu saat tidak ada senior di sebelahmu.

🏘  Zona Desa hampir/sudah taklukkan — berikutnya Hutan Teks!
EOF
  }
}
