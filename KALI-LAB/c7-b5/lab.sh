#!/usr/bin/env bash
# Lab c7-b5 — Chữ ký số, chứng chỉ và TLS với openssl
# Cách dùng: bash lab.sh setup | check | reset

LAB_ID="c7-b5"
LAB_TITLE="Chữ ký số, chứng chỉ và TLS với openssl"
source "$(dirname "${BASH_SOURCE[0]}")/../lib/lab-common.sh"

PYTHON="${LAB_PYTHON:-python3}"
PORT=18750
SRV="$LAB_DIR/.srv"
PKI="$LAB_DIR/pki"
SIG="$LAB_DIR/ky-so"
WORK="$LAB_DIR/work"

PORTAL_CN="portal.lab"
PORTAL_DAYS=90
CSR_CN="siem.blue.lab"
CSR_SAN1="siem.blue.lab"
CSR_SAN2="logs.blue.lab"
HMAC_KEY="khoa-chung-webhook-c7b5-2026"

# --- Tiện ích cục bộ ----------------------------------------------------
_port_open() { (exec 3<>"/dev/tcp/127.0.0.1/$1") 2>/dev/null; }

# _ossl ...  — chạy openssl im lặng, không bao giờ chờ nhập, bỏ \r.
_ossl() { openssl "$@" </dev/null 2>/dev/null | tr -d '\r'; }

# _mk ...    — chạy openssl trong lúc setup; lỗi thì dừng và in log.
_mk() {
  if ! openssl "$@" </dev/null >>"$SRV/setup.log" 2>&1; then
    err "openssl lỗi khi chạy: openssl $1 ... (xem $SRV/setup.log)"
    tail -n 5 "$SRV/setup.log" >&2
    exit 1
  fi
}

_write_cnf() {
  cat > "$SRV/lab-ca.cnf" <<'EOF'
# openssl config for lab c7-b5 only (lab CA and certificates)
[ req ]
distinguished_name = dn
prompt             = no

[ dn ]
CN = lab-c7-b5

[ v3_root ]
basicConstraints     = critical, CA:TRUE
keyUsage             = critical, keyCertSign, cRLSign
subjectKeyIdentifier = hash

[ v3_issuing ]
basicConstraints       = critical, CA:TRUE, pathlen:0
keyUsage               = critical, keyCertSign, cRLSign
subjectKeyIdentifier   = hash
authorityKeyIdentifier = keyid:always

[ v3_portal ]
basicConstraints       = critical, CA:FALSE
keyUsage               = critical, digitalSignature, keyEncipherment
extendedKeyUsage       = serverAuth
subjectAltName         = DNS:portal.lab, DNS:www.portal.lab, DNS:api.portal.lab, IP:127.0.0.1
subjectKeyIdentifier   = hash
authorityKeyIdentifier = keyid:always
EOF
}

