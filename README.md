```
   ███████╗███████╗██████╗ ██╗   ██╗███████╗██████╗
   ██╔════╝██╔════╝██╔══██╗██║   ██║██╔════╝██╔══██╗
   ███████╗█████╗  ██████╔╝██║   ██║█████╗  ██████╔╝
   ╚════██║██╔══╝  ██╔══██╗╚██╗ ██╔╝██╔══╝  ██╔══██╗
   ███████║███████╗██║  ██║ ╚████╔╝ ███████╗██║  ██║
   ╚══════╝╚══════╝╚═╝  ╚═╝  ╚═══╝  ╚══════╝╚═╝  ╚═╝
            ⚔   Q  U  E  S  T   ⚔
```

**Server Quest** adalah game petualangan di terminal untuk belajar Linux, CLI, dan
sysadmin, dari `ls` pertama sampai deploy web, database, Docker, dan hardening server.

Mirip CTF, tapi tujuannya **mengajar**: setiap quest punya cerita, pelajaran singkat,
tugas nyata di server sungguhan, hint bertahap, dan buku contekan yang terisi otomatis
selama kamu bermain.

## 🗺 Peta Dunia: 9 zona, 50 quest

| Zona | Nama | Yang dipelajari |
|---|---|---|
| 1 | 🏘 Desa Terminal | navigasi, file, folder, mencari |
| 2 | 🌲 Hutan Teks | buat/salin/hapus, grep, pipe, editor |
| 3 | 🏰 Benteng Izin | chmod, chown, sudo, user & group |
| 4 | ⚙ Menara Mesin | proses, systemd, journalctl, disk, cron |
| 5 | 🌉 Pelabuhan Jaringan | ip, port, DNS, SSH key, rsync, curl API |
| 6 | 🏙 Kota Web | apt, nginx, deploy Node.js, reverse proxy |
| 7 | 🗄 Gudang Data | MariaDB, user DB, SQL, backup & restore |
| 8 | 🐳 Pelabuhan Kontainer | docker run, port, volume, Dockerfile, compose |
| 9 | 👑 Istana Otomasi | bash script, backup otomatis, hardening, **BOSS** |

Zona berikutnya terbuka setelah zona sebelumnya selesai. Setiap zona memberi gelar
baru, dari *Pendatang Baru* sampai *SYSADMIN SEJATI*.

## ⚠ Sebelum mulai

Server Quest mengubah sistem **sungguhan**: quest-nya memasang nginx, MariaDB, Docker,
firewall, dan mengubah config SSH. Jadi pasang di **mesin khusus latihan**:

- VM baru (Multipass, VirtualBox, VMware, Hyper-V), **atau**
- VPS murah / server lab, **atau**
- Container LXC (Proxmox/LXD) dengan `nesting=1` agar Docker bisa jalan.

Syarat: **Ubuntu 22.04/24.04** atau **Debian 12**, dengan systemd, akses root, dan
internet. Container Docker biasa tidak bisa dipakai karena tidak ada systemd.

Jangan pasang di laptop utama atau server produksi.

## 🚀 Instalasi

### Cara termudah (Windows / macOS / Linux): Multipass

1. Pasang [Multipass](https://canonical.com/multipass/install).
2. Buat VM dan pasang game-nya:

```bash
multipass launch 24.04 --name serverquest --memory 2G --disk 15G
multipass exec serverquest -- bash -c "curl -fsSL https://raw.githubusercontent.com/Ariefhuda/serverquest/main/install.sh | sudo bash"
```

3. Masuk dan mulai main:

```bash
multipass exec serverquest -- sudo su - petualang
```

### Di server Ubuntu/Debian yang sudah ada

Kalau `curl` belum ada, pasang dulu dengan `sudo apt update && sudo apt install -y curl`.

```bash
curl -fsSL https://raw.githubusercontent.com/Ariefhuda/serverquest/main/install.sh | sudo bash
```

Atau dengan clone:

```bash
git clone https://github.com/Ariefhuda/serverquest.git
cd serverquest
sudo ./install.sh
```

**Opsi:** nama pemain dan target tanggal selesai (untuk hitung mundur di dasbor):

```bash
sudo ./install.sh budi 2027-03-01
# atau
curl -fsSL https://raw.githubusercontent.com/Ariefhuda/serverquest/main/install.sh | sudo bash -s -- budi 2027-03-01
```

Default-nya pemain `petualang` dengan password awal **`mulai123`**. Quest pertama
akan menyuruhmu menggantinya.

Login sebagai pemain:

```bash
su - petualang              # dari mesin itu sendiri
ssh petualang@IP-SERVER     # dari komputer lain (lebih seru!)
```

Dasbor muncul otomatis saat login.

## 🎮 Cara main

| Perintah | Fungsi |
|---|---|
| `quest` | dasbor + quest aktif |
| `quest misi` | cerita, pelajaran & tugas lengkap (**mulai di sini**) |
| `quest hint` | petunjuk bertahap, gratis! |
| `quest cek` | periksa tugas praktik |
| `quest jawab X` | kirim `FLAG{...}` atau jawaban |
| `quest peta` | peta dunia |
| `quest daftar` | semua quest & statusnya |
| `quest pilih 2.3` | pindah ke quest lain (di zona yang sudah terbuka) |
| `quest belajar 1.4` | baca ulang pelajaran quest mana pun |
| `quest catatan` | buku contekan pribadimu (`~/CATATAN-SAKTI.md`) |
| `quest sertifikat "Nama"` | sertifikat tamat (terbuka setelah 50 quest), dicetak ke `~/SERTIFIKAT-SERVER-QUEST.html` |

Singkatan: `q` = `quest`, misalnya `q cek`, `q hint`.

**Aturan main:**
- Ketik sendiri perintahnya, jangan copy-paste. Otot jari juga perlu belajar.
- Baca pesan error! Server hampir selalu bilang salahnya.
- Pakai hint tanpa malu, karena tujuannya paham, bukan gengsi.

## 🔄 Reset & hapus

```bash
sudo ./uninstall.sh --reset   # ulang dari quest 1 (progres dihapus)
sudo ./uninstall.sh           # hapus game-nya
```

Paket yang dipasang selama bermain (nginx, mariadb, docker, dll.) dan user pemain
tidak ikut dihapus. Cara paling bersih untuk mulai ulang adalah hapus VM-nya:
`multipass delete --purge serverquest`.

## 🧩 Struktur

```
engine          mesin game (dijalankan via sudo oleh perintah `quest`)
lib.sh          fungsi bantu untuk quest (need, make_flag, put_p, ...)
zones/NN-*.sh   isi quest per zona
install.sh      installer
uninstall.sh    penghapus / reset
```

Setiap quest adalah fungsi bash `q_Z_N` di file zona, yang berisi `TITLE`, `XP`,
`TYPE` (`cek` atau `jawab`), `story`, `lesson`, `task`, `HINTS`, `CHEAT`, `world`
(menyiapkan dunia), dan `check` atau `answer`. Mau menambah quest? Salin quest yang
sudah ada sebagai contoh, lalu tambahkan ID-nya ke `ZQ[zona]`.

Kontribusi berupa quest baru, perbaikan, atau terjemahan sangat diterima.

## 📜 Lisensi

[MIT](LICENSE)
