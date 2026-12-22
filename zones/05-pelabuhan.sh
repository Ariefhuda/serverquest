# Zona 5 — Pelabuhan Jaringan (IP, port, DNS, SSH, transfer, HTTP)
ZNAME[5]="Pelabuhan Jaringan"; ZICON[5]="🌉"; ZRANK[5]="Navigator Jaringan"
ZDESC[5]="ip, port, DNS, SSH key, rsync, curl API"
ZQ[5]="5.1 5.2 5.3 5.4 5.5 5.6 5.7"

q_5_1() {
  TITLE="Alamat Rumahmu di Jaringan"; XP=15; TYPE=jawab
  story() { cat <<'EOF'
Kapten pelabuhan bertanya: "Kapal-kapal butuh alamatmu
untuk mengirim barang. Apa alamatmu?" Kamu baru sadar,
kamu tidak tahu alamat servermu sendiri.
EOF
  }
  lesson() { cat <<'EOF'
Setiap perangkat di jaringan punya alamat IP.

  ip a   (ip addr)   → semua interface + IP-nya
  ip -br a           → versi ringkas (brief)
  hostname -I        → cuma daftar IP
  ip route           → rute; "default via X" = GATEWAY
                       (pintu keluar ke internet)

Interface yang umum:
  lo     → loopback 127.0.0.1 = "diri sendiri"
  eth0 / ens3 / enp0s3 → kartu jaringan utama
                (namanya beda-beda tiap mesin)
  zt.. / tailscale0 → VPN (kalau ada)

IP privat (tidak bisa diakses langsung dari internet):
  10.x.x.x   172.16-31.x.x   192.168.x.x

Format 10.1.15.97/24 → /24 = satu jaringan berisi
10.1.15.0 – 10.1.15.255.
EOF
  }
  task() { cat <<'EOF'
Apa alamat IPv4 server ini di interface utamanya
(eth0 / ens3 / enp... — bukan lo)?
Jawab:  quest jawab <ip>    (tanpa /24)
Bonus: cari juga gateway-nya dengan ip route.
EOF
  }
  HINTS=(
    "Ketik: ip -br a"
    "Lihat baris interface utama (eth0/ens3/enp..., bukan lo), kolom ketiga. Contoh format: 10.x.x.x/24"
    "Jawab tanpa bagian /24-nya. Misal ip-nya 10.1.15.50/24 → quest jawab 10.1.15.50"
  )
  CHEAT=(
    "ip -br a            # IP ringkas"
    "ip a                # IP lengkap"
    "hostname -I         # daftar IP"
    "ip route            # default via = gateway"
  )
  answer() { ip -4 -o addr show scope global | awk '{print $4}' | cut -d/ -f1; ip -4 -o addr show scope global | awk '{print $4}'; }
  debrief() { cat <<'EOF'
Hal pertama saat masuk server baru: ip -br a dan
ip route. Kalau server "tidak bisa internetan", cek:
punya IP? punya gateway? bisa ping gateway?
EOF
  }
}

