# Zona 6 — Kota Web (nginx, deploy app, reverse proxy, log, update)
ZNAME[6]="Kota Web"; ZICON[6]="🏙 "; ZRANK[6]="Arsitek Web"
ZDESC[6]="apt, nginx, deploy Node.js, reverse proxy"
ZQ[6]="6.1 6.2 6.3 6.4 6.5 6.6"

q_6_1() {
  TITLE="Mendirikan Kota (apt & nginx)"; XP=20; TYPE=cek
  story() { cat <<'EOF'
Kamu tiba di tanah kosong yang luas. Walikota memberi
mandat: "Bangun kota web di sini. Mulailah dengan
gerbang utama — sebuah web server."
EOF
  }
  lesson() { cat <<'EOF'
apt = toko aplikasi Ubuntu (package manager):
  sudo apt update            → perbarui DAFTAR paket
                               (lakukan dulu!)
  sudo apt install nginx     → pasang
  sudo apt remove nginx      → copot
  sudo apt upgrade           → upgrade semua paket
  apt search kata            → cari paket
  apt show nginx             → info paket

update ≠ upgrade!
  update  = refresh katalog
  upgrade = benar-benar memasang versi baru

NGINX = web server + reverse proxy paling populer.
Lokasi penting:
  /etc/nginx/nginx.conf          → config utama
  /etc/nginx/sites-available/    → semua config situs
  /etc/nginx/sites-enabled/      → situs yang AKTIF
                                   (symlink ke available)
  /var/www/html/                 → halaman default
  /var/log/nginx/access.log      → log pengunjung
  /var/log/nginx/error.log       → log error
EOF
  }
  task() { cat <<'EOF'
1. Perbarui daftar paket dan pasang nginx.
2. Pastikan service nginx aktif dan enabled.
3. Tes: curl -I http://localhost  → harus 200 OK
Lalu: quest cek
EOF
  }
  HINTS=(
    "sudo apt update"
    "sudo apt install -y nginx"
    "systemctl status nginx  lalu  curl -I http://localhost"
  )
  CHEAT=(
    "sudo apt update && sudo apt install -y PAKET"
    "apt search kata / apt show paket"
    "dpkg -l | grep nginx       # paket terpasang"
    "curl -I http://localhost   # cek header & status"
  )
  check() {
    need "nginx terpasang" bash -c "command -v nginx"
    need "service nginx aktif" systemctl is-active nginx
    need "service nginx enabled" systemctl is-enabled nginx
    need "http://localhost menjawab 200" http_ok http://127.0.0.1/
  }
  debrief() { cat <<'EOF'
Hampir semua server web di kampus (termasuk banyak
milik USU) berjalan di atas nginx atau Apache. Gerbang
kotamu sudah berdiri!
EOF
  }
}

