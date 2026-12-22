# Zona 8 — Pelabuhan Kontainer (Docker)
ZNAME[8]="Pelabuhan Kontainer"; ZICON[8]="🐳"; ZRANK[8]="Kapten Kontainer"
ZDESC[8]="docker run, port, volume, Dockerfile, compose"
ZQ[8]="8.1 8.2 8.3 8.4 8.5"

q_8_1() {
  TITLE="Kapal Kontainer Pertama"; XP=25; TYPE=cek
  story() { cat <<'EOF'
Di ujung kota ada pelabuhan baru tempat kapal-kapal
membawa KONTAINER: kotak standar berisi aplikasi
lengkap dengan semua kebutuhannya. Bongkar-pasang
dalam hitungan detik.
EOF
  }
  lesson() { cat <<'EOF'
Docker = menjalankan aplikasi dalam KONTAINER.
  IMAGE     = cetakan/resep (mis. nginx, mysql, node)
  CONTAINER = hasil cetakan yang sedang berjalan

Bandingkan dengan yang kamu kenal:
  VM (Proxmox VM)  → komputer virtual utuh, berat
  LXC (Proxmox CT) → mirip OS utuh, ringan
                     (server quest ini LXC!)
  Docker           → SATU aplikasi per kontainer

Instal (Ubuntu):
  sudo apt install -y docker.io docker-compose-v2
  sudo usermod -aG docker $USER
  → logout & login lagi (atau: newgrp docker)

⚠  Anggota grup docker = setara root. Hati-hati
   memberikannya.

Perintah dasar:
  docker run hello-world   → unduh image + jalankan
  docker ps                → kontainer yang jalan
  docker ps -a             → semua, termasuk yang mati
  docker images            → image yang terunduh
  docker logs NAMA         → log kontainer
  docker rm NAMA           → hapus kontainer
EOF
  }
  task() { cat <<'EOF'
1. Pasang docker.io dan docker-compose-v2.
2. Masukkan dirimu ke grup docker, lalu login ulang
   (exit lalu ssh lagi) atau jalankan: newgrp docker
3. Jalankan  docker run hello-world  TANPA sudo.
Lalu: quest cek
EOF
  }
  HINTS=(
    "sudo apt install -y docker.io docker-compose-v2"
    "sudo usermod -aG docker \$USER   lalu   exit, login lagi  (cek: groups)"
    "docker run hello-world  — baca pesan yang muncul, ia menjelaskan apa yang barusan terjadi!"
  )
  CHEAT=(
    "sudo apt install -y docker.io docker-compose-v2"
    "sudo usermod -aG docker \$USER   # lalu login ulang"
    "docker run IMAGE ; docker ps -a ; docker images"
    "docker logs NAMA ; docker rm NAMA"
  )
  check() {
    need "Docker terpasang" bash -c "command -v docker"
    need "Service docker aktif" systemctl is-active docker
    need_sh "$P anggota grup docker" "id -nG '$P' | tr ' ' '\n' | grep -qx docker"
    need_sh "Kontainer hello-world pernah dijalankan" "docker ps -a --filter ancestor=hello-world --format '{{.ID}}' | grep -q ."
    need_p "Bisa pakai docker TANPA sudo" "docker ps"
  }
  debrief() { cat <<'EOF'
Pesan hello-world menjelaskan 4 langkah: client →
daemon → pull image → buat kontainer. Itu arsitektur
Docker dalam satu layar.
EOF
  }
}

