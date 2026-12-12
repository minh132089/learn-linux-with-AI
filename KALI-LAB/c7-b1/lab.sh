#!/usr/bin/env bash
# Lab c7-b1 — Hardening theo baseline với Lynis
# Cách dùng: bash lab.sh setup | check | reset

LAB_ID="c7-b1"
LAB_TITLE="Hardening theo baseline với Lynis"
source "$(dirname "${BASH_SOURCE[0]}")/../lib/lab-common.sh"

BASE="$LAB_DIR/baseline"
CUR="$LAB_DIR/current"
REPORT="$LAB_DIR/lynis-report.dat"

# Các điểm lệch (drift) được cài sẵn vào snapshot current/
DRIFT_SVC_NEW="bluetooth"
DRIFT_SVC_GONE="ufw"
DRIFT_PORT="8080"
DRIFT_SUID="/usr/bin/find"
DRIFT_USER="devtest"

# _svc_list tên... — in danh sách unit giống output của
#   systemctl list-unit-files --type=service --state=enabled --no-legend
_svc_list() {
  local u
  for u in "$@"; do
    printf '%-36s enabled enabled\n' "$u.service"
  done
}

_write_services() {
  _svc_list apparmor cron e2scrub_reap getty@ mariadb networking nginx \
    rsyslog ssh systemd-timesyncd ufw unattended-upgrades > "$BASE/services.txt"
  _svc_list apparmor bluetooth cron e2scrub_reap getty@ mariadb networking nginx \
    rsyslog ssh systemd-timesyncd unattended-upgrades > "$CUR/services.txt"
}

_write_ports() {
  cat > "$BASE/ports.txt" <<'EOF'
LISTEN 0      511          0.0.0.0:80        0.0.0.0:*    users:(("nginx",pid=812,fd=6),("nginx",pid=811,fd=6))
LISTEN 0      128          0.0.0.0:22        0.0.0.0:*    users:(("sshd",pid=640,fd=3))
LISTEN 0      80         127.0.0.1:3306      0.0.0.0:*    users:(("mariadbd",pid=733,fd=21))
LISTEN 0      511          0.0.0.0:443       0.0.0.0:*    users:(("nginx",pid=812,fd=8),("nginx",pid=811,fd=8))
LISTEN 0      128             [::]:22           [::]:*    users:(("sshd",pid=640,fd=4))
LISTEN 0      511             [::]:80           [::]:*    users:(("nginx",pid=812,fd=7),("nginx",pid=811,fd=7))
EOF
  cat > "$CUR/ports.txt" <<'EOF'
LISTEN 0      128          0.0.0.0:22        0.0.0.0:*    users:(("sshd",pid=655,fd=3))
LISTEN 0      5            0.0.0.0:8080      0.0.0.0:*    users:(("python3",pid=23817,fd=3))
LISTEN 0      511          0.0.0.0:443       0.0.0.0:*    users:(("nginx",pid=830,fd=8),("nginx",pid=829,fd=8))
LISTEN 0      80         127.0.0.1:3306      0.0.0.0:*    users:(("mariadbd",pid=748,fd=21))
LISTEN 0      511          0.0.0.0:80        0.0.0.0:*    users:(("nginx",pid=830,fd=6),("nginx",pid=829,fd=6))
LISTEN 0      128             [::]:22           [::]:*    users:(("sshd",pid=655,fd=4))
LISTEN 0      511             [::]:80           [::]:*    users:(("nginx",pid=830,fd=7),("nginx",pid=829,fd=7))
EOF
}

_write_suid() {
  cat > "$BASE/suid.txt" <<'EOF'
/usr/bin/mount
/usr/bin/chsh
/usr/bin/su
/usr/bin/gpasswd
/usr/bin/umount
/usr/bin/passwd
/usr/bin/newgrp
/usr/bin/sudo
/usr/bin/chfn
/usr/bin/fusermount3
/usr/lib/openssh/ssh-keysign
/usr/lib/dbus-1.0/dbus-daemon-launch-helper
EOF
  cat > "$CUR/suid.txt" <<'EOF'
/usr/bin/chfn
/usr/bin/su
/usr/bin/mount
/usr/bin/passwd
/usr/bin/find
/usr/bin/sudo
/usr/bin/gpasswd
/usr/bin/chsh
/usr/bin/umount
/usr/bin/newgrp
/usr/bin/fusermount3
/usr/lib/dbus-1.0/dbus-daemon-launch-helper
/usr/lib/openssh/ssh-keysign
EOF
}

