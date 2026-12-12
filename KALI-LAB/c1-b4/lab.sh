#!/usr/bin/env bash
# Lab c1-b4 — Đọc và so sánh nội dung file
# Cách dùng: bash lab.sh setup | check | reset

LAB_ID="c1-b4"
LAB_TITLE="Đọc và so sánh nội dung file"
source "$(dirname "${BASH_SOURCE[0]}")/../lib/lab-common.sh"

EV="$LAB_DIR/evidence"
CFG="$LAB_DIR/config"
DL="$LAB_DIR/downloads"
LOG="$LAB_DIR/logs/access.log"
API_KEY="sk-lab-7f3a9c21e"

# _sshd FILE GIÁ_TRỊ — sinh sshd_config mẫu với PermitRootLogin = GIÁ_TRỊ.
_sshd() {
  cat > "$1" <<EOF
# sshd_config (giả lập cho lab)
Include /etc/ssh/sshd_config.d/*.conf
Port 22
AddressFamily any
ListenAddress 0.0.0.0
HostKey /etc/ssh/ssh_host_ed25519_key
SyslogFacility AUTH
LogLevel INFO
LoginGraceTime 2m
PermitRootLogin $2
StrictModes yes
MaxAuthTries 3
MaxSessions 10
PubkeyAuthentication yes
AuthorizedKeysFile .ssh/authorized_keys
PasswordAuthentication no
PermitEmptyPasswords no
KbdInteractiveAuthentication no
UsePAM yes
X11Forwarding no
PrintMotd no
AcceptEnv LANG LC_*
Subsystem sftp /usr/lib/openssh/sftp-server
EOF
}

do_setup() {
  need_cmd file strings xxd sha256sum ||
    warn "Lab vẫn tạo được, nhưng cần các công cụ trên để làm bài (gói: file, binutils, xxd)."
  mkdir -p "$EV" "$CFG" "$DL" "$LAB_DIR/logs"

  # 1) File mang đuôi giả
  printf '#!/bin/bash\n# lab script (harmless)\necho "Xin chao"\n' > "$EV/invoice.pdf"
  printf 'Bao cao quy 4 (gia lap)\n' | gzip -c > "$EV/holiday.jpg"
  printf '\x89PNG\r\n\x1a\n\x00\x00\x00\x0dIHDR\x00\x00\x00\x01\x00\x00\x00\x01\x08\x02\x00\x00\x00\x90\x77\x53\xde' > "$EV/readme.txt"
  printf '%%PDF-1.4\n%% tai lieu gia lap\n1 0 obj\n<< >>\nendobj\n%%%%EOF\n' > "$EV/report.pdf"
  printf 'ten,diem\nan,9\nbinh,7\n' > "$EV/data.csv"

  # 2) File nhị phân chứa chuỗi bí mật
  {
    head -c 1500 /dev/zero
    printf '\x01\x02\xff\xfeAB\x00\x07'
    printf 'build-id: 0042-lab\x00'
    head -c 700 /dev/zero
    printf 'API_KEY=%s\x00' "$API_KEY"
    head -c 900 /dev/zero
    printf 'x\x00yz\x00\xff\xfe'
  } > "$EV/blob.bin"

  # 3) Hai bản cấu hình SSH, khác nhau đúng một dòng
  _sshd "$CFG/sshd_config.bak" no
  _sshd "$CFG/sshd_config" yes

  # 4) Ba bản "tải về", chỉ một bản khớp hash chính thức
  local n
  for n in 1 2 3; do
    printf '#!/bin/sh\n# linpeas (giả lập cho lab, vô hại) — build 773%s\necho "Đang quét..."\n' "$n" > "$DL/linpeas_$n.sh"
  done
  sha256sum "$DL/linpeas_2.sh" | cut -d' ' -f1 > "$DL/SHA256-chinh-thuc.txt"

  # 5) Log truy cập web
  awk 'BEGIN {
    for (i = 1; i <= 137; i++)
      printf "10.0.%d.%d - - [09/Dec/2025:10:%02d:%02d +0700] \"GET /page%d HTTP/1.1\" 200 %d\n",
             i % 7, (i * 37) % 250 + 1, int(i / 60), i % 60, i, 200 + i
  }' > "$LOG"
}

_changed_line() {
  diff "$CFG/sshd_config.bak" "$CFG/sshd_config" | sed -n 's/^> //p'
}

_matching_download() {
  local official f
  official="$(tr -d '[:space:]' < "$DL/SHA256-chinh-thuc.txt")"
  for f in "$DL"/*.sh; do
    if [[ "$(sha256sum "$f" | cut -d' ' -f1)" == "$official" ]]; then
      basename "$f"
    fi
  done
}

# Chấp nhận cả khi người học chép kèm dấu "> " của diff.
_q4_ok() {
  local line
  line="$(_changed_line)"
  [[ -n "$line" ]] && ans_eq q4.txt "$line" && return 0
  [[ -n "$line" ]] && ans_eq q4.txt "> $line"
}

do_check() {
  check "Q1: File đội lốt là script shell" \
    "file evidence/* — tìm dòng có chữ 'shell script'" \
    ans_eq q1.txt "invoice.pdf"

  check "Q2: Loại thật của readme.txt" \
    "file evidence/readme.txt; chỉ ghi tên định dạng" \
    ans_has q2.txt 'png'

  check "Q3: API key trong blob.bin" \
    "strings evidence/blob.bin | grep -i key; ghi phần sau dấu =" \
    ans_has q3.txt "(^|=)${API_KEY}\$"

  check "Q4: Dòng cấu hình đã bị đổi" \
    "diff config/sshd_config.bak config/sshd_config; lấy dòng bắt đầu bằng >" \
    _q4_ok

  check "Q5: Bản tải về khớp hash chính thức" \
    "sha256sum downloads/*.sh rồi so với SHA256-chinh-thuc.txt" \
    ans_eq q5.txt "$(_matching_download)"

  check "Q6: Số dòng của access.log" \
    "wc -l < logs/access.log" \
    ans_num q6.txt "$(wc -l < "$LOG" | tr -d ' ')"

  check "Q7: IP ở dòng cuối của access.log" \
    "tail -n 1 logs/access.log; IP là cụm đầu tiên" \
    ans_eq q7.txt "$(tail -n 1 "$LOG" | cut -d' ' -f1)"
}

lab_main "$@"
