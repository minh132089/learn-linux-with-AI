#!/usr/bin/env bash
# Lab c6-b6 — Dự án cuối: script audit bảo mật
# Cách dùng: bash lab.sh setup | check | reset

LAB_ID="c6-b6"
LAB_TITLE="Dự án cuối: script audit bảo mật"
source "$(dirname "${BASH_SOURCE[0]}")/../lib/lab-common.sh"

SCRIPT="$LAB_DIR/audit.sh"
REPORT="$LAB_DIR/bao-cao-audit.md"
SECTIONS=(
  "## Tài khoản UID 0"
  "## User có shell đăng nhập"
  "## File SUID/SGID"
  "## File ai cũng ghi được"
  "## Cổng đang lắng nghe"
  "## Cron của user"
)
RUN_CODE=1

do_setup() {
  local s="$LAB_DIR/scan"
  mkdir -p "$LAB_DIR/mock" "$s/bin" "$s/tools" "$s/etc" "$s/www"

  cat > "$LAB_DIR/mock/passwd" <<'EOF'
root:x:0:0:root:/root:/usr/bin/zsh
daemon:x:1:1:daemon:/usr/sbin:/usr/sbin/nologin
bin:x:2:2:bin:/bin:/usr/sbin/nologin
sys:x:3:3:sys:/dev:/usr/sbin/nologin
sync:x:4:65534:sync:/bin:/bin/sync
www-data:x:33:33:www-data:/var/www:/usr/sbin/nologin
nobody:x:65534:65534:nobody:/nonexistent:/usr/sbin/nologin
sshd:x:105:65534::/run/sshd:/usr/sbin/nologin
postgres:x:120:128:PostgreSQL administrator,,,:/var/lib/postgresql:/bin/false
kali:x:1000:1000:Kali,,,:/home/kali:/usr/bin/zsh
dev:x:1001:1001:Developer:/home/dev:/bin/sh
sysupdate:x:0:0::/tmp/.cache:/bin/bash
EOF

  # File bình thường
  printf 'Thư mục mẫu cho lab audit.\n' > "$s/readme.txt"
  printf '#!/bin/sh\nfind /tmp -mtime +7 -delete\n' > "$s/bin/cleanup.sh"
  printf 'Ghi chú vận hành.\n' > "$s/tools/notes.txt"
  printf 'db_host=127.0.0.1\n' > "$s/etc/app.conf.bak"
  printf '<h1>Intranet</h1>\n' > "$s/www/index.html"
  chmod 644 "$s/readme.txt" "$s/tools/notes.txt" "$s/etc/app.conf.bak" "$s/www/index.html"
  chmod 755 "$s/bin/cleanup.sh"

  # "Bằng chứng" cần phát hiện
  printf '#!/bin/sh\n/bin/sh -p\n' > "$s/bin/backup-helper"
  chmod 4755 "$s/bin/backup-helper"
  printf '#!/bin/sh\necho "report"\n' > "$s/tools/report-gen"
  chmod 2755 "$s/tools/report-gen"
  printf 'db_host=127.0.0.1\ndb_pass=Summer2024!\n' > "$s/etc/app.conf"
  chmod 666 "$s/etc/app.conf"

  cat > "$LAB_DIR/README-LAB.txt" <<'EOF'
Lab c6-b6: viết ~/lab/c6-b6/audit.sh, chạy: ./audit.sh mock/passwd scan
Script phải ghi báo cáo vào bao-cao-audit.md (thư mục hiện tại) với đủ 6 mục.
EOF
}

# _section "## Tiêu đề" [file] — in các dòng không trống thuộc một mục của báo cáo.
_section() {
  local f="${2:-$REPORT}"
  [[ -f "$f" ]] || return 1
  awk -v h="$1" '
    { sub(/\r$/, ""); sub(/[ \t]+$/, "") }
    $0 == h { on = 1; next }
    /^## / { on = 0 }
    on && NF { print }' "$f"
}

# _run_audit THƯ-MỤC-CHẠY FILE-PASSWD — chạy audit.sh của học viên.
_run_audit() {
  [[ -f "$SCRIPT" ]] || return 1
  (cd "$1" && rm -f bao-cao-audit.md &&
    timeout 60 bash "$SCRIPT" "$2" "$LAB_DIR/scan" >/dev/null 2>&1 </dev/null)
}

_shebang_exec() {
  [[ -x "$SCRIPT" ]] && head -n 1 "$SCRIPT" | grep -qE '^#!.*(bash|sh)'
}

_run_ok() {
  [[ "$RUN_CODE" == 0 && -s "$REPORT" ]]
}