# Root CA (tự ký) → Issuing CA → chứng chỉ máy chủ portal.lab
_make_pki() {
  local cnf="$SRV/lab-ca.cnf"
  _mk genpkey -algorithm EC -pkeyopt ec_paramgen_curve:P-256 -out "$SRV/root-ca.key"
  _mk req -config "$cnf" -x509 -new -key "$SRV/root-ca.key" -sha256 -days 3650 \
    -subj "/C=VN/O=Lab Blue Team/CN=Lab Root CA" -extensions v3_root \
    -set_serial 0x1001 -out "$PKI/lab-root-ca.crt"

  _mk genpkey -algorithm EC -pkeyopt ec_paramgen_curve:P-256 -out "$SRV/issuing-ca.key"
  _mk req -config "$cnf" -new -key "$SRV/issuing-ca.key" \
    -subj "/C=VN/O=Lab Blue Team/CN=Lab Issuing CA 01" -out "$SRV/issuing-ca.csr"
  _mk x509 -req -in "$SRV/issuing-ca.csr" -CA "$PKI/lab-root-ca.crt" -CAkey "$SRV/root-ca.key" \
    -set_serial 0x2001 -days 1825 -sha256 -extfile "$cnf" -extensions v3_issuing \
    -out "$PKI/lab-issuing-ca.crt"

  _mk genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:2048 -out "$SRV/portal.key"
  _mk req -config "$cnf" -new -key "$SRV/portal.key" \
    -subj "/C=VN/O=ACME Lab/CN=$PORTAL_CN" -out "$SRV/portal.csr"
  _mk x509 -req -in "$SRV/portal.csr" -CA "$PKI/lab-issuing-ca.crt" -CAkey "$SRV/issuing-ca.key" \
    -set_serial 0x3001 -days "$PORTAL_DAYS" -sha256 -extfile "$cnf" -extensions v3_portal \
    -out "$PKI/portal.crt"

  # Máy chủ gửi kèm chứng chỉ trung gian (chuỗi đầy đủ, trừ root).
  cat "$PKI/portal.crt" "$PKI/lab-issuing-ca.crt" > "$SRV/portal-chain.pem"
  chmod 600 "$SRV"/*.key
}

# _bulletin HASH URL — nội dung một bản tin phát hành phần mềm.
_bulletin() {
  cat <<EOF
BẢN TIN PHÁT HÀNH: log-shipper 2.4.1
Nhà phát hành : Blue Team Lab Packaging
Ngày          : 2026-12-01
Gói           : log-shipper_2.4.1_amd64.deb
SHA-256 của gói: $1
Tải về        : $2
Ghi chú       : sửa lỗi xoay vòng log, thêm TLS 1.3 cho kênh gửi log.
EOF
}

# Nhà phát hành ký bản tin B; bản tin A đã bị sửa đường dẫn và hash.
_make_signed_files() {
  local good_hash bad_hash
  good_hash="$(printf 'log-shipper_2.4.1_amd64.deb ban that' | sha256sum | awk '{ print $1 }')"
  bad_hash="$(printf 'log-shipper_2.4.1_amd64.deb ban gia' | sha256sum | awk '{ print $1 }')"

  _mk genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:2048 -out "$SRV/publisher.key"
  _mk pkey -in "$SRV/publisher.key" -pubout -out "$SIG/nha-phat-hanh.pub"

  _bulletin "$bad_hash" "https://updates.blue-lab.net/pool/log-shipper_2.4.1_amd64.deb" > "$SIG/cap-nhat-A.txt"
  _bulletin "$good_hash" "https://updates.blue.lab/pool/log-shipper_2.4.1_amd64.deb" > "$SIG/cap-nhat-B.txt"
  _mk dgst -sha256 -sign "$SRV/publisher.key" -out "$SIG/cap-nhat.txt.sig" "$SIG/cap-nhat-B.txt"

  printf '%s\n' "$HMAC_KEY" > "$SIG/hmac-key.txt"
  printf '%s\n' '{"event":"alert","rule":"ssh-bruteforce","src_ip":"198.51.100.77","severity":"high","time":"2026-12-11T01:41:52+07:00"}' \
    > "$SIG/webhook.json"
}

_write_server() {
  cat > "$SRV/https_portal.py" <<'PYEOF'
#!/usr/bin/env python3
"""HTTPS portal gia lap cho lab c7-b5. Chi lang nghe tren 127.0.0.1."""
import ssl
import sys
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

PORT = int(sys.argv[1])
CHAIN = sys.argv[2]
KEY = sys.argv[3]

PAGE = (
    "<!doctype html><html><head><meta charset=\"utf-8\">"
    "<title>portal.lab</title></head><body>"
    "<h1>portal.lab - cổng nội bộ giả lập (lab c7-b5)</h1>"
    "<p>Kết nối này đi qua TLS. Hãy kiểm tra chứng chỉ bằng openssl s_client.</p>"
    "</body></html>\n"
)


class Handler(BaseHTTPRequestHandler):
    server_version = "portal.lab"
    sys_version = ""
    timeout = 10

    def log_message(self, fmt, *args):
        pass

    def do_GET(self):
        data = PAGE.encode("utf-8")
        self.send_response(200)
        self.send_header("Content-Type", "text/html; charset=utf-8")
        self.send_header("Content-Length", str(len(data)))
        self.send_header("Strict-Transport-Security", "max-age=31536000")
        self.end_headers()
        self.wfile.write(data)


class TLSServer(ThreadingHTTPServer):
    daemon_threads = True

    def __init__(self, addr, handler, context):
        super().__init__(addr, handler)
        self.context = context

    def finish_request(self, request, client_address):
        # Bat tay TLS trong luong rieng: client cham hay sai giao thuc
        # khong lam treo ca server.
        request.settimeout(10)
        try:
            conn = self.context.wrap_socket(request, server_side=True)
        except (ssl.SSLError, OSError):
            return
        try:
            self.RequestHandlerClass(conn, client_address, self)
        except (ssl.SSLError, OSError):
            pass
        finally:
            try:
                conn.close()
            except OSError:
                pass


def main():
    context = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
    context.minimum_version = ssl.TLSVersion.TLSv1_2
    context.load_cert_chain(CHAIN, KEY)
    server = TLSServer(("127.0.0.1", PORT), Handler, context)
    server.serve_forever()


if __name__ == "__main__":
    main()
PYEOF
}

do_setup() {
  need_cmd openssl "$PYTHON" timeout || exit 1
  if _port_open "$PORT"; then
    err "Cổng $PORT đang bị chiếm. Xem ai giữ cổng: ss -tlnp | grep $PORT"
    err "Giải phóng cổng rồi chạy: bash lab.sh reset && bash lab.sh setup"
    exit 1
  fi
  mkdir -p "$SRV" "$PKI" "$SIG" "$WORK"
  : > "$SRV/setup.log"

  info "Đang tạo CA của lab và chứng chỉ cho $PORTAL_CN (mất vài giây)..."
  _write_cnf
  _make_pki
  _make_signed_files

  cat > "$WORK/bao-cao.txt" <<'EOF'
BÁO CÁO CA TRỰC SOC - ca đêm 11/12
- 01:41 cảnh báo ssh-bruteforce từ 198.51.100.77, đã chuyển cấp cho trưởng ca.
- Các dịch vụ khác hoạt động bình thường.
Người lập: analyst ca đêm
EOF

  _write_server
  start_bg "$PYTHON" "$SRV/https_portal.py" "$PORT" "$SRV/portal-chain.pem" "$SRV/portal.key"
  if ! wait_port "$PORT" 8; then
    err "HTTPS server không khởi động được. Kiểm tra: $PYTHON --version"
    exit 1
  fi

  cat > "$LAB_DIR/README-LAB.txt" <<EOF
Lab c7-b5: chữ ký số, chứng chỉ và TLS.
- pki/    : chứng chỉ Root CA, Issuing CA và chứng chỉ máy chủ portal.lab
- ky-so/  : khoá công khai nhà phát hành, 2 bản tin cập nhật, 1 chữ ký, dữ liệu HMAC
- work/   : nơi bạn tạo khoá, CSR, chữ ký của mình
- answers/: câu trả lời dạng chữ
HTTPS server của lab: 127.0.0.1:$PORT (chỉ trong máy bạn)
EOF
  info "HTTPS server giả lập portal.lab đang chạy tại: 127.0.0.1:$PORT"
}

# --- Hàm hỗ trợ chấm ---------------------------------------------------
_pub_of_key() { _ossl pkey -in "$1" -pubout -passin pass:; }
_pub_of_pub() { _ossl pkey -pubin -in "$1" -pubout; }

# _san_from_text — đọc output "-text", in mỗi tên SAN một dòng.
_san_from_text() {
  awk 'f { print; exit } /Subject Alternative Name/ { f = 1 }'
}

# _norm_san — chuẩn hoá danh sách SAN: bỏ tiền tố DNS:/IP Address:, chữ thường.
_norm_san() {
  tr -d '\r' | tr ',' '\n' |
    sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//' \
        -e 's/^[Dd][Nn][Ss]:[[:space:]]*//' \
        -e 's/^[Ii][Pp] [Aa][Dd][Dd][Rr][Ee][Ss][Ss]:[[:space:]]*//' \
        -e 's/^[Ii][Pp]:[[:space:]]*//' |
    tr '[:upper:]' '[:lower:]' | grep -v '^$' | sort -u
}

