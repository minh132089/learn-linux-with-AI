#!/usr/bin/env bash
# Lab c5-kt — Kiểm tra tổng hợp Course 5 (mạng trên Linux)
# Cách dùng: bash lab.sh setup | check | reset

LAB_ID="c5-kt"
LAB_TITLE="Kiểm tra tổng hợp Course 5"
LAB_PASS_PCT=80
source "$(dirname "${BASH_SOURCE[0]}")/../lib/lab-common.sh"

PYTHON="${LAB_PYTHON:-python3}"
SRV="$LAB_DIR/.srv"
STATE="$LAB_DIR/.state"
HOSTS="$LAB_DIR/etc/hosts"
DIG="$LAB_DIR/dns/dig-www.txt"
BACKUP_DIR="$LAB_DIR/srv/backup-tam"
PORT_WEB=18581
PORT_METRICS=18582
PORT_EXTRA=18584
PORT_CACHE=18586
APP_VER="3.2.7"
CODE_NB="NB-7341"
CODE_BC="BC-58204"
CODE_MT="MT-3318"

# --- Tiện ích chung -------------------------------------------------------
_port_open() { (exec 3<>"/dev/tcp/127.0.0.1/$1") 2>/dev/null; }
_st() { cat "$STATE/$1" 2>/dev/null; }
_line() { ans "$1" | sed -n "${2}p"; }                     # _line FILE N
_alive() { [[ -n "$1" ]] && kill -0 "$1" 2>/dev/null; }
_has_code() { [[ -n "$2" ]] && ans "$1" | grep -qF -- "$2"; }

