# Server Quest — pustaka bantu untuk mesin & quest
# shellcheck shell=bash

if [ -t 1 ] || [ -n "${SQ_FORCE_COLOR:-}" ]; then
  R=$'\e[31m'; G=$'\e[32m'; Y=$'\e[33m'; B=$'\e[34m'; M=$'\e[35m'; C=$'\e[36m'
  W=$'\e[97m'; D=$'\e[2m'; BO=$'\e[1m'; I=$'\e[3m'; N=$'\e[0m'
else
  R=; G=; Y=; B=; M=; C=; W=; D=; BO=; I=; N=
fi

# Jalankan perintah sebagai pemain (login shell, HOME benar)
as_p() { runuser -l "$P" -c "$1"; }

# Pemeriksaan: need "deskripsi" perintah...
need() {
  local msg=$1; shift
  if "$@" >/dev/null 2>&1; then
    echo "  ${G}✓${N} $msg"
  else
    echo "  ${R}✗${N} $msg"
    CHECK_FAIL=1
  fi
}
# Pemeriksaan dengan perintah shell sebagai string
need_sh() { local msg=$1; need "$msg" bash -c "$2"; }
# Pemeriksaan dijalankan sebagai pemain
need_p() { local msg=$1; need "$msg" runuser -l "$P" -c "$2"; }

# Bikin / ambil flag unik untuk quest
make_flag() {
  local id=$1 word=$2 f=$VAR/flags/$1
  if [ ! -s "$f" ]; then
    echo "FLAG{${word}_$(od -An -tx1 -N3 /dev/urandom | tr -d ' \n')}" > "$f"
    chmod 600 "$f"
  fi
  cat "$f"
}
get_flag() { cat "$VAR/flags/$1" 2>/dev/null; }

# Tulis file milik pemain: put_p path mode < isi
put_p() {
  local path=$1 mode=${2:-644} d
  d=$(dirname "$path"); mkdir -p "$d"
  while [[ "$d" == "$PH"/* ]]; do chown "$P:$P" "$d"; d=$(dirname "$d"); done
  cat > "$path"
  chown "$P:$P" "$path"; chmod "$mode" "$path"
}
own_p() { chown -R "$P:$P" "$@"; }

http_ok() { curl -fsS -m 5 -o /dev/null "$1"; }
http_has() { curl -fsS -m 5 "$1" 2>/dev/null | grep -qi -- "$2"; }
