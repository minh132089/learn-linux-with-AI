#!/usr/bin/env bash
# Lab c7-kt — Kiểm tra tổng hợp Course 7 (phòng thủ Linux theo Security+)
# Cách dùng: bash lab.sh setup | check | reset
#
# An toàn: mọi "hiện vật" là file văn bản giả lập trong ~/lab/c7-kt.
# Hai dịch vụ nền là openssl s_server, chỉ nghe trên 127.0.0.1 (cổng 18780, 18781).
# Không cần sudo, không sửa gì ngoài thư mục lab; reset dừng cả hai dịch vụ.

LAB_ID="c7-kt"
LAB_TITLE="Kiểm tra tổng hợp Course 7"
LAB_PASS_PCT=80
source "$(dirname "${BASH_SOURCE[0]}")/../lib/lab-common.sh"

HV="$LAB_DIR/hien-vat"
MC="$LAB_DIR/may-chu"
BL="$LAB_DIR/baseline"
PKI="$LAB_DIR/pki"
EVID="$LAB_DIR/evidence"
STATE="$LAB_DIR/.state"
SRV="$LAB_DIR/.srv"
HIDE="$LAB_DIR/tmp/.font-cache"
BIN="$HIDE/kupdated"
FAKE_NAME="[kworker/u8:3]"
PORT_API=18780
PORT_BAD=18781
API_CN="api03.saomai.lab"
BAD_CN="cdn-sync.example.net"
CTV="ctv.hai"
BASE_EPOCH=1796432400            # baseline chính thức: 2026-12-05 01:00:00 UTC
OOV="B D F A E C"                # mạng → RAM → tiến trình → đĩa → log ở máy khác → backup

# --- Tiện ích -----------------------------------------------------------
_st() { cat "$STATE/$1" 2>/dev/null; }
_sha() { sha256sum "$1" 2>/dev/null | awk '{ print $1 }'; }
_port_open() { (exec 3<>"/dev/tcp/127.0.0.1/$1") 2>/dev/null; }
_ossl() { openssl "$@" </dev/null 2>/dev/null | tr -d '\r'; }
_mk() {
  openssl "$@" </dev/null >>"$SRV/setup.log" 2>&1 && return 0
  err "openssl lỗi khi chạy: openssl $1 ... (xem $SRV/setup.log)"; exit 1
}
_gz() { gzip -9n > "$1"; }

# --- Hiện vật: Lynis, quét lỗ hổng, cấu hình mật khẩu, chage, audit -----
_write_lynis() {
  cat > "$HV/lynis-report.dat" <<'EOF'
# Lynis Report
report_version_major=1
report_version_minor=0
report_datetime_start=2026-12-12 01:02:11
hostname=api03
os_name=Debian
os_version=12
lynis_version=3.1.2
warning[]=FIRE-4512|iptables module(s) loaded, but no rules active|-|-|
suggestion[]=AUTH-9230|Configure password hashing rounds in /etc/login.defs|-|-|
suggestion[]=AUTH-9262|Install a PAM module for password strength testing like pam_cracklib or pam_passwdqc|-|-|
warning[]=AUTH-9284|Account lockout after repeated failed logins is not configured (pam_faillock)|-|-|
suggestion[]=AUTH-9286|Configure maximum password age in /etc/login.defs|-|-|
suggestion[]=SSH-7408|Consider hardening SSH configuration|MaxAuthTries (set 6 to 3)|-|
warning[]=PKGS-7392|Found one or more vulnerable packages.|-|-|
suggestion[]=LOGG-2154|Enable logging to an external logging host for forensic purposes and warning escalation|-|-|
warning[]=SSH-7412|PermitRootLogin is set to yes|-|-|
suggestion[]=FINT-4350|Install a file integrity tool to monitor changes to critical and sensitive files|-|-|
manual[]=Verify all warning[] entries before closing the ticket
vulnerable_package[]=sudo
vulnerable_package[]=nginx
lynis_tests_done=263
hardening_index=58
report_datetime_end=2026-12-12 01:04:37
EOF
}