_write_passwd() {
  local common
  common='root:x:0:0:root:/root:/bin/bash
daemon:x:1:1:daemon:/usr/sbin:/usr/sbin/nologin
bin:x:2:2:bin:/bin:/usr/sbin/nologin
sys:x:3:3:sys:/dev:/usr/sbin/nologin
sync:x:4:65534:sync:/bin:/bin/sync'
  {
    printf '%s\n' "$common"
    cat <<'EOF'
www-data:x:33:33:www-data:/var/www:/usr/sbin/nologin
backup:x:34:34:backup:/var/backups:/usr/sbin/nologin
nobody:x:65534:65534:nobody:/nonexistent:/usr/sbin/nologin
systemd-network:x:998:998:systemd Network Management:/:/usr/sbin/nologin
messagebus:x:100:107::/nonexistent:/usr/sbin/nologin
sshd:x:101:65534::/run/sshd:/usr/sbin/nologin
mysql:x:102:110:MariaDB Server,,,:/nonexistent:/bin/false
admin:x:1000:1000:Quan tri vien,,,:/home/admin:/bin/bash
EOF
  } > "$BASE/passwd.txt"
  {
    printf '%s\n' "$common"
    cat <<'EOF'
www-data:x:33:33:www-data:/var/www:/bin/bash
backup:x:34:34:backup:/var/backups:/usr/sbin/nologin
nobody:x:65534:65534:nobody:/nonexistent:/usr/sbin/nologin
systemd-network:x:998:998:systemd Network Management:/:/usr/sbin/nologin
messagebus:x:100:107::/nonexistent:/usr/sbin/nologin
sshd:x:101:65534::/run/sshd:/usr/sbin/nologin
mysql:x:102:110:MariaDB Server,,,:/nonexistent:/bin/false
admin:x:1000:1000:Quan tri vien,,,:/home/admin:/bin/bash
devtest:x:1001:1001:test tam thoi,,,:/home/devtest:/bin/bash
EOF
  } > "$CUR/passwd.txt"
}

_write_info() {
  cat > "$BASE/APPROVED.txt" <<'EOF'
Baseline máy chủ web01, phiên bản 1.0
Phê duyệt: 2026-09-01, phiếu thay đổi CHG-0412
Dựa trên: CIS Debian Linux 12 Benchmark, Level 1 - Server (đã điều chỉnh cho web01)
Dịch vụ được phép: ssh, nginx, mariadb và các dịch vụ hệ thống trong services.txt
Tường lửa máy (ufw) bắt buộc bật.
Ngoại lệ đã duyệt: MariaDB (cổng 3306) chỉ nghe trên 127.0.0.1.
EOF
  cat > "$CUR/SNAPSHOT-INFO.txt" <<'EOF'
Snapshot web01 lúc 2026-12-11 02:00, do script kiểm kê chạy bằng root.
Mỗi file là output thô của một lệnh (baseline/ được chụp bằng đúng các lệnh này):
  services.txt : systemctl list-unit-files --type=service --state=enabled --no-legend
  ports.txt    : ss -tlnpH
  suid.txt     : find / -xdev -type f -perm -4000 2>/dev/null
  passwd.txt   : cat /etc/passwd
EOF
  cat > "$LAB_DIR/README-LAB.txt" <<'EOF'
Lab c7-b1
- baseline/ : trạng thái web01 đã được phê duyệt.
- current/  : snapshot chụp đêm qua. Tìm các điểm lệch (drift) so với baseline.
- Câu trả lời ghi vào answers/q1.txt ... q8.txt.
- Nhiệm vụ 7 chạy Lynis trên chính Kali của bạn (cần sudo), báo cáo lưu ở
  ~/lab/c7-b1/lynis-report.dat
EOF
}

_have_lynis() {
  command -v lynis >/dev/null 2>&1 || [[ -x /usr/sbin/lynis || -x /usr/bin/lynis ]]
}

do_setup() {
  mkdir -p "$BASE" "$CUR"
  _write_services
  _write_ports
  _write_suid
  _write_passwd
  _write_info
  if ! _have_lynis; then
    need_cmd lynis
    warn "Chỉ nhiệm vụ 7 cần Lynis. Các nhiệm vụ khác vẫn làm được ngay."
  fi
  info "Máy web01 có thể đã bị 'trôi' khỏi baseline. So baseline/ với current/ để tìm ra."
}

# --- Hàm hỗ trợ chấm ---------------------------------------------------
_one_line() { [[ "$(ans "$1" | wc -l)" -eq 1 ]]; }

