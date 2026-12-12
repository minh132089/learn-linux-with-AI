#!/usr/bin/env bash
# Lab c1-kt — Kiểm tra tổng hợp Course 1 (c1-b1 → c1-b6)
# Cách dùng: bash lab.sh setup | check | reset

LAB_ID="c1-kt"
LAB_TITLE="Kiểm tra tổng hợp Course 1"
LAB_PASS_PCT=80
source "$(dirname "${BASH_SOURCE[0]}")/../lib/lab-common.sh"

KHO="$LAB_DIR/kho"
DS="$LAB_DIR/da-sap-xep"
BG="$KHO/.ban-giao"
CFG="$KHO/cau-hinh"
GOC="$KHO/sao-luu/cau-hinh-goc"
CC="$KHO/cong-cu"
TL="$KHO/tai-lieu"
MOC="$BG/.moc-ban-giao"
OLD_IP="10.20.30.40"
NEW_IP="10.20.30.41"

LOG_2023=(app-2023-10.log app-2023-11.log app-2023-12.log)
LOG_2024=(app-2024-01.log app-2024-03.log app-2024-07.log app-2024-11.log)
LOG_GIU=(app-2023-tong-hop.log app-2024-tong-hop.log app-2025-01.log app-2025-02.log)
TOOLS=(sao-luu-db.sh day-file.sh don-log.sh kiem-tra-dia.sh .cron-dem.sh)
LENH_Q2=(cd find pwd sha256sum echo strings type grep)

# --- Dữ liệu gốc (dùng cả lúc setup lẫn lúc chấm) ---------------------
_app_conf_goc() {
  cat <<EOF
# app.conf - cấu hình ứng dụng kho nội bộ
ten_ung_dung=kho-noi-bo
cong=8080
db_host=$OLD_IP
cache_host=$OLD_IP
sao_luu_den=$OLD_IP:/srv/backup
debug=true
che_do_bao_tri=off
EOF
}

_conf_goc() {
  case "$1" in
    app.conf)    _app_conf_goc ;;
    db.conf)     printf '[database]\nbind_address=127.0.0.1\nport=5432\nmax_connections=100\nlog_queries=off\n' ;;
    mail.conf)   printf '[mail]\nsmtp_host=mail.noi-bo.local\nsmtp_port=25\nnguoi_gui=kho@noi-bo.local\n' ;;
    backup.conf) printf '[backup]\nlich=02:00 hang ngay\ngiu_lai=7\nthu_muc=/srv/backup\n' ;;
  esac
}

_tool_body() {
  case "$1" in
    sao-luu-db.sh)   printf '#!/bin/bash\n# Sao luu CSDL moi dem\npg_dump -h %s kho > /srv/backup/kho.sql\n' "$OLD_IP" ;;
    day-file.sh)     printf '#!/bin/bash\n# Day file bao cao sang may chu luu tru\nscp /srv/bao-cao/*.csv admin@%s:/srv/nhan/\n' "$OLD_IP" ;;
    don-log.sh)      printf '#!/bin/bash\n# Xoa log tam cu hon 30 ngay\nfind /srv/tmp -name "*.log" -mtime +30 -delete\n' ;;
    kiem-tra-dia.sh) printf '#!/bin/bash\n# Canh bao khi o dia day\ndf -h /srv\n' ;;
    .cron-dem.sh)    printf '#!/bin/bash\n# Chay luc 1 gio sang\nrsync -a /srv/kho/ %s::kho/\n' "$OLD_IP" ;;
  esac
}

_mk_logs() {
  local f
  mkdir -p "$KHO/log/web"
  for f in "${LOG_2023[@]}" "${LOG_2024[@]}" "${LOG_GIU[@]}"; do
    printf 'INFO kho-noi-bo: khoi dong dich vu (%s)\n' "$f" > "$KHO/log/$f"
  done
  yes '10.0.5.12 - - [02/Dec/2025:09:15:00 +0700] "GET /kho/ton-kho HTTP/1.1" 200 812' |
    head -c 40000 > "$KHO/log/web/access.log"
  printf 'Thong ke truy cap theo tuan\n' > "$KHO/log/web/swp-thong-ke.txt"
}

