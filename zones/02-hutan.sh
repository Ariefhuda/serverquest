# Zona 2 — Hutan Teks (file & olah teks)
ZNAME[2]="Hutan Teks"; ZICON[2]="🌲"; ZRANK[2]="Penebang Teks"
ZDESC[2]="buat/salin/hapus, grep, pipe, editor"
ZQ[2]="2.1 2.2 2.3 2.4 2.5 2.6"

q_2_1() {
  TITLE="Membangun Pondok"; XP=15; TYPE=cek
  story() { cat <<'EOF'
Hutan Teks lebat dan gelap. Sebelum menjelajah, kamu
butuh pondok untuk menyimpan barang-barangmu.
EOF
  }
  lesson() { cat <<'EOF'
Membuat folder & file:
  mkdir pondok              → buat folder
  mkdir -p a/b/c            → buat folder bertingkat
  mkdir -p pondok/{x,y,z}   → buat x, y, z sekaligus
  touch file.txt            → buat file kosong

Menulis ke file (REDIRECT):
  echo "halo" > file.txt    → TIMPA isi file
  echo "lagi" >> file.txt   → TAMBAH di baris akhir

⚠  > menghapus isi lama tanpa bertanya!
   Salah ketik > padahal maksudnya >> = data hilang.

Cek hasil:  cat file.txt   atau   tree pondok
EOF
  }
  task() { cat <<'EOF'
1. Buat folder ~/pondok dengan 3 sub-folder:
   dapur, kamar, gudang
2. Buat file ~/pondok/kamar/catatan.txt yang:
   baris 1 berisi: halo server
   baris 2 berisi: aku siap
   (pakai echo dengan > lalu >>)
Lalu: quest cek
EOF
  }
  HINTS=(
    "mkdir -p ~/pondok/{dapur,kamar,gudang}  (tanpa spasi di dalam kurung kurawal)"
    'echo "halo server" > ~/pondok/kamar/catatan.txt'
    'echo "aku siap" >> ~/pondok/kamar/catatan.txt   lalu cek: cat ~/pondok/kamar/catatan.txt'
  )
  CHEAT=(
    "mkdir -p a/b/c              # folder bertingkat"
    "mkdir -p x/{satu,dua}       # banyak folder sekaligus"
    "touch file.txt              # file kosong"
    'echo "teks" > file          # TIMPA'
    'echo "teks" >> file         # TAMBAH'
    "tree folder                 # lihat struktur"
  )
  check() {
    local d=$PH/pondok
    need "Folder ~/pondok/dapur ada" test -d "$d/dapur"
    need "Folder ~/pondok/kamar ada" test -d "$d/kamar"
    need "Folder ~/pondok/gudang ada" test -d "$d/gudang"
    need "File ~/pondok/kamar/catatan.txt ada" test -f "$d/kamar/catatan.txt"
    need_sh "Baris 1 = 'halo server'" "sed -n 1p '$d/kamar/catatan.txt' | grep -qix 'halo server'"
    need_sh "Baris 2 = 'aku siap'" "sed -n 2p '$d/kamar/catatan.txt' | grep -qix 'aku siap'"
  }
  debrief() { cat <<'EOF'
> dan >> dipakai terus di dunia server: menyimpan output
ke log, membuat file config cepat, dsb. Ingat: satu
panah = timpa, dua panah = tambah.
EOF
  }
}

