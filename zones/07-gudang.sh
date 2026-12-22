# Zona 7 — Gudang Data (MariaDB: instal, user, SQL, backup, restore)
ZNAME[7]="Gudang Data"; ZICON[7]="🗄 "; ZRANK[7]="Penjaga Data"
ZDESC[7]="MariaDB, user DB, SQL, backup & restore"
ZQ[7]="7.1 7.2 7.3 7.4 7.5"

q_7_1() {
  TITLE="Membangun Gudang Data"; XP=20; TYPE=cek
  story() { cat <<'EOF'
Kota butuh tempat menyimpan data warga: nama, nomor,
nilai. File teks sudah tidak cukup. Saatnya membangun
gudang data sungguhan — sebuah database server.
EOF
  }
  lesson() { cat <<'EOF'
MariaDB = turunan MySQL, sangat umum di server kampus.

  sudo apt install -y mariadb-server
  systemctl status mariadb

Masuk ke konsol database sebagai root DB:
  sudo mysql
  (di Ubuntu, root DB login lewat sudo — tanpa
   password — fitur bernama unix_socket)

Perintah dasar di dalam konsol (akhiri dengan ;):
  SHOW DATABASES;
  CREATE DATABASE nama;
  USE nama;
  SHOW TABLES;
  SELECT VERSION();
  exit

Langsung dari shell tanpa masuk konsol:
  sudo mysql -e "SHOW DATABASES;"

Di server produksi jalankan juga:
  sudo mysql_secure_installation
EOF
  }
  task() { cat <<'EOF'
1. Pasang mariadb-server.
2. Pastikan service mariadb aktif & enabled.
3. Masuk dengan sudo mysql, jalankan SHOW DATABASES;
   lalu exit.
Lalu: quest cek
EOF
  }
  HINTS=(
    "sudo apt install -y mariadb-server"
    "systemctl status mariadb"
    "sudo mysql   →   SHOW DATABASES;   →   exit"
  )
  CHEAT=(
    "sudo apt install -y mariadb-server"
    "sudo mysql                     # konsol sebagai root DB"
    'sudo mysql -e "SHOW DATABASES;"'
    "SHOW DATABASES; USE db; SHOW TABLES;"
  )
  check() {
    need "mariadb terpasang" bash -c "command -v mariadb || command -v mysql"
    need "service mariadb aktif" systemctl is-active mariadb
    need "service mariadb enabled" systemctl is-enabled mariadb
    need "database menjawab query" mysql -e "SELECT 1"
  }
  debrief() { cat <<'EOF'
Gudang data berdiri. Ingat: database adalah aset
PALING berharga di server. Website bisa dibangun ulang,
data yang hilang tidak.
EOF
  }
}