_mk_tai_lieu() {
  mkdir -p "$TL"
  printf '%%PDF-1.4\n%% Huong dan van hanh kho\n%%%%EOF\n' > "$TL/huong-dan-van-hanh.pdf"
  printf '\x89PNG\r\n\x1a\n\x00\x00\x00\x0dIHDR\x00\x00\x00\x01\x00\x00\x00\x01\x08\x02\x00\x00\x00\x90\x77\x53\xde' > "$TL/so-do-mang.png"
  printf 'Bang gia dich vu 2025\n' | gzip -n -c > "$TL/bang-gia.pdf"
  printf '#!/bin/bash\n# script nho, vo hai\necho "chup anh phong may"\n' > "$TL/anh-phong-may.jpg"
  printf 'ten,dien_thoai\nAn,0901000001\nBinh,0901000002\n' > "$TL/danh-ba.csv"
  printf '%%PDF-1.4\n%% Danh sach lien he nha cung cap\n%%%%EOF\n' > "$TL/lien-he.txt"
  printf '#!/bin/bash\necho "khoi dong kho"\n' > "$TL/khoi-dong.sh"
}

_mk_sao_luu() {
  local d="$KHO/sao-luu"
  mkdir -p "$d/thang-11" "$d/.cu" "$GOC"
  printf 'CSDL kho 2025-11-28 (thieu bang don_hang)\n' | gzip -n -c > "$d/db-2025-11-28.tar.gz"
  printf 'CSDL kho 2025-11-29 (loi khi nen)\n'         | gzip -n -c > "$d/thang-11/db-2025-11-29.tar.gz"
  printf 'CSDL kho 2025-11-30 (chua kiem tra)\n'       | gzip -n -c > "$d/thang-11/db-2025-11-30.tar.gz"
  printf 'CSDL kho 2025-11-26 (da khoi phuc thu OK)\n' | gzip -n -c > "$d/.cu/db-2025-11-26.tar.gz"
  printf 'CSDL kho 2025-11-25 (ban nhap)\n'            | gzip -n -c > "$d/.cu/db-2025-11-25.tar.gz"
  touch -d "2025-11-26 02:00" "$d/.cu/db-2025-11-26.tar.gz"
  touch -d "2025-11-25 02:00" "$d/.cu/db-2025-11-25.tar.gz"
  local c
  for c in app.conf db.conf mail.conf backup.conf; do _conf_goc "$c" > "$GOC/$c"; done
}