_write_vuln() {
  mkdir -p "$HV/doc/openssh-server" "$HV/doc/sudo" "$HV/doc/openssl"
  cat > "$HV/vuln-scan.csv" <<'EOF'
id,cve,cvss,kev,epss,package,installed,fixed
F01,CVE-2099-41001,9.1,no,0.02,libexpat1,2.5.0-1+deb12u1,2.5.0-1+deb12u2
F02,CVE-2099-41002,7.4,yes,0.52,openssh-server,1:9.2p1-2+deb12u5,9.9p1
F03,CVE-2099-41003,8.8,yes,0.71,sudo,1.9.13p3-1+deb12u1,1.9.13p3-1+deb12u2
F04,CVE-2099-41004,6.1,yes,0.71,nginx,1.22.1-9+deb12u2,1.22.1-9+deb12u3
F05,CVE-2099-41005,9.8,no,0.93,openssl,3.0.17-1~deb12u2,3.0.18-1~deb12u1
F06,CVE-2099-41006,5.0,no,0.40,curl,7.88.1-10+deb12u12,7.88.1-10+deb12u14
F07,CVE-2099-41007,7.8,yes,0.09,linux-image-amd64,6.1.140-1,6.1.147-1
F08,CVE-2099-41008,4.3,no,0.01,bash,5.2.15-2+b8,5.2.15-2+deb12u2
EOF
  _gz "$HV/doc/openssh-server/changelog.Debian.gz" <<'EOF'
openssh (1:9.2p1-2+deb12u6) bookworm-security; urgency=medium

  * Fix CVE-2099-40990: ssh-agent could crash on malformed constraints.

 -- Lab Maintainer <maint@example.org>  Tue, 08 Dec 2026 10:00:00 +0000

openssh (1:9.2p1-2+deb12u5) bookworm; urgency=medium

  * Fix a crash in ssh-keyscan with very long host names.

 -- Lab Maintainer <maint@example.org>  Mon, 12 Oct 2026 09:00:00 +0000

openssh (1:9.2p1-2+deb12u4) bookworm-security; urgency=high

  * Backport upstream fix for CVE-2099-41002: race condition in sshd
    signal handler (fixed upstream in 9.9p1).

 -- Lab Maintainer <maint@example.org>  Thu, 20 Aug 2026 14:00:00 +0000
EOF
  _gz "$HV/doc/sudo/changelog.Debian.gz" <<'EOF'
sudo (1.9.13p3-1+deb12u2) bookworm-security; urgency=high

  * Fix CVE-2099-41003: privilege escalation via crafted sudoedit path.

 -- Lab Maintainer <maint@example.org>  Wed, 09 Dec 2026 08:00:00 +0000

sudo (1.9.13p3-1+deb12u1) bookworm; urgency=medium

  * Fix CVE-2099-37120: wrong host matching with -h option.

 -- Lab Maintainer <maint@example.org>  Mon, 16 Feb 2026 08:45:00 +0000
EOF
  _gz "$HV/doc/openssl/changelog.Debian.gz" <<'EOF'
openssl (3.0.17-1~deb12u2) bookworm-security; urgency=medium

  * Fix CVE-2099-40001 and CVE-2099-40002 (Low).

 -- Lab Maintainer <maint@example.org>  Fri, 02 Oct 2026 11:00:00 +0000
EOF
}

_write_auth_conf() {
  mkdir -p "$HV/etc/security"
  cat > "$HV/etc/security/pwquality.conf" <<'EOF'
# BẢN SAO /etc/security/pwquality.conf của api03 (chỉ để sửa trong lab)
minlen = 8
minclass = 4
ucredit = -1
dcredit = -1
dictcheck = 0
retry = 3
EOF
  cat > "$HV/etc/security/faillock.conf" <<'EOF'
# BẢN SAO /etc/security/faillock.conf của api03 (chỉ để sửa trong lab)
# Configuration for locking the user after multiple failed
# authentication attempts.
#
# deny = 3
# fail_interval = 900
# unlock_time = 600
# even_deny_root
# root_unlock_time = 900
EOF
  local u last pexp aexp max warn
  while IFS='|' read -r u last pexp aexp max warn; do
    printf '$ sudo chage -l %s\n' "$u"
    printf 'Last password change\t\t\t\t\t: %s\n' "$last"
    printf 'Password expires\t\t\t\t\t: %s\n' "$pexp"
    printf 'Password inactive\t\t\t\t\t: never\n'
    printf 'Account expires\t\t\t\t\t\t: %s\n' "$aexp"
    printf 'Minimum number of days between password change\t\t: 0\n'
    printf 'Maximum number of days between password change\t\t: %s\n' "$max"
    printf 'Number of days of warning before password expires\t: %s\n\n' "$warn"
  done > "$HV/chage-l.txt" <<'EOF'
ops.lan|Oct 02, 2026|never|never|99999|7
dev.khoa|Sep 14, 2026|never|never|99999|7
ctv.hai|Nov 16, 2026|Jan 15, 2027|Feb 28, 2027|60|10
intern.vy|Dec 01, 2026|Mar 01, 2027|Jan 31, 2027|90|14
EOF
}