q_6_2() {
  TITLE="Website Pertamamu"; XP=30; TYPE=cek
  story() { cat <<'EOF'
Gerbang sudah berdiri, tapi kota masih kosong. Warga
ingin melihat papan nama kota: sebuah website sungguhan
buatanmu, di distrik 8080.
EOF
  }
  lesson() { cat <<'EOF'
Setiap situs di nginx = satu "server block".
Buat file /etc/nginx/sites-available/kotaku :

  server {
      listen 8080;
      server_name _;
      root /var/www/kotaku;
      index index.html;

      location / {
          try_files $uri $uri/ =404;
      }
  }

Aktifkan dengan symlink (pintasan):
  sudo ln -s /etc/nginx/sites-available/kotaku \
             /etc/nginx/sites-enabled/

WAJIB sebelum reload — tes config:
  sudo nginx -t
  → "syntax is ok" + "test is successful"
  sudo systemctl reload nginx

Kalau nginx -t gagal, JANGAN reload/restart. Baca
error-nya (biasanya lupa ; atau kurung kurawal).
EOF
  }
  task() { cat <<'EOF'
1. Buat /var/www/kotaku/index.html berisi HTML dengan
   judul <h1>...</h1> (tulis apa saja, misal namamu).
2. Buat server block yang listen di port 8080 dengan
   root /var/www/kotaku.
3. Aktifkan (symlink), nginx -t, reload.
4. Tes: curl http://localhost:8080
Lalu: quest cek

Bonus: lihat dari browser laptopmu! Jalankan di laptop:
 ssh -L 8080:localhost:8080 USER@IP-SERVER
lalu buka http://localhost:8080 di browser laptop.
EOF
  }
  HINTS=(
    "sudo mkdir -p /var/www/kotaku  lalu  sudo nano /var/www/kotaku/index.html  — isi misal: <h1>Kota milik Arief</h1>"
    "sudo nano /etc/nginx/sites-available/kotaku  — salin contoh server block dari 'quest belajar'."
    "sudo ln -s /etc/nginx/sites-available/kotaku /etc/nginx/sites-enabled/  →  sudo nginx -t  →  sudo systemctl reload nginx  →  curl localhost:8080"
  )
  CHEAT=(
    "sudo nano /etc/nginx/sites-available/SITUS"
    "sudo ln -s /etc/nginx/sites-available/SITUS /etc/nginx/sites-enabled/"
    "sudo nginx -t                 # SELALU sebelum reload"
    "sudo systemctl reload nginx"
    "ssh -L 8080:localhost:8080 user@host   # tunnel ke browser lokal"
  )
  check() {
    need_sh "/var/www/kotaku/index.html ada dan berisi <h1>" "grep -qi '<h1' /var/www/kotaku/index.html"
    need "Config nginx valid (nginx -t)" nginx -t
    need "localhost:8080 menjawab 200" http_ok http://127.0.0.1:8080/
    need_sh "Yang tampil di :8080 adalah index.html milikmu" "curl -fsS -m5 http://127.0.0.1:8080/ | diff -q - /var/www/kotaku/index.html"
  }
  debrief() { cat <<'EOF'
sites-available → ln -s → nginx -t → reload.
Pola ini dipakai untuk SETIAP website baru di server
nginx. Kamu baru saja men-deploy website statis!
EOF
  }
}