_mykey_ok() {
  local key="$WORK/my.key" txt
  [[ -f "$key" ]] || return 1
  perm_is "$key" 600 || return 1
  txt="$(_ossl pkey -in "$key" -noout -text -passin pass:)"
  grep -q '3072 bit' <<<"$txt" && grep -qi 'modulus' <<<"$txt"
}

_csr_ok() {
  local csr="$WORK/my.csr" key="$WORK/my.key" cn san pub
  [[ -f "$csr" && -f "$key" ]] || return 1
  openssl req -in "$csr" -noout -verify </dev/null >/dev/null 2>&1 || return 1
  cn="$(_ossl req -in "$csr" -noout -subject -nameopt RFC2253 |
    sed 's/^subject=[[:space:]]*//' | tr ',' '\n' | sed -n 's/^CN=//p' | head -n 1)"
  [[ "$cn" == "$CSR_CN" ]] || return 1
  san="$(_ossl req -in "$csr" -noout -text | _san_from_text | _norm_san)"
  grep -qxF "$CSR_SAN1" <<<"$san" && grep -qxF "$CSR_SAN2" <<<"$san" || return 1
  pub="$(_pub_of_key "$key")"
  [[ -n "$pub" && "$(_ossl req -in "$csr" -noout -pubkey)" == "$pub" ]]
}