# _sc EPOCH.MS:SEQ SUCCESS EXIT AUID UID COMM EXE KEY FILE → một sự kiện audit (raw)
_sc() {
  local hex
  hex="$(printf '%s\0%s' "$6" "$9" | od -An -tx1 | tr -d ' \n' | tr 'a-f' 'A-F')"
  printf 'type=SYSCALL msg=audit(%s): arch=c000003e syscall=257 success=%s exit=%s a0=ffffff9c a1=55d0c6a1b2a0 a2=241 a3=1b6 items=2 ppid=4410 pid=%s auid=%s uid=%s gid=%s euid=%s suid=%s fsuid=%s egid=%s sgid=%s fsgid=%s tty=pts1 ses=12 comm="%s" exe="%s" subj=unconfined key="%s"\n' \
    "$1" "$2" "$3" "${1##*:}" "$4" "$5" "$5" "$5" "$5" "$5" "$5" "$5" "$5" "$6" "$7" "$8"
  printf 'type=PATH msg=audit(%s): item=1 name="%s" inode=393311 dev=fe:01 mode=0100440 ouid=0 ogid=0 rdev=00:00 nametype=NORMAL\n' "$1" "$9"
  printf 'type=PROCTITLE msg=audit(%s): proctitle=%s\n' "$1" "$hex"
}

_write_audit() {
  mkdir -p "$HV/audit"
  {
    _sc 1796094605.204:3301 yes 3 1001 0 visudo /usr/sbin/visudo sudoers /etc/sudoers.d/90-ops
    printf 'type=USER_LOGIN msg=audit(1796868940.010:3388): pid=3990 uid=0 auid=1001 ses=9 msg='"'"'op=login id=1001 exe="/usr/sbin/sshd" hostname=? addr=10.20.0.15 terminal=/dev/pts/0 res=success'"'"'\n'
    _sc 1796868940.551:3390 yes 3 1001 0 passwd /usr/bin/passwd identity /etc/shadow
    printf 'type=USER_LOGIN msg=audit(1797014402.120:9101): pid=4401 uid=0 auid=1002 ses=12 msg='"'"'op=login id=1002 exe="/usr/sbin/sshd" hostname=? addr=10.20.0.77 terminal=/dev/pts/1 res=success'"'"'\n'
    _sc 1797014472.318:9114 yes 3 1002 0 sed /usr/bin/sed sshd-config /etc/ssh/sshd_config
    _sc 1797014610.902:9120 no -13 1003 1003 vim.basic /usr/bin/vim.basic sudoers /etc/sudoers.d/90-ops
    _sc 1797014647.512:9123 yes 3 1002 0 tee /usr/bin/tee sudoers /etc/sudoers.d/90-ops
  } > "$HV/audit/audit.log"
}

# --- Máy chủ: FIM với hai bản baseline, một bản có chữ ký thật -----------
_sum_tree() { (cd "$MC" && find etc -type f | LC_ALL=C sort | while IFS= read -r f; do sha256sum "$f"; done); }

_write_server_files() {
  mkdir -p "$MC/etc/ssh" "$MC/etc/sudoers.d" "$MC/etc/cron.d" "$BL"
  printf '127.0.0.1   localhost\n10.20.0.30  api03.saomai.lab api03\n' > "$MC/etc/hosts"
  cat > "$MC/etc/passwd" <<'EOF'
root:x:0:0:root:/root:/bin/bash
daemon:x:1:1:daemon:/usr/sbin:/usr/sbin/nologin
www-data:x:33:33:www-data:/var/www:/usr/sbin/nologin
sshd:x:101:65534::/run/sshd:/usr/sbin/nologin
ops.lan:x:1001:1001:Nguyen Thi Lan (Ops),,,:/home/ops.lan:/bin/bash
dev.khoa:x:1002:1002:Tran Minh Khoa (Dev),,,:/home/dev.khoa:/bin/bash
intern.vy:x:1003:1003:Le Thao Vy (thuc tap),,,:/home/intern.vy:/bin/bash
ctv.hai:x:1004:1004:Pham Van Hai (nha thau),,,:/home/ctv.hai:/bin/bash
EOF
  printf 'root:x:0:\nsudo:x:27:ops.lan\nops:x:1010:ops.lan,dev.khoa\n' > "$MC/etc/group"
  printf 'Port 22\nPermitRootLogin no\nPasswordAuthentication no\nMaxAuthTries 3\n' > "$MC/etc/ssh/sshd_config"
  printf '%%ops ALL=(root) /usr/bin/systemctl restart api03\n' > "$MC/etc/sudoers.d/90-ops"
  printf '30 2 * * * root /usr/local/bin/backup-db.sh\n' > "$MC/etc/cron.d/backup-db"
  _sum_tree > "$BL/ban-A.sha256"
  # Sự cố: sửa sshd_config, sửa sudoers, thả cron ẩn; rồi giả thời gian (timestomp)
  sed -i 's/^PermitRootLogin no/PermitRootLogin yes/' "$MC/etc/ssh/sshd_config"
  printf 'dev.khoa ALL=(ALL) NOPASSWD: ALL\n' >> "$MC/etc/sudoers.d/90-ops"
  printf '*/10 * * * * root /usr/bin/curl -fsS https://%s/u -o /dev/null\n' "$BAD_CN" > "$MC/etc/cron.d/.sync"
  find "$MC" -type f -exec touch -d "2026-12-01 08:00:00" {} +
  # Bản B do kẻ xâm nhập dựng lại để che dấu vết (quên mất sshd_config)
  { _sum_tree | grep -v ' etc/ssh/sshd_config$'; grep ' etc/ssh/sshd_config$' "$BL/ban-A.sha256"; } |
    LC_ALL=C sort -k 2 > "$BL/ban-B.sha256"
  _mk genpkey -algorithm EC -pkeyopt ec_paramgen_curve:P-256 -out "$SRV/soc-lead.key"
  _mk pkey -in "$SRV/soc-lead.key" -pubout -out "$BL/soc-lead.pub"
  _mk dgst -sha256 -sign "$SRV/soc-lead.key" -out "$BL/baseline-chinh-thuc.sig" "$BL/ban-A.sha256"
  printf 'Baseline chính thức của api03 chụp lúc 2026-12-05 01:00:00 UTC (08:00 giờ VN),\nký bằng khoá của trưởng nhóm SOC (soc-lead.pub). Đường dẫn tính từ thư mục may-chu/.\n' > "$BL/GHI-CHU.txt"
}