q_6_3() {
  TITLE="Menghidupkan Aplikasi Kota"; XP=40; TYPE=cek
  story() { cat <<'EOF'
Tim developer kota mengirim aplikasi Node.js. "Tolong
jalankan di server ya, yang penting tetap hidup walau
server restart dan jangan jalan sebagai root!"
EOF
  }
  lesson() { cat <<'EOF'
Aplikasi (Node, Python, PHP-FPM, Go) dijalankan sebagai
SERVICE agar:
  • otomatis hidup lagi kalau crash (Restart=always)
  • ikut nyala saat boot (enable)
  • log-nya masuk journalctl

Contoh /etc/systemd/system/kota-app.service :

  [Unit]
  Description=Kota App
  After=network.target

  [Service]
  User=NAMAMU
  WorkingDirectory=/home/NAMAMU/kota/app-kota
  Environment=PORT=3000
  ExecStart=/usr/bin/node server.js
  Restart=always

  [Install]
  WantedBy=multi-user.target

Setelah membuat/mengubah file .service:
  sudo systemctl daemon-reload
  sudo systemctl enable --now kota-app

Kenapa tidak `node server.js &` saja? Karena mati saat
kamu logout, tidak restart saat crash, log hilang.
(Alternatif populer: pm2 — dipakai di CT101-mu!)
EOF
  }
  task() { cat <<'EOF'
Aplikasi ada di ~/kota/app-kota
1. Pasang Node.js (sudo apt install -y nodejs).
2. Coba jalankan manual dulu:
     cd ~/kota/app-kota && PORT=3000 node server.js
   lalu dari terminal lain/tab lain:
     curl localhost:3000/api/health
   (Ctrl+C untuk mematikan)
3. Buat service kota-app: jalan sebagai USER-MU (bukan
   root), port 3000, enable + start.
Lalu: quest cek
EOF
  }
  HINTS=(
    "sudo apt install -y nodejs  →  node --version"
    "sudo nano /etc/systemd/system/kota-app.service — salin contoh di 'quest belajar', ganti NAMAMU dengan hasil whoami."
    "sudo systemctl daemon-reload && sudo systemctl enable --now kota-app  →  systemctl status kota-app  →  curl localhost:3000/api/health"
  )
  CHEAT=(
    "sudo nano /etc/systemd/system/APP.service"
    "sudo systemctl daemon-reload        # setelah ubah .service"
    "sudo systemctl enable --now APP"
    "journalctl -u APP -f                # log aplikasi"
    "ps -o user= -p \$(systemctl show -p MainPID --value APP)"
  )
  world() {
    local d=$PH/kota/app-kota
    mkdir -p "$d"
    cat > "$d/server.js" <<'EOF'
// Kota App — aplikasi contoh untuk Server Quest
const http = require('http');
const PORT = process.env.PORT || 3000;
const VERSI = '1.0';

function json(res, code, obj) {
  res.writeHead(code, { 'Content-Type': 'application/json' });
  res.end(JSON.stringify(obj) + '\n');
}

const server = http.createServer((req, res) => {
  const url = new URL(req.url, 'http://localhost');
  const p = url.pathname;
  if (p === '/api/health') return json(res, 200, { status: 'ok', versi: VERSI });
  if (p === '/api/info') return json(res, 200, { aplikasi: 'Kota App', versi: VERSI, pid: process.pid, user: process.env.USER || null, waktu: new Date().toISOString() });
  if (p === '/api/mahasiswa') return json(res, 200, [{ nim: '221402001', nama: 'Budi' }, { nim: '221402002', nama: 'Sari' }]);
  if (p === '/api/bayar') {
    try {
      const saldo = undefined;
      saldo.kurangi(1000); // BUG: saldo belum diambil dari database
    } catch (e) {
      console.error(`[${new Date().toISOString()}] ERROR di /api/bayar: ${e.message}`);
      return json(res, 500, { error: 'Internal Server Error' });
    }
  }
  return json(res, 404, { error: 'tidak ditemukan', path: p });
});

server.listen(PORT, () => console.log(`Kota App v${VERSI} jalan di port ${PORT}`));
EOF
    cat > "$d/package.json" <<'EOF'
{
  "name": "kota-app",
  "version": "1.0.0",
  "description": "Aplikasi contoh Server Quest",
  "main": "server.js",
  "scripts": { "start": "node server.js" }
}
EOF
    cat > "$d/README.md" <<'EOF'
# Kota App
Jalankan: `PORT=3000 node server.js`
Endpoint: /api/health, /api/info, /api/mahasiswa, /api/bayar
EOF
    # repo git + "remote" berisi versi 2.0 untuk Quest 6.6
    local gi=(-c user.name="Tim Developer Kota" -c user.email="dev@kota.quest" -c init.defaultBranch=main)
    rm -rf "$d/.git" /srv/git/app-kota.git /tmp/sq-v2
    git "${gi[@]}" -C "$d" init -q
    git "${gi[@]}" -C "$d" add -A
    git "${gi[@]}" -C "$d" commit -qm "Kota App v1.0"
    mkdir -p /srv/git
    git "${gi[@]}" clone -q --bare "$d" /srv/git/app-kota.git
    git -C "$d" remote add origin /srv/git/app-kota.git
    git -C "$d" config branch.main.remote origin
    git -C "$d" config branch.main.merge refs/heads/main
    git "${gi[@]}" clone -q /srv/git/app-kota.git /tmp/sq-v2
    sed -i "s/const VERSI = '1.0';/const VERSI = '2.0';/" /tmp/sq-v2/server.js
    python3 - /tmp/sq-v2/server.js <<'PY'
import sys
p=sys.argv[1]; s=open(p).read()
a=s.index("  if (p === '/api/bayar') {"); b=s.index("  return json(res, 404")
s=s[:a]+"  if (p === '/api/bayar') {\n    // FIX v2.0: saldo diambil dulu sebelum dikurangi\n    const saldo = { nilai: 50000, kurangi(n) { this.nilai -= n; } };\n    saldo.kurangi(1000);\n    return json(res, 200, { status: 'lunas', sisa_saldo: saldo.nilai });\n  }\n"+s[b:]
open(p,'w').write(s)
PY
    sed -i 's/"version": "1.0.0"/"version": "2.0.0"/' /tmp/sq-v2/package.json
    git "${gi[@]}" -C /tmp/sq-v2 commit -qam "v2.0: perbaiki bug /api/bayar (saldo undefined)"
    git -C /tmp/sq-v2 push -q origin main
    rm -rf /tmp/sq-v2
    chown -R "$P:$P" "$PH/kota" /srv/git
    git -C "$d" config --global --add safe.directory '*' 2>/dev/null
  }
  check() {
    need "Node.js terpasang" bash -c "command -v node"
    need "Service kota-app aktif" systemctl is-active kota-app
    need "Service kota-app enabled" systemctl is-enabled kota-app
    need "localhost:3000/api/health menjawab ok" http_has http://127.0.0.1:3000/api/health '"ok"'
    need_sh "Aplikasi jalan sebagai $P (bukan root)" "pid=\$(systemctl show -p MainPID --value kota-app); [ \"\$(ps -o user= -p \$pid | tr -d ' ')\" = '$P' ]"
  }
  debrief() { cat <<'EOF'
Kamu baru saja men-deploy aplikasi backend dengan cara
yang benar: service systemd, user non-root, auto-
restart. Ini persis yang dilakukan tim server ke
aplikasi buatan developer.
EOF
  }
}

