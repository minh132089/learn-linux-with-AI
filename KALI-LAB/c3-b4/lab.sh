#!/usr/bin/env bash
# Lab c3-b4 — awk và sed
# Cách dùng: bash lab.sh setup | check | reset

LAB_ID="c3-b4"
LAB_TITLE="awk và sed"
source "$(dirname "${BASH_SOURCE[0]}")/../lib/lab-common.sh"

EXP_OPEN_CSV="ip,port,service
10.10.20.5,22,ssh
10.10.20.5,80,http
10.10.20.9,21,ftp
10.10.20.9,8080,http-proxy"

do_setup() {
  # Cột: ip  phương-thức  đường-dẫn  mã-trạng-thái  bytes
  cat > "$LAB_DIR/traffic.log" <<'EOF'
10.0.0.5 GET /index.html 200 5120
10.0.0.8 GET /login 200 2048
10.0.0.5 POST /login 302 512
10.0.0.12 GET /images/logo.png 200 40960
10.0.0.8 GET /admin 403 256
10.0.0.5 GET /dashboard 200 15360
10.0.0.20 GET /.env 404 128
10.0.0.20 GET /wp-login.php 404 128
10.0.0.12 GET /index.html 200 5120
10.0.0.20 GET /backup.zip 404 128
10.0.0.8 GET /reports/q4.pdf 200 524288
10.0.0.5 GET /api/users 500 64
10.0.0.20 GET /phpmyadmin 404 128
10.0.0.12 GET /about 200 3072
10.0.0.5 GET /api/users 200 8192
10.0.0.20 GET /admin 403 256
10.0.0.8 GET /logout 200 128
10.0.0.20 GET /config.php 404 128
10.0.0.12 GET /contact 200 2560
10.0.0.5 GET /index.html 304 0
EOF

  cat > "$LAB_DIR/scan.txt" <<'EOF'
Starting Nmap (giả lập cho lab c3-b4)
Nmap scan report for 10.10.20.5
PORT     STATE    SERVICE
22/tcp   open     ssh
80/tcp   open     http
443/tcp  closed   https

Nmap scan report for 10.10.20.9
PORT     STATE    SERVICE
21/tcp   open     ftp
3306/tcp filtered mysql
8080/tcp open     http-proxy

Nmap done: 2 IP addresses (2 hosts up)
EOF

  cat > "$LAB_DIR/app.conf" <<'EOF'
# Cấu hình ứng dụng web (dữ liệu giả lập)
# Môi trường: production

app_name=shop-mock
db_host=db01.internal.lab
db_port=5432
db_user=webapp
db_password=Sup3rS3cret!
cache_host=db01.internal.lab

# Email
smtp_host=mail.internal.lab
smtp_password=MailPass#2024
allowed_hosts=db01.internal.lab web01.internal.lab db01.internal.lab
api_key=sk_live_9f8e7d6c
EOF
}

# --- Đáp án tính độc lập bằng vòng lặp bash ---------------------------
_bytes_of_ip() {
  local ip m p s b sum=0
  while read -r ip m p s b; do
    [[ "$ip" == "$1" ]] && sum=$((sum + b))
  done < "$LAB_DIR/traffic.log"
  echo "$sum"
}

_bytes_per_ip() {
  local -A tot=()
  local ip m p s b k
  while read -r ip m p s b; do
    tot[$ip]=$(( ${tot[$ip]:-0} + b ))
  done < "$LAB_DIR/traffic.log"
  for k in "${!tot[@]}"; do echo "$k ${tot[$k]}"; done
}

_error_count() {
  local ip m p s b n=0
  while read -r ip m p s b; do
    (( s >= 400 )) && n=$((n + 1))
  done < "$LAB_DIR/traffic.log"
  echo "$n"
}

_top_error_ip() {
  local -A cnt=()
  local ip m p s b k best="" max=0
  while read -r ip m p s b; do
    (( s >= 400 )) && cnt[$ip]=$(( ${cnt[$ip]:-0} + 1 ))
  done < "$LAB_DIR/traffic.log"
  for k in "${!cnt[@]}"; do
    if (( cnt[$k] > max )); then max=${cnt[$k]}; best=$k; fi
  done
  echo "$best"
}