# --- PKI và hai dịch vụ TLS ---------------------------------------------
_cnf() {  # _cnf FILE "Tổ chức" "CN"
  cat > "$1" <<EOF
[ req ]
distinguished_name = dn
prompt = no
[ dn ]
C = VN
O = $2
CN = $3
[ v3_ca ]
basicConstraints = critical, CA:TRUE
keyUsage = critical, keyCertSign, cRLSign
subjectKeyIdentifier = hash
[ v3_api ]
basicConstraints = critical, CA:FALSE
keyUsage = critical, digitalSignature
extendedKeyUsage = serverAuth
subjectAltName = DNS:$API_CN, DNS:api.saomai.lab, IP:127.0.0.1
[ v3_bad ]
basicConstraints = critical, CA:FALSE
subjectAltName = DNS:$BAD_CN
EOF
}

_make_pki() {
  local k
  mkdir -p "$PKI"
  for k in root iss api bad; do _mk genpkey -algorithm EC -pkeyopt ec_paramgen_curve:P-256 -out "$SRV/$k.key"; done
  _cnf "$SRV/root.cnf" "Sao Mai Corp" "Sao Mai Root CA"
  _cnf "$SRV/iss.cnf" "Sao Mai Corp" "Sao Mai Issuing CA 02"
  _cnf "$SRV/api.cnf" "Sao Mai Corp" "$API_CN"
  _cnf "$SRV/bad.cnf" "CDN Sync" "$BAD_CN"
  _mk req -config "$SRV/root.cnf" -x509 -new -key "$SRV/root.key" -sha256 -days 3650 \
    -extensions v3_ca -set_serial 0x7001 -out "$PKI/saomai-root-ca.crt"
  _mk req -config "$SRV/iss.cnf" -new -key "$SRV/iss.key" -out "$SRV/iss.csr"
  _mk x509 -req -in "$SRV/iss.csr" -CA "$PKI/saomai-root-ca.crt" -CAkey "$SRV/root.key" -sha256 \
    -set_serial 0x7002 -days 1825 -extfile "$SRV/iss.cnf" -extensions v3_ca -out "$SRV/iss.crt"
  _mk req -config "$SRV/api.cnf" -new -key "$SRV/api.key" -out "$SRV/api.csr"
  _mk x509 -req -in "$SRV/api.csr" -CA "$SRV/iss.crt" -CAkey "$SRV/iss.key" -sha256 \
    -set_serial 0x7003 -days 45 -extfile "$SRV/api.cnf" -extensions v3_api -out "$SRV/api.crt"
  _mk req -config "$SRV/bad.cnf" -x509 -new -key "$SRV/bad.key" -sha256 -days 30 \
    -extensions v3_bad -set_serial 0x0bad -out "$SRV/bad.crt"
  chmod 600 "$SRV"/*.key
}

# Dịch vụ thật của công ty: chỉ gửi chứng chỉ lá, thiếu CA trung gian.
_start_api() {
  start_bg openssl s_server -accept "127.0.0.1:$PORT_API" -cert "$SRV/api.crt" -key "$SRV/api.key" -www -quiet
  tail -n 1 "$PID_FILE" > "$STATE/api_pid"
  wait_port "$PORT_API" 8
}

# Tiến trình đáng ngờ: bản sao openssl trong thư mục ẩn, đội tên luồng kernel.
_start_bad() {
  mkdir -p "$HIDE"
  cp "$(command -v openssl)" "$BIN" || { err "Không sao chép được openssl."; exit 1; }
  chmod 755 "$BIN"
  cp "$SRV/bad.crt" "$HIDE/.c.pem"; cp "$SRV/bad.key" "$HIDE/.k.pem"
  _sha "$BIN" > "$STATE/bad_sha"
  realpath "$BIN" > "$STATE/bad_exe"
  start_bg bash -c 'b=$1; n=$2; shift 2; exec -a "$n" "$b" "$@"' _ "$BIN" "$FAKE_NAME" \
    s_server -accept "127.0.0.1:$PORT_BAD" -cert "$HIDE/.c.pem" -key "$HIDE/.k.pem" -www -quiet
  tail -n 1 "$PID_FILE" > "$STATE/bad_pid"
  wait_port "$PORT_BAD" 8
}

do_setup() {
  need_cmd openssl sha256sum gzip zcat od realpath timeout || exit 1
  local p
  for p in "$PORT_API" "$PORT_BAD"; do
    if _port_open "$p"; then
      err "Cổng $p đang bị chiếm. Xem: ss -tlnp | grep $p, rồi: bash lab.sh reset && bash lab.sh setup"
      exit 1
    fi
  done
  mkdir -p "$HV" "$MC" "$BL" "$EVID" "$STATE" "$SRV"
  : > "$SRV/setup.log"
  info "Đang dựng hiện vật và chứng chỉ (mất vài giây)..."
  _write_lynis
  _write_vuln
  _write_auth_conf
  _write_audit
  _write_server_files
  _make_pki
  _start_api || { err "Dịch vụ TLS cổng $PORT_API không khởi động được."; exit 1; }
  _start_bad || { err "Tiến trình giả lập cổng $PORT_BAD không khởi động được."; exit 1; }
  cat > "$LAB_DIR/README-LAB.txt" <<EOF
Lab c7-kt: kiểm tra tổng hợp Course 7 (máy chủ api03 của công ty Sao Mai).
- hien-vat/ : lynis-report.dat, vuln-scan.csv + doc/, etc/security/ (bản sao để sửa),
              chage-l.txt, audit/audit.log
- may-chu/  : bản sao thư mục etc/ của api03 hiện tại
- baseline/ : hai bản baseline A, B; chữ ký baseline-chinh-thuc.sig; khoá soc-lead.pub
- pki/      : Root CA của công ty
- evidence/ : nơi lưu chứng cứ bạn thu thập
Dịch vụ TLS nội bộ: 127.0.0.1:$PORT_API. Trên máy bạn còn một tiến trình đáng ngờ (vô hại).
EOF
  info "Sự cố đang diễn ra: đừng dừng tiến trình nào trước khi tới câu 13."
}

# --- Đáp án tính từ dữ liệu ---------------------------------------------
_ln() { ans "$1" 2>/dev/null | sed -n "${2}p"; }
_is() { local g; g="$(_ln "$1" "$2")"; [[ -n "$3" && -n "$g" && "${g,,}" == "${3,,}" ]]; }
_num() { local g; g="$(_ln "$1" "$2" | grep -oE -- '-?[0-9]+' | head -n 1)"; [[ -n "$3" && "$g" == "$3" ]]; }

_conf_val() {
  awk -v k="$2" '{ sub(/\r$/, ""); sub(/#.*/, ""); l = $0; gsub(/[ \t]/, "", l) }
    index(l, k "=") == 1 { v = substr(l, length(k) + 2) } END { if (v != "") print v }' "$1"
}
_conf_flag() {
  awk -v k="$2" '{ sub(/\r$/, ""); sub(/#.*/, ""); gsub(/^[ \t]+|[ \t]+$/, "") } $0 == k { f = 1 } END { exit !f }' "$1"
}
_zero_or_none() { local v; v="$(_conf_val "$1" "$2")"; [[ -z "$v" || "$v" == "0" ]]; }