q_7_2() {
  TITLE="Kunci Gudang untuk Aplikasi"; XP=30; TYPE=cek
  story() { cat <<'EOF'
Aplikasi kota butuh akses ke gudang. Tapi memberinya
kunci root? Jangan! Satu aplikasi = satu user = satu
database. Prinsip "hak seminimal mungkin".
EOF
  }
  lesson() { cat <<'EOF'
Di dalam sudo mysql:

  CREATE DATABASE kotaku;
  CREATE USER 'kotaku'@'localhost'
         IDENTIFIED BY 'PasswordKuat!123';
  GRANT ALL PRIVILEGES ON kotaku.* TO 'kotaku'@'localhost';
  FLUSH PRIVILEGES;

  kotaku.*   → hanya database kotaku, semua tabel
  @localhost → hanya boleh login dari server ini

Cek:
  SHOW GRANTS FOR 'kotaku'@'localhost';

Simpan kredensial agar tidak mengetik password di
command line (yang tercatat di history!):
  nano ~/.my.cnf
    [client]
    user=kotaku
    password=PasswordKuat!123
    database=kotaku
  chmod 600 ~/.my.cnf

Setelah itu cukup ketik:  mysql
EOF
  }
  task() { cat <<'EOF'
1. Buat database kotaku.
2. Buat user kotaku@localhost dengan password pilihanmu,
   beri akses penuh HANYA ke database kotaku.
3. Simpan kredensial di ~/.my.cnf (izin 600) sehingga
   perintah `mysql` (tanpa sudo) langsung masuk sebagai
   kotaku.
Tes: mysql -e "SELECT CURRENT_USER();"
Lalu: quest cek
EOF
  }
  HINTS=(
    "sudo mysql  lalu  CREATE DATABASE kotaku;"
    "CREATE USER 'kotaku'@'localhost' IDENTIFIED BY 'passwordmu'; GRANT ALL PRIVILEGES ON kotaku.* TO 'kotaku'@'localhost'; FLUSH PRIVILEGES; exit"
    "nano ~/.my.cnf → isi [client] user=kotaku password=passwordmu database=kotaku → chmod 600 ~/.my.cnf → mysql -e 'SELECT CURRENT_USER();'"
  )
  CHEAT=(
    "CREATE DATABASE db;"
    "CREATE USER 'u'@'localhost' IDENTIFIED BY 'pw';"
    "GRANT ALL PRIVILEGES ON db.* TO 'u'@'localhost';"
    "SHOW GRANTS FOR 'u'@'localhost';"
    "~/.my.cnf  [client] user= password= database=   (chmod 600)"
  )
  check() {
    need_sh "Database kotaku ada" "mysql -Nse \"SHOW DATABASES LIKE 'kotaku'\" | grep -qx kotaku"
    need_sh "User kotaku@localhost ada" "mysql -Nse \"SELECT User FROM mysql.user WHERE User='kotaku' AND Host='localhost'\" | grep -qx kotaku"
    need_sh "Hak kotaku HANYA untuk database kotaku (bukan *.*)" "g=\$(mysql -Nse \"SHOW GRANTS FOR 'kotaku'@'localhost'\"); echo \"\$g\" | grep -q '\`kotaku\`\\.\\*' && ! echo \"\$g\" | grep -q 'ALL PRIVILEGES ON \\*\\.\\*'"
    need_sh "~/.my.cnf ada dengan izin 600" "[ \"\$(stat -c %a '$PH/.my.cnf')\" = 600 ]"
    need_p "Perintah mysql (tanpa sudo) masuk sebagai kotaku" "mysql -Nse 'SELECT CURRENT_USER()' | grep -q '^kotaku@localhost'"
  }
  debrief() { cat <<'EOF'
Kalau aplikasi diretas, penyerang hanya bisa merusak
database kotaku — bukan semua database di server. Itu
alasan prinsip least privilege. Auditor keamanan PSI
pasti menanyakan ini.
EOF
  }
}

