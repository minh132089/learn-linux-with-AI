#!/usr/bin/env bash
# Lab c5-b5 — Nmap và tcpdump trên localhost
# Cách dùng: bash lab.sh setup | check | reset

LAB_ID="c5-b5"
LAB_TITLE="Nmap và tcpdump trên localhost"
source "$(dirname "${BASH_SOURCE[0]}")/../lib/lab-common.sh"

PYTHON="${LAB_PYTHON:-python3}"
SRV="$LAB_DIR/.srv"
PORT_HTTP=18550
PORT_SSH=18551
PORT_FTP=18552
PORT_API=18553
SSH_BANNER="SSH-2.0-OpenSSH_7.2p2 Ubuntu-4ubuntu2.8"
FTP_BANNER="220 (vsFTPd 2.3.4)"
API_KEY="FLAG{http_khong_ma_hoa_lo_het}"

# --- Tiện ích cục bộ ----------------------------------------------------
_port_open() { (exec 3<>"/dev/tcp/127.0.0.1/$1") 2>/dev/null; }

_ans_flag() { [[ -f "$ANS_DIR/$1" ]] && ans "$1" | grep -qF -- "$2"; }

_open_ports_ok() {
  local got
  got="$(ans q1.txt | grep -oE '[0-9]{4,5}' | sort -u | tr '\n' ' ')"
  [[ "$got" == "$PORT_HTTP $PORT_SSH $PORT_FTP $PORT_API " ]]
}

_scan_file_ok() {
  local f="$LAB_DIR/scan.txt"
  file_has "$f" '^# Nmap .*scan initiated.*(-s[A-Za-z]*V|[[:space:]]-A([[:space:]]|$))' &&
    file_has "$f" "^${PORT_SSH}/tcp[[:space:]]+open" &&
    file_has "$f" "^${PORT_API}/tcp[[:space:]]+open"
}

_pcap_ok() {
  local f="$LAB_DIR/capture.pcap"
  [[ -s "$f" ]] && grep -aq 'X-Api-Key' "$f"
}

_python_version() {
  "$PYTHON" -c 'import sys; print(sys.version.split()[0])' 2>/dev/null
}

_write_services() {
  mkdir -p "$SRV/www"
  cat > "$SRV/www/index.html" <<'EOF'
<!doctype html>
<html><head><meta charset="utf-8"><title>Lab c5-b5</title></head>
<body><h1>Máy chủ giả lập của lab c5-b5</h1></body></html>
EOF

  cat > "$SRV/banner.py" <<'PYEOF'
#!/usr/bin/env python3
"""Dịch vụ chỉ gửi banner (lab c5-b5). Banner được truyền qua tham số."""
import socketserver
import sys

BANNER = (sys.argv[2] + "\r\n").encode("utf-8")


class Handler(socketserver.BaseRequestHandler):
    def handle(self):
        try:
            self.request.sendall(BANNER)
            self.request.settimeout(10)
            self.request.recv(1024)
        except OSError:
            pass


class Server(socketserver.ThreadingTCPServer):
    allow_reuse_address = True
    daemon_threads = True


if __name__ == "__main__":
    with Server(("127.0.0.1", int(sys.argv[1])), Handler) as srv:
        srv.serve_forever()
PYEOF

  cat > "$SRV/api.py" <<'PYEOF'
#!/usr/bin/env python3
"""API nội bộ (lab c5-b5): nhận báo cáo qua HTTP thường, không mã hoá."""
import json
import sys
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer


class Handler(BaseHTTPRequestHandler):
    server_version = "ACME-API/1.0"
    sys_version = ""

    def log_message(self, fmt, *args):
        pass

    def _send(self, code, body):
        data = body.encode("utf-8")
        self.send_response(code)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def do_GET(self):
        self._send(200, json.dumps({"info": "API nội bộ: chỉ nhận POST /api/report"},
                                   ensure_ascii=False) + "\n")

    def do_POST(self):
        length = int(self.headers.get("Content-Length") or 0)
        if length:
            self.rfile.read(length)
        self._send(200, '{"status": "received"}\n')


if __name__ == "__main__":
    ThreadingHTTPServer(("127.0.0.1", int(sys.argv[1])), Handler).serve_forever()
PYEOF

  cat > "$SRV/agent.py" <<'PYEOF'
#!/usr/bin/env python3
"""Agent nội bộ (lab c5-b5): cứ 4 giây gửi báo cáo kèm API key qua HTTP."""
import json
import socket
import sys
import time

PORT = int(sys.argv[1])
API_KEY = sys.argv[2]
BODY = json.dumps({"host": "web-01", "cpu": 17, "disk": "62%", "status": "ok"}).encode()
REQUEST = (
    "POST /api/report HTTP/1.1\r\n"
    "Host: 127.0.0.1:%d\r\n"
    "User-Agent: acme-agent/2.0\r\n"
    "X-Api-Key: %s\r\n"
    "Content-Type: application/json\r\n"
    "Content-Length: %d\r\n"
    "Connection: close\r\n\r\n" % (PORT, API_KEY, len(BODY))
).encode() + BODY

while True:
    try:
        with socket.create_connection(("127.0.0.1", PORT), timeout=3) as sock:
            sock.sendall(REQUEST)
            sock.settimeout(3)
            while sock.recv(4096):
                pass
    except OSError:
        pass
    time.sleep(4)
PYEOF
}