_lynis_lockout_id() {
  grep '^warning\[\]=' "$HV/lynis-report.dat" | grep -i 'lockout' | head -n 1 | cut -d= -f2 | cut -d'|' -f1
}

_faillock_ok() {
  local f="$HV/etc/security/faillock.conf"
  [[ "$(_conf_val "$f" deny)" == "5" && "$(_conf_val "$f" fail_interval)" == "900" &&
    "$(_conf_val "$f" unlock_time)" == "900" ]] && _conf_flag "$f" even_deny_root
}

_pwq_ok() {
  local f="$HV/etc/security/pwquality.conf" v k
  v="$(_conf_val "$f" minlen)"
  [[ "$v" =~ ^[0-9]+$ ]] && ((v >= 15)) || return 1
  for k in minclass dcredit ucredit lcredit ocredit; do _zero_or_none "$f" "$k" || return 1; done
  [[ "$(_conf_val "$f" dictcheck)" == "1" && "$(_conf_val "$f" usercheck)" == "1" ]] || return 1
  grep -v '^[[:space:]]*#' "$f" | grep -E '^[[:space:]]*badwords[[:space:]]*=' | grep -qi 'saomai' &&
    _conf_flag "$f" enforce_for_root
}

_chage_field() {  # _chage_field USER "Nhãn đầu dòng"
  awk -v u="$1" -v k="$2" '/^\$ / { cur = ($NF == u); next }
    cur && index($0, k) == 1 { sub(/^[^:]*:[ \t]*/, ""); print; exit }' "$HV/chage-l.txt"
}