do_setup() {
  need_cmd file sha256sum gzip diff || exit 1
  need_cmd strings || warn "Thiếu strings (gói binutils): cần cho Câu 11."
  mkdir -p "$BG/.lich-su" "$CFG" "$CC"

  # Ghi chú bàn giao (thư mục ẩn)
  cat > "$BG/ghi-chu-ban-giao.txt" <<EOF
Ghi chu ban giao kho du lieu - nguoi quan tri cu
- May chu cu $OLD_IP se tat. May moi: $NEW_IP.
- Ban sao luu CSDL chuan: xem hash trong sha256-ban-chuan.txt.
- Log cu (2023, 2024) can chuyen ra khoi kho/log.
EOF
  _mk_sao_luu
  printf 'Ban sao luu CSDL chuan (da khoi phuc thu thanh cong):\n%s\n' \
    "$(sha256sum "$KHO/sao-luu/.cu/db-2025-11-26.tar.gz" | cut -d' ' -f1)" > "$BG/sha256-ban-chuan.txt"
  printf 'Truc dem: 0901000009\n' > "$BG/.danh-ba-khan-cap.txt"
  printf '2025-11-15 doi mat khau SMTP\n' > "$BG/.lich-su/nhat-ky.txt"

  # Cấu hình: db.conf và mail.conf khác bản gốc một dòng
  _conf_goc app.conf > "$CFG/app.conf"
  _conf_goc backup.conf > "$CFG/backup.conf"
  _conf_goc db.conf | sed 's/^bind_address=.*/bind_address=0.0.0.0/' > "$CFG/db.conf"
  _conf_goc mail.conf | sed 's/^smtp_port=.*/smtp_port=587/' > "$CFG/mail.conf"

  # Công cụ
  local t
  for t in "${TOOLS[@]}"; do _tool_body "$t" > "$CC/$t"; done
  printf 'Cac script van hanh kho. Xem cau hinh may chu trong tung script.\n' > "$CC/README.txt"
  {
    head -c 900 /dev/zero
    printf 'dong-bo agent v2.3\x00'
    head -c 300 /dev/zero
    printf 'https://api.noi-bo.local/v2/sync\x00\x01\x02\xff'
    head -c 500 /dev/zero
    printf 'http://capnhat.noi-bo.local/agent-2.3.tar\x00'
    head -c 200 /dev/zero
    printf 'https://cdn.noi-bo.local/static\x00User-Agent: dong-bo/2.3\x00'
    head -c 400 /dev/zero
  } > "$CC/dong-bo.bin"

  _mk_logs
  _mk_tai_lieu

  # File tạm của vim bị bỏ quên
  printf 'b0VIM 9.1 (swap gia lap)\n' > "$CFG/.app.conf.swp"
  printf 'b0VIM 9.1 (swap gia lap)\n' > "$KHO/log/web/.access.log.swp"
  printf 'b0VIM 9.1 (swap gia lap)\n' > "$KHO/.ghi-chu.swp"

  # Thời gian sửa cố định (đặt sau cùng)
  find "$KHO" -type f ! -path "*/.cu/*" -exec touch -d "2025-10-01 09:00" {} +
  touch -d "2025-11-20 10:30" "$CFG/mail.conf"
  touch -d "2025-12-01 08:00" "$MOC"
  touch -d "2025-12-03 23:47" "$CFG/db.conf"
}

# --- Hàm chấm --------------------------------------------------------
_eq() { [[ -n "$2" ]] && ans_eq "$1" "$2"; }
_names() { sed 's#.*/##'; }

_builtins() {
  local c
  for c in "${LENH_Q2[@]}"; do
    [[ "$(type -t "$c")" == builtin ]] && printf '%s\n' "$c"
  done
}

_q3_ok() {
  local n
  n="$(find "$BG" -mindepth 1 -maxdepth 1 | wc -l | tr -d ' ')"
  ((n > 0)) && ans_num q3.txt "$n"
}

