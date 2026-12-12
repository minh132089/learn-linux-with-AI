#!/usr/bin/env bash
# Lab c5-b3 — curl và wget với dịch vụ web
# Cách dùng: bash lab.sh setup | check | reset

LAB_ID="c5-b3"
LAB_TITLE="curl và wget với dịch vụ web"
source "$(dirname "${BASH_SOURCE[0]}")/../lib/lab-common.sh"

PYTHON="${LAB_PYTHON:-python3}"
SRV="$LAB_DIR/.srv"
PORT=18530

SERVER_NAME="ACME-Portal/2.4.1"
FLAG_HEADER="FLAG{doc_header_truoc_khi_doc_body}"
FLAG_ROBOTS="FLAG{robots_txt_khong_phai_bao_mat}"
FLAG_UA="FLAG{user_agent_chi_la_mot_header}"
FLAG_PROFILE="FLAG{token_mo_cua_trang_profile}"
FLAG_REDIRECT="FLAG{curl_L_theo_toi_cung}"
TOKEN="tk-7f3a9c2e51"

# --- Tiện ích cục bộ ----------------------------------------------------
_port_open() { (exec 3<>"/dev/tcp/127.0.0.1/$1") 2>/dev/null; }

# _ans_flag FILE "FLAG{...}"  — câu trả lời có chứa đúng chuỗi flag.
_ans_flag() { [[ -f "$ANS_DIR/$1" ]] && ans "$1" | grep -qF -- "$2"; }

_download_ok() { cmp -s "$SRV/files/report.txt" "$LAB_DIR/downloads/report.txt"; }

_write_server() {
  mkdir -p "$SRV/files" "$LAB_DIR/downloads"
  cat > "$SRV/files/report.txt" <<'EOF'
ACME CORP - BÁO CÁO QUÉT LỖ HỔNG HÀNG TUẦN
==========================================
Máy chủ        Mức độ    Vấn đề
web-01         CAO       Header Server lộ phiên bản phần mềm
web-01         TRUNG     robots.txt trỏ tới thư mục ghi chú admin
api-01         CAO       Phân quyền dựa trên User-Agent
api-01         THẤP      Token không hết hạn
Người lập: nhóm Blue Team ACME
EOF

  cat > "$SRV/portal.py" <<'PYEOF'
#!/usr/bin/env python3
"""ACME Portal giả lập cho lab c5-b3. Chỉ lắng nghe trên 127.0.0.1."""
import json
import os
import sys
from http.cookies import CookieError, SimpleCookie
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from urllib.parse import parse_qs

PORT = int(sys.argv[1])
FILES_DIR = sys.argv[2]

SERVER_NAME = "ACME-Portal/2.4.1"
FLAG_HEADER = "FLAG{doc_header_truoc_khi_doc_body}"
FLAG_ROBOTS = "FLAG{robots_txt_khong_phai_bao_mat}"
FLAG_UA = "FLAG{user_agent_chi_la_mot_header}"
FLAG_PROFILE = "FLAG{token_mo_cua_trang_profile}"
FLAG_REDIRECT = "FLAG{curl_L_theo_toi_cung}"
TOKEN = "tk-7f3a9c2e51"
USERNAME, PASSWORD = "analyst", "analyst123"
MOBILE_UA = "ACME-Mobile/1.0"

HOME = """<!doctype html>
<html><head><meta charset="utf-8"><title>ACME Portal</title></head>
<body>
<h1>ACME Portal - cổng nội bộ</h1>
<ul>
  <li>Báo cáo tuần: <a href="/files/report.txt">/files/report.txt</a></li>
  <li>Ứng dụng di động dùng API tại <code>/mobile-api</code></li>
  <li>API đăng nhập: <code>/api/login</code> (trường: username, password)</li>
  <li>Trang cá nhân: <code>/profile</code> (cần đăng nhập)</li>
  <li>Trang đăng nhập cũ vẫn còn ở <a href="/old-login">/old-login</a></li>
</ul>
</body></html>
"""

TEXT = "text/plain; charset=utf-8"
JSON_TYPE = "application/json; charset=utf-8"


class Handler(BaseHTTPRequestHandler):
    def version_string(self):
        return SERVER_NAME

    def log_message(self, fmt, *args):
        pass

    def _send(self, code, body, ctype="text/html; charset=utf-8", headers=()):
        data = body.encode("utf-8") if isinstance(body, str) else body
        self.send_response(code)
        self.send_header("Content-Type", ctype)
        self.send_header("Content-Length", str(len(data)))
        self.send_header("X-Flag", FLAG_HEADER)
        for key, value in headers:
            self.send_header(key, value)
        self.end_headers()
        if self.command != "HEAD":
            self.wfile.write(data)

    def _json(self, code, obj, headers=()):
        body = json.dumps(obj, ensure_ascii=False, indent=2) + "\n"
        self._send(code, body, JSON_TYPE, headers)

    def _has_token(self):
        if self.headers.get("Authorization", "").strip() == "Bearer " + TOKEN:
            return True
        cookie = SimpleCookie()
        try:
            cookie.load(self.headers.get("Cookie", ""))
        except CookieError:
            return False
        return "session" in cookie and cookie["session"].value == TOKEN

    def do_HEAD(self):
        self.do_GET()

    def do_GET(self):
        path = self.path.split("?", 1)[0]
        ua = self.headers.get("User-Agent", "")
        if path == "/":
            self._send(200, HOME)
        elif path == "/robots.txt":
            self._send(200, "User-agent: *\nDisallow: /admin-notes\n", TEXT)
        elif path == "/admin-notes":
            self._send(200, "Ghi chú admin - KHÔNG CÔNG KHAI\n"
                            "- Nhớ đổi mật khẩu analyst sau đợt kiểm thử\n"
                            "- Flag: " + FLAG_ROBOTS + "\n", TEXT)
        elif path == "/mobile-api":
            if MOBILE_UA in ua:
                self._json(200, {"status": "ok", "flag": FLAG_UA})
            else:
                self._json(403, {
                    "error": "Chỉ ứng dụng có User-Agent '" + MOBILE_UA
                             + "' mới được truy cập",
                    "user_agent_cua_ban": ua,
                })
        elif path == "/old-login":
            self._send(301, "Đã chuyển\n", TEXT, [("Location", "/login-v2")])
        elif path == "/login-v2":
            self._send(302, "Đã chuyển\n", TEXT, [("Location", "/welcome")])
        elif path == "/welcome":
            self._send(200, "Bạn đã đi hết chuỗi chuyển hướng.\nFlag: "
                            + FLAG_REDIRECT + "\n", TEXT)
        elif path == "/profile":
            if self._has_token():
                self._json(200, {"user": USERNAME, "role": "analyst",
                                 "flag": FLAG_PROFILE})
            else:
                self._json(401, {"error": "Cần xác thực: gửi header "
                                 "'Authorization: Bearer <token>' "
                                 "hoặc cookie session=<token>"})
        elif path == "/api/login":
            self._json(405, {"error": "Method không được phép. Hãy dùng POST.",
                             "fields": ["username", "password"]},
                       [("Allow", "POST")])
        elif path == "/files/report.txt":
            with open(os.path.join(FILES_DIR, "report.txt"), "rb") as fh:
                self._send(200, fh.read(), TEXT)
        else:
            self._send(404, "404 - Không tìm thấy\n", TEXT)

    def _read_credentials(self):
        length = int(self.headers.get("Content-Length") or 0)
        raw = self.rfile.read(length).decode("utf-8", "replace") if length else ""
        if "json" in self.headers.get("Content-Type", ""):
            try:
                data = json.loads(raw)
            except ValueError:
                return None, None
            if not isinstance(data, dict):
                return None, None
            return str(data.get("username", "")), str(data.get("password", ""))
        form = parse_qs(raw)
        return form.get("username", [""])[0], form.get("password", [""])[0]

    def do_POST(self):
        path = self.path.split("?", 1)[0]
        if path != "/api/login":
            self._send(404, "404 - Không tìm thấy\n", TEXT)
            return
        user, password = self._read_credentials()
        if user == USERNAME and password == PASSWORD:
            self._json(200, {
                "status": "ok",
                "token": TOKEN,
                "huong_dan": "Gửi token qua header 'Authorization: Bearer <token>'",
            }, [("Set-Cookie", "session=" + TOKEN + "; Path=/; HttpOnly")])
        else:
            self._json(401, {"status": "error",
                             "message": "Sai tên đăng nhập hoặc mật khẩu"})


if __name__ == "__main__":
    server = ThreadingHTTPServer(("127.0.0.1", PORT), Handler)
    server.serve_forever()
PYEOF
}

