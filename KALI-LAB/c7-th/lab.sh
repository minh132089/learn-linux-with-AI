#!/usr/bin/env bash
# Lab c7-th — Tình huống Course 7 (3 tình huống, 9 câu chấm)
# Cách dùng: bash lab.sh setup | check | reset

LAB_ID="c7-th"
LAB_TITLE="Tình huống Course 7"
LAB_PASS_PCT=80
source "$(dirname "${BASH_SOURCE[0]}")/../lib/lab-common.sh"

TH1="$LAB_DIR/th1"
TH2="$LAB_DIR/th2"
TH3="$LAB_DIR/th3"

_eq() { [[ -n "$2" ]] && ans_eq "$1" "$2"; }

# =====================================================================
# TÌNH HUỐNG 1 — Tối nay chỉ kịp vá hai gói (mã CVE và gói đều giả lập)
# =====================================================================

TH1_BAO_NHAM="CVE-2025-90004"   # samba: bản đang cài đã được vá ngược

_th1_bang() {
  cat <<'CSV'
ma,goi,phien_ban_cai,cvss,epss,kev
CVE-2025-90001,openssl,3.0.15-1~deb12u1,9.8,0.02,khong
CVE-2025-90002,nginx,1.22.1-9+deb12u1,7.5,0.61,co
CVE-2025-90003,sudo,1.9.13p3-1+deb12u1,7.8,0.35,co
CVE-2025-90004,samba,4.17.12-0+deb12u2,9.9,0.93,co
CVE-2025-90005,curl,7.88.1-10+deb12u8,6.5,0.74,khong
CVE-2025-90006,vim,9.0.1378-2,8.4,0.01,khong
CSV
}

_th1_log_goi() {   # _th1_log_goi GÓI BẢN-CÓ-VÁ MÃ BẢN-TRƯỚC
  cat <<EOF2
$1 ($2) bookworm-security; urgency=high

  * Backport ban va cua nha phat trien cho $3.

 -- Debian Security Team  Mon, 20 Oct 2025 10:00:00 +0200

$1 ($4) bookworm; urgency=medium

  * Sua loi dich thuat, khong lien quan bao mat.

 -- Debian Maintainers  Tue, 02 Sep 2025 10:00:00 +0200
EOF2
}

setup_th1() {
  mkdir -p "$TH1/changelog"
  _th1_bang > "$TH1/lo-hong.csv"
  _th1_log_goi openssl 3.0.15-1~deb12u2 CVE-2025-90001 3.0.15-1~deb12u1 > "$TH1/changelog/openssl.txt"
  _th1_log_goi nginx 1.22.1-9+deb12u2 CVE-2025-90002 1.22.1-9+deb12u1 > "$TH1/changelog/nginx.txt"
  _th1_log_goi sudo 1.9.13p3-1+deb12u2 CVE-2025-90003 1.9.13p3-1+deb12u1 > "$TH1/changelog/sudo.txt"
  _th1_log_goi samba 4.17.12-0+deb12u2 CVE-2025-90004 4.17.12-0+deb12u1 > "$TH1/changelog/samba.txt"
  _th1_log_goi curl 7.88.1-10+deb12u9 CVE-2025-90005 7.88.1-10+deb12u8 > "$TH1/changelog/curl.txt"
  _th1_log_goi vim 9.0.1378-2+deb12u1 CVE-2025-90006 9.0.1378-2 > "$TH1/changelog/vim.txt"
}

# Thứ tự ưu tiên: KEV trước, rồi EPSS, rồi CVSS (theo bài c7-b2), bỏ báo nhầm.
_th1_xep() {
  _th1_bang | tail -n +2 | grep -v "^$TH1_BAO_NHAM," |
    awk -F, '{ print ($6 == "co" ? 1 : 0) "," $5 "," $4 "," $2 }' |
    LC_ALL=C sort -t, -k1,1nr -k2,2nr -k3,3nr | cut -d, -f4
}

_th1_ke_hoach() {
  local f="$TH1/ke-hoach.csv" exp
  [[ -f "$f" ]] || return 1
  exp="$(printf 'thu_tu,goi\n'; _th1_xep | awk '{ print NR "," $0 }')"
  [[ "$(tr -d ' \r' < "$f" | grep .)" == "$exp" ]]
}