# bytes-per-ip.txt: chấp nhận nhiều dấu cách giữa hai cột.
_bpi_ok() {
  local got
  got="$(ans bytes-per-ip.txt | tr -s ' \t' ' ' | sort -u)"
  [[ -n "$got" && "$got" == "$(_bytes_per_ip | sort -u)" ]]
}

_redacted_ok() {
  local f="$ANS_DIR/app-redacted.conf" orig="$LAB_DIR/app.conf"
  [[ -f "$f" ]] || return 1
  grep -qF 'Sup3rS3cret!' "$f" && return 1
  grep -qF 'MailPass#2024' "$f" && return 1
  grep -qx 'db_password=\*\*\*\*' "$f" || return 1
  grep -qx 'smtp_password=\*\*\*\*' "$f" || return 1
  # Mọi dòng không chứa "password" phải giữ nguyên.
  [[ "$(grep -v password "$f")" == "$(grep -v password "$orig")" ]]
}

_backup_ok() {
  cmp -s "$ANS_DIR/app-redacted.conf.bak" "$LAB_DIR/app.conf"
}

_moved_ok() {
  local f="$ANS_DIR/app-moved.conf" orig="$LAB_DIR/app.conf" n_old n_new
  [[ -f "$f" ]] || return 1
  grep -qF 'db01.internal.lab' "$f" && return 1
  n_old="$(grep -oF 'db01.internal.lab' "$orig" | awk 'END { print NR }')"
  n_new="$(grep -oF 'db02.internal.lab' "$f" | awk 'END { print NR }')"
  [[ "$n_old" == "$n_new" ]] || return 1
  # Ngoài tên máy, mọi thứ khác phải giữ nguyên.
  [[ "$(awk '{ while ((i = index($0, "db02.internal.lab")) > 0)
                 $0 = substr($0, 1, i + 1) "01" substr($0, i + 4); print }' "$f")" == "$(cat "$orig")" ]]
}

_clean_ok() {
  local f="$ANS_DIR/app-clean.conf"
  [[ -f "$f" ]] || return 1
  [[ "$(cat "$f")" == "$(awk '!/^[ \t]*#/ && NF' "$LAB_DIR/app.conf")" ]]
}

do_check() {
  check "Nhiệm vụ 1: Tổng bytes của 10.0.0.5" \
    "awk '\$1 == \"10.0.0.5\" { s += \$5 } END { print s }' traffic.log" \
    ans_num q1.txt "$(_bytes_of_ip 10.0.0.5)"

  check "Nhiệm vụ 2: Tổng bytes theo từng IP" \
    "Dùng mảng: awk '{ t[\$1] += \$5 } END { for (ip in t) print ip, t[ip] }'" \
    _bpi_ok

  check "Nhiệm vụ 3: Số request lỗi (mã >= 400)" \
    "awk '\$4 >= 400' traffic.log | wc -l" \
    ans_num q3.txt "$(_error_count)"

  check "Nhiệm vụ 4: IP gây nhiều lỗi nhất" \
    "awk '\$4 >= 400 { print \$1 }' traffic.log | sort | uniq -c | sort -nr" \
    ans_eq q4.txt "$(_top_error_ip)"

  check "Nhiệm vụ 5: open-ports.csv đúng định dạng ip,port,service" \
    "Nhớ IP ở dòng 'Nmap scan report', in khi gặp dòng có STATE là open; nhớ dòng tiêu đề" \
    ans_set_eq open-ports.csv "$EXP_OPEN_CSV"

  check "Nhiệm vụ 6a: app-redacted.conf đã che mật khẩu, phần khác giữ nguyên" \
    "cp app.conf answers/app-redacted.conf rồi sed -i.bak -E 's/(password=).*/\\1****/' ..." \
    _redacted_ok

  check "Nhiệm vụ 6b: Có file sao lưu app-redacted.conf.bak giống bản gốc" \
    "sed -i.bak tự tạo bản sao lưu trước khi sửa" \
    _backup_ok

  check "Nhiệm vụ 7: app-moved.conf đã đổi MỌI db01.internal.lab thành db02" \
    "Có dòng chứa 2 lần db01: cần cờ g ở cuối lệnh s///g" \
    _moved_ok

  check "Nhiệm vụ 8: app-clean.conf không còn chú thích và dòng trống" \
    "sed -e '/^#/d' -e '/^\$/d' app.conf. Cẩn thận: đừng xoá dòng có # ở giữa" \
    _clean_ok
}

lab_main "$@"