q_6_4() {
  TITLE="Gerbang Kota: Reverse Proxy"; XP=40; TYPE=cek
  story() { cat <<'EOF'
Warga bingung: website di port 8080, aplikasi di port
3000. "Masa kami harus hafal nomor pintu?" Walikota
memerintahkan: satu gerbang utama (port 80) untuk
semuanya.
EOF
  }
  lesson() { cat <<'EOF'
REVERSE PROXY: nginx berdiri di depan, menerima semua
tamu di port 80, lalu meneruskan ke "belakang":

  Browser → nginx :80 ─┬─ /      → file /var/www/kotaku
                       └─ /api/  → app Node :3000

  server {
      listen 80 default_server;
      server_name _;
      root /var/www/kotaku;
      index index.html;

      location / {
          try_files $uri $uri/ =404;
      }

      location /api/ {
          proxy_pass http://127.0.0.1:3000;
          proxy_set_header Host $host;
          proxy_set_header X-Real-IP $remote_addr;
          proxy_set_header X-Forwarded-For
                           $proxy_add_x_forwarded_for;
      }
  }

⚠  Situs "default" bawaan juga listen di 80 dengan
   default_server → bentrok! Nonaktifkan:
   sudo rm /etc/nginx/sites-enabled/default
   (hanya symlink-nya; file asli tetap di available)

⚠  proxy_pass TANPA garis miring di akhir → path
   diteruskan utuh (/api/health tetap /api/health).
EOF
  }
  task() { cat <<'EOF'
Atur nginx agar di port 80:
  http://localhost/            → website kotaku
  http://localhost/api/health  → aplikasi Node
(Site 8080 boleh tetap ada.)
Jangan lupa nginx -t sebelum reload!
Lalu: quest cek
EOF
  }
  HINTS=(
    "Buat file baru: sudo nano /etc/nginx/sites-available/kota-gerbang — salin server block dari 'quest belajar'."
    "sudo rm /etc/nginx/sites-enabled/default  lalu  sudo ln -s /etc/nginx/sites-available/kota-gerbang /etc/nginx/sites-enabled/"
    "sudo nginx -t && sudo systemctl reload nginx  →  curl localhost/  dan  curl localhost/api/health"
  )
  CHEAT=(
    "location /api/ { proxy_pass http://127.0.0.1:3000; }"
    "proxy_set_header Host \$host;"
    "proxy_set_header X-Real-IP \$remote_addr;"
    "sudo rm /etc/nginx/sites-enabled/default"
    "sudo nginx -t && sudo systemctl reload nginx"
  )
  check() {
    need "Config nginx valid" nginx -t
    need_sh "localhost/ menampilkan website kotaku" "curl -fsS -m5 http://127.0.0.1/ | diff -q - /var/www/kotaku/index.html"
    need "localhost/api/health diteruskan ke aplikasi" http_has http://127.0.0.1/api/health '"ok"'
    need "localhost/api/info juga jalan" http_has http://127.0.0.1/api/info 'Kota App'
  }
  debrief() { cat <<'EOF'
Ini arsitektur 90% website modern: nginx di depan
(SSL, file statis, keamanan), aplikasi di belakang.
Di tahap berikutnya biasanya ditambah HTTPS dengan
certbot (butuh domain publik).
EOF
  }
}

