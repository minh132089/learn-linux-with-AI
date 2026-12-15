#!/usr/bin/env bash
# Lab c5-th — Tình huống Course 5 (3 tình huống, 9 câu chấm)
# Cách dùng: bash lab.sh setup | check | reset
# Mọi dịch vụ chỉ nghe trên 127.0.0.1, cổng 18850-18859.

LAB_ID="c5-th"
LAB_TITLE="Tình huống Course 5"
LAB_PASS_PCT=80
source "$(dirname "${BASH_SOURCE[0]}")/../lib/lab-common.sh"

TH1="$LAB_DIR/th1"
TH2="$LAB_DIR/th2"
TH3="$LAB_DIR/th3"
STATE="$LAB_DIR/.state"
SRV="$STATE/srv.py"

PORT_GIA=18851      # bảng giá: được duyệt
PORT_KHO=18852      # tra kho: được duyệt
PORT_LA=18855       # trang quản trị cũ: không được duyệt
PORT_API=18857      # API đơn hàng của tình huống 3
PHIEN_BAN_LA="QuanTriCu/1.4.2"
MA_DON="DH-77-4193"

_eq() { [[ -n "$2" ]] && ans_eq "$1" "$2"; }
_mo() { (exec 3<>"/dev/tcp/127.0.0.1/$1") 2>/dev/null; }
_dong() { ! _mo "$1"; }

# --- Dịch vụ web giả lập dùng chung, vai trò truyền bằng tham số -------
_viet_srv() {
  mkdir -p "$STATE"
  cat > "$SRV" <<'PY'
"""Dịch vụ giả lập cho lab c5-th. Chỉ nghe trên 127.0.0.1."""
import sys
from http.server import BaseHTTPRequestHandler, HTTPServer
from urllib.parse import parse_qs

ROLE, PORT, DATA = sys.argv[1], int(sys.argv[2]), sys.argv[3]
COOKIE = "phien=at-5f21c8"


class H(BaseHTTPRequestHandler):
    server_version = DATA if ROLE == "quan-tri" else "AnTam-Web/2.0"
    sys_version = ""

    def log_message(self, fmt, *args):
        pass

    def tra(self, code, body, headers=()):
        raw = (body + "\n").encode("utf-8")
        self.send_response(code)
        for k, v in headers:
            self.send_header(k, v)
        self.send_header("Content-Type", "text/plain; charset=utf-8")
        self.send_header("Content-Length", str(len(raw)))
        self.end_headers()
        if self.command != "HEAD":
            self.wfile.write(raw)

    def do_GET(self):
        if ROLE == "quan-tri":
            return self.tra(200, "TRANG QUAN TRI (ban thu nghiem) - khong can mat khau")
        if ROLE != "api":
            return self.tra(200, DATA)
        if self.path == "/v1/don-hang":
            return self.tra(301, "Da chuyen", [("Location", "/v2/don-hang-moi")])
        if self.path == "/v2/don-hang-moi":
            if COOKIE in self.headers.get("Cookie", ""):
                return self.tra(200, "don hang moi nhat: " + DATA)
            return self.tra(401, "Het phien. Hay dang nhap lai.")
        return self.tra(404, "Khong co trang nay")

    do_HEAD = do_GET

    def do_POST(self):
        n = int(self.headers.get("Content-Length") or 0)
        form = parse_qs(self.rfile.read(n).decode("utf-8", "replace"))
        if ROLE != "api" or self.path != "/dang-nhap":
            return self.tra(404, "Khong co trang nay")
        if form.get("user") == ["may-ban-hang"] and form.get("matkhau") == ["banhang-2025"]:
            return self.tra(200, "Dang nhap thanh cong", [("Set-Cookie", COOKIE + "; Path=/; HttpOnly")])
        return self.tra(403, "Sai tai khoan hoac mat khau")


HTTPServer(("127.0.0.1", PORT), H).serve_forever()
PY
}