q_7_3() {
  TITLE="Inventaris Gudang (SQL)"; XP=30; TYPE=jawab
  story() { cat <<'EOF'
Kiriman data datang: daftar 300 mahasiswa dalam satu
file .sql. Rektorat ingin tahu sesuatu, dan mereka
ingin jawabannya SEKARANG.
EOF
  }
  lesson() { cat <<'EOF'
Import file .sql ke database:
  mysql kotaku < file.sql
  (memakai kredensial ~/.my.cnf-mu)

SQL dasar untuk bertanya ke data:
  SELECT * FROM mahasiswa LIMIT 5;
  SELECT COUNT(*) FROM mahasiswa;
  SELECT nama, ipk FROM mahasiswa
    WHERE prodi = 'Ilmu Komputer' AND ipk >= 3.5
    ORDER BY ipk DESC;
  SELECT prodi, COUNT(*) FROM mahasiswa
    GROUP BY prodi;
  DESCRIBE mahasiswa;      → struktur tabel

Dari shell langsung:
  mysql -e "SELECT COUNT(*) FROM mahasiswa;"
  mysql -t -e "..."        → tampilan tabel rapi
EOF
  }
  task() { cat <<'EOF'
1. Import ~/gudang/data-mahasiswa.sql ke database
   kotaku.
2. Jawab pertanyaan rektorat:
   Berapa mahasiswa prodi 'Teknologi Informasi'
   angkatan 2022 yang IPK-nya >= 3.50?
Jawab:  quest jawab <angka>
EOF
  }
  HINTS=(
    "mysql kotaku < ~/gudang/data-mahasiswa.sql   lalu   mysql -e 'DESCRIBE mahasiswa;'"
    "Pakai SELECT COUNT(*) FROM mahasiswa WHERE ... dengan 3 syarat digabung AND."
    "mysql -e \"SELECT COUNT(*) FROM mahasiswa WHERE prodi='Teknologi Informasi' AND angkatan=2022 AND ipk>=3.50;\""
  )
  CHEAT=(
    "mysql db < file.sql                     # import"
    "SELECT * FROM t LIMIT 5;"
    "SELECT COUNT(*) FROM t WHERE a='x' AND b>=1;"
    "SELECT kolom, COUNT(*) FROM t GROUP BY kolom;"
    "DESCRIBE t;"
  )
  world() {
    mkdir -p "$PH/gudang"
    python3 - "$PH/gudang/data-mahasiswa.sql" "$VAR/answer_7.3" <<'PY'
import random, sys
random.seed(73)
out, ans = sys.argv[1], sys.argv[2]
depan = ["Andi","Budi","Citra","Dewi","Eka","Fajar","Gita","Hadi","Indah","Joko","Kiki","Lina","Made","Nanda","Oki","Putri","Rizki","Sari","Tono","Uli","Vina","Wahyu","Yogi","Zahra","Arief","Bayu","Dinda","Rahmat","Siti","Taufik"]
belakang = ["Siregar","Nasution","Lubis","Harahap","Sitompul","Tarigan","Ginting","Sembiring","Manurung","Pane","Hasibuan","Daulay","Saragih","Purba","Simanjuntak"]
prodi = ["Teknologi Informasi","Ilmu Komputer","Teknik Sipil","Sistem Informasi","Teknik Elektro"]
rows=[]; cnt=0
for i in range(300):
    pr = random.choice(prodi); ang = random.choice([2020,2021,2022,2023,2024])
    ipk = round(random.uniform(2.40, 4.00), 2)
    nim = f"{str(ang)[2:]}{1400+prodi.index(pr)*2+2}{i+1:03d}"
    nama = f"{random.choice(depan)} {random.choice(belakang)}"
    rows.append((nim,nama,pr,ang,ipk))
    if pr=="Teknologi Informasi" and ang==2022 and ipk>=3.50: cnt+=1
with open(out,"w") as f:
    f.write("-- Data mahasiswa (fiktif) untuk Server Quest\n")
    f.write("DROP TABLE IF EXISTS mahasiswa;\n")
    f.write("CREATE TABLE mahasiswa (\n  nim VARCHAR(12) PRIMARY KEY,\n  nama VARCHAR(60) NOT NULL,\n  prodi VARCHAR(40) NOT NULL,\n  angkatan INT NOT NULL,\n  ipk DECIMAL(3,2) NOT NULL\n);\n")
    for r in rows:
        f.write(f"INSERT INTO mahasiswa VALUES ('{r[0]}','{r[1]}','{r[2]}',{r[3]},{r[4]:.2f});\n")
open(ans,"w").write(f"{cnt}\n")
PY
    own_p "$PH/gudang"
  }
  answer() {
    if mysql -Nse "SELECT COUNT(*) FROM kotaku.mahasiswa" 2>/dev/null | grep -qx 300; then
      cat "$VAR/answer_7.3"
    else
      echo "__belum_import__"
    fi
  }
  debrief() { cat <<'EOF'
Permintaan data mendadak dari pimpinan itu NYATA di
PSI. Dengan SQL dasar, kamu bisa menjawabnya dalam
hitungan detik — langsung dari terminal.
EOF
  }
}