# _ans_unit FILE tên — chấp nhận "tên" hoặc "tên.service" (kể cả dòng dán từ diff).
_ans_unit() {
  local got
  _one_line "$1" || return 1
  got="$(ans "$1" | sed -E 's/^[<>][[:space:]]*//' | awk '{ print $1 }')"
  got="${got%.service}"
  [[ -n "$got" && "${got,,}" == "$2" ]]
}

# _ans_port FILE cổng — chấp nhận "8080", ":8080", "0.0.0.0:8080".
_ans_port() {
  local got
  _one_line "$1" || return 1
  got="$(ans "$1" | awk '{ print $1 }' | grep -oE '[0-9]+$')"
  [[ "$got" == "$2" ]]
}

# _ans_user FILE tên — một tên duy nhất (chấp nhận cả dòng passwd đầy đủ).
_ans_user() {
  local got
  _one_line "$1" || return 1
  got="$(ans "$1")"
  [[ "${got%%:*}" == "$2" ]]
}

_enabled_services() {
  command -v systemctl >/dev/null 2>&1 || return 1
  systemctl list-unit-files --type=service --state=enabled --no-legend 2>/dev/null
}

_check_real_services() {
  local units n
  if units="$(_enabled_services)" && [[ -n "$units" ]]; then
    n="$(printf '%s\n' "$units" | grep -c .)"
    check "Q6: Số dịch vụ (.service) đang enabled trên Kali của bạn" \
      "systemctl list-unit-files --type=service --state=enabled --no-legend | wc -l" \
      ans_num q6.txt "$n"
  else
    warn "Không đọc được systemd trên máy này (không phải Kali thật?), bỏ qua Q6."
  fi
}

_check_lynis() {
  local hi wn fix
  if [[ ! -e "$REPORT" ]]; then
    warn "Chưa có $REPORT nên CHƯA chấm Q7, Q8 (Lynis)."
    warn "Làm nhiệm vụ 7 rồi chạy lại: bash lab.sh check"
    return 0
  fi
  if [[ ! -r "$REPORT" ]]; then
    fix="File báo cáo đang thuộc root. Chạy: sudo chown \"\$USER\": $REPORT"
    check "Q7: Hardening index của Kali (theo Lynis)" "$fix" false
    check "Q8: Số cảnh báo (warning) Lynis tìm thấy" "$fix" false
    return 0
  fi
  hi="$(grep -m 1 '^hardening_index=' "$REPORT" | cut -d= -f2 | tr -dc '0-9')"
  wn="$(grep -c '^warning\[\]=' "$REPORT")"
  if [[ -n "$hi" ]]; then
    check "Q7: Hardening index của Kali (theo Lynis)" \
      "grep '^hardening_index=' ~/lab/c7-b1/lynis-report.dat" \
      ans_num q7.txt "$hi"
  else
    check "Q7: Hardening index của Kali (theo Lynis)" \
      "Báo cáo chưa có dòng hardening_index= (Lynis bị dừng giữa chừng?). Chạy lại lệnh ở nhiệm vụ 7 và chờ tới khi xong" \
      false
  fi
  check "Q8: Số cảnh báo (warning) Lynis tìm thấy" \
    "grep -c '^warning\\[\\]=' ~/lab/c7-b1/lynis-report.dat" \
    ans_num q8.txt "$wn"
}

do_check() {
  check "Q1: Dịch vụ được bật thêm so với baseline" \
    "diff baseline/services.txt current/services.txt: dòng bắt đầu bằng > chỉ có ở current. Ghi tên unit" \
    _ans_unit q1.txt "$DRIFT_SVC_NEW"

  check "Q2: Dịch vụ bảo mật bị tắt so với baseline" \
    "Cũng lệnh diff đó: dòng bắt đầu bằng < chỉ có ở baseline" \
    _ans_unit q2.txt "$DRIFT_SVC_GONE"

  check "Q3: Cổng mới đang lắng nghe" \
    "Chỉ so cột 4 (địa chỉ:cổng) sau khi sort: comm -13 <(awk '{print \$4}' baseline/ports.txt | sort) <(awk '{print \$4}' current/ports.txt | sort)" \
    _ans_port q3.txt "$DRIFT_PORT"

  check "Q4: File SUID mới xuất hiện" \
    "Output của find không theo thứ tự. comm -13 <(sort baseline/suid.txt) <(sort current/suid.txt)" \
    ans_eq q4.txt "$DRIFT_SUID"

  check "Q5: Tài khoản mới (chưa có trong baseline)" \
    "So theo tên (cột 1): comm -13 <(cut -d: -f1 baseline/passwd.txt | sort) <(cut -d: -f1 current/passwd.txt | sort)" \
    _ans_user q5.txt "$DRIFT_USER"

  _check_real_services
  _check_lynis
}

lab_main "$@"