q_2_2() {
  TITLE="Beres-beres Gudang"; XP=20; TYPE=cek
  story() { cat <<'EOF'
Kamu menemukan gudang tua yang berantakan. Ada laporan
penting, foto-foto, dan tumpukan sampah. Waktunya beres-
beres!
EOF
  }
  lesson() { cat <<'EOF'
  cp a.txt b.txt            → salin (copy)
  cp a.txt folder/          → salin ke folder
  cp -r folderA folderB     → salin folder (rekursif)
  mv a.txt b.txt            → ganti nama (rename)
  mv a.txt folder/          → pindahkan (move)
  rm file.txt               → hapus file
  rm -r folder              → hapus folder + isinya

Wildcard *:
  mv *.jpg foto/            → pindahkan semua .jpg
  rm *.tmp                  → hapus semua .tmp

⚠  Linux TIDAK punya Recycle Bin. rm = hilang selamanya.
   Kebiasaan aman: ls *.tmp dulu, cek hasilnya,
   BARU rm *.tmp. Atau pakai rm -i (tanya dulu).
EOF
  }
  task() { cat <<'EOF'
Gudang ada di ~/hutan/gudang-berantakan. Lakukan:
1. SALIN laporan-penting.txt ke ~/pondok/gudang/
   (yang asli tetap di tempat)
2. Buat folder ~/pondok/gudang/foto lalu PINDAHKAN
   semua file .jpg ke sana
3. HAPUS semua file .tmp
4. HAPUS folder "bekas" beserta isinya
Lalu: quest cek
EOF
  }
  HINTS=(
    "cd ~/hutan/gudang-berantakan  lalu  ls -la  untuk melihat isinya."
    "cp laporan-penting.txt ~/pondok/gudang/   dan   mkdir ~/pondok/gudang/foto   lalu   mv *.jpg ~/pondok/gudang/foto/"
    "ls *.tmp (cek dulu!) lalu rm *.tmp   dan   rm -r bekas"
  )
  CHEAT=(
    "cp a b                # salin"
    "cp -r dirA dirB       # salin folder"
    "mv a b                # pindah / ganti nama"
    "rm file               # hapus (permanen!)"
    "rm -r folder          # hapus folder"
    "ls *.tmp && rm *.tmp  # cek dulu, baru hapus"
  )
  world() {
    local d=$PH/hutan/gudang-berantakan i
    mkdir -p "$d/bekas/kardus"
    echo "LAPORAN PENTING: stok kayu bulan ini 120 batang." > "$d/laporan-penting.txt"
    for i in 1 2 3 4 5; do echo "foto-$i (anggap ini gambar)" > "$d/foto-hutan-$i.jpg"; done
    for i in $(seq 1 10); do echo "sampah $i" > "$d/sampah-$i.tmp"; done
    echo "barang rongsok" > "$d/bekas/kardus/rongsok.txt"
    echo "kursi patah" > "$d/bekas/kursi.txt"
    echo "jangan hapus aku, aku peta hutan" > "$d/peta-hutan.txt"
    own_p "$PH/hutan"
  }
  check() {
    local d=$PH/hutan/gudang-berantakan g=$PH/pondok/gudang
    need "Laporan tersalin ke ~/pondok/gudang/" test -f "$g/laporan-penting.txt"
    need "Laporan asli masih ada (disalin, bukan dipindah)" test -f "$d/laporan-penting.txt"
    need_sh "5 foto ada di ~/pondok/gudang/foto/" "[ \$(ls '$g/foto/'*.jpg 2>/dev/null | wc -l) -eq 5 ]"
    need_sh "Tidak ada .jpg tersisa di gudang lama" "! ls '$d/'*.jpg >/dev/null 2>&1"
    need_sh "Semua file .tmp terhapus" "! ls '$d/'*.tmp >/dev/null 2>&1"
    need "Folder bekas terhapus" bash -c "[ ! -e '$d/bekas' ]"
    need "peta-hutan.txt TIDAK ikut terhapus" test -f "$d/peta-hutan.txt"
  }
  debrief() { cat <<'EOF'
Membersihkan file lama, memindahkan upload, menyalin
config sebelum diedit (cp nginx.conf nginx.conf.bak!)
— semua pakai cp, mv, rm. Dan kamu tidak menghapus
peta-hutan.txt. Itu tanda sysadmin yang hati-hati. 👍
EOF
  }
}