q_7_4() {
  TITLE="Asuransi Gudang (Backup)"; XP=30; TYPE=cek
  story() { cat <<'EOF'
Tetua kota menatapmu serius: "Ada dua jenis sysadmin:
yang SUDAH pernah kehilangan data, dan yang AKAN.
Bedanya cuma satu: punya backup atau tidak."
EOF
  }
  lesson() { cat <<'EOF'
mysqldump = memotret seluruh database jadi file SQL.

  mysqldump kotaku > kotaku.sql
  mysqldump kotaku | gzip > kotaku.sql.gz   ← lebih kecil

Beri tanggal otomatis dengan $(date +%F):
  date +%F          → 2026-12-09
  mysqldump kotaku | gzip > kotaku-$(date +%F).sql.gz

Cek isi backup tanpa membongkar:
  zcat kotaku-2026-12-09.sql.gz | head -30
  gzip -t file.sql.gz   → tes file tidak rusak

Aturan 3-2-1 backup:
  3 salinan, 2 media berbeda, 1 di lokasi lain.
Dan: backup yang belum pernah DIUJI RESTORE = belum
tentu backup.
EOF
  }
  task() { cat <<'EOF'
Backup database kotaku ke:
  ~/gudang/backup/kotaku-YYYY-MM-DD.sql.gz
(YYYY-MM-DD = tanggal hari ini, pakai $(date +%F))
Lalu: quest cek
EOF
  }
  HINTS=(
    "mkdir -p ~/gudang/backup"
    "mysqldump kotaku | gzip > ~/gudang/backup/kotaku-\$(date +%F).sql.gz"
    "Cek: ls -lh ~/gudang/backup/  dan  zcat ~/gudang/backup/kotaku-*.sql.gz | head"
  )
  CHEAT=(
    "mysqldump DB | gzip > DB-\$(date +%F).sql.gz"
    "zcat file.sql.gz | head        # intip isi"
    "gzip -t file.sql.gz            # cek integritas"
  )
  check() {
    local f="$PH/gudang/backup/kotaku-$(date +%F).sql.gz"
    need "File ~/gudang/backup/kotaku-$(date +%F).sql.gz ada" test -s "$f"
    need "File gzip valid (tidak rusak)" gzip -t "$f"
    need_sh "Berisi struktur tabel mahasiswa" "zcat '$f' | grep -q 'CREATE TABLE \`mahasiswa\`'"
    need_sh "Berisi data (INSERT)" "zcat '$f' | grep -q 'INSERT INTO \`mahasiswa\`'"
  }
  debrief() { cat <<'EOF'
Backup sudah ada. Tapi apakah backup itu benar-benar
bisa dipakai? Kamu akan segera tahu... 😈
EOF
  }
}

q_7_5() {
  TITLE="BENCANA! Tabel Hilang"; XP=40; TYPE=cek
  story() { cat <<'EOF'
⚠  ALARM! Seorang intern lain tak sengaja menjalankan
DROP TABLE mahasiswa; di server. 300 data mahasiswa
LENYAP. Rektorat panik. Semua mata tertuju padamu.
Untung kamu punya backup... kan?
EOF
  }
  lesson() { cat <<'EOF'
RESTORE = kebalikan dari backup:

  zcat backup.sql.gz | mysql kotaku
  (atau: gunzip -c backup.sql.gz | mysql kotaku)

Untuk file .sql biasa:
  mysql kotaku < backup.sql

Verifikasi setelah restore:
  mysql -e "SHOW TABLES;"
  mysql -e "SELECT COUNT(*) FROM mahasiswa;"

Prosedur insiden yang baik:
  1. Tetap tenang, jangan panik-ketik.
  2. Pastikan apa yang hilang (SHOW TABLES).
  3. Pilih backup terbaru yang valid.
  4. Restore, lalu VERIFIKASI jumlah data.
  5. Catat kejadiannya (post-mortem).
EOF
  }
  task() { cat <<'EOF'
Tabel mahasiswa di database kotaku sudah terhapus.
1. Pastikan dulu memang hilang (SHOW TABLES).
2. Pulihkan dari backup yang kamu buat di Quest 7.4.
3. Verifikasi: harus ada 300 mahasiswa lagi.
Lalu: quest cek
EOF
  }
  HINTS=(
    "mysql -e 'SHOW TABLES;'  — kosong kan? Lalu ls ~/gudang/backup/"
    "zcat ~/gudang/backup/kotaku-*.sql.gz | mysql kotaku"
    "mysql -e 'SELECT COUNT(*) FROM mahasiswa;'  → harus 300"
  )
  CHEAT=(
    "zcat backup.sql.gz | mysql DB   # restore"
    "mysql DB < backup.sql"
    'mysql -e "SELECT COUNT(*) FROM t;"   # verifikasi'
  )
  on_start() { mysql -e "DROP TABLE IF EXISTS kotaku.mahasiswa;"; }
  check() {
    need_sh "Tabel mahasiswa kembali ada" "mysql -Nse \"SHOW TABLES FROM kotaku LIKE 'mahasiswa'\" | grep -qx mahasiswa"
    need_sh "Berisi 300 mahasiswa" "mysql -Nse 'SELECT COUNT(*) FROM kotaku.mahasiswa' | grep -qx 300"
  }
  debrief() { cat <<'EOF'
Kamu baru saja menyelamatkan data 300 mahasiswa.
Hal yang membedakan sysadmin junior dan senior bukan
"tidak pernah ada insiden", tapi "pulih dengan cepat
karena sudah siap".

🗄  Gudang Data takluk! Berikutnya: Pelabuhan Kontainer
(Docker).
EOF
  }
}