_q4_ok() {
  local d w
  d="$(date -d "$(_chage_field "$CTV" "Account expires")" +%F 2>/dev/null)"
  w="$(_chage_field "$CTV" "Number of days of warning")"
  _is q4.txt 1 "$d" && _num q4.txt 2 "$w"
}

_fix_ver() {  # _fix_ver GÓI CVE → phiên bản Debian có bản vá (dòng tiêu đề ngay trên CVE)
  zcat "$HV/doc/$1/changelog.Debian.gz" 2>/dev/null | awk -v c="$2" '
    /^[^ \t].*\(.*\)/ { v = $0; sub(/^[^(]*\(/, "", v); sub(/\).*/, "", v) }
    index($0, c) { print v; exit }'
}
_ver_ge() {
  if command -v dpkg >/dev/null 2>&1; then dpkg --compare-versions "$1" ge "$2"; return; fi
  [[ "$(printf '%s\n%s\n' "$1" "$2" | sort -V | tail -n 1)" == "$1" ]]
}
_fp_rows() {  # in "id phiên-bản-vá" của các finding báo nhầm
  local id cve pkg inst v
  while IFS=, read -r id cve _ _ _ pkg inst _; do
    [[ -f "$HV/doc/$pkg/changelog.Debian.gz" ]] || continue
    v="$(_fix_ver "$pkg" "$cve")"
    [[ -n "$v" ]] && _ver_ge "$inst" "$v" && printf '%s %s\n' "$id" "$v"
  done < <(tail -n +2 "$HV/vuln-scan.csv")
}

_q5_ok() {
  local fp got
  fp="$(_fp_rows)"
  [[ "$(grep -c . <<<"$fp")" -eq 1 ]] || return 1
  got="$(_ln q5.txt 2 | grep -oE '([0-9]+:)?[0-9][A-Za-z0-9.+~]*-[A-Za-z0-9.+~]+' | head -n 1 | sed 's/^[0-9]*://')"
  _is q5.txt 1 "${fp%% *}" && [[ -n "$got" && "$got" == "$(awk '{ print $2 }' <<<"$fp" | sed 's/^[0-9]*://')" ]]
}

_q6_ok() {
  local fp exp got
  fp="$(_fp_rows | awk '{ print $1 }')"
  [[ -n "$fp" ]] || return 1
  exp="$(tail -n +2 "$HV/vuln-scan.csv" | grep -vF -f <(sed 's/$/,/' <<<"$fp") |
    LC_ALL=C sort -t, -k4,4r -k5,5gr -k3,3gr | cut -d, -f1 | head -n 4 | paste -sd' ')"
  got="$(ans q6.txt | head -n 4 | tr '[:lower:]' '[:upper:]' | paste -sd' ')"
  [[ -n "$exp" && "$got" == "$exp" ]]
}

_genuine() {  # A hoặc B: bản baseline khớp chữ ký
  local x
  for x in A B; do
    openssl dgst -sha256 -verify "$BL/soc-lead.pub" -signature "$BL/baseline-chinh-thuc.sig" \
      "$BL/ban-$x.sha256" </dev/null >/dev/null 2>&1 && { echo "$x"; return 0; }
  done
  return 1
}

_fim_expected() {
  local b="$BL/ban-$1.sha256"
  (cd "$MC" && sha256sum -c "$b" 2>/dev/null | grep -E ': FAILED' | sed 's/: FAILED.*//')
  comm -13 <(cut -c67- "$b" | LC_ALL=C sort) <(cd "$MC" && find etc -type f | LC_ALL=C sort)
}

