#!/usr/bin/env bash
# Lab c5-b4 — Netcat: con dao đa năng
# Cách dùng: bash lab.sh setup | check | reset

LAB_ID="c5-b4"
LAB_TITLE="Netcat: con dao đa năng"
source "$(dirname "${BASH_SOURCE[0]}")/../lib/lab-common.sh"

PYTHON="${LAB_PYTHON:-python3}"
SRV="$LAB_DIR/.srv"
PORT_FTP=18540
PORT_HELLO=18541
PORT_RECV=18542
PORT_LISTEN=18543   # cổng học viên tự mở listener — lab KHÔNG lắng nghe ở đây
FLAG_HELLO="FLAG{nc_noi_chuyen_bang_tcp}"
FLAG_LISTEN="FLAG{nghe_cong_bang_nc_l}"

# --- Tiện ích cục bộ ----------------------------------------------------
_port_open() { (exec 3<>"/dev/tcp/127.0.0.1/$1") 2>/dev/null; }

_ans_flag() { [[ -f "$ANS_DIR/$1" ]] && ans "$1" | grep -qF -- "$2"; }

# Các cổng mở phải đúng 18540 18541 18542 (chấp nhận thêm 18543 nếu lúc quét
# học viên đang mở listener của Nhiệm vụ 6).
_scan_ok() {
  local got
  got="$(ans q1.txt | grep -oE '[0-9]{4,5}' | grep -vx "$PORT_LISTEN" | sort -u | tr '\n' ' ')"
  [[ "$got" == "$PORT_FTP $PORT_HELLO $PORT_RECV " ]]
}

_transfer_ok() {
  cmp -s "$LAB_DIR/loot/bang-chung.txt" "$LAB_DIR/received/file.bin" &&
    [[ -s "$SRV/receipts.log" ]]
}