q_6_5() {
  TITLE="Detektif Log Kota"; XP=30; TYPE=jawab
  story() { cat <<'EOF'
Laporan masuk dari warga: "Ada yang error waktu saya
bayar!" Tapi warga tidak tahu halaman mana. Untungnya,
gerbang kota mencatat setiap kunjungan.
EOF
  }
  lesson() { cat <<'EOF'
Format access.log nginx (satu baris = satu request):
 IP - - [waktu] "METHOD /path HTTP/1.1" STATUS BYTES ...
 $1             $6      $7              $9

Investigasi:
  sudo tail -f /var/log/nginx/access.log   → live
  sudo awk '$9 == 500' /var/log/nginx/access.log
  sudo awk '{print $9}' access.log | sort | uniq -c
       → rekap jumlah per status code
  sudo grep ' 500 ' /var/log/nginx/access.log

Lalu cari PENYEBAB di log aplikasinya:
  journalctl -u kota-app -n 50
  sudo tail /var/log/nginx/error.log

Membedakan error:
  404 → halaman tidak ada
  500 → aplikasinya error (bug) → cek log app
  502 → aplikasinya MATI/tak terjangkau → cek service
  504 → aplikasinya terlalu lama menjawab
EOF
  }
  task() { cat <<'EOF'
Barusan ada banyak pengunjung ke kotamu. Beberapa
mendapat error 500.
1. Endpoint (path) mana yang menghasilkan error 500?
2. Lihat juga di log aplikasi: apa pesan error-nya?
Jawab:  quest jawab /path/nya
EOF
  }
  HINTS=(
    "sudo awk '{print \$9}' /var/log/nginx/access.log | sort | uniq -c   — ada berapa 500?"
    "sudo awk '\$9 == 500 {print \$7}' /var/log/nginx/access.log | sort | uniq -c"
    "Path-nya /api/bayar. Lihat penyebabnya: journalctl -u kota-app | grep ERROR — lalu quest jawab /api/bayar"
  )
  CHEAT=(
    "sudo tail -f /var/log/nginx/access.log"
    "sudo awk '{print \$9}' access.log | sort | uniq -c   # rekap status"
    "sudo awk '\$9==500 {print \$7}' access.log | sort | uniq -c"
    "journalctl -u APP | grep -i error"
  )
  on_start() {
    local i
    for i in $(seq 1 25); do curl -s -o /dev/null http://127.0.0.1/; done
    for i in $(seq 1 15); do curl -s -o /dev/null http://127.0.0.1/api/health; done
    for i in $(seq 1 8);  do curl -s -o /dev/null http://127.0.0.1/api/mahasiswa; done
    for i in 1 2 3 4;     do curl -s -o /dev/null http://127.0.0.1/api/bayar; curl -s -o /dev/null http://127.0.0.1/api/info; done
    for i in 1 2 3 4 5;   do curl -s -o /dev/null http://127.0.0.1/halaman-lama.php; done
    curl -s -o /dev/null http://127.0.0.1/wp-login.php
  }
  answer() { printf '%s\n' "/api/bayar" "api/bayar" "/api/bayar/"; }
  debrief() { cat <<'EOF'
Developer: "Kok error 500?" Kamu: "Di /api/bayar,
log aplikasinya bilang 'Cannot read properties of
undefined (reading kurangi)'." Developer langsung tahu
harus memperbaiki apa. Itu kolaborasi yang ideal.

(Kamu juga lihat ada yang coba akses /wp-login.php?
 Itu bot pemindai — sangat umum di server publik!)
EOF
  }
}