_all_sections() {
  local s
  [[ -f "$REPORT" ]] || return 1
  for s in "${SECTIONS[@]}"; do
    [[ -n "$(_section "$s")" ]] || return 1
  done
}

# _sec_has "## Tiêu đề" từ... — mục chứa mọi từ (so khớp cả từ).
_sec_has() {
  local sec="$1" w content
  shift
  content="$(_section "$sec")" || return 1
  for w in "$@"; do
    grep -qw -- "$w" <<<"$content" || return 1
  done
}

# _sec_lacks "## Tiêu đề" chuỗi... — mục không chứa chuỗi nào trong danh sách.
_sec_lacks() {
  local sec="$1" w content
  shift
  content="$(_section "$sec")" || return 1
  for w in "$@"; do
    grep -qF -- "$w" <<<"$content" && return 1
  done
  return 0
}

_uid0_ok() {
  _sec_has "${SECTIONS[0]}" root sysupdate && _sec_lacks "${SECTIONS[0]}" kali dev
}

_shell_ok() {
  _sec_has "${SECTIONS[1]}" root kali dev sysupdate &&
    _sec_lacks "${SECTIONS[1]}" www-data nobody daemon postgres sshd sync
}

_suid_ok() {
  _sec_has "${SECTIONS[2]}" backup-helper report-gen &&
    _sec_lacks "${SECTIONS[2]}" cleanup.sh readme.txt
}

_writable_ok() {
  _sec_has "${SECTIONS[3]}" app.conf &&
    _sec_lacks "${SECTIONS[3]}" app.conf.bak readme.txt index.html backup-helper
}

# Chạy với một file passwd khác để chắc script không ghi cứng kết quả.
_not_hardcoded() {
  local alt="$LAB_DIR/.check-alt" r
  rm -rf "$alt"
  mkdir -p "$alt"
  cat > "$alt/passwd" <<'EOF'
root:x:0:0:root:/root:/bin/bash
svc:x:999:999::/opt/svc:/usr/sbin/nologin
alice:x:1002:1002::/home/alice:/bin/bash
backdoor:x:0:0::/dev/shm:/bin/sh
EOF
  _run_audit "$alt" "$alt/passwd" || return 1
  r="$alt/bao-cao-audit.md"
  _section "${SECTIONS[0]}" "$r" | grep -qw backdoor &&
    ! _section "${SECTIONS[0]}" "$r" | grep -qw sysupdate &&
    _section "${SECTIONS[1]}" "$r" | grep -qw alice &&
    ! _section "${SECTIONS[1]}" "$r" | grep -qw svc
}

do_check() {
  _run_audit "$LAB_DIR" "$LAB_DIR/mock/passwd"
  RUN_CODE=$?

  check "audit.sh có shebang và quyền thực thi" \
    "Dòng 1: #!/usr/bin/env bash; rồi chmod +x ~/lab/c6-b6/audit.sh" \
    _shebang_exec

  check "Chạy ./audit.sh mock/passwd scan thành công và tạo bao-cao-audit.md" \
    "Script phải thoát mã 0 và tự ghi báo cáo vào bao-cao-audit.md ở thư mục hiện tại (dùng { ... } > \"\$OUT\")" \
    _run_ok

  check "Báo cáo đủ 6 mục đúng tên, mục nào cũng có nội dung" \
    "Copy tiêu đề từ lab.md; mục không có kết quả phải ghi '(không có)'" \
    _all_sections

  check "Mục UID 0: phát hiện tài khoản lạ ngoài root" \
    "awk -F: '\$3 == 0 { print \$1 }' \"\$PASSWD_FILE\": UID là cột 3" \
    _uid0_ok

  check "Mục shell đăng nhập: đúng tài khoản, không lẫn tài khoản nologin/false/sync" \
    "Lọc cột 7 bằng: \$7 !~ /(nologin|false|sync)\$/" \
    _shell_ok

  check "Mục SUID/SGID: phát hiện cả file SUID và file SGID" \
    "find \"\$SCAN_DIR\" -type f \\( -perm -4000 -o -perm -2000 \\)" \
    _suid_ok

  check "Mục file ai cũng ghi được: phát hiện đúng, không báo nhầm" \
    "find \"\$SCAN_DIR\" -type f -perm -0002 (chỉ file mà others có quyền ghi)" \
    _writable_ok

  check "Không ghi cứng: với file passwd khác vẫn phát hiện đúng" \
    "Mọi hàm phải đọc từ \"\$PASSWD_FILE\" / \"\$SCAN_DIR\", không ghi cứng tên tài khoản hay đường dẫn" \
    _not_hardcoded
}

lab_main "$@"