_issuer_cn() {
  _ossl x509 -in "$PKI/portal.crt" -noout -issuer -nameopt RFC2253 |
    sed 's/^issuer=[[:space:]]*//' | tr ',' '\n' | sed -n 's/^CN=//p' | head -n 1
}

_ans_san_ok() {
  local exp got
  exp="$(_ossl x509 -in "$PKI/portal.crt" -noout -text | _san_from_text | _norm_san)"
  got="$(ans san.txt | _norm_san)"
  [[ -n "$exp" && "$got" == "$exp" ]]
}

_ans_expiry_ok() {
  local raw got iso dmy mdy
  raw="$(_ossl x509 -in "$PKI/portal.crt" -noout -enddate | sed 's/^notAfter=//')"
  [[ -n "$raw" ]] || return 1
  got="$(ans het-han.txt | tr -s ' \t' ' ')"
  [[ -n "$got" ]] || return 1
  iso="$(date -u -d "$raw" +%Y-%m-%d 2>/dev/null)"
  dmy="$(date -u -d "$raw" +%d/%m/%Y 2>/dev/null)"
  mdy="$(printf '%s\n' "$raw" | tr -s ' ' | awk '{ print $1 " " $2 " .*" $4 }')"
  { [[ -n "$iso" ]] && grep -qF -- "$iso" <<<"$got"; } ||
    { [[ -n "$dmy" ]] && grep -qF -- "$dmy" <<<"$got"; } ||
    grep -qiE -- "$mdy" <<<"$got"
}

# Chạy s_client một lần, giống lệnh người học được yêu cầu chạy.
_TLS_OUT=""
_tls_probe() {
  _port_open "$PORT" || return 1
  _TLS_OUT="$(timeout 15 openssl s_client -connect "127.0.0.1:$PORT" -servername "$PORTAL_CN" \
    -CAfile "$PKI/lab-root-ca.crt" </dev/null 2>&1 | tr -d '\r')"
}

_exp_tls_version() {
  local v
  v="$(sed -n 's/^[[:space:]]*Protocol[[:space:]]*:[[:space:]]*//p' <<<"$_TLS_OUT" | head -n 1)"
  [[ -n "$v" ]] || v="$(sed -n 's/^New, \([^,]*\), Cipher is.*/\1/p' <<<"$_TLS_OUT" | head -n 1)"
  printf '%s\n' "$v"
}

_exp_verify_code() {
  sed -n 's/^[[:space:]]*Verify return code: \([0-9][0-9]*\).*/\1/p' <<<"$_TLS_OUT" | head -n 1
}

# TLSv1.3 / TLS 1.3 / 1.3 → 1.3
_tls_norm() { tr '[:upper:]' '[:lower:]' | tr -d ' v\r' | sed 's/^tls//'; }

_ans_tls_ok() {
  local exp_v exp_c got_v
  exp_v="$(_exp_tls_version | _tls_norm)"
  exp_c="$(_exp_verify_code)"
  [[ -n "$exp_v" && -n "$exp_c" ]] || return 1
  got_v="$(ans tls-version.txt | head -n 1 | _tls_norm)"
  [[ "$got_v" == "$exp_v" ]] && ans_num verify.txt "$exp_c"
}

_mysig_ok() {
  local pub="$WORK/my.pub" sig="$WORK/bao-cao.txt.sig" doc="$WORK/bao-cao.txt" kpub
  [[ -f "$pub" && -f "$sig" && -f "$doc" && -f "$WORK/my.key" ]] || return 1
  kpub="$(_pub_of_key "$WORK/my.key")"
  [[ -n "$kpub" && "$(_pub_of_pub "$pub")" == "$kpub" ]] || return 1
  openssl dgst -sha256 -verify "$pub" -signature "$sig" "$doc" </dev/null >/dev/null 2>&1
}