q_8_2() {
  TITLE="Kapal Web yang Tak Tenggelam"; XP=30; TYPE=cek
  story() { cat <<'EOF'
Kamu ingin menjalankan web server kedua TANPA
memasangnya di server. Cukup turunkan satu kontainer
nginx dari kapal. Dan kapal itu harus bangkit lagi
sendiri kalau terbalik.
EOF
  }
  lesson() { cat <<'EOF'
  docker run -d \
    --name kapal-web \
    -p 8081:80 \
    --restart unless-stopped \
    nginx:alpine

  -d              → jalan di belakang (detached)
  --name          → beri nama (bukan nama acak)
  -p HOST:KONT    → port 8081 server → port 80 kontainer
  --restart unless-stopped → hidup lagi setelah crash /
                             reboot, kecuali kamu stop
  nginx:alpine    → image:tag (alpine = versi mini)

Mengelola:
  docker ps
  docker logs -f kapal-web
  docker exec -it kapal-web sh   → masuk ke dalamnya
                                   (exit untuk keluar)
  docker stop / start / restart kapal-web
  docker rm -f kapal-web         → hapus paksa
EOF
  }
  task() { cat <<'EOF'
Jalankan kontainer nginx:alpine bernama kapal-web,
port 8081 di server → 80 di kontainer, restart policy
unless-stopped.
Tes: curl -I localhost:8081
Bonus: docker exec -it kapal-web sh → lihat isinya.
Lalu: quest cek
EOF
  }
  HINTS=(
    "Gunakan docker run -d dengan --name, -p, dan --restart."
    "docker run -d --name kapal-web -p 8081:80 --restart unless-stopped nginx:alpine"
    "Kalau namanya sudah terpakai karena percobaan sebelumnya: docker rm -f kapal-web, lalu ulangi."
  )
  CHEAT=(
    "docker run -d --name N -p 8081:80 --restart unless-stopped IMAGE"
    "docker exec -it N sh          # masuk kontainer"
    "docker logs -f N"
    "docker stop|start|restart N ; docker rm -f N"
  )
  check() {
    need_sh "Kontainer kapal-web berjalan" "[ \"\$(docker inspect -f '{{.State.Running}}' kapal-web)\" = true ]"
    need_sh "Restart policy unless-stopped" "[ \"\$(docker inspect -f '{{.HostConfig.RestartPolicy.Name}}' kapal-web)\" = unless-stopped ]"
    need "localhost:8081 menjawab 200" http_ok http://127.0.0.1:8081/
  }
  debrief() { cat <<'EOF'
Satu baris perintah = web server baru, tanpa apt
install, tanpa mengotori sistem. Itulah kenapa Docker
dipakai di mana-mana.
EOF
  }
}

q_8_3() {
  TITLE="Muatan Milikmu Sendiri (volume)"; XP=30; TYPE=cek
  story() { cat <<'EOF'
Kapal web menampilkan halaman bawaan. Membosankan. Dan
kalau kontainernya dihapus, semua yang kamu ubah di
dalamnya ikut tenggelam. Kamu butuh muatan yang aman
DI LUAR kapal.
EOF
  }
  lesson() { cat <<'EOF'
Kontainer itu SEMENTARA. Dihapus → isinya hilang.
Data yang penting harus disimpan di luar, lewat VOLUME:

  -v /path/di/server:/path/di/kontainer
  -v /path/di/server:/path/di/kontainer:ro  (read-only)

Contoh: tampilkan website dari folder server:
  docker run -d --name kapal-muatan \
    -p 8082:80 \
    -v ~/kapal/html:/usr/share/nginx/html:ro \
    nginx:alpine

Ubah file di ~/kapal/html → langsung terlihat, tanpa
restart kontainer.

Dipakai untuk: data database (/var/lib/mysql), file
upload, config. Hapus kontainernya → data tetap aman.
EOF
  }
  task() { cat <<'EOF'
1. Buat ~/kapal/html/index.html berisi teks
   "Kapal milik <namamu>".
2. Jalankan kontainer nginx:alpine bernama kapal-muatan
   di port 8082 yang menyajikan folder itu
   (mount ke /usr/share/nginx/html).
3. Tes: curl localhost:8082
Lalu: quest cek
EOF
  }
  HINTS=(
    "mkdir -p ~/kapal/html && echo 'Kapal milik namamu' > ~/kapal/html/index.html"
    "docker run -d --name kapal-muatan -p 8082:80 -v ~/kapal/html:/usr/share/nginx/html:ro nginx:alpine"
    "curl localhost:8082 — kalau 403, cek izin file (ls -l ~/kapal/html) dan pastikan nama filenya index.html"
  )
  CHEAT=(
    "docker run -v /host/path:/kontainer/path IMAGE"
    "docker run -v /host/path:/kontainer/path:ro IMAGE  # read-only"
    "docker inspect -f '{{json .Mounts}}' N"
    "docker volume ls          # volume bernama"
  )
  check() {
    need_sh "Kontainer kapal-muatan berjalan" "[ \"\$(docker inspect -f '{{.State.Running}}' kapal-muatan)\" = true ]"
    need_sh "Folder ~/kapal/html di-mount ke /usr/share/nginx/html" "docker inspect -f '{{range .Mounts}}{{.Source}}={{.Destination}} {{end}}' kapal-muatan | grep -q '$PH/kapal/html=/usr/share/nginx/html'"
    need_sh "localhost:8082 menampilkan 'Kapal milik ...'" "curl -fsS -m5 http://127.0.0.1:8082/ | grep -qi 'kapal milik'"
  }
  debrief() { cat <<'EOF'
Aturan emas Docker: kontainer boleh dibuang kapan saja,
DATA tidak. Selalu tanyakan "datanya disimpan di
volume mana?" sebelum menghapus kontainer.
EOF
  }
}