_fim_answer() {
  ans q8.txt | sed -E "s#^~/#$HOME/#; s#^$MC/##; s#^(\./)?(may-chu/)?##; s#: FAILED.*##; s#^/etc/#etc/#" |
    sed -E 's#^([^e]|e[^t]|et[^c]|etc[^/])#etc/\1#' | LC_ALL=C sort -u
}

_q8_ok() {
  local g exp
  g="$(_genuine)" || return 1
  exp="$(_fim_expected "$g" | LC_ALL=C sort -u)"
  [[ -n "$exp" && "$(_fim_answer)" == "$exp" ]]
}

_audit_hit() {  # "key auid exe" của lần ghi thành công vào sudoers sau mốc baseline
  awk -v t="$BASE_EPOCH" '/^type=SYSCALL/ && / success=yes / && /key="sudoers"/ {
      if (!match($0, /audit\([0-9]+/)) next
      if (substr($0, RSTART + 6, RLENGTH - 6) + 0 <= t) next
      a = ""; x = ""; k = ""
      for (i = 1; i <= NF; i++) {
        if ($i ~ /^auid=/) a = substr($i, 6)
        if ($i ~ /^exe=/) x = substr($i, 5)
        if ($i ~ /^key=/) k = substr($i, 5)
      }
      gsub(/"/, "", x); gsub(/"/, "", k); print k, a, x }' "$HV/audit/audit.log" | tail -n 1
}