q_6_6() {
  TITLE="Update Tanpa Drama (git deploy)"; XP=40; TYPE=cek
  story() { cat <<'EOF'
Developer sudah memperbaiki bug /api/bayar dan merilis
versi 2.0 ke repository. "Tolong deploy ya, Bang.
Jangan sampai kota mati lama-lama."
EOF
  }
  lesson() { cat <<'EOF'
Alur deploy update yang aman:

  cd ~/kota/app-kota
  git status              → ada perubahan lokal? (harus
                            bersih sebelum pull)
  git log --oneline -5    → versi sekarang
  git fetch               → ambil info terbaru
  git log --oneline HEAD..origin/main
                          → apa saja yang akan masuk?
  git pull                → tarik perubahan
  (npm install           → kalau dependensi berubah)
  sudo systemctl restart kota-app
  curl localhost/api/health   → VERIFIKASI!
  journalctl -u kota-app -n 20 → ada error baru?

ROLLBACK kalau versi baru rusak:
  git log --oneline
  git checkout <hash-commit-lama>
  sudo systemctl restart kota-app
EOF
  }
  task() { cat <<'EOF'
1. Deploy versi terbaru dari repository ke
   ~/kota/app-kota (git pull).
2. Restart aplikasinya.
3. Verifikasi: /api/health harus versi 2.0 dan
   /api/bayar tidak error lagi (lewat port 80).
Lalu: quest cek
EOF
  }
  HINTS=(
    "cd ~/kota/app-kota && git status && git log --oneline"
    "git pull   lalu   sudo systemctl restart kota-app"
    "curl localhost/api/health  (harus versi 2.0)  dan  curl -i localhost/api/bayar  (harus 200)"
  )
  CHEAT=(
    "git status ; git log --oneline -5"
    "git fetch ; git log --oneline HEAD..origin/main"
    "git pull && sudo systemctl restart APP"
    "git checkout <hash>   # rollback"
    "curl localhost/api/health   # selalu verifikasi"
  )
  check() {
    need_sh "Repo lokal sudah di commit terbaru" "cd '$PH/kota/app-kota' && [ \"\$(git -c safe.directory='*' rev-parse HEAD)\" = \"\$(git -c safe.directory='*' --git-dir=/srv/git/app-kota.git rev-parse main)\" ]"
    need "/api/health melaporkan versi 2.0" http_has http://127.0.0.1/api/health '"2.0"'
    need_sh "/api/bayar sekarang 200 (bug teratasi)" "[ \"\$(curl -s -o /dev/null -w '%{http_code}' -m5 http://127.0.0.1/api/bayar)\" = 200 ]"
  }
  debrief() { cat <<'EOF'
pull → restart → verifikasi → cek log. Dan selalu tahu
cara rollback. Di dunia profesional ini nanti
diotomatisasi (CI/CD), tapi dasarnya persis sama.

🏙  Kota Web takluk! Kamu sudah bisa DEPLOY.
Berikutnya: Gudang Data (database).
EOF
  }
}