q_8_4() {
  TITLE="Merakit Kapal Sendiri (Dockerfile)"; XP=40; TYPE=cek
  story() { cat <<'EOF'
Image dari orang lain itu praktis, tapi aplikasi kota
buatan developer tidak ada di toko mana pun. Kamu
harus merakit image-nya sendiri.
EOF
  }
  lesson() { cat <<'EOF'
Dockerfile = resep membuat image.

  FROM node:20-alpine        ← mulai dari image dasar
  WORKDIR /app               ← folder kerja di dalam
  COPY package.json .        ← salin file dari server
  COPY server.js .
  ENV PORT=3000              ← variabel lingkungan
  EXPOSE 3000                ← dokumentasi port
  USER node                  ← jangan jalan sebagai root
  CMD ["node", "server.js"]  ← perintah saat start

Build (titik = folder ini sebagai "konteks"):
  docker build -t kota-app:1.0 .

Jalankan:
  docker run -d --name kapal-app -p 3001:3000 kota-app:1.0

Tag (kota-app:1.0) = nama:versi. Pakai versi jelas,
jangan cuma "latest", supaya bisa rollback.
EOF
  }
  task() { cat <<'EOF'
Di ~/kapal/app-docker sudah ada server.js dan
package.json (salinan Kota App).
1. Tulis Dockerfile di folder itu.
2. Build image bernama kota-app dengan tag 1.0.
3. Jalankan kontainer kapal-app: port 3001 → 3000.
4. Tes: curl localhost:3001/api/health
Lalu: quest cek
EOF
  }
  HINTS=(
    "cd ~/kapal/app-docker && nano Dockerfile — salin contoh dari 'quest belajar'."
    "docker build -t kota-app:1.0 .    (jangan lupa titiknya!)"
    "docker run -d --name kapal-app -p 3001:3000 kota-app:1.0  →  curl localhost:3001/api/health"
  )
  CHEAT=(
    "FROM / WORKDIR / COPY / ENV / EXPOSE / USER / CMD"
    "docker build -t nama:tag ."
    "docker images"
    "docker run -d --name N -p 3001:3000 nama:tag"
  )
  world() {
    local d=$PH/kapal/app-docker
    mkdir -p "$d"
    cp "$PH/kota/app-kota/server.js" "$PH/kota/app-kota/package.json" "$d/" 2>/dev/null
    own_p "$PH/kapal"
  }
  check() {
    need "Dockerfile ada di ~/kapal/app-docker" test -f "$PH/kapal/app-docker/Dockerfile"
    need "Image kota-app:1.0 ada" docker image inspect kota-app:1.0
    need_sh "Kontainer kapal-app berjalan dari image kota-app:1.0" "[ \"\$(docker inspect -f '{{.State.Running}} {{.Config.Image}}' kapal-app)\" = 'true kota-app:1.0' ]"
    need "localhost:3001/api/health menjawab ok" http_has http://127.0.0.1:3001/api/health '"ok"'
  }
  debrief() { cat <<'EOF'
Developer memberi Dockerfile, kamu build & jalankan —
di laptop, di server PSI, di cloud: hasilnya SAMA.
"It works on my machine" tidak berlaku lagi.
EOF
  }
}