q_5_2() {
  TITLE="Pintu Rahasia di Dermaga"; XP=25; TYPE=flag
  story() { cat <<'EOF'
Pelabuhan punya ribuan pintu bernomor (PORT). Seorang
penyelundup membuka pintu rahasia dan menjalankan toko
gelap di sana. Pintu nomor berapa? Itu yang harus kamu
cari tahu.
EOF
  }
  lesson() { cat <<'EOF'
IP = alamat gedung. PORT = nomor pintu di gedung itu.
Setiap service "mendengarkan" (LISTEN) di satu port:
  22 → SSH     80 → HTTP     443 → HTTPS
  3306 → MySQL   5432 → PostgreSQL   8006 → Proxmox

Lihat port yang sedang terbuka:
  sudo ss -tulpn
    t=TCP  u=UDP  l=listening  p=proses  n=angka

Kolom penting:
  Local Address:Port   →  0.0.0.0:80   = terbuka untuk
                                         semua
                          127.0.0.1:80 = hanya dari
                                         server ini
  Process              →  siapa yang membuka port

Mengetuk pintu HTTP:
  curl http://127.0.0.1:PORT
  curl -i http://...      (tampilkan header juga)
EOF
  }
  task() { cat <<'EOF'
Ada program python3 yang membuka port rahasia (antara
20000-29999) di server ini.
1. Temukan port-nya dengan ss.
2. Ketuk pintunya dengan curl. Ambil flag!
EOF
  }
  HINTS=(
    "sudo ss -tulpn  — perhatikan kolom Process, cari yang python3."
    "sudo ss -tulpn | grep python"
    "Port ada setelah titik dua di 127.0.0.1:XXXXX → curl http://127.0.0.1:XXXXX"
  )
  CHEAT=(
    "sudo ss -tulpn             # port yang terbuka + prosesnya"
    "sudo ss -tulpn | grep :80  # siapa pakai port 80?"
    "curl http://127.0.0.1:PORT # ketuk service HTTP"
    "curl -i URL                # + header"
  )
  world() {
    local f port; f=$(make_flag 5.2 dermaga)
    port=$(( 20000 + RANDOM % 9999 )); echo "$port" > "$VAR/port_5.2"
    cat > /usr/local/sbin/toko-gelap <<EOF
#!/usr/bin/python3
from http.server import BaseHTTPRequestHandler, HTTPServer
class H(BaseHTTPRequestHandler):
    def do_GET(self):
        body = ("Psst... kamu menemukan toko gelap di pintu $port!\\n"
                "Flag: $f\\n").encode()
        self.send_response(200); self.send_header("Content-Type","text/plain; charset=utf-8")
        self.end_headers(); self.wfile.write(body)
    def log_message(self, *a): pass
HTTPServer(("127.0.0.1", $port), H).serve_forever()
EOF
    chmod 700 /usr/local/sbin/toko-gelap
    cat > /etc/systemd/system/toko-gelap.service <<'EOF'
[Unit]
Description=Toko gelap (Server Quest)
[Service]
ExecStart=/usr/bin/python3 /usr/local/sbin/toko-gelap
Restart=always
[Install]
WantedBy=multi-user.target
EOF
    systemctl daemon-reload
  }
  on_start() { systemctl enable --now toko-gelap; }
  debrief() { cat <<'EOF'
"Website tidak bisa diakses" → cek: apakah service-nya
LISTEN? Di port yang benar? Di 0.0.0.0 atau cuma
127.0.0.1? sudo ss -tulpn menjawab ketiganya sekaligus.
EOF
  }
}

q_5_3() {
  TITLE="Buku Telepon Internet (DNS)"; XP=15; TYPE=jawab
  story() { cat <<'EOF'
Kapal dari USU mengirim pesan, tapi hanya menulis nama
"usu.ac.id". Kapten bingung: "Nama saja tidak cukup,
kapal butuh ALAMAT IP!"
EOF
  }
  lesson() { cat <<'EOF'
DNS = buku telepon internet: menerjemahkan NAMA → IP.

  dig usu.ac.id             → tanya DNS (detail)
  dig +short usu.ac.id      → cuma jawabannya
  dig usu.ac.id MX          → server email-nya
  dig @8.8.8.8 usu.ac.id    → tanya ke DNS Google
  nslookup usu.ac.id        → alternatif lama
  host usu.ac.id            → alternatif ringkas

Server ini bertanya ke DNS yang tercatat di
/etc/resolv.conf.

Jenis record penting:
  A      → nama → IPv4
  AAAA   → nama → IPv6
  CNAME  → nama → nama lain (alias)
  MX     → server email domain itu
EOF
  }
  task() { cat <<'EOF'
Cari alamat IPv4 (record A) dari domain usu.ac.id
Jawab:  quest jawab <ip>   (salah satu, kalau lebih
dari satu)
EOF
  }
  HINTS=(
    "Pakai dig."
    "dig +short usu.ac.id"
    "Jawab dengan baris IP yang muncul (format angka.angka.angka.angka)."
  )
  CHEAT=(
    "dig +short domain        # IP dari nama"
    "dig domain MX            # server email"
    "dig @8.8.8.8 domain      # tanya DNS tertentu"
    "cat /etc/resolv.conf     # DNS yang dipakai server"
  )
  answer() { dig +short A usu.ac.id | grep -E '^[0-9.]+$'; getent ahostsv4 usu.ac.id | awk '{print $1}' | sort -u; }
  debrief() { cat <<'EOF'
"Website-nya error setelah pindah server" sering kali
masalah DNS yang belum mengarah ke IP baru. dig adalah
alat pertama untuk memeriksanya.
EOF
  }
}