_q9_ok() {
  local k a x u
  read -r k a x <<<"$(_audit_hit)"
  u="$(awk -F: -v id="$a" '$3 == id { print $1 }' "$MC/etc/passwd")"
  [[ -n "$k" && -n "$u" && -n "$x" ]] || return 1
  [[ "$(_ln q9.txt 1 | sed -E 's/^key=//; s/"//g')" == "$k" ]] && _is q9.txt 2 "$u" &&
    [[ "$(_ln q9.txt 3 | sed -E 's/^exe=//; s/"//g')" == "$x" ]]
}

_TLS=""
_q10_ok() {
  local cn end code
  cn="$(_ossl x509 -in "$SRV/api.crt" -noout -issuer -nameopt RFC2253 | tr ',' '\n' | sed -n 's/^.*CN=//p' | head -n 1)"
  end="$(date -u -d "$(_ossl x509 -in "$SRV/api.crt" -noout -enddate | sed 's/^notAfter=//')" +%F 2>/dev/null)"
  code="$(sed -n 's/^[[:space:]]*Verify return code: \([0-9]*\).*/\1/p' <<<"$_TLS" | head -n 1)"
  _is q10.txt 1 "$cn" && _is q10.txt 2 "$end" && _num q10.txt 3 "$code"
}

_q11_ok() {
  local p
  p="$(_ln q11.txt 2 | sed -E "s#^~/#$HOME/#; s# \(deleted\)\$##")"
  _num q11.txt 1 "$(_st bad_pid)" && [[ -n "$p" && "$p" == "$(_st bad_exe)" ]]
}

_q12_ok() {
  local cn code
  cn="$(_ossl x509 -in "$SRV/bad.crt" -noout -subject -nameopt RFC2253 | tr ',' '\n' | sed -n 's/^.*CN=//p' | head -n 1)"
  code="$(openssl verify -CAfile "$PKI/saomai-root-ca.crt" "$SRV/bad.crt" </dev/null 2>&1 |
    grep -oE 'error [0-9]+' | head -n 1 | grep -oE '[0-9]+')"
  _is q12.txt 1 "$cn" && _num q12.txt 2 "$code"
}

_q13_ok() {
  local net="$EVID/01-ket-noi.txt" ps="$EVID/02-tien-trinh.txt" f
  [[ "$API_ALIVE" == 1 && -s "$net" && -s "$ps" ]] || return 1
  grep -qF ":$PORT_BAD" "$net" && grep -qw -- "$(_st bad_pid)" "$ps" && [[ ! "$ps" -ot "$net" ]] || return 1
  [[ "$(_sha "$EVID/mau.bin")" == "$(_st bad_sha)" ]] || return 1
  for f in 01-ket-noi.txt 02-tien-trinh.txt mau.bin; do grep -qF -- "$f" "$EVID/SHA256SUMS" 2>/dev/null || return 1; done
  (cd "$EVID" && sha256sum -c --status SHA256SUMS) || return 1
  ! kill -0 "$(_st bad_pid)" 2>/dev/null && ! _port_open "$PORT_BAD"
}

_q14_ok() { [[ "$(ans q14.txt | cut -c1 | tr 'a-f' 'A-F' | paste -sd' ')" == "$OOV" ]]; }

do_check() {
  API_ALIVE=0
  _port_open "$PORT_API" && kill -0 "$(_st api_pid)" 2>/dev/null && API_ALIVE=1
  if [[ "$API_ALIVE" != 1 ]]; then
    warn "Dịch vụ TLS cổng $PORT_API đã tắt (câu 13 sẽ ✗). Đang bật lại để chấm câu 10."
    _start_api >/dev/null 2>&1
  fi
  _TLS="$(timeout 15 openssl s_client -connect "127.0.0.1:$PORT_API" -servername "$API_CN" \
    -CAfile "$PKI/saomai-root-ca.crt" </dev/null 2>&1 | tr -d '\r')"

  check "Câu 1 [c7-b1]: Hardening index và số warning trong báo cáo Lynis" "Ôn lại c7-b1 (cấu trúc lynis-report.dat, grep -c với dấu ^)" \
    eval '_num q1.txt 1 "$(grep -m1 "^hardening_index=" "$HV/lynis-report.dat" | cut -d= -f2)" && _num q1.txt 2 "$(grep -c "^warning\[\]=" "$HV/lynis-report.dat")"'
  check "Câu 2 [c7-b1 + c7-b3]: Mã warning về khoá tài khoản và faillock.conf đã sửa" "Ôn lại c7-b1 (warning[] và mã test) và c7-b3 (pam_faillock, faillock.conf)" \
    eval '_is q2.txt 1 "$(_lynis_lockout_id)" && _faillock_ok'
  check "Câu 3 [c7-b3]: pwquality.conf đúng chính sách mới" "Ôn lại c7-b3 (pwquality.conf, bảng NIST SP 800-63B-4)" _pwq_ok
  check "Câu 4 [c7-b3]: Ngày tài khoản $CTV hết hạn và số ngày cảnh báo" "Ôn lại c7-b3 (đọc chage -l: Account expires khác Password expires)" _q4_ok
  check "Câu 5 [c7-b2]: Finding báo nhầm do backport và phiên bản chứa bản vá" "Ôn lại c7-b2 (zgrep changelog, so phiên bản Debian)" _q5_ok
  check "Câu 6 [c7-b2]: Bốn finding cần xử lý trước, đúng thứ tự" "Ôn lại c7-b2 (KEV → EPSS → CVSS, bỏ false positive)" _q6_ok
  check "Câu 7 [c7-b5]: Bản baseline có chữ ký hợp lệ" "Ôn lại c7-b5 (openssl dgst -verify với khoá công khai)" \
    eval '_is q7.txt 1 "$(_genuine)" || [[ "$(_ln q7.txt 1 | sed -E "s#.*ban-##; s#\.sha256##" | tr a-z A-Z)" == "$(_genuine)" ]]'
  check "Câu 8 [c7-b4 + c7-b5]: File bị sửa hoặc mới xuất hiện so với baseline thật" "Ôn lại c7-b4 (sha256sum -c, comm để tìm file mới) và c7-b5 (chọn đúng baseline)" _q8_ok
  check "Câu 9 [c7-b4]: Key, người đăng nhập (auid) và chương trình đã sửa sudoers" "Ôn lại c7-b4 (đọc bản ghi SYSCALL: success, auid, exe, key), tra UID trong /etc/passwd)" _q9_ok
  check "Câu 10 [c7-b5]: Issuer, ngày hết hạn và Verify return code của dịch vụ $PORT_API" "Ôn lại c7-b5 (openssl s_client -CAfile, openssl x509 -issuer -enddate)" _q10_ok
  check "Câu 11 [c7-b6]: PID và file chương trình thật của tiến trình nghe cổng $PORT_BAD" "Ôn lại c7-b6 (ss -tlnp, /proc/<PID>/exe)" _q11_ok
  check "Câu 12 [c7-b5 + c7-b6]: Chứng chỉ của tiến trình đáng ngờ: CN và mã lỗi xác minh" "Ôn lại c7-b5 (subject, chứng chỉ tự ký, mã Verify return code)" _q12_ok
  check "Câu 13 [c7-b6]: Thu chứng cứ đúng thứ tự, có hash, rồi mới ngăn chặn" "Ôn lại c7-b6 (order of volatility, cp /proc/<PID>/exe, sha256sum, kill đúng PID)" _q13_ok
  check "Câu 14 [c7-b6]: Sắp xếp theo order of volatility" "Ôn lại c7-b6 (mục 2: thu thập theo order of volatility)" _q14_ok
}

do_reset_extra() {
  local pid
  for pid in "$(_st bad_pid)" "$(_st api_pid)"; do
    [[ -n "$pid" ]] && kill "$pid" 2>/dev/null
  done
  if command -v pkill >/dev/null 2>&1; then
    pkill -f "$HIDE/.c.pem" 2>/dev/null
    pkill -f "$SRV/api.crt" 2>/dev/null
  fi
  return 0
}

lab_main "$@"