_authentic_file() {
  local f
  for f in "$SIG"/cap-nhat-*.txt; do
    if openssl dgst -sha256 -verify "$SIG/nha-phat-hanh.pub" -signature "$SIG/cap-nhat.txt.sig" \
      "$f" </dev/null >/dev/null 2>&1; then
      basename "$f"
      return 0
    fi
  done
  return 1
}

_ans_authentic_ok() {
  local exp letter got
  exp="$(_authentic_file)" || return 1
  letter="${exp#cap-nhat-}"
  letter="${letter%.txt}"
  got="$(ans file-that.txt | head -n 1)"
  [[ -n "$got" ]] && grep -qiE "^(.*/)?(cap-nhat-)?${letter}(\.txt)?$" <<<"$got"
}

_exp_hmac() {
  local key
  key="$(cat "$SIG/hmac-key.txt" 2>/dev/null)"
  [[ -n "$key" ]] || return 1
  _ossl dgst -sha256 -hmac "$key" "$SIG/webhook.json" | awk '{ print $NF }'
}

_ans_hmac_ok() {
  local exp
  exp="$(_exp_hmac)"
  [[ ${#exp} -eq 64 ]] && ans hmac.txt | tr '[:upper:]' '[:lower:]' | grep -qF -- "$exp"
}

do_check() {
  if ! _tls_probe; then
    warn "HTTPS server của lab không chạy, nhiệm vụ 4 sẽ không chấm được. Chạy lại: bash lab.sh setup"
  fi

  check "NV1: Khoá riêng work/my.key là RSA 3072 bit, quyền 600" \
    "openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:3072 -out work/my.key; rồi chmod 600 work/my.key" \
    _mykey_ok

  check "NV2: CSR work/my.csr đúng CN, đủ 2 SAN và làm từ khoá của bạn" \
    "openssl req -new -key work/my.key -subj \"/C=VN/O=Blue Team Lab/CN=$CSR_CN\" -addext \"subjectAltName=DNS:$CSR_SAN1,DNS:$CSR_SAN2\" -out work/my.csr" \
    _csr_ok

  check "NV3a: CN của bên phát hành (Issuer) chứng chỉ portal.lab (issuer.txt)" \
    "openssl x509 -in pki/portal.crt -noout -issuer; chỉ ghi phần sau CN=" \
    ans_eq_ci issuer.txt "$(_issuer_cn)"

  check "NV3b: Đủ các tên trong Subject Alternative Name (san.txt)" \
    "openssl x509 -in pki/portal.crt -noout -ext subjectAltName; mỗi tên một dòng, có cả địa chỉ IP" \
    _ans_san_ok

  check "NV3c: Ngày hết hạn của chứng chỉ portal.lab (het-han.txt)" \
    "openssl x509 -in pki/portal.crt -noout -enddate; ghi dạng YYYY-MM-DD hoặc chép nguyên dòng notAfter" \
    _ans_expiry_ok

  check "NV4: s_client với -CAfile: phiên bản TLS và mã Verify return code" \
    "openssl s_client -connect 127.0.0.1:$PORT -servername $PORTAL_CN -CAfile pki/lab-root-ca.crt </dev/null; tls-version.txt = dòng Protocol, verify.txt = số trong Verify return code" \
    _ans_tls_ok

  check "NV5: Chữ ký work/bao-cao.txt.sig xác minh OK bằng work/my.pub (khớp my.key)" \
    "openssl pkey -in work/my.key -pubout -out work/my.pub; openssl dgst -sha256 -sign work/my.key -out work/bao-cao.txt.sig work/bao-cao.txt" \
    _mysig_ok

  check "NV6: Bản tin cập nhật nào là thật (file-that.txt)" \
    "Xác minh từng file: openssl dgst -sha256 -verify ky-so/nha-phat-hanh.pub -signature ky-so/cap-nhat.txt.sig <file>" \
    _ans_authentic_ok

  check "NV7: HMAC-SHA256 của ky-so/webhook.json (hmac.txt)" \
    "openssl dgst -sha256 -hmac \"\$(cat ky-so/hmac-key.txt)\" ky-so/webhook.json; ghi chuỗi hex 64 ký tự" \
    _ans_hmac_ok
}

do_reset_extra() {
  if command -v pkill >/dev/null 2>&1; then
    pkill -f "$SRV/https_portal.py" 2>/dev/null
  fi
  return 0
}

lab_main "$@"