q_5_4() {
  TITLE="Peta Lokal (/etc/hosts)"; XP=15; TYPE=cek
  story() { cat <<'EOF'
Markas rahasiamu butuh nama, tapi kamu tidak punya
domain sungguhan. Kapten berbisik: "Tulis saja di peta
lokalmu. Server akan percaya peta itu lebih dulu."
EOF
  }
  lesson() { cat <<'EOF'
/etc/hosts = "DNS pribadi" server. Dibaca SEBELUM
bertanya ke DNS sungguhan. Formatnya:

  IP            nama1   nama2
  127.0.0.1     localhost
  10.1.15.97    app.lokal   app

Kegunaan nyata:
  • Tes website dengan domain sebelum DNS-nya diatur
  • Memberi nama ke server lain di jaringan internal

Edit (butuh root):
  sudo nano /etc/hosts

Cek:
  getent hosts nama     → apa kata sistem?
  ping -c 2 nama
EOF
  }
  task() { cat <<'EOF'
Tambahkan nama "markas.quest" yang mengarah ke
127.0.0.1 di /etc/hosts.
Cek dengan ping -c 2 markas.quest, lalu: quest cek
EOF
  }
  HINTS=(
    "sudo nano /etc/hosts"
    "Tambah baris baru di bawah:  127.0.0.1   markas.quest"
    "Simpan (Ctrl+O, Enter, Ctrl+X) lalu: getent hosts markas.quest"
  )
  CHEAT=(
    "sudo nano /etc/hosts     # DNS lokal"
    "getent hosts nama        # cek resolusi nama"
    "ping -c 2 nama           # tes"
  )
  check() {
    need_sh "markas.quest → 127.0.0.1" "getent hosts markas.quest | awk '{print \$1}' | grep -qx 127.0.0.1"
    need_sh "localhost masih utuh (tidak terhapus)" "getent ahostsv4 localhost | grep -q '^127\\.0\\.0\\.1'"
  }
  debrief() { cat <<'EOF'
Nanti di Kota Web kamu bisa memakai trik ini untuk
menguji virtual host nginx dengan nama domain sebelum
DNS sungguhan dibuat oleh tim jaringan.
EOF
  }
}

q_5_5() {
  TITLE="Kunci Ajaib SSH"; XP=30; TYPE=cek
  story() { cat <<'EOF'
Kamu sudah tahu sendiri betapa berbahayanya kunci SSH
yang dicuri bersama laptop. Kali ini, kamu akan
membuat kunci yang benar — dan paham cara kerjanya.
EOF
  }
  lesson() { cat <<'EOF'
SSH key = pasangan GEMBOK + KUNCI:
  id_ed25519.pub → GEMBOK (public)  — boleh disebar,
                   dipasang di server tujuan
  id_ed25519     → KUNCI (private)  — RAHASIA, jangan
                   pernah dibagikan/diupload!

Langkah:
  1. ssh-keygen -t ed25519
     (Enter untuk lokasi default; passphrase =
      password tambahan untuk kuncinya, disarankan)
  2. ssh-copy-id user@server
     → memasang gembok ke ~/.ssh/authorized_keys
       di server tujuan
  3. ssh user@server   → masuk tanpa password server

Izin wajib (SSH menolak kalau terlalu longgar):
  ~/.ssh               700
  ~/.ssh/authorized_keys  600
  kunci private        600

Laptop dicuri? Hapus gemboknya dari authorized_keys
di semua server — persis yang kita lakukan dulu.
EOF
  }
  task() { cat <<'EOF'
1. Buat SSH key untuk akunmu (ed25519).
2. Pasang gemboknya ke akun prajurit@localhost
   (pakai password prajurit dari Quest 3.4).
3. Tes: ssh prajurit@localhost harus masuk TANPA
   password akun prajurit. (exit untuk kembali)
Lalu: quest cek
EOF
  }
  HINTS=(
    "ssh-keygen -t ed25519   — tekan Enter untuk semua pertanyaan kalau mau tanpa passphrase."
    "ssh-copy-id prajurit@localhost   — ketik yes untuk fingerprint, lalu password prajurit."
    "ssh prajurit@localhost  → masuk? ketik exit. Kalau pakai passphrase, quest cek butuh ssh-agent; lebih mudah buat key tanpa passphrase untuk latihan ini."
  )
  CHEAT=(
    "ssh-keygen -t ed25519        # buat pasangan kunci"
    "ssh-copy-id user@host        # pasang gembok di server"
    "ssh user@host                # masuk"
    "ssh -J lompat@host user@target  # lewat jump host"
    "chmod 700 ~/.ssh; chmod 600 ~/.ssh/authorized_keys"
  )
  check() {
    need_sh "Kamu punya SSH key (~/.ssh/id_*.pub)" "ls '$PH'/.ssh/id_*.pub"
    need_sh "Gembokmu terpasang di authorized_keys prajurit" "for k in '$PH'/.ssh/id_*.pub; do grep -qF \"\$(awk '{print \$2}' \$k)\" /home/prajurit/.ssh/authorized_keys && exit 0; done; exit 1"
    need_p "Login ke prajurit@localhost tanpa password" "ssh -o BatchMode=yes -o StrictHostKeyChecking=accept-new -o ConnectTimeout=5 prajurit@localhost true"
  }
  debrief() { cat <<'EOF'
Di PSI, akses ke server hampir pasti pakai SSH key,
bukan password. Dan kalau laptopmu hilang lagi (amit-
amit), kamu sekarang tahu persis apa yang harus dicabut.
EOF
  }
}