q_8_5() {
  TITLE="Armada Lengkap (Docker Compose)"; XP=40; TYPE=cek
  story() { cat <<'EOF'
Satu kapal sudah biasa. Sekarang kamu memimpin ARMADA:
kapal aplikasi dan kapal nginx berlayar bersama,
saling kenal, dan dikomandoi dengan satu perintah.
EOF
  }
  lesson() { cat <<'EOF'
Docker Compose = menjalankan banyak kontainer dari
satu file compose.yaml:

  services:
    app:
      image: kota-app:1.0
      restart: unless-stopped
    web:
      image: nginx:alpine
      ports:
        - "8083:80"
      volumes:
        - ./nginx.conf:/etc/nginx/conf.d/default.conf:ro
      depends_on:
        - app
      restart: unless-stopped

⚠  YAML peka spasi! Pakai SPASI (bukan Tab), indentasi
   konsisten 2 spasi.

Di dalam compose, kontainer saling memanggil dengan
NAMA SERVICE: nginx bisa proxy_pass ke http://app:3000

  docker compose up -d      → nyalakan armada
  docker compose ps         → status
  docker compose logs -f    → log semua
  docker compose down       → matikan & hapus
EOF
  }
  task() { cat <<'EOF'
Di ~/kapal/armada sudah ada nginx.conf (proxy ke
http://app:3000). Tulis compose.yaml di sana dengan:
  • service app → image kota-app:1.0
  • service web → nginx:alpine, port 8083:80, mount
    ./nginx.conf ke /etc/nginx/conf.d/default.conf
Nyalakan dengan docker compose up -d.
Tes: curl localhost:8083/api/health
Lalu: quest cek
EOF
  }
  HINTS=(
    "cd ~/kapal/armada && cat nginx.conf — perhatikan proxy_pass http://app:3000 (app = nama service)."
    "nano compose.yaml — salin contoh dari 'quest belajar'. Hati-hati indentasi (spasi, bukan Tab)."
    "docker compose up -d  →  docker compose ps  →  curl localhost:8083/api/health. Error? docker compose logs"
  )
  CHEAT=(
    "docker compose up -d ; docker compose ps"
    "docker compose logs -f ; docker compose down"
    "# antar service: panggil pakai nama service (http://app:3000)"
  )
  world() {
    local d=$PH/kapal/armada
    mkdir -p "$d"
    cat > "$d/nginx.conf" <<'EOF'
server {
    listen 80;
    location / {
        return 200 "Armada kota berlayar! Coba /api/health\n";
        add_header Content-Type text/plain;
    }
    location /api/ {
        proxy_pass http://app:3000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
}
EOF
    own_p "$PH/kapal"
  }
  check() {
    local d=$PH/kapal/armada
    need_sh "compose.yaml (atau docker-compose.yml) ada" "ls '$d'/compose.y*ml '$d'/docker-compose.y*ml 2>/dev/null | grep -q ."
    need_sh "Service app & web berjalan via compose" "cd '$d' && [ \"\$(docker compose ps --status running --services 2>/dev/null | sort | tr '\n' ' ')\" = 'app web ' ]"
    need "localhost:8083/api/health menjawab ok (lewat nginx → app)" http_has http://127.0.0.1:8083/api/health '"ok"'
  }
  debrief() { cat <<'EOF'
Banyak aplikasi kampus modern di-deploy dengan
compose: app + database + redis + nginx dalam satu
file. Kamu sekarang bisa membaca DAN menulisnya.

🐳 Pelabuhan Kontainer takluk! Tinggal satu: ISTANA.
EOF
  }
}
