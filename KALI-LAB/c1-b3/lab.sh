#!/usr/bin/env bash
# Lab c1-b3 — Thao tác file và thư mục
# Cách dùng: bash lab.sh setup | check | reset

LAB_ID="c1-b3"
LAB_TITLE="Thao tác file và thư mục"
source "$(dirname "${BASH_SOURCE[0]}")/../lib/lab-common.sh"

ENG="$LAB_DIR/engagement"
INBOX="$LAB_DIR/inbox"
TPL="$LAB_DIR/templates/report-template"
TRASH="$LAB_DIR/trash"

do_setup() {
  mkdir -p "$INBOX" "$TPL/sections" "$TRASH"

  local f
  for f in scan-10.0.0.1.nmap scan-10.0.0.2.nmap scan-10.0.0.5.xml; do
    printf '# Nmap scan report (giả lập) — %s\n22/tcp open ssh\n80/tcp open http\n' "$f" > "$INBOX/$f"
  done
  printf '/admin (Status: 301)\n/backup (Status: 200)\n' > "$INBOX/gobuster-web.txt"
  printf '+ Server: Apache/2.4.41 (Ubuntu)\n' > "$INBOX/nikto-web.txt"
  printf 'admin\nbackup\nsupport\n' > "$INBOX/users.txt"
  printf 'admin:5f4dcc3b5aa765d61d8327deb882cf99\n' > "$INBOX/hashes.txt"
  printf 'PNG giả lập: trang đăng nhập\n' > "$INBOX/screenshot-login.png"
  printf 'PNG giả lập: trang quản trị\n' > "$INBOX/screenshot-admin.png"
  printf '# Ghi chú recon\nMục tiêu: 10.0.0.0/24\nMARKER-c1b3-notes\n' > "$INBOX/notes.md"
  printf '# Bản nháp báo cáo (đừng xoá)\nMARKER-c1b3-draft\n' > "$INBOX/draft-report.md"

  printf '# Báo cáo kiểm thử xâm nhập\n' > "$TPL/report.md"
  printf '## 1. Tóm tắt\n' > "$TPL/sections/01-tom-tat.md"
  printf '## 2. Các phát hiện\n' > "$TPL/sections/02-phat-hien.md"

  for f in 1 2 3 4 5; do
    printf 'log tạm số %s\n' "$f" > "$TRASH/tmp-$f.log"
  done
  printf 'File quan trọng, đừng xoá\n' > "$TRASH/keep.log"
}

# _count DIR "mẫu" — số file (không đệ quy) trong DIR khớp mẫu.
_count() { find "$1" -maxdepth 1 -type f -name "$2" 2>/dev/null | wc -l | tr -d ' '; }

_dirs_ok() {
  local d
  for d in recon scans/nmap scans/web loot report; do
    [[ -d "$ENG/$d" ]] || return 1
  done
}

_nmap_ok() {
  [[ "$(_count "$ENG/scans/nmap" 'scan-*')" == 3 && "$(_count "$INBOX" 'scan-*')" == 0 ]]
}

_web_ok() {
  [[ "$(_count "$ENG/scans/web" '*-web.txt')" == 2 && "$(_count "$INBOX" '*-web.txt')" == 0 ]]
}

_loot_ok() {
  [[ -f "$ENG/loot/users.txt" && -f "$ENG/loot/hashes.txt" ]] &&
    [[ ! -e "$INBOX/users.txt" && ! -e "$INBOX/hashes.txt" ]]
}

_png_ok() {
  [[ "$(_count "$ENG/report" '*.png')" == 2 && "$(_count "$INBOX" '*.png')" == 0 ]]
}

_rename_ok() {
  file_has "$ENG/recon/ghi-chu.md" 'MARKER-c1b3-notes' && [[ ! -e "$INBOX/notes.md" ]]
}

_copy_ok() {
  [[ -f "$TPL/report.md" && -d "$ENG/report/template" ]] &&
    diff -r "$TPL" "$ENG/report/template"
}

_link_ok() {
  # -ef: hai đường dẫn trỏ tới cùng một thư mục (test tự đi theo symlink).
  [[ -L "$LAB_DIR/current" && -d "$ENG" && "$LAB_DIR/current" -ef "$ENG" ]]
}

_trash_ok() {
  [[ "$(_count "$TRASH" 'tmp-*.log')" == 0 && -f "$TRASH/keep.log" ]]
}

_draft_ok() { file_has "$INBOX/draft-report.md" 'MARKER-c1b3-draft'; }

do_check() {
  check "Q1: Lệnh mkdir dùng -p và brace expansion" \
    "Ghi lại lệnh vào answers/q1.txt; lệnh cần có 'mkdir -p' và dấu { }" \
    ans_has q1.txt 'mkdir .*-p.*\{.*,.*\}'

  check "Nhiệm vụ 1: Đủ 5 thư mục trong engagement/" \
    "Cần: recon, scans/nmap, scans/web, loot, report" \
    _dirs_ok

  check "Nhiệm vụ 2: 3 file nmap đã vào scans/nmap/" \
    "mv inbox/*.nmap inbox/*.xml engagement/scans/nmap/" \
    _nmap_ok

  check "Nhiệm vụ 3: 2 file *-web.txt đã vào scans/web/" \
    "Dùng mẫu *-web.txt" \
    _web_ok

  check "Nhiệm vụ 4a: users.txt và hashes.txt đã vào loot/" \
    "mv inbox/users.txt inbox/hashes.txt engagement/loot/" \
    _loot_ok

  check "Nhiệm vụ 4b: 2 ảnh .png đã vào report/" \
    "Dùng mẫu *.png" \
    _png_ok

  check "Nhiệm vụ 5: notes.md → recon/ghi-chu.md" \
    "mv inbox/notes.md engagement/recon/ghi-chu.md" \
    _rename_ok

  check "Nhiệm vụ 6: Đã sao chép đủ thư mục mẫu, bản gốc còn nguyên" \
    "cp -r templates/report-template engagement/report/template" \
    _copy_ok

  check "Nhiệm vụ 7: Symlink current → engagement" \
    "ln -s ~/lab/c1-b3/engagement ~/lab/c1-b3/current (đích trước, tên link sau)" \
    _link_ok

  check "Nhiệm vụ 8a: Đã xoá hết tmp-*.log, keep.log còn nguyên" \
    "ls trash/tmp-*.log trước, rồi rm trash/tmp-*.log" \
    _trash_ok

  check "Nhiệm vụ 8b: Không xoá nhầm inbox/draft-report.md" \
    "Nếu lỡ xoá, chạy lại: bash lab.sh setup" \
    _draft_ok
}

lab_main "$@"
