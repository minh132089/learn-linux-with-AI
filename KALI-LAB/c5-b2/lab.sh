#!/usr/bin/env bash
# Lab c5-b2 — Cổng và kết nối mạng
# Cách dùng: bash lab.sh setup | check | reset

LAB_ID="c5-b2"
LAB_TITLE="Cổng và kết nối mạng"
source "$(dirname "${BASH_SOURCE[0]}")/../lib/lab-common.sh"

PYTHON="${LAB_PYTHON:-python3}"
SRV="$LAB_DIR/.srv"
PORT_WEB=18520
PORT_ECHO=18521
PORT_BAD=4444
ROGUE="system-update-helper.py"

# --- Tiện ích cục bộ ----------------------------------------------------
_port_open() { (exec 3<>"/dev/tcp/127.0.0.1/$1") 2>/dev/null; }

_require_free_ports() {
  local p busy=()
  for p in "$@"; do
    _port_open "$p" && busy+=("$p")
  done
  if ((${#busy[@]} > 0)); then
    err "Cổng đang bị chiếm: ${busy[*]}. Xem ai giữ cổng: ss -tlnp | grep <cổng>"
    err "Giải phóng cổng (hoặc reset lab cũ), rồi chạy: bash lab.sh reset && bash lab.sh setup"
    exit 1
  fi
}

# _start_service PORT FILE_PID lệnh...  — chạy nền, chờ cổng mở, lưu PID.
_start_service() {
  local port="$1" pidfile="$2"
  shift 2
  start_bg "$@"
  tail -n 1 "$PID_FILE" > "$pidfile"
  if ! wait_port "$port" 5; then
    err "Không khởi động được dịch vụ ở cổng $port. Kiểm tra: $PYTHON --version"
    exit 1
  fi
}

_write_services() {
  mkdir -p "$SRV/www"
  cat > "$SRV/www/index.html" <<'EOF'
<!doctype html>
<html><head><meta charset="utf-8"><title>Intranet</title></head>
<body><h1>Trang nội bộ (lab c5-b2)</h1><p>Dịch vụ web hợp lệ.</p></body></html>
EOF

  cat > "$SRV/echo.py" <<'EOF'
#!/usr/bin/env python3
"""Dịch vụ echo hợp lệ của lab c5-b2: gửi lại đúng dòng nhận được."""
import socketserver
import sys


class EchoHandler(socketserver.StreamRequestHandler):
    timeout = 30

    def handle(self):
        try:
            for line in self.rfile:
                self.wfile.write(line)
        except OSError:
            pass


class Server(socketserver.ThreadingTCPServer):
    allow_reuse_address = True
    daemon_threads = True


if __name__ == "__main__":
    port = int(sys.argv[1])
    with Server(("127.0.0.1", port), EchoHandler) as srv:
        srv.serve_forever()
EOF

  cat > "$SRV/$ROGUE" <<'EOF'
#!/usr/bin/env python3
"""Tiến trình 'lạ' của lab c5-b2 (vô hại): chỉ chào rồi đóng kết nối."""
import socketserver
import sys


class Handler(socketserver.BaseRequestHandler):
    def handle(self):
        try:
            self.request.sendall(b"update-channel ready\n")
        except OSError:
            pass


class Server(socketserver.ThreadingTCPServer):
    allow_reuse_address = True
    daemon_threads = True


if __name__ == "__main__":
    port = int(sys.argv[1])
    with Server(("127.0.0.1", port), Handler) as srv:
        srv.serve_forever()
EOF
}

do_setup() {
  need_cmd "$PYTHON" || exit 1
  need_cmd ss lsof || warn "Thiếu ss/lsof: sudo apt install -y iproute2 lsof"
  _require_free_ports "$PORT_WEB" "$PORT_ECHO" "$PORT_BAD"
  _write_services

  cat > "$LAB_DIR/approved-services.txt" <<EOF
# Danh sách dịch vụ ĐƯỢC PHÉP chạy trên máy này (quản trị viên đã duyệt)
# Cổng       Dịch vụ             Ghi chú
$PORT_WEB/tcp    web nội bộ          python3 -m http.server
$PORT_ECHO/tcp    echo kiểm thử       dùng để đo độ trễ
EOF

  _start_service "$PORT_WEB" "$SRV/.pid_web" \
    "$PYTHON" -m http.server --bind 127.0.0.1 --directory "$SRV/www" "$PORT_WEB"
  _start_service "$PORT_ECHO" "$SRV/.pid_echo" "$PYTHON" "$SRV/echo.py" "$PORT_ECHO"
  _start_service "$PORT_BAD" "$SRV/.pid_bad" "$PYTHON" "$SRV/$ROGUE" "$PORT_BAD"
}

do_check() {
  check "Q1: Cổng nằm ngoài danh sách duyệt" \
    "ss -tln | grep 127.0.0.1 rồi so với approved-services.txt" \
    ans_num q1.txt "$PORT_BAD"

  check "Q2: PID của tiến trình ở cổng lạ" \
    "ss -tlnp → cột Process, phần pid=..." \
    ans_num q2.txt "$(cat "$SRV/.pid_bad" 2>/dev/null)"

  check "Q3: Tên file script của tiến trình lạ" \
    "ps -p <PID> -o args — chỉ ghi tên file .py" \
    ans_has q3.txt "^(.*/)?${ROGUE//./\\.}$"

  check "Q4: PID của dịch vụ web cổng $PORT_WEB" \
    "ss -tlnp | grep $PORT_WEB" \
    ans_num q4.txt "$(cat "$SRV/.pid_web" 2>/dev/null)"

  check "Q5: User chạy dịch vụ cổng $PORT_ECHO" \
    "lsof -i :$PORT_ECHO → cột USER" \
    ans_eq q5.txt "$(id -un)"

  local svc
  svc="$(awk '$2 == "3306/tcp" { print $1; exit }' /etc/services 2>/dev/null)"
  if [[ -n "$svc" ]]; then
    check "Q6: Tên dịch vụ của 3306/tcp trong /etc/services" \
      "grep -w 3306/tcp /etc/services" \
      ans_eq_ci q6.txt "$svc"
  else
    warn "/etc/services không có 3306/tcp, bỏ qua Q6."
  fi

  check "Q7a: Cổng lạ $PORT_BAD đã bị đóng" \
    "kill <PID ở Q2>, rồi kiểm tra: ss -tln | grep $PORT_BAD" \
    not _port_open "$PORT_BAD"

  check "Q7b: Dịch vụ hợp lệ $PORT_WEB và $PORT_ECHO vẫn chạy" \
    "Lỡ kill nhầm? Chạy lại: bash lab.sh setup" \
    _approved_up
}

_approved_up() { _port_open "$PORT_WEB" && _port_open "$PORT_ECHO"; }

lab_main "$@"
