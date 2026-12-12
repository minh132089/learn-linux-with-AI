#!/usr/bin/env bash
# Lab c1-b2 — Điều hướng hệ thống tệp
# Cách dùng: bash lab.sh setup | check | reset

LAB_ID="c1-b2"
LAB_TITLE="Điều hướng hệ thống tệp"
source "$(dirname "${BASH_SOURCE[0]}")/../lib/lab-common.sh"

SRV="$LAB_DIR/server"
FLAG="FLAG{hidden_files_are_not_invisible}"

# _mkfile FILE "dòng mẫu" SỐ_BYTE — tạo file văn bản có kích thước cố định.
_mkfile() { yes "$2" | head -c "$3" > "$1"; }

do_setup() {
  mkdir -p "$SRV"/{etc/ssh,var/log/apache2,home/{alice,bob,carol},tmp,opt/tools}

  # --- etc ---
  printf 'web01\n' > "$SRV/etc/hostname"
  printf '127.0.0.1 localhost\n10.10.10.5 db01\n' > "$SRV/etc/hosts"
  printf 'root:x:0:0:root:/root:/bin/bash\nalice:x:1000:1000::/home/alice:/bin/bash\n' > "$SRV/etc/passwd"
  printf '# m h dom mon dow user command\n* * * * * root /tmp/.cache-update.sh\n' > "$SRV/etc/crontab"
  printf 'PermitRootLogin no\nPasswordAuthentication no\n' > "$SRV/etc/ssh/sshd_config"

  # --- var/log ---
  _mkfile "$SRV/var/log/auth.log" "Dec  9 03:10:01 web01 sshd[811]: Failed password for root from 203.0.113.7 port 51122 ssh2" 12000
  _mkfile "$SRV/var/log/syslog" "Dec  9 03:14:02 web01 systemd[1]: Started Session 4 of user alice." 30000
  _mkfile "$SRV/var/log/kern.log" "Dec  9 00:00:00 web01 kernel: [    0.000000] Linux version 6.1.0-amd64" 8000
  _mkfile "$SRV/var/log/dpkg.log" "2025-12-01 09:00:00 status installed nginx:amd64 1.22.1" 20000
  _mkfile "$SRV/var/log/apache2/access.log" '10.0.0.8 - - [09/Dec/2025:03:00:00 +0700] "GET / HTTP/1.1" 200 512' 15000

  # --- home ---
  printf 'Việc cần làm: cập nhật nginx\n' > "$SRV/home/alice/todo.txt"
  printf 'ls\ncd /tmp\nchmod +x .cache-update.sh\n' > "$SRV/home/bob/.bash_history"
  printf '# ~/.profile\n' > "$SRV/home/bob/.profile"
  printf '# ~/.bashrc\n' > "$SRV/home/bob/.bashrc"
  mkdir -p "$SRV/home/bob/.ssh"
  printf -- '-----BEGIN OPENSSH PRIVATE KEY-----\n(khoá giả lập cho lab)\n-----END OPENSSH PRIVATE KEY-----\n' > "$SRV/home/bob/.ssh/id_ed25519"
  printf 'project-a\nproject-b\n' > "$SRV/home/bob/projects.txt"
  mkdir -p "$SRV/home/carol/.config/.notes"
  printf '%s\n' "$FLAG" > "$SRV/home/carol/.config/.notes/flag.txt"
  printf 'Không có gì ở đây cả :) Tìm kỹ hơn nhé.\n' > "$SRV/home/carol/flag.txt"

  # --- tmp, opt ---
  printf '#!/bin/bash\n# script giả lập cho lab, không làm gì cả\nexit 0\n' > "$SRV/tmp/.cache-update.sh"
  printf 'session-data\n' > "$SRV/tmp/sess_8f2a1"
  printf 'Công cụ nội bộ\n' > "$SRV/opt/tools/README"

  # --- Thời gian sửa cố định (đặt sau cùng, vì ghi file làm đổi mtime thư mục) ---
  touch -d "2024-01-10 08:00" "$SRV/etc/hostname"
  touch -d "2024-11-20 14:30" "$SRV/etc/hosts"
  touch -d "2025-03-02 09:15" "$SRV/etc/passwd"
  touch -d "2025-12-09 03:14" "$SRV/etc/crontab"
  touch -d "2024-05-05 10:00" "$SRV/etc/ssh/sshd_config" "$SRV/etc/ssh"
}

# _path_eq FILE "đường dẫn" — bỏ dấu / ở cuối, hiểu ~ là $HOME.
#   Đường dẫn tuyệt đối trỏ tới cùng một thư mục (qua symlink) cũng tính đúng.
_path_eq() {
  local got
  got="$(ans "$1" | head -n 1)"
  got="${got/#\~/$HOME}"
  while [[ "$got" == */ && "$got" != "/" ]]; do got="${got%/}"; done
  [[ -n "$got" ]] || return 1
  [[ "$got" == "${2%/}" ]] && return 0
  [[ "$got" == /* && -e "$got" && -e "$2" && "$got" -ef "$2" ]]
}

_largest_log() {
  find "$SRV/var/log" -maxdepth 1 -type f -printf '%s %f\n' | sort -nr | head -n 1 | cut -d' ' -f2-
}

_newest_in_etc() {
  find "$SRV/etc" -mindepth 1 -maxdepth 1 -printf '%T@ %f\n' | sort -nr | head -n 1 | cut -d' ' -f2-
}

_hidden_in_bob() {
  find "$SRV/home/bob" -mindepth 1 -maxdepth 1 -name '.*' | wc -l | tr -d ' '
}

do_check() {
  check "Q1: Đường dẫn tuyệt đối của server/var/log" \
    "cd vào thư mục đó rồi dùng pwd; đường dẫn tuyệt đối bắt đầu bằng /" \
    _path_eq q1.txt "$SRV/var/log"

  check "Q2: Đường dẫn tương đối từ home/alice tới var/log" \
    "Lên 2 cấp (../..) rồi đi xuống var/log" \
    _path_eq q2.txt "../../var/log"

  check "Q3: Tên file ẩn trong server/tmp" \
    "ls -la server/tmp; tên file ẩn bắt đầu bằng dấu chấm" \
    ans_eq q3.txt ".cache-update.sh"

  check "Q4: Flag thật của carol" \
    "ls -laR server/home/carol; flag thật nằm trong thư mục ẩn" \
    ans_eq q4.txt "$FLAG"

  check "Q5: File lớn nhất trong server/var/log" \
    "ls -lhS server/var/log; bỏ qua thư mục" \
    ans_eq q5.txt "$(_largest_log)"

  check "Q6: Mục mới sửa nhất trong server/etc" \
    "ls -lt server/etc; mục đầu tiên là mới nhất" \
    ans_eq q6.txt "$(_newest_in_etc)"

  check "Q7: Số mục ẩn trong server/home/bob" \
    "ls -A server/home/bob; đếm các mục bắt đầu bằng dấu chấm" \
    ans_num q7.txt "$(_hidden_in_bob)"

  check "Q8: Thư mục wordlist trên Kali" \
    "Xem bảng FHS trong bài học: nằm dưới /usr/share" \
    _path_eq q8.txt "/usr/share/wordlists"
}

lab_main "$@"