q_5_6() {
  TITLE="Mengirim Paket ke Kapal Lain"; XP=25; TYPE=cek
  story() { cat <<'EOF'
Ada 20 paket di dermaga yang harus dikirim ke kapal
milik prajurit. Mengangkutnya satu per satu? Tidak.
Kamu punya derek raksasa bernama rsync.
EOF
  }
  lesson() { cat <<'EOF'
Menyalin file ANTAR server lewat SSH:

scp (sederhana):
  scp file.txt user@host:/tujuan/
  scp -r folder user@host:/tujuan/
  scp user@host:/var/log/x.log .    (ambil ke sini)

rsync (pintar — hanya kirim yang berubah):
  rsync -avz folder/ user@host:/tujuan/
    -a arsip (pertahankan izin, waktu, dll)
    -v verbose   -z kompres   --progress
  rsync -avzn ...   → -n = DRY RUN, coba dulu tanpa
                      benar-benar menyalin

⚠  Garis miring di akhir sumber itu PENTING:
  rsync -a paket  host:/x/  → jadi /x/paket/...
  rsync -a paket/ host:/x/  → isinya langsung di /x/
EOF
  }
  task() { cat <<'EOF'
Kirim semua isi ~/pelabuhan/paket ke akun prajurit
di localhost, ke dalam folder /home/prajurit/terima/
(boleh jadi /home/prajurit/terima/paket/... juga).
Pakai rsync atau scp lewat SSH (prajurit@localhost).
Lalu: quest cek
EOF
  }
  HINTS=(
    "Karena Quest 5.5, kamu sudah bisa ssh ke prajurit@localhost tanpa password. rsync memakai SSH yang sama."
    "rsync -avzn ~/pelabuhan/paket/ prajurit@localhost:~/terima/   (dry run dulu)"
    "Kalau hasil dry run sudah benar, hapus n:  rsync -avz ~/pelabuhan/paket/ prajurit@localhost:~/terima/"
  )
  CHEAT=(
    "scp file user@host:/tujuan/"
    "scp -r folder user@host:/tujuan/"
    "rsync -avz src/ user@host:/tujuan/   # sinkron pintar"
    "rsync -avzn ...                      # dry run"
  )
  world() {
    local d=$PH/pelabuhan/paket i
    mkdir -p "$d"
    for i in $(seq -w 1 20); do head -c 2048 /dev/urandom | base64 > "$d/paket-$i.dat"; done
    own_p "$PH/pelabuhan"
  }
  check() {
    need_sh "20 paket tiba di /home/prajurit/terima dengan isi identik" "
      cd '$PH/pelabuhan/paket' || exit 1
      n=0
      for f in paket-*.dat; do
        h=\$(md5sum \"\$f\" | cut -d' ' -f1)
        if find /home/prajurit/terima -name \"\$f\" -type f -exec md5sum {} + 2>/dev/null | grep -q \"^\$h\"; then n=\$((n+1)); fi
      done
      [ \$n -eq 20 ]"
    need_sh "File dimiliki prajurit (dikirim lewat SSH sebagai prajurit)" "[ -z \"\$(find /home/prajurit/terima -name 'paket-*.dat' ! -user prajurit)\" ] && [ -n \"\$(find /home/prajurit/terima -name 'paket-*.dat')\" ]"
  }
  debrief() { cat <<'EOF'
Pindah website ke server baru, upload hasil build,
ambil log untuk dianalisis — semuanya rsync. Ingat
selalu dry run (-n) dulu untuk transfer besar.
EOF
  }
}

q_5_7() {
  TITLE="Gerbang API Sang Syahbandar"; XP=30; TYPE=flag
  story() { cat <<'EOF'
Syahbandar pelabuhan hanya melayani lewat API. Ia tidak
mau bicara dengan browser — hanya dengan mereka yang
tahu cara mengirim permintaan HTTP dengan benar.
EOF
  }
  lesson() { cat <<'EOF'
HTTP = bahasa web. Permintaan punya METHOD:
  GET → minta data     POST → kirim data
  PUT/PATCH → ubah     DELETE → hapus

Kode status jawaban:
  200 OK            201 Created
  301/302 Redirect  400 Bad Request
  401 Unauthorized  403 Forbidden  404 Not Found
  500 Server Error  502 Bad Gateway (app di belakang mati)

curl untuk API:
  curl http://host/path                 → GET
  curl -i http://host/path              → + header & status
  curl -X POST http://host/path \
       -H "Content-Type: application/json" \
       -H "X-Token: abc" \
       -d '{"nama":"budi"}'
  curl -s URL | jq          → rapikan JSON
  (\ di akhir baris = lanjut ke baris berikutnya)
EOF
  }
  task() { cat <<'EOF'
API syahbandar ada di http://127.0.0.1:8088
1. Mulai dengan GET ke / dan BACA petunjuknya.
2. Ikuti instruksinya sampai mendapat flag.
Pesan error dari API akan membimbingmu.
EOF
  }
  HINTS=(
    "curl -s http://127.0.0.1:8088/ | jq"
    "API minta POST ke /izin-berlayar dengan header X-Kata-Sandi dan body JSON berisi nama kapal."
    "curl -s -X POST http://127.0.0.1:8088/izin-berlayar -H 'Content-Type: application/json' -H 'X-Kata-Sandi: layar-terkembang' -d '{\"kapal\":\"pinisi\"}' | jq"
  )
  CHEAT=(
    "curl -i URL                         # status + header"
    "curl -s URL | jq                    # JSON rapi"
    "curl -X POST URL -H 'Content-Type: application/json' -d '{\"a\":1}'"
    "curl -H 'Authorization: Bearer TOKEN' URL"
  )
  world() {
    local f; f=$(make_flag 5.7 syahbandar)
    cat > /usr/local/sbin/syahbandar-api <<EOF
#!/usr/bin/python3
import json
from http.server import BaseHTTPRequestHandler, HTTPServer
FLAG = "$f"
class H(BaseHTTPRequestHandler):
    def out(self, code, obj):
        b = json.dumps(obj, ensure_ascii=False, indent=2).encode()
        self.send_response(code); self.send_header("Content-Type","application/json; charset=utf-8")
        self.end_headers(); self.wfile.write(b + b"\\n")
    def log_message(self, *a): pass
    def do_GET(self):
        if self.path == "/":
            self.out(200, {"pesan": "Selamat datang di kantor syahbandar.",
                           "petunjuk": "Untuk izin berlayar, kirim POST ke /izin-berlayar",
                           "syarat": ["header X-Kata-Sandi: layar-terkembang",
                                      "body JSON berisi field 'kapal' (nama kapalmu)"]})
        elif self.path == "/izin-berlayar":
            self.out(405, {"error": "Method GET tidak diizinkan di sini. Pakai POST (curl -X POST)."})
        else:
            self.out(404, {"error": "Halaman tidak ada. Mulai dari GET /"})
    def do_POST(self):
        if self.path != "/izin-berlayar":
            return self.out(404, {"error": "Endpoint salah. Yang benar: /izin-berlayar"})
        if self.headers.get("X-Kata-Sandi") != "layar-terkembang":
            return self.out(401, {"error": "Header X-Kata-Sandi salah/tidak ada. Pakai -H 'X-Kata-Sandi: layar-terkembang'"})
        n = int(self.headers.get("Content-Length") or 0)
        raw = self.rfile.read(n).decode(errors="replace")
        try:
            data = json.loads(raw)
        except Exception:
            return self.out(400, {"error": "Body bukan JSON valid. Contoh: -d '{\"kapal\":\"pinisi\"}' (dan header Content-Type: application/json)", "diterima": raw})
        if not isinstance(data, dict) or not data.get("kapal"):
            return self.out(400, {"error": "Field 'kapal' wajib diisi."})
        self.out(201, {"pesan": f"Izin berlayar untuk kapal {data['kapal']} DISETUJUI!", "flag": FLAG})
HTTPServer(("127.0.0.1", 8088), H).serve_forever()
EOF
    chmod 700 /usr/local/sbin/syahbandar-api
    cat > /etc/systemd/system/syahbandar-api.service <<'EOF'
[Unit]
Description=API Syahbandar (Server Quest)
[Service]
ExecStart=/usr/bin/python3 /usr/local/sbin/syahbandar-api
Restart=always
[Install]
WantedBy=multi-user.target
EOF
    systemctl daemon-reload
  }
  on_start() { systemctl enable --now syahbandar-api; }
  debrief() { cat <<'EOF'
Developer bilang "API-nya error di server!" → kamu bisa
membuktikan sendiri dengan curl -i: apakah 401, 404,
500, atau 502? Masing-masing punya penyebab berbeda.

🌉 Pelabuhan Jaringan takluk! Berikutnya: KOTA WEB —
inti dari deployment!
EOF
  }
}