q_2_3() {
  TITLE="Gulungan Sepanjang 20.000 Baris"; XP=15; TYPE=flag
  story() { cat <<'EOF'
Penjaga hutan menyerahkan sebuah gulungan log raksasa.
"Pesan terpenting selalu ada di AKHIR," katanya. "Jangan
coba baca semuanya, kamu bisa tersesat di dalamnya."
EOF
  }
  lesson() { cat <<'EOF'
File log server bisa jutaan baris. Jangan pakai cat!

  head file          → 10 baris PERTAMA
  head -n 3 file     → 3 baris pertama
  tail file          → 10 baris TERAKHIR
  tail -n 50 file    → 50 baris terakhir
  tail -f file       → pantau LIVE (baris baru muncul
                       terus; Ctrl+C untuk berhenti)
  wc -l file         → hitung jumlah baris
  less file          → baca santai:
                       Space=turun, b=naik, G=ke akhir,
                       g=ke awal, /kata=cari, q=keluar

`tail -f /var/log/nginx/error.log` adalah perintah yang
paling sering diketik sysadmin saat ada masalah!
EOF
  }
  task() { cat <<'EOF'
Gulungan ada di ~/hutan/gulungan.log
1. Cek berapa barisnya (wc -l) — penasaran kan?
2. Flag ada di BARIS PALING AKHIR. Ambil!
EOF
  }
  HINTS=(
    "Perintah untuk melihat bagian akhir file adalah tail."
    "tail ~/hutan/gulungan.log"
    "tail -n 1 ~/hutan/gulungan.log"
  )
  CHEAT=(
    "head -n 20 file      # 20 baris awal"
    "tail -n 50 file      # 50 baris akhir"
    "tail -f file         # pantau live (Ctrl+C stop)"
    "wc -l file           # hitung baris"
    "less file            # baca (q keluar, /cari, G akhir)"
  )
  world() {
    local f; f=$(make_flag 2.3 gulungan)
    python3 - "$PH/hutan/gulungan.log" "$f" <<'PY'
import random, sys
random.seed(23)
path, flag = sys.argv[1], sys.argv[2]
msg = ["burung berkicau","angin bertiup","daun gugur","rusa lewat","hujan rintik","kayu dipotong","penjaga patroli"]
with open(path,"w") as fh:
    for i in range(1, 20000):
        fh.write(f"[hari-{i//500+1:03d}] baris {i:05d}: {random.choice(msg)}\n")
    fh.write(f"[AKHIR] Pesan terakhir penjaga hutan: {flag}\n")
PY
    chown "$P:$P" "$PH/hutan/gulungan.log"
  }
  debrief() { cat <<'EOF'
tail -f adalah "CCTV" untuk server. Nanti di Kota Web
kamu akan memakai tail -f untuk melihat error nginx
secara langsung saat website diakses.
EOF
  }
}

q_2_4() {
  TITLE="Jarum di Tumpukan Jerami"; XP=20; TYPE=flag
  story() { cat <<'EOF'
Seorang pencuri menyembunyikan flag asli di antara 40
gulungan jerami, lalu menyebar puluhan flag PALSU untuk
mengecoh. Untungnya, flag asli ditandai kata
"kode-asli".
EOF
  }
  lesson() { cat <<'EOF'
grep = mesin pencari teks di dalam file.

  grep "kata" file          → baris yang mengandung kata
  grep -i "kata" file       → abaikan huruf besar/kecil
  grep -n "kata" file       → tampilkan nomor baris
  grep -r "kata" folder/    → cari di SEMUA file folder
  grep -c "kata" file       → hitung jumlah baris cocok
  grep -v "kata" file       → baris yang TIDAK mengandung
  grep -l "kata" -r folder/ → nama file saja

Contoh nyata di server:
  grep -i error /var/log/syslog
  grep -r "server_name" /etc/nginx/
EOF
  }
  task() { cat <<'EOF'
Folder: ~/hutan/jerami (40 file)
1. Coba dulu grep -r "FLAG" — lihat betapa banyak
   flag palsunya!
2. Cari baris yang mengandung "kode-asli" untuk
   menemukan flag yang benar.
EOF
  }
  HINTS=(
    "grep -r mencari di semua file di dalam folder."
    'grep -r "kode-asli" ~/hutan/jerami'
    "Hasilnya: nama-file:isi-baris. Flag-nya ada di bagian isi baris itu."
  )
  CHEAT=(
    'grep "kata" file             # cari teks'
    'grep -rin "kata" folder/     # rekursif, abaikan kapital, + no. baris'
    'grep -v "kata" file          # kebalikan'
    'grep -c "kata" file          # hitung'
    'grep -rl "kata" folder/      # nama file saja'
  )
  world() {
    local f; f=$(make_flag 2.4 jarum)
    python3 - "$PH/hutan/jerami" "$f" <<'PY'
import os, random, sys
random.seed(24)
d, flag = sys.argv[1], sys.argv[2]
os.makedirs(d, exist_ok=True)
words = ["jerami","kering","sapi","petani","ladang","matahari","tikus","gudang"]
real = random.randint(5, 39)
for n in range(1, 41):
    with open(os.path.join(d, f"jerami-{n:02d}.txt"), "w") as fh:
        for i in range(200):
            r = random.random()
            if r < 0.01:
                fake = "FLAG{palsu_%06x}" % random.getrandbits(24)
                fh.write(f"catatan pencuri: {fake} hehe ketipu\n")
            else:
                fh.write(" ".join(random.choice(words) for _ in range(6)) + "\n")
        if n == real:
            fh.write(f"kode-asli: {flag}\n")
PY
    own_p "$PH/hutan/jerami"
  }
  debrief() { cat <<'EOF'
Di dunia nyata: "Ada error 'Connection refused' di log
mana ya?" → grep -rn "Connection refused" /var/log/
Kunci grep yang hebat: pilih kata yang UNIK.
EOF
  }
}

