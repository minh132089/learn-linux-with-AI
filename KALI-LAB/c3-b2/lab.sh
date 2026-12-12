#!/usr/bin/env bash
# Lab c3-b2 — grep và biểu thức chính quy
# Cách dùng: bash lab.sh setup | check | reset

LAB_ID="c3-b2"
LAB_TITLE="grep và biểu thức chính quy"
source "$(dirname "${BASH_SOURCE[0]}")/../lib/lab-common.sh"

EXP_EMAILS="admin.hcm@example-corp.vn
lan.nguyen@example-corp.vn
sales@shop-mock.com
dev@example-corp.vn
ops-team@mail.example.org"

EXP_IPS="10.10.14.23
192.168.56.101
10.10.14.1
8.8.8.8
1.1.1.1
172.16.0.5"

EXP_URLS="https://shop-mock.com/deals
http://192.168.56.101/admin/backup.zip
https://portal.example-corp.vn/reset?token=abc123
http://git.example-corp.vn/repo.git"

EXP_USER="www-data"

do_setup() {
  cat > "$LAB_DIR/leak.txt" <<'EOF'
=== paste-7731 · dumped 2026-11-02 ===
# forum: darkmarket-mock (dữ liệu giả lập cho lab, không có thật)
user: admin_hcm  email: admin.hcm@example-corp.vn  password: Summer2024!
user: lan.nguyen email: lan.nguyen@example-corp.vn Password: matkhau123
contact sales at sales@shop-mock.com or visit https://shop-mock.com/deals
server 10.10.14.23 responded with banner OpenSSH_8.9p1
backup host 192.168.56.101 exposes http://192.168.56.101/admin/backup.zip
note: firmware v2.4.1 and build 10.2.33 are vulnerable
PASSWORD reset link: https://portal.example-corp.vn/reset?token=abc123
dev@example-corp.vn pushed to http://git.example-corp.vn/repo.git
duplicate entry: admin.hcm@example-corp.vn
gateway 10.10.14.1 dns 8.8.8.8 secondary 1.1.1.1
# end of dump
user: test password: (empty)
ftp creds sent to ops-team@mail.example.org from 172.16.0.5
EOF

  # Dòng thứ 8 cố ý chỉ chứa dấu cách (printf giữ nguyên khoảng trắng).
  printf '%s\n' \
    '# Cấu hình dịch vụ giả lập' \
    '# Dòng bắt đầu bằng # là chú thích' \
    '' \
    'listen_address = 127.0.0.1' \
    'listen_port = 8080' \
    '   # chú thích thụt lề vẫn là chú thích' \
    'admin_user = admin' \
    '   ' \
    'log_level = debug' \
    '# allow_remote = yes' \
    'max_clients = 50' > "$LAB_DIR/config.conf"

  cat > "$LAB_DIR/server.log" <<'EOF'
INFO  2026-12-01 08:00:01 service started pid=2211
INFO  2026-12-01 08:00:05 listening on 127.0.0.1:8080
WARN  2026-12-01 08:03:12 slow response from db (1200ms)
ERROR 2026-12-01 08:04:40 db connection refused
INFO  2026-12-01 08:05:00 retrying db connection
INFO  2026-12-01 08:05:02 db connected
WARN  2026-12-01 08:10:31 config reload requested, ERROR count reset
ERROR 2026-12-01 08:12:09 upload failed: disk quota exceeded
INFO  2026-12-01 08:15:44 user login ok user=lan
CRITICAL 2026-12-01 08:17:03 integrity check failed on /var/www/html/index.php
  detail: file hash changed, expected a1b2c3 got ffee99
  detail: last modified by user=www-data via upload.php
INFO  2026-12-01 08:17:10 alert sent to soc@example-corp.vn
ERROR 2026-12-01 08:20:55 alert webhook timeout
INFO  2026-12-01 08:30:00 nightly job scheduled
EOF
}

do_check() {
  check "Nhiệm vụ 1: Số dòng chứa 'password' (mọi kiểu chữ)" \
    "grep -ic password leak.txt" \
    ans_num q1.txt "$(awk 'tolower($0) ~ /password/' "$LAB_DIR/leak.txt" | awk 'END { print NR }')"

  check "Nhiệm vụ 2: Danh sách email (không trùng)" \
    "grep -Eo '<mẫu email>' leak.txt | sort -u > answers/emails.txt" \
    ans_set_eq emails.txt "$EXP_EMAILS"

  check "Nhiệm vụ 3: Danh sách IPv4 (không trùng)" \
    "Mẫu ([0-9]{1,3}\.){3}[0-9]{1,3} với grep -Eo, rồi sort -u" \
    ans_set_eq ips.txt "$EXP_IPS"

  check "Nhiệm vụ 4: Danh sách URL (không trùng)" \
    "Mẫu 'https?://[^ ]+' với grep -Eo, rồi sort -u" \
    ans_set_eq urls.txt "$EXP_URLS"

  check "Nhiệm vụ 5: Số dòng cấu hình có hiệu lực" \
    "grep -Evc '^[[:space:]]*(#|\$)' config.conf" \
    ans_num q5.txt "$(awk '!/^[ \t]*(#|$)/' "$LAB_DIR/config.conf" | awk 'END { print NR }')"

  check "Nhiệm vụ 6: Số thứ tự dòng CRITICAL" \
    "grep -n CRITICAL server.log, lấy con số trước dấu :" \
    ans_eq q6.txt "$(awk 'index($0, "CRITICAL") { print NR; exit }' "$LAB_DIR/server.log")"

  check "Nhiệm vụ 7: User đã sửa file" \
    "grep -A 2 CRITICAL server.log, tìm user=..." \
    ans_eq q7.txt "$EXP_USER"

  check "Nhiệm vụ 8: Số dòng bắt đầu bằng ERROR" \
    "grep -c '^ERROR' server.log" \
    ans_num q8.txt "$(awk '/^ERROR/' "$LAB_DIR/server.log" | awk 'END { print NR }')"
}

lab_main "$@"