_start_service() {
  local port="$1"
  shift
  start_bg "$@"
  if ! wait_port "$port" 5; then
    err "Không khởi động được dịch vụ ở cổng $port. Kiểm tra: $PYTHON --version"
    exit 1
  fi
}

do_setup() {
  need_cmd "$PYTHON" || exit 1
  need_cmd nmap tcpdump || warn "Cài công cụ: sudo apt install -y nmap tcpdump"

  local p busy=()
  for p in $(seq 18550 18560); do
    _port_open "$p" && busy+=("$p")
  done
  if ((${#busy[@]} > 0)); then
    err "Cổng đang bị chiếm: ${busy[*]}. Xem ai giữ cổng: ss -tlnp | grep <cổng>"
    err "Giải phóng cổng rồi chạy: bash lab.sh reset && bash lab.sh setup"
    exit 1
  fi

  _write_services
  _start_service "$PORT_HTTP" "$PYTHON" -m http.server --bind 127.0.0.1 \
    --directory "$SRV/www" "$PORT_HTTP"
  _start_service "$PORT_SSH" "$PYTHON" "$SRV/banner.py" "$PORT_SSH" "$SSH_BANNER"
  _start_service "$PORT_FTP" "$PYTHON" "$SRV/banner.py" "$PORT_FTP" "$FTP_BANNER"
  _start_service "$PORT_API" "$PYTHON" "$SRV/api.py" "$PORT_API"
  start_bg "$PYTHON" "$SRV/agent.py" "$PORT_API" "$API_KEY"
  info "Phạm vi được phép quét: 127.0.0.1, cổng 18550-18560."
}

do_check() {
  if ! _port_open "$PORT_API"; then
    warn "Dịch vụ lab không chạy. Nếu cần làm tiếp: bash lab.sh setup"
  fi

  check "Q1: Các cổng mở trong dải 18550-18560" \
    "nmap -sT -p 18550-18560 127.0.0.1" \
    _open_ports_ok

  check "Q2: scan.txt là kết quả nmap -sV lưu bằng -oN" \
    "nmap -sV -p 18550-18560 127.0.0.1 -oN ~/lab/c5-b5/scan.txt" \
    _scan_file_ok

  local pyver
  pyver="$(_python_version)"
  check "Q3: Phiên bản Python của dịch vụ web cổng $PORT_HTTP" \
    "Cột VERSION trong scan.txt, hoặc: curl -I http://127.0.0.1:$PORT_HTTP/" \
    ans_has q3.txt "(^|[^0-9.])${pyver//./\\.}([^0-9]|\$)"

  check "Q4: Phần mềm và phiên bản ở cổng $PORT_SSH" \
    "Cột VERSION của $PORT_SSH/tcp trong scan.txt" \
    ans_has q4.txt 'openssh.*7\.2p2'

  check "Q5: Phần mềm và phiên bản ở cổng $PORT_FTP" \
    "Cột VERSION của $PORT_FTP/tcp, hoặc banner: nc -nv 127.0.0.1 $PORT_FTP" \
    ans_has q5.txt 'vsftpd.*2\.3\.4'

  check "Q6: capture.pcap có traffic của agent (cổng $PORT_API)" \
    "sudo tcpdump -i lo -n -Z \"\$USER\" -w ~/lab/c5-b5/capture.pcap 'tcp port $PORT_API' (đợi 10-15 giây rồi Ctrl+C)" \
    _pcap_ok

  check "Q7: API key bị lộ trong traffic" \
    "tcpdump -r ~/lab/c5-b5/capture.pcap -n -A | grep -i api-key" \
    _ans_flag q7.txt "$API_KEY"
}

lab_main "$@"