_chay() {   # _chay VAI-TRO CỔNG DỮ-LIỆU
  start_bg python3 "$SRV" "$1" "$2" "$3"
  wait_port "$2" 8 || { err "Không khởi động được dịch vụ ở cổng $2."; exit 1; }
}

# =====================================================================
# TÌNH HUỐNG 1 — Vào bằng số thì được, vào bằng tên thì lỗi
# =====================================================================

IP_CU="10.30.0.25"
IP_MOI="10.30.0.52"
DNS_SRV="10.30.0.2"

_th1_hosts() {
  cat <<EOF2
127.0.0.1	localhost
127.0.1.1	may-thu-ngan-03
10.30.0.11	shop.antam.lab
# $IP_CU	kho-cu.antam.lab
$IP_CU	kho.antam.lab
10.30.0.31	mail.antam.lab
10.30.0.40	in.antam.lab may-in
::1		localhost ip6-localhost
EOF2
}

_th1_dig() {   # _th1_dig TÊN IP ID
  cat <<EOF2

; <<>> DiG 9.20.4-3-Debian <<>> $1
;; global options: +cmd
;; Got answer:
;; ->>HEADER<<- opcode: QUERY, status: NOERROR, id: $3
;; flags: qr aa rd ra; QUERY: 1, ANSWER: 1, AUTHORITY: 0, ADDITIONAL: 1

;; QUESTION SECTION:
;$1.			IN	A

;; ANSWER SECTION:
$1.		300	IN	A	$2

;; Query time: 1 msec
;; SERVER: $DNS_SRV#53($DNS_SRV) (UDP)
;; MSG SIZE  rcvd: 60
EOF2
}

setup_th1() {
  mkdir -p "$TH1/dig"
  _th1_hosts > "$TH1/hosts"
  _th1_dig shop.antam.lab 10.30.0.11 20411 > "$TH1/dig/shop.txt"
  _th1_dig kho.antam.lab "$IP_MOI" 31822 > "$TH1/dig/kho.txt"
  _th1_dig mail.antam.lab 10.30.0.31 11920 > "$TH1/dig/mail.txt"
  _th1_dig in.antam.lab 10.30.0.40 52013 > "$TH1/dig/in.txt"
}

_gon() { tr -s ' \t' ' ' | sed 's/ $//' | grep -v '^$'; }

# Chỉ dòng của kho.antam.lab đổi sang địa chỉ mới (hoặc bỏ hẳn/ghi chú lại dòng đó).
_th1_hosts_dung() {
  local f="$TH1/hosts" cac_dong
  [[ -f "$f" ]] || return 1
  cac_dong="$(_th1_hosts | _gon | grep -v ' kho\.antam\.lab$')"
  [[ "$(_gon < "$f" | grep -v ' kho\.antam\.lab$')" == "$cac_dong" ]] || return 1
  ! _gon < "$f" | grep -v '^#' | grep ' kho\.antam\.lab$' | grep -qv "^$IP_MOI "
}

check_th1() {
  check "TH1.1 [c5-b1]: Tìm ra tên miền bị trỏ sai" \
    "Ôn lại c5-b1 (máy hỏi nơi nào trước khi hỏi DNS)" \
    ans_eq_ci th1-ten-mien.txt "kho.antam.lab"
  check "TH1.2 [c5-b1]: Bản sao hosts không còn trỏ sai" \
    "Ôn lại c5-b1 (cấu trúc một dòng hosts). Các dòng khác phải giữ nguyên" \
    _th1_hosts_dung
  check "TH1.3 [c5-b1]: Máy chủ DNS đã trả lời đúng" \
    "Ôn lại c5-b1 (đọc phần cuối kết quả tra DNS)" \
    _eq th1-may-dns.txt "$DNS_SRV"
}

# =====================================================================
# TÌNH HUỐNG 2 — Trang quản trị trả lời người lạ
# =====================================================================