_q4_ok() {
  local got
  got="$(ans q4.txt | head -n 1)"
  [[ -n "$got" && "$got" != /* && "$got" != "~"* ]] || return 1
  ( cd "$KHO/log/web" && [[ -f "$got" && "$got" -ef "$BG/sha256-ban-chuan.txt" ]] )
}

_q5_ok() {
  local d
  for d in log-cu/2023 log-cu/2024 can-sua sao-luu-chuan; do
    [[ -d "$DS/$d" ]] || return 1
  done
}

# _moved_ok THƯ-MỤC-ĐÍCH tên... — đủ file ở đích, không còn trong kho/log.
_moved_ok() {
  local dst="$1" f
  shift
  for f in "$@"; do
    [[ -f "$dst/$f" && ! -e "$KHO/log/$f" ]] || return 1
  done
  [[ "$(find "$dst" -type f | wc -l | tr -d ' ')" == "$#" ]]
}

_q6_ok() {
  local f
  _moved_ok "$DS/log-cu/2023" "${LOG_2023[@]}" || return 1
  _moved_ok "$DS/log-cu/2024" "${LOG_2024[@]}" || return 1
  for f in "${LOG_GIU[@]}"; do [[ -f "$KHO/log/$f" ]] || return 1; done
}

_q7_ok() {
  [[ -L "$LAB_DIR/cau-hinh-chinh" && -f "$CFG/app.conf" && "$LAB_DIR/cau-hinh-chinh" -ef "$CFG/app.conf" ]]
}

_q8_ok() {
  [[ -z "$(find "$KHO" -name '*.swp' 2>/dev/null)" ]] &&
    [[ -f "$KHO/log/web/swp-thong-ke.txt" && -f "$KHO/log/web/access.log" && -f "$CFG/app.conf" ]]
}

# Tên file trong tai-lieu/ có loại thật không khớp đuôi.
_lech_duoi() {
  local f mime pat
  for f in "$TL"/*; do
    [[ -f "$f" ]] || continue
    case "${f##*.}" in
      pdf) pat='^application/pdf$' ;;
      png) pat='^image/png$' ;;
      jpg | jpeg) pat='^image/jpeg$' ;;
      sh) pat='^text/x-(shellscript|sh)$' ;;
      csv) pat='^text/(csv|plain)$' ;;
      txt) pat='^text/plain$' ;;
      *) continue ;;
    esac
    mime="$(file -b --mime-type "$f")"
    grep -qE "$pat" <<< "$mime" || basename "$f"
  done
}

_hash_chuan() { grep -oE '[0-9a-f]{64}' "$BG/sha256-ban-chuan.txt" | head -n 1; }

_ban_chuan_path() {
  local h f
  h="$(_hash_chuan)"
  [[ -n "$h" ]] || return 1
  while IFS= read -r f; do
    [[ "$(sha256sum "$f" | cut -d' ' -f1)" == "$h" ]] && printf '%s\n' "$f"
  done < <(find "$KHO/sao-luu" -type f -name '*.tar.gz')
}

_q10_ok() {
  local src name cp_f
  src="$(_ban_chuan_path | head -n 1)"
  [[ -n "$src" ]] || return 1
  name="$(basename "$src")"
  cp_f="$DS/sao-luu-chuan/$name"
  _eq q10.txt "$name" && [[ -f "$cp_f" ]] &&
    [[ "$(sha256sum "$cp_f" | cut -d' ' -f1)" == "$(_hash_chuan)" ]] &&
    [[ "$(stat -c %Y "$cp_f")" == "$(stat -c %Y "$src")" ]]
}

_url_http() { grep -aoE 'http://[[:alnum:]./:_-]+' "$CC/dong-bo.bin" | head -n 1; }

# Dòng mới của file .conf bị sửa sau mốc bàn giao (bỏ qua app.conf của Câu 14).
_dong_bi_doi() {
  local f
  while IFS= read -r f; do
    [[ -f "$GOC/$(basename "$f")" ]] && diff "$GOC/$(basename "$f")" "$f" | sed -n 's/^> //p'
  done < <(find "$CFG" -maxdepth 1 -type f -name '*.conf' ! -name app.conf -newer "$MOC")
}

_q12_ok() {
  local line
  line="$(_dong_bi_doi)"
  [[ -n "$line" && "$(printf '%s\n' "$line" | wc -l)" -eq 1 ]] || return 1
  ans_eq q12.txt "$line" || ans_eq q12.txt "> $line"
}

_q13_ok() {
  local t exp got
  exp="$(for t in "${TOOLS[@]}"; do _tool_body "$t" | grep -qF "$OLD_IP" && echo "$t"; done | sort)"
  got="$(find "$DS/can-sua" -maxdepth 1 -type f 2>/dev/null | _names | sort)"
  [[ -n "$exp" && "$got" == "$exp" ]] || return 1
  [[ -z "$(grep -rlF "$OLD_IP" "$CC" 2>/dev/null)" ]] || return 1
  for t in "${TOOLS[@]}"; do
    _tool_body "$t" | grep -qF "$OLD_IP" || [[ -f "$CC/$t" ]] || return 1
  done
}

_q14_ok() {
  local f="$CFG/app.conf" exp
  [[ -f "$f" && ! -L "$f" ]] || return 1
  exp="$({ _app_conf_goc | sed "s/10\.20\.30\.40/$NEW_IP/g" | grep -v '^debug='
           printf 'nguoi_phu_trach=%s\n' "$(whoami)"; } | _norm)"
  [[ "$(_norm < "$f")" == "$exp" ]]
}

do_check() {
  check "Câu 1 [c1-b1]: Tuỳ chọn diff bỏ qua hoa/thường" \
    "Ôn lại c1-b1 (man, tìm trong man bằng /)" \
    ans_has q1.txt '^(-?i|--ignore-case)$'

  check "Câu 2 [c1-b1]: Các lệnh builtin của shell" \
    "Ôn lại c1-b1 (type)" \
    ans_set_eq q2.txt "$(_builtins)"

  check "Câu 3 [c1-b2]: Số mục trong thư mục bàn giao ẩn" \
    "Ôn lại c1-b2 (file ẩn, ls -A)" \
    _q3_ok

  check "Câu 4 [c1-b2]: Đường dẫn tương đối tới file hash chuẩn" \
    "Ôn lại c1-b2 (đường dẫn tương đối, ..)" \
    _q4_ok

  check "Câu 5 [c1-b3]: Cấu trúc thư mục da-sap-xep/" \
    "Ôn lại c1-b3 (mkdir -p, brace expansion)" \
    _q5_ok

  check "Câu 6 [c1-b3]: Log theo tháng 2023, 2024 đã chuyển đúng chỗ" \
    "Ôn lại c1-b3 (mv với wildcard * và ?)" \
    _q6_ok

  check "Câu 7 [c1-b3]: Symlink cau-hinh-chinh → app.conf" \
    "Ôn lại c1-b3 (ln -s)" \
    _q7_ok

  check "Câu 8 [c1-b5 + c1-b3]: Đã xoá hết file .swp, không xoá nhầm" \
    "Ôn lại c1-b5 (find -name, file ẩn) và c1-b3 (rm an toàn)" \
    _q8_ok

  check "Câu 9 [c1-b4]: Tài liệu có loại thật lệch với đuôi" \
    "Ôn lại c1-b4 (file, magic bytes)" \
    ans_set_eq q9.txt "$(_lech_duoi)"

  check "Câu 10 [c1-b4 + c1-b5 + c1-b3]: Bản sao lưu chuẩn đã tìm và sao chép giữ thời gian" \
    "Ôn lại c1-b5 (find đệ quy), c1-b4 (sha256sum) và c1-b3 (cp -p)" \
    _q10_ok

  check "Câu 11 [c1-b4 + c1-b5]: Địa chỉ http:// không mã hoá trong dong-bo.bin" \
    "Ôn lại c1-b4 (strings) và c1-b5 (grep)" \
    _eq q11.txt "$(_url_http)"

  check "Câu 12 [c1-b5 + c1-b4]: Dòng cấu hình bị đổi sau bàn giao" \
    "Ôn lại c1-b5 (find -newer) và c1-b4 (diff)" \
    _q12_ok

  check "Câu 13 [c1-b5 + c1-b3]: Script trỏ tới máy chủ cũ đã vào can-sua/" \
    "Ôn lại c1-b5 (grep -r, file ẩn) và c1-b3 (mv)" \
    _q13_ok

  check "Câu 14 [c1-b6]: app.conf đã sửa đúng ba yêu cầu" \
    "Ôn lại c1-b6 (vim :%s, dd, o; hoặc nano)" \
    _q14_ok
}

lab_main "$@"