do_setup() {
  need_cmd "$PYTHON" || exit 1
  need_cmd curl wget || warn "Thiếu curl/wget: sudo apt install -y curl wget"
  if _port_open "$PORT"; then
    err "Cổng $PORT đang bị chiếm. Xem ai giữ cổng: ss -tlnp | grep $PORT"
    err "Giải phóng cổng rồi chạy: bash lab.sh reset && bash lab.sh setup"
    exit 1
  fi
  _write_server
  start_bg "$PYTHON" "$SRV/portal.py" "$PORT" "$SRV/files"
  if ! wait_port "$PORT" 5; then
    err "Web server không khởi động được. Kiểm tra: $PYTHON --version"
    exit 1
  fi
  info "ACME Portal đang chạy tại: http://127.0.0.1:$PORT/"
}

do_check() {
  if ! _port_open "$PORT"; then
    warn "Web server lab không chạy. Nếu cần làm tiếp: bash lab.sh setup"
  fi

  check "Q1: Header Server" \
    "curl -I http://127.0.0.1:$PORT/ → dòng 'Server:', chỉ ghi phần giá trị" \
    ans_has q1.txt "^(server:[[:space:]]*)?${SERVER_NAME//./\\.}$"

  check "Q2: Flag trong header" \
    "Tìm header bắt đầu bằng X- trong output của curl -I" \
    _ans_flag q2.txt "$FLAG_HEADER"

  check "Q3: Flag ở đường dẫn trong robots.txt" \
    "curl .../robots.txt rồi mở đường dẫn sau 'Disallow:'" \
    _ans_flag q3.txt "$FLAG_ROBOTS"

  check "Q4: Flag của /mobile-api" \
    "Đọc thông báo lỗi 403, dùng curl -A \"...\"" \
    _ans_flag q4.txt "$FLAG_UA"

  check "Q5: Token đăng nhập" \
    "curl -d \"username=analyst&password=analyst123\" .../api/login" \
    ans_eq q5.txt "$TOKEN"

  check "Q6: Flag của /profile" \
    "curl -H \"Authorization: Bearer <token>\" .../profile" \
    _ans_flag q6.txt "$FLAG_PROFILE"

  check "Q7: Flag cuối chuỗi chuyển hướng" \
    "curl -L http://127.0.0.1:$PORT/old-login" \
    _ans_flag q7.txt "$FLAG_REDIRECT"

  check "Q8: report.txt đã tải đúng vào downloads/" \
    "wget -P ~/lab/c5-b3/downloads http://127.0.0.1:$PORT/files/report.txt" \
    _download_ok
}

lab_main "$@"