check_th1() {
  check "TH1.1 [c7-b2]: Chỉ ra cảnh báo nhầm" \
    "Ôn lại c7-b2 (bản phân phối vá ngược mà không đổi số phiên bản chính)" \
    ans_eq_ci th1-bao-nham.txt "$TH1_BAO_NHAM"
  check "TH1.2 [c7-b2]: Chọn đúng hai gói vá tối nay" \
    "Ôn lại c7-b2 (cái gì đang bị khai thác thật đi trước điểm số)" \
    ans_set_eq th1-hai-goi.txt "$(_th1_xep | head -n 2)"
  check "TH1.3 [c7-b2]: Kế hoạch vá đúng thứ tự và định dạng" \
    "Ôn lại c7-b2 (thứ tự xét các tiêu chí)" \
    _th1_ke_hoach
}

# =====================================================================
# TÌNH HUỐNG 2 — Trang chủ bị đổi chữ lúc nửa đêm
# =====================================================================

TH2_FILE="web/khuyen-mai/index.html"
TH2_FILES=(web/index.html web/lien-he.html web/gioi-thieu.html web/khuyen-mai/index.html web/khuyen-mai/dieu-kien.html web/css/chinh.css)

_th2_noi_dung() { printf '<!-- An Tam -->\n<h1>Trang %s</h1>\n<p>Cua hang may tinh An Tam, 12 Le Loi. Giam 10%% cho hoc sinh.</p>\n' "$1"; }

_th2_passwd() {
  cat <<'PW'
root:x:0:0:root:/root:/bin/bash
www-data:x:33:33:www-data:/var/www:/usr/sbin/nologin
minh:x:1001:1001:Le Quang Minh:/home/minh:/bin/bash
tuan:x:1002:1002:Tran Anh Tuan:/home/tuan:/bin/bash
thietke:x:1003:1003:Tai khoan thue ngoai:/home/thietke:/bin/bash
PW
}

# _th2_sk GIỜ SỐ SUCCESS AUID UID COMM FILE — một sự kiện audit (2 bản ghi).
_th2_sk() {
  printf 'type=SYSCALL msg=audit(03/11/2025 %s.118:%d) : arch=x86_64 syscall=openat success=%s a2=O_WRONLY|O_CREAT|O_TRUNC items=2 ppid=%d pid=%d auid=%s uid=%s euid=%s tty=pts0 comm=%s exe=/usr/bin/%s key=web-doi\n' \
    "$1" "$2" "$3" $((2000 + $2)) $((2100 + $2)) "$4" "$5" "$5" "$6" "$6"
  printf 'type=PATH msg=audit(03/11/2025 %s.118:%d) : item=1 name=/srv/%s mode=file,644 ouid=root nametype=NORMAL\n' "$1" "$2" "$7"
}

_th2_audit() {
  local i
  for i in $(seq 1 60); do
    _th2_sk "$(printf '%02d:%02d:07' $((8 + i / 8)) $((i * 7 % 60)))" $((500 + i)) yes 1001 1001 rsync web/css/chinh.css
  done
  _th2_sk 20:14:31 571 no  1002 1002 nano web/khuyen-mai/index.html
  _th2_sk 21:02:10 572 yes 1002 0    nano web/khuyen-mai/dieu-kien.html
  _th2_sk 23:52:44 573 yes 1003 0    vim  web/khuyen-mai/index.html
  for i in $(seq 1 45); do
    _th2_sk "$(printf '23:%02d:%02d' $((54 + i / 10)) $((i * 11 % 60)))" $((580 + i)) yes 1001 1001 rsync web/css/chinh.css
  done
}

setup_th2() {
  local f goc
  mkdir -p "$TH2"
  for goc in "$TH2" "$TH2/ban-sach"; do
    for f in "${TH2_FILES[@]}"; do
      mkdir -p "$goc/$(dirname "$f")"
      _th2_noi_dung "$f" > "$goc/$f"
    done
  done
  (cd "$TH2" && sha256sum "${TH2_FILES[@]}" | sed 's/ \*/  /' > baseline.sha256)
  _th2_noi_dung "$TH2_FILE" | sed 's/Giam 10%/Giam 90%/' > "$TH2/$TH2_FILE"
  # Nhiễu: mọi file cùng một thời gian sửa, không đoán được bằng ngày giờ.
  find "$TH2/web" "$TH2/ban-sach" -type f -exec touch -d "2025-11-01 09:00" {} +
  _th2_audit > "$TH2/audit.txt"
  _th2_passwd > "$TH2/passwd"
}