setup_th2() {
  mkdir -p "$TH2"
  cat > "$TH2/dich-vu-duoc-duyet.txt" <<EOF2
Danh sach dich vu duoc phep chay (chi dung dai cong 18850-18855)
cong $PORT_GIA   bang gia
cong $PORT_KHO   tra kho
EOF2
  _chay gia "$PORT_GIA" "Bang gia An Tam: ban phim 250000, chuot 120000"
  _chay kho "$PORT_KHO" "Ton kho: ban phim 14, chuot 32"
  _chay quan-tri "$PORT_LA" "$PHIEN_BAN_LA"
}

_th2_da_tat() { _dong "$PORT_LA" && _mo "$PORT_GIA" && _mo "$PORT_KHO"; }

check_th2() {
  check "TH2.1 [c5-b2]: Tìm ra cổng không có trong danh sách duyệt" \
    "Ôn lại c5-b2 (liệt kê cổng đang lắng nghe)" \
    _eq th2-cong-la.txt "$PORT_LA"
  check "TH2.2 [c5-b3]: Phiên bản phần mềm mà dịch vụ lạ tự khai" \
    "Ôn lại c5-b3 (xem header của câu trả lời)" \
    _eq th2-phien-ban.txt "$PHIEN_BAN_LA"
  check "TH2.3 [c5-b2]: Đã tắt đúng dịch vụ lạ, hai dịch vụ kia vẫn chạy" \
    "Ôn lại c5-b2 (từ cổng tìm ra PID). Lỡ tắt nhầm thì chạy lại setup" \
    _th2_da_tat
}

# =====================================================================
# TÌNH HUỐNG 3 — Máy bán hàng báo hết phiên liên tục
# =====================================================================

setup_th3() {
  mkdir -p "$TH3"
  cat > "$TH3/tai-lieu-api.txt" <<EOF2
TAI LIEU API DON HANG - AN TAM (ban cap nhat thang 10)
Dia chi goc: http://127.0.0.1:$PORT_API

1. Dang nhap
   Gui form toi /dang-nhap voi 2 truong: user, matkhau
   Dung thi may chu cap mot cookie phien.
2. Xem don hang moi nhat
   Duong dan cu /v1/don-hang da ngung. May chu se chi sang duong dan moi.
   Moi lan goi deu phai kem cookie phien.

Tai khoan may ban hang: may-ban-hang / banhang-2025
EOF2
  _chay api "$PORT_API" "$MA_DON"
}

check_th3() {
  check "TH3.1 [c5-b3]: Đường dẫn mới mà máy chủ chỉ sang" \
    "Ôn lại c5-b3 (header của câu trả lời chuyển hướng)" \
    _eq th3-duong-dan-moi.txt "/v2/don-hang-moi"
  check "TH3.2 [c5-b3]: Mã trạng thái khi gọi mà không có phiên" \
    "Ôn lại c5-b3 (dòng đầu tiên của câu trả lời HTTP)" \
    _eq th3-ma-loi.txt "401"
  check "TH3.3 [c5-b3]: Mã đơn hàng mới nhất" \
    "Ôn lại c5-b3 (gửi form, lưu cookie rồi gửi lại cookie)" \
    _eq th3-ma-don.txt "$MA_DON"
}

do_setup() {
  need_cmd python3 curl || exit 1
  command -v ss >/dev/null || warn "Không thấy lệnh ss (gói iproute2): cần cho tình huống 2."
  local p ban=()
  for p in "$PORT_GIA" "$PORT_KHO" "$PORT_LA" "$PORT_API"; do _mo "$p" && ban+=("$p"); done
  if ((${#ban[@]} > 0)); then
    err "Cổng đang bị chiếm: ${ban[*]}. Giải phóng các cổng này rồi chạy lại setup."
    exit 1
  fi
  _viet_srv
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