_require_free() {   # _require_free TỪ ĐẾN — dừng nếu có cổng trong dải đang bị chiếm
  local p busy=()
  for p in $(seq "$1" "$2"); do _port_open "$p" && busy+=("$p"); done
  if ((${#busy[@]} > 0)); then
    err "Cổng đang bị chiếm: ${busy[*]}. Xem ai giữ cổng: ss -tlnp | grep <cổng>"
    err "Giải phóng cổng (hoặc reset lab cũ), rồi chạy: bash lab.sh reset && bash lab.sh setup"
    exit 1
  fi
}

_start() {   # _start TÊN CỔNG lệnh... — chạy nền, lưu PID vào .state/TÊN, chờ cổng mở
  local name="$1" port="$2"
  shift 2
  start_bg "$@"
  tail -n 1 "$PID_FILE" > "$STATE/$name"
  wait_port "$port" 5 || { err "Không khởi động được dịch vụ ở cổng $port. Kiểm tra: $PYTHON --version"; exit 1; }
}

# --- Dựng dữ liệu -------------------------------------------------
_write_artifacts() {
  mkdir -p "$LAB_DIR/etc" "$LAB_DIR/dns" "$BACKUP_DIR"
  printf '%s\n' "127.0.0.1	localhost" "127.0.1.1	srv-saomai" "127.0.0.1	portal.saomai.lab" \
    "# 127.0.0.1	beta.saomai.lab   (ngừng từ tháng 11)" "127.0.0.1	noibo.saomai.lab" \
    "10.20.0.15	app01.saomai.lab" "10.20.0.21	db01.saomai.lab" "" "# IPv6" \
    "::1		localhost ip6-localhost ip6-loopback" > "$HOSTS"
  cat > "$DIG" <<'EOF'

; <<>> DiG 9.20.4-3-Debian <<>> www.saomai.lab
;; global options: +cmd
;; Got answer:
;; ->>HEADER<<- opcode: QUERY, status: NOERROR, id: 40321
;; flags: qr aa rd ra; QUERY: 1, ANSWER: 2, AUTHORITY: 0, ADDITIONAL: 1

;; QUESTION SECTION:
;www.saomai.lab.			IN	A

;; ANSWER SECTION:
www.saomai.lab.		3600	IN	CNAME	portal.saomai.lab.
portal.saomai.lab.	120	IN	A	10.20.0.15

;; Query time: 2 msec
;; SERVER: 10.20.0.2#53(10.20.0.2) (UDP)
;; WHEN: Sat Dec 12 09:15:02 +07 2026
;; MSG SIZE  rcvd: 81
EOF
  cat > "$LAB_DIR/dich-vu-duoc-duyet.txt" <<'EOF'
# Dịch vụ ĐƯỢC DUYỆT chạy trên srv-saomai (bản kiểm kê ngày 12/12)
# Ứng dụng dùng dải cổng 18580-18589, chỉ nghe trên 127.0.0.1.
# Chương trình            Vai trò
saomai-web.py             ứng dụng web chính (portal và trang nội bộ)
metrics-exporter.py       trang trạng thái, số liệu giám sát
cache-sync.py             đồng bộ cache
EOF
  printf -- '-- Bản dump thử nghiệm, KHÔNG được chia sẻ ra ngoài\nCREATE TABLE khach_hang (id INT, ten TEXT);\n' \
    > "$BACKUP_DIR/db-dump-2026-12-01.sql"
  printf 'Mở http.server tạm để chép dump sang máy test. Nhớ tắt sau khi chép xong!\n' > "$BACKUP_DIR/ghi-chu.txt"
}

# Một script Python cho cả 3 dịch vụ được duyệt; vai trò chọn theo tên file.
_write_services() {
  mkdir -p "$SRV"
  printf '%s\n' "version=$APP_VER" "code_nb=$CODE_NB" "code_bc=$CODE_BC" "code_mt=$CODE_MT" \
    "cookie=s-9d2e71" "user=kiemtra" "password=ktra-2026" "metrics_port=$PORT_METRICS" > "$SRV/web.conf"
  cat > "$SRV/saomai-web.py" <<'PYEOF'
#!/usr/bin/env python3
"""Dịch vụ giả lập của lab c5-kt, vai trò theo tên file. Chỉ nghe trên 127.0.0.1."""
import os
import socketserver
import sys
from http.cookies import CookieError, SimpleCookie
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import parse_qs

ROLE, PORT = os.path.basename(sys.argv[0]), int(sys.argv[1])
with open(sys.argv[2], encoding="utf-8") as fh:
    C = dict(line.rstrip("\n").split("=", 1) for line in fh if "=" in line)
NF = "404 - Không tìm thấy\n"
NOIBO = ("Cổng nội bộ Sao Mai\nMã trang: %s\nĐăng nhập: POST /dang-nhap (trường: user, matkhau)\n"
         "Tài khoản kiểm thử: %s / %s\nBáo cáo vận hành: /bao-cao (cần đăng nhập)\n"
         % (C["code_nb"], C["user"], C["password"]))


class Web(BaseHTTPRequestHandler):
    server_version = "SaoMai-Web" if ROLE == "saomai-web.py" else "metrics-exporter/1.1"
    sys_version = ""

    def log_message(self, fmt, *args):
        pass

    def send(self, code, body, headers=()):
        data = body.encode("utf-8")
        self.send_response(code)
        self.send_header("Content-Type", "text/plain; charset=utf-8")
        self.send_header("Content-Length", str(len(data)))
        if ROLE == "saomai-web.py":
            self.send_header("X-App-Version", C["version"])
        for key, value in headers:
            self.send_header(key, value)
        self.end_headers()
        if self.command != "HEAD":
            self.wfile.write(data)

    def logged_in(self):
        cookie = SimpleCookie()
        try:
            cookie.load(self.headers.get("Cookie", ""))
        except CookieError:
            return False
        return "phien" in cookie and cookie["phien"].value == C["cookie"]

    def do_HEAD(self):
        self.do_GET()

    def do_GET(self):
        path = self.path.split("?", 1)[0]
        host = self.headers.get("Host", "").split(":")[0].strip().lower()
        if ROLE == "metrics-exporter.py":
            pages = {"/trang-thai": (200, "Trạng thái: OK\nMã trạng thái: %s\n" % C["code_mt"], ()),
                     "/metrics": (200, "saomai_requests_total 18234\nsaomai_errors_total 12\n", ())}
        elif host == "noibo.saomai.lab":
            report = ((200, "Báo cáo vận hành tháng 12\nMã báo cáo: %s\n" % C["code_bc"], ())
                      if self.logged_in() else (401, "Cần đăng nhập: gửi cookie phiên nhận từ /dang-nhap\n", ()))
            pages = {"/": (200, NOIBO, ()), "/bao-cao": report}
        elif host == "beta.saomai.lab":
            pages = {}
        else:
            url = "http://127.0.0.1:%s/trang-thai" % C["metrics_port"]
            pages = {"/": (200, "Portal Sao Mai\nChào mừng tới cổng thông tin khách hàng.\n", ()),
                     "/robots.txt": (200, "User-agent: *\nDisallow: /bao-tri\n", ()),
                     "/bao-tri": (301, "Đã chuyển\n", [("Location", "/bao-tri/")]),
                     "/bao-tri/": (302, "Đã chuyển sang dịch vụ giám sát\n", [("Location", url)])}
        self.send(*pages.get(path, (404, NF, ())))

    def do_POST(self):
        host = self.headers.get("Host", "").split(":")[0].strip().lower()
        length = int(self.headers.get("Content-Length") or 0)
        form = parse_qs(self.rfile.read(length).decode("utf-8", "replace") if length else "")
        if ROLE != "saomai-web.py" or host != "noibo.saomai.lab" or self.path != "/dang-nhap":
            self.send(404, NF)
        elif form.get("user", [""])[0] == C["user"] and form.get("matkhau", [""])[0] == C["password"]:
            self.send(200, "Đăng nhập thành công.\n", [("Set-Cookie", "phien=%s; Path=/; HttpOnly" % C["cookie"])])
        else:
            self.send(401, "Sai user hoặc matkhau.\n")


class Cache(socketserver.BaseRequestHandler):
    def handle(self):
        try:
            self.request.sendall(b"cache-sync: dong bo xong\n")
        except OSError:
            pass


class TCP(socketserver.ThreadingTCPServer):
    allow_reuse_address = True
    daemon_threads = True


if ROLE == "cache-sync.py":
    TCP(("127.0.0.1", PORT), Cache).serve_forever()
else:
    ThreadingHTTPServer(("127.0.0.1", PORT), Web).serve_forever()
PYEOF
  cp "$SRV/saomai-web.py" "$SRV/metrics-exporter.py"
  cp "$SRV/saomai-web.py" "$SRV/cache-sync.py"
}

do_setup() {
  need_cmd "$PYTHON" || exit 1
  need_cmd ip ss curl || warn "Thiếu công cụ: sudo apt install -y iproute2 curl"
  _require_free 18580 18589
  mkdir -p "$STATE"
  _write_artifacts
  _write_services
  _start web "$PORT_WEB" "$PYTHON" "$SRV/saomai-web.py" "$PORT_WEB" "$SRV/web.conf"
  _start metrics "$PORT_METRICS" "$PYTHON" "$SRV/metrics-exporter.py" "$PORT_METRICS" "$SRV/web.conf"
  _start cache "$PORT_CACHE" "$PYTHON" "$SRV/cache-sync.py" "$PORT_CACHE" "$SRV/web.conf"
  # Dịch vụ thừa: http.server chạy ngay trong thư mục backup-tam (dòng lệnh không lộ đường dẫn).
  _start extra "$PORT_EXTRA" bash -c 'cd "$1" && exec "$2" -m http.server --bind 127.0.0.1 "$3"' \
    _ "$BACKUP_DIR" "$PYTHON" "$PORT_EXTRA"
  info "Máy chủ srv-saomai giả lập đã chạy. Dữ liệu ở: $LAB_DIR"
}

# --- Hàm hỗ trợ chấm ----------------------------------------------
_q1() {
  local iface ip
  iface="$(ip route show default 2>/dev/null |
    awk '{ for (i = 1; i < NF; i++) if ($i == "dev") { print $(i + 1); exit } }')"
  [[ -n "$iface" && "$(_line q1.txt 1)" == "$iface" ]] || return 1
  ip="$(_line q1.txt 2)"
  ip="${ip%%/*}"
  [[ -n "$ip" ]] && ip -4 -o addr show dev "$iface" 2>/dev/null |
    awk '{ split($4, a, "/"); print a[1] }' | grep -qxF -- "$ip"
}

_dig_rr() {   # _dig_rr LOẠI CỘT — một cột của bản ghi đầu tiên có loại LOẠI trong ANSWER SECTION
  awk -v t="$1" -v c="$2" '/^;; ANSWER SECTION:/ { f = 1; next } /^[[:space:]]*$/ { f = 0 }
    f && $4 == t { v = $c; sub(/\.$/, "", v); print v; exit }' "$DIG"
}

_q2() {
  local cname ip ttl got
  cname="$(_dig_rr CNAME 5)"; ip="$(_dig_rr A 5)"; ttl="$(_dig_rr A 2)"
  [[ -n "$cname" && -n "$ip" && -n "$ttl" ]] || return 1
  got="$(_line q2.txt 1 | tr '[:upper:]' '[:lower:]')"
  [[ "${got%.}" == "$cname" && "$(_line q2.txt 2)" == "$ip" && "$(_line q2.txt 3)" == "$ttl" ]]
}

_norm_path() { local p="${1/#\~/$HOME}"; p="${p%/}"; realpath -m -- "$p" 2>/dev/null || printf '%s\n' "$p"; }

_q3() {
  local pid got
  pid="$(_st extra)"; got="$(_line q3.txt 3)"
  [[ -n "$pid" && "$(_line q3.txt 1)" == "$PORT_EXTRA" && "$(_line q3.txt 2)" == "$pid" ]] &&
    [[ -n "$got" && "$(_norm_path "$got")" == "$(_norm_path "$BACKUP_DIR")" ]]
}

_q4() {
  not _port_open "$PORT_EXTRA" && ! _alive "$(_st extra)" &&
    _port_open "$PORT_WEB" && _port_open "$PORT_METRICS" && _port_open "$PORT_CACHE"
}

_q5() {
  [[ "$(_line q5.txt 1)" == "$PORT_WEB" ]] &&
    _line q5.txt 2 | grep -qiE "^(x-app-version:[[:space:]]*)?${APP_VER//./\\.}$"
}

_q6() {   # tên *.saomai.lab (trừ portal) trỏ về 127.x trên dòng không bị ghi chú
  local exp
  exp="$(awk '$1 ~ /^127\./ { for (i = 2; i <= NF; i++)
           if ($i ~ /\.saomai\.lab$/ && $i != "portal.saomai.lab") print $i }' "$HOSTS")"
  [[ -n "$exp" && "$(wc -l <<<"$exp")" -eq 1 ]] || return 1
  [[ "$(_line q6.txt 1 | tr '[:upper:]' '[:lower:]')" == "$exp" ]] && _line q6.txt 2 | grep -qxF -- "$CODE_NB"
}

_q8() { _line q8.txt 1 | grep -qxF -- "$CODE_MT" && _line q8.txt 2 | grep -qE '(^|/)metrics-exporter\.py$'; }

do_check() {
  _port_open "$PORT_WEB" || warn "Ứng dụng web của lab không chạy. Nếu cần làm lại: bash lab.sh setup"

  check "Câu 1 [c5-b1]: Interface của default route và IPv4 của nó (máy thật)" \
    "Ôn lại c5-b1 (ip route, ip -4 a show <interface>)" _q1
  check "Câu 2 [c5-b1]: Đọc kết quả dig: tên thật, IP và TTL" \
    "Ôn lại c5-b1 (đọc ANSWER SECTION: cột TTL, loại bản ghi CNAME/A)" _q2
  check "Câu 3 [c5-b2]: Dịch vụ thừa: cổng, PID, thư mục đang chia sẻ" \
    "Ôn lại c5-b2 (ss -tlnp, ps -p <PID> -o args, /proc/<PID>/cwd)" _q3
  check "Câu 4 [c5-b2]: Đã tắt đúng dịch vụ thừa, dịch vụ được duyệt vẫn chạy" \
    "Ôn lại c5-b2 (kill đúng PID). Lỡ tắt nhầm thì: bash lab.sh setup" _q4
  check "Câu 5 [c5-b2 + c5-b3]: Cổng của saomai-web.py và phiên bản ứng dụng" \
    "Ôn lại c5-b2 (ss -tlnp, ps) và c5-b3 (curl -I, đọc header)" _q5
  check "Câu 6 [c5-b1 + c5-b3]: Tên miền nội bộ trong hosts và mã trang của nó" \
    "Ôn lại c5-b1 (đọc /etc/hosts, dòng #) và c5-b3 (curl -H \"Host: ...\")" _q6
  check "Câu 7 [c5-b3]: Mã báo cáo sau khi đăng nhập" \
    "Ôn lại c5-b3 (curl -d gửi form, -c lưu cookie, -b gửi cookie)" _has_code q7.txt "$CODE_BC"
  check "Câu 8 [c5-b3 + c5-b2]: Đường dẫn trong robots.txt dẫn tới đâu, ai phục vụ" \
    "Ôn lại c5-b3 (robots.txt, curl -L) và c5-b2 (từ cổng lần ra tiến trình)" _q8

}

lab_main "$@"