_th2_khoi_phuc() {
  local f
  for f in "${TH2_FILES[@]}"; do
    [[ -f "$TH2/$f" && "$(cat "$TH2/$f")" == "$(_th2_noi_dung "$f")" ]] || return 1
  done
}

_th2_file_bi_doi() {
  local got
  got="$(ans th2-file-bi-doi.txt | head -n 1 | sed 's|^\./||')"
  [[ "$got" == "$TH2_FILE" ]]
}

check_th2() {
  check "TH2.1 [c7-b4]: Chỉ ra file bị đổi" \
    "Ôn lại c7-b4 (so hiện tại với baseline hash)" \
    _th2_file_bi_doi
  check "TH2.2 [c7-b4]: Đã khôi phục trang web từ bản sạch" \
    "Ôn lại c7-b4 (khôi phục xong thì kiểm lại toàn bộ với baseline)" \
    _th2_khoi_phuc
  check "TH2.3 [c7-b4]: Chỉ ra tài khoản đứng sau" \
    "Ôn lại c7-b4 (trường nào giữ nguyên dù người đó đã dùng sudo; thao tác có thành công không)" \
    ans_eq th2-tai-khoan.txt "thietke"
}

# =====================================================================
# TÌNH HUỐNG 3 — Khách báo "kết nối không an toàn"
# =====================================================================

_o() { MSYS_NO_PATHCONV=1 openssl "$@" 2>/dev/null; }

# _th3_cap TÊN CN SAN CA — cấp chứng chỉ 10 năm, cùng một khoá của dịch vụ.
_th3_cap() {
  _o req -new -key dich-vu/key.pem -subj "/O=An Tam/CN=$2" -out .tam/x.csr &&
    printf 'subjectAltName=%s\n' "$3" > .tam/ext &&
    _o x509 -req -in .tam/x.csr -CA ".tam/$4.crt" -CAkey ".tam/$4.key" -CAcreateserial -days 3650 -sha256 -extfile .tam/ext -out "kho/$1.pem"
}

_th3_tao() {
  local ca
  for ca in that gia; do
    _o req -x509 -newkey rsa:2048 -nodes -keyout ".tam/$ca.key" -out ".tam/$ca.crt" -days 3650 -sha256 -subj "/O=An Tam/CN=An Tam Root CA" || return 1
  done
  _o genrsa -out dich-vu/key.pem 2048 || return 1
  _th3_cap cert-a www.antam.lab "DNS:shop-cu.antam.lab" that &&
    _th3_cap cert-b www.antam.lab "DNS:www.antam.lab,DNS:antam.lab" gia &&
    _th3_cap cert-c antam.lab "DNS:antam.lab,DNS:www.antam.lab" that &&
    _th3_cap cert-d mail.antam.lab "DNS:mail.antam.lab" that
}

setup_th3() {
  mkdir -p "$TH3/kho" "$TH3/dich-vu" "$TH3/.tam"
  (cd "$TH3" && _th3_tao) || { err "Không tạo được chứng chỉ. Kiểm tra lệnh openssl."; exit 1; }
  cp "$TH3/.tam/that.crt" "$TH3/ca-cong-ty.pem"
  cp "$TH3/kho/cert-a.pem" "$TH3/dich-vu/cert.pem"
  rm -rf "$TH3/.tam"
}

_th3_thay_dung() { [[ -f "$TH3/dich-vu/cert.pem" ]] && cmp -s "$TH3/kho/cert-c.pem" "$TH3/dich-vu/cert.pem"; }

check_th3() {
  check "TH3.1 [c7-b5]: Lý do chứng chỉ đang dùng bị từ chối" \
    "Ôn lại c7-b5 (trình duyệt đọc trường nào để so tên)" \
    ans_eq_ci th3-ly-do.txt "sai-ten"
  check "TH3.2 [c7-b5]: Dịch vụ đã dùng đúng chứng chỉ" \
    "Ôn lại c7-b5 (phải vừa đúng tên, vừa do CA công ty ký)" \
    _th3_thay_dung
  check "TH3.3 [c7-b5]: Chỉ ra chứng chỉ giả danh" \
    "Ôn lại c7-b5 (xác minh chữ ký bằng CA, đừng tin tên CA ghi bên trong)" \
    ans_eq th3-gia-danh.txt "cert-b.pem"
}

do_setup() {
  need_cmd openssl sha256sum || exit 1
  setup_th1
  setup_th2
  setup_th3
}

do_check() {
  check_th1
  check_th2
  check_th3
}

lab_main "$@"