q_2_5() {
  TITLE="Pipa Ajaib Penjaga Hutan"; XP=25; TYPE=jawab
  story() { cat <<'EOF'
Ada yang terus-menerus mengetuk gerbang hutan. Penjaga
mencatat semua kunjungan di log. "Siapa yang paling
sering datang?" tanyanya. Ada 3000 baris...
EOF
  }
  lesson() { cat <<'EOF'
PIPE | menyambungkan output satu perintah ke input
perintah berikutnya, seperti pipa air.

  cat file | grep 404 | wc -l
  → ambil isi → saring yang 404 → hitung

Alat pemotong & penghitung:
  awk '{print $1}'   → ambil kolom ke-1 (pemisah spasi)
  cut -d' ' -f1      → sama, versi cut
  sort               → urutkan
  uniq -c            → hitung baris kembar BERURUTAN
                       (makanya harus sort dulu!)
  sort -rn           → urut angka, terbesar di atas
  head -5            → ambil 5 teratas

Resep legendaris "siapa paling sering":
  awk '{print $1}' access.log | sort | uniq -c | sort -rn | head

(Resep ini persis yang dipakai untuk mencari siapa saja
 yang membuka Proxmox web-mu hari itu!)
EOF
  }
  task() { cat <<'EOF'
Log ada di ~/hutan/akses-gerbang.log (format nginx).
Kolom pertama adalah alamat IP pengunjung.

Alamat IP mana yang PALING BANYAK mengakses?
Jawab: quest jawab <alamat-ip>

Bangun pipanya pelan-pelan, tambah satu | setiap kali
dan lihat hasilnya berubah.
EOF
  }
  HINTS=(
    "Mulai dari: head -3 ~/hutan/akses-gerbang.log  — perhatikan kolom pertama."
    "awk '{print \$1}' ~/hutan/akses-gerbang.log | sort | uniq -c"
    "awk '{print \$1}' ~/hutan/akses-gerbang.log | sort | uniq -c | sort -rn | head -3"
  )
  CHEAT=(
    "cmd1 | cmd2                      # pipe"
    "awk '{print \$1}' file           # kolom 1"
    "sort | uniq -c | sort -rn        # hitung & urutkan"
    "awk '{print \$1}' access.log | sort | uniq -c | sort -rn | head"
    "grep ' 404 ' access.log | wc -l  # jumlah 404"
  )
  world() {
    python3 - "$PH/hutan/akses-gerbang.log" "$VAR/answer_2.5" <<'PY'
import random, sys
random.seed(25)
path, ans = sys.argv[1], sys.argv[2]
ips = [f"10.205.{random.randint(1,30)}.{random.randint(2,254)}" for _ in range(40)]
top = "10.205.77.13"
weights = [random.randint(20,90) for _ in ips]
paths = ["/","/login","/api/data","/gambar/logo.png","/admin","/api/mahasiswa","/favicon.ico"]
codes = [200,200,200,200,304,404,500,301]
lines = []
for ip, w in zip(ips, weights):
    for _ in range(w): lines.append(ip)
for _ in range(131): lines.append(top)
random.shuffle(lines)
lines = lines[:3000] if len(lines) > 3000 else lines
with open(path,"w") as fh:
    for i, ip in enumerate(lines):
        h, m, s = (8 + i // 360) % 24, (i // 6) % 60, (i * 7) % 60
        fh.write(f'{ip} - - [09/Dec/2026:{h:02d}:{m:02d}:{s:02d} +0700] "GET {random.choice(paths)} HTTP/1.1" {random.choice(codes)} {random.randint(200,9000)} "-" "Mozilla/5.0"\n')
from collections import Counter
c = Counter(l.split()[0] for l in open(path))
open(ans,"w").write(c.most_common(1)[0][0] + "\n")
PY
    chown "$P:$P" "$PH/hutan/akses-gerbang.log"
  }
  answer() { cat "$VAR/answer_2.5"; }
  debrief() { cat <<'EOF'
Kamu baru saja menulis "one-liner" analisis log — skill
yang bikin senior terkesan. Variasinya tak terbatas:
ganti $1 dengan $7 (path) atau $9 (status code) untuk
cari halaman terpopuler atau error terbanyak.
EOF
  }
}

q_2_6() {
  TITLE="Editor Sakti: nano & vim"; XP=20; TYPE=cek
  story() { cat <<'EOF'
Pondokmu punya file pengaturan. Kamu harus mengeditnya
langsung di terminal — di server tidak ada Notepad,
apalagi VS Code.
EOF
  }
  lesson() { cat <<'EOF'
NANO — editor ramah pemula:
  nano file.conf
  • Ketik langsung untuk mengedit
  • Ctrl+O lalu Enter  → simpan
  • Ctrl+X             → keluar
  • Ctrl+W             → cari kata
  • Ctrl+K             → potong satu baris
  (^ di bagian bawah layar artinya Ctrl)

VIM — editor yang PASTI ada di semua server.
Minimal kuasai jurus bertahan hidup:
  vim file.conf
  • i       → mode ketik (INSERT)
  • Esc     → keluar mode ketik
  • :wq     → simpan & keluar
  • :q!     → keluar TANPA simpan (panik? ini jalannya)

Kebiasaan pro: backup dulu sebelum edit config!
  cp pengaturan.conf pengaturan.conf.bak
EOF
  }
  task() { cat <<'EOF'
Edit ~/pondok/pengaturan.conf:
1. Ubah  mode = pemula   menjadi  mode = pejuang
2. Ubah  port = 8000     menjadi  port = 8080
3. Tambah baris baru di akhir:  pemilik = <namamu>
Bonus (tidak wajib): bikin backup .bak dulu.
Lalu: quest cek
EOF
  }
  HINTS=(
    "nano ~/pondok/pengaturan.conf  — gerakkan kursor dengan tombol panah."
    "Hapus 'pemula' lalu ketik 'pejuang'. Ubah 8000 jadi 8080. Di baris paling bawah ketik: pemilik = namamu"
    "Simpan: Ctrl+O lalu Enter. Keluar: Ctrl+X. Cek: cat ~/pondok/pengaturan.conf"
  )
  CHEAT=(
    "nano file           # Ctrl+O simpan, Ctrl+X keluar, Ctrl+W cari"
    "vim file            # i ketik, Esc, :wq simpan, :q! batal"
    "cp f.conf f.conf.bak  # SELALU backup sebelum edit"
  )
  world() {
    put_p "$PH/pondok/pengaturan.conf" <<'EOF'
# Pengaturan Pondok
nama_pondok = pondok-hutan
mode = pemula
port = 8000
log = /var/log/pondok.log
EOF
  }
  check() {
    local f=$PH/pondok/pengaturan.conf
    need_sh "mode = pejuang" "grep -Eq '^mode *= *pejuang *$' '$f'"
    need_sh "port = 8080" "grep -Eq '^port *= *8080 *$' '$f'"
    need_sh "ada baris pemilik = <nama>" "grep -Eq '^pemilik *= *[^ ]+' '$f'"
    need_sh "baris lain tidak rusak (nama_pondok & log masih ada)" "grep -q '^nama_pondok' '$f' && grep -q '^log' '$f'"
  }
  debrief() { cat <<'EOF'
Mengedit config adalah 50% pekerjaan sysadmin. Kalau
suatu saat terjebak di vim: Esc, lalu ketik :q! — kamu
selamat. 😄

🌲 Hutan Teks selesai! Berikutnya: Benteng Izin.
EOF
  }
}