_write_services() {
  mkdir -p "$SRV" "$LAB_DIR/loot" "$LAB_DIR/received"

  cat > "$LAB_DIR/loot/bang-chung.txt" <<'EOF'
=== BẰNG CHỨNG THU THẬP (lab c5-b4) ===
Máy: web-01 (giả lập)
- /var/www/html/upload/shell.php  tạo lúc 02:13
- Tài khoản lạ: backup2 (UID 0)
- Kết nối ra ngoài tới 203.0.113.66:443 mỗi 5 phút
Người thu thập: học viên Linux for Cybersecurity
EOF

  cat > "$SRV/acme_ftpd.py" <<'PYEOF'
#!/usr/bin/env python3
"""Dịch vụ giống FTP (giả lập, lab c5-b4): gửi banner, trả lời USER/PASS/QUIT."""
import socketserver
import sys

BANNER = "220 ACME-FTPd 3.0.7 ready (lab c5-b4)\r\n"


class Handler(socketserver.StreamRequestHandler):
    timeout = 120

    def _say(self, text):
        self.wfile.write(text.encode("utf-8"))

    def handle(self):
        try:
            self._say(BANNER)
            for raw in self.rfile:
                line = raw.decode("utf-8", "replace").strip()
                cmd, _, arg = line.partition(" ")
                cmd = cmd.upper()
                if cmd == "USER":
                    self._say("331 Password required for %s\r\n" % (arg or "?"))
                elif cmd == "PASS":
                    self._say("530 Login incorrect.\r\n")
                elif cmd == "QUIT":
                    self._say("221 Goodbye.\r\n")
                    return
                elif cmd:
                    self._say("500 Unknown command.\r\n")
        except OSError:
            pass


class Server(socketserver.ThreadingTCPServer):
    allow_reuse_address = True
    daemon_threads = True


if __name__ == "__main__":
    with Server(("127.0.0.1", int(sys.argv[1])), Handler) as srv:
        srv.serve_forever()
PYEOF

  cat > "$SRV/hello.py" <<'PYEOF'
#!/usr/bin/env python3
"""Dịch vụ 'lời chào bí mật' (lab c5-b4): nhận đúng dòng HELLO thì trả flag."""
import socketserver
import sys

FLAG = sys.argv[2]


class Handler(socketserver.StreamRequestHandler):
    timeout = 120

    def handle(self):
        try:
            self.wfile.write("Ai đó? Gửi một dòng HELLO để được chào lại.\n".encode("utf-8"))
            line = self.rfile.readline().decode("utf-8", "replace").strip()
            if not line:
                return
            if line.upper() == "HELLO":
                reply = "Chào bạn! Flag: " + FLAG + "\n"
            else:
                reply = "Sai lời chào. Gửi đúng chữ HELLO.\n"
            self.wfile.write(reply.encode("utf-8"))
        except OSError:
            pass


class Server(socketserver.ThreadingTCPServer):
    allow_reuse_address = True
    daemon_threads = True


if __name__ == "__main__":
    with Server(("127.0.0.1", int(sys.argv[1])), Handler) as srv:
        srv.serve_forever()
PYEOF

  cat > "$SRV/receiver.py" <<'PYEOF'
#!/usr/bin/env python3
"""Máy chủ thu thập (lab c5-b4): lưu dữ liệu nhận được, ghi biên nhận."""
import hashlib
import socketserver
import sys
import time

OUT_FILE = sys.argv[2]
LOG_FILE = sys.argv[3]


class Handler(socketserver.BaseRequestHandler):
    def handle(self):
        chunks = []
        self.request.settimeout(30)
        try:
            while True:
                data = self.request.recv(65536)
                if not data:
                    break
                chunks.append(data)
                self.request.settimeout(3)  # hết dữ liệu 3 giây thì coi như xong
        except OSError:
            pass
        blob = b"".join(chunks)
        if not blob:  # kết nối rỗng (nc -z, kiểm tra cổng) thì bỏ qua
            return
        with open(OUT_FILE, "wb") as fh:
            fh.write(blob)
        digest = hashlib.sha256(blob).hexdigest()
        with open(LOG_FILE, "a", encoding="utf-8") as fh:
            fh.write("%s %d %s\n" % (time.strftime("%Y-%m-%d %H:%M:%S"), len(blob), digest))
        try:
            msg = "Đã nhận %d byte, sha256=%s\n" % (len(blob), digest)
            self.request.sendall(msg.encode("utf-8"))
        except OSError:
            pass


class Server(socketserver.ThreadingTCPServer):
    allow_reuse_address = True
    daemon_threads = True


if __name__ == "__main__":
    with Server(("127.0.0.1", int(sys.argv[1])), Handler) as srv:
        srv.serve_forever()
PYEOF

  cat > "$SRV/notifier.py" <<'PYEOF'
#!/usr/bin/env python3
"""Bản tin tự động (lab c5-b4): vài giây thử kết nối tới cổng học viên một lần."""
import socket
import sys
import time

PORT = int(sys.argv[1])
MESSAGE = ("Bản tin tự động từ hệ thống giám sát: kết nối thành công!\n"
           "Flag: " + sys.argv[2] + "\n")

while True:
    try:
        with socket.create_connection(("127.0.0.1", PORT), timeout=2) as sock:
            sock.sendall(MESSAGE.encode("utf-8"))
            time.sleep(0.5)
    except OSError:
        pass
    time.sleep(3)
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
  need_cmd nc || warn "Chưa có nc: sudo apt install -y netcat-traditional"

  local p busy=()
  for p in $(seq 18538 18546); do
    _port_open "$p" && busy+=("$p")
  done
  if ((${#busy[@]} > 0)); then
    err "Cổng đang bị chiếm: ${busy[*]}. Xem ai giữ cổng: ss -tlnp | grep <cổng>"
    err "Giải phóng cổng rồi chạy: bash lab.sh reset && bash lab.sh setup"
    exit 1
  fi

  _write_services
  _start_service "$PORT_FTP" "$PYTHON" "$SRV/acme_ftpd.py" "$PORT_FTP"
  _start_service "$PORT_HELLO" "$PYTHON" "$SRV/hello.py" "$PORT_HELLO" "$FLAG_HELLO"
  _start_service "$PORT_RECV" "$PYTHON" "$SRV/receiver.py" "$PORT_RECV" \
    "$LAB_DIR/received/file.bin" "$SRV/receipts.log"
  start_bg "$PYTHON" "$SRV/notifier.py" "$PORT_LISTEN" "$FLAG_LISTEN"
}

do_check() {
  if ! _port_open "$PORT_FTP"; then
    warn "Dịch vụ lab không chạy. Nếu cần làm tiếp: bash lab.sh setup"
  fi

  check "Q1: Các cổng mở trong dải 18538-18546" \
    "nc -zvn -w 1 127.0.0.1 18538-18546 2>&1 | grep open" \
    _scan_ok

  check "Q2: Tên phần mềm và phiên bản ở banner cổng $PORT_FTP" \
    "nc -nv 127.0.0.1 $PORT_FTP → đọc dòng đầu tiên (bắt đầu bằng 220)" \
    ans_has q2.txt 'ACME-FTPd.*3\.0\.7'

  check "Q3: Mã trả lời cho lệnh USER guest" \
    "Trong phiên nc tới $PORT_FTP, gõ: USER guest" \
    ans_num q3.txt 331

  check "Q4: Flag của lời chào bí mật" \
    "echo HELLO | nc -q 2 127.0.0.1 $PORT_HELLO" \
    _ans_flag q4.txt "$FLAG_HELLO"

  check "Q5: Máy chủ thu thập nhận đúng file bang-chung.txt" \
    "nc -nv -q 1 127.0.0.1 $PORT_RECV < ~/lab/c5-b4/loot/bang-chung.txt" \
    _transfer_ok

  check "Q6: Flag của bản tin tự động" \
    "nc -lvnp $PORT_LISTEN rồi đợi vài giây" \
    _ans_flag q6.txt "$FLAG_LISTEN"
}

lab_main "$@"
