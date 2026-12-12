#!/usr/bin/env bash
# Lab c4-b6 — Nén, sao lưu và dung lượng đĩa
# Cách dùng: bash lab.sh setup | check | reset

LAB_ID="c4-b6"
LAB_TITLE="Nén, sao lưu và dung lượng đĩa"
source "$(dirname "${BASH_SOURCE[0]}")/../lib/lab-common.sh"

WEB="$LAB_DIR/web"
RECV="$LAB_DIR/nhan-duoc"
OLD_BACKUP="$LAB_DIR/backup/web-2025-11-01.tar.gz"
EXPOSED=(config.php.bak index.php~ backup.tar.gz db.sql.old)

_rand_hex() { od -An -N6 -tx1 /dev/urandom | tr -d ' \n'; }

# _make_zip ZIP DIR — nén DIR (đường dẫn tương đối trong zip) bằng zip, hoặc python nếu không có zip.
_make_zip() {
  local zipf="$1" dir="$2" py
  if command -v zip >/dev/null 2>&1; then
    (cd "$(dirname "$dir")" && zip -qr "$zipf" "$(basename "$dir")")
    return
  fi
  for py in python3 python; do
    if "$py" -c 'import zipfile' >/dev/null 2>&1; then
      (cd "$(dirname "$dir")" && "$py" - "$zipf" "$(basename "$dir")" <<'PY'
import os, sys, zipfile
out, root = sys.argv[1], sys.argv[2]
with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
    for base, _, files in os.walk(root):
        for f in files:
            z.write(os.path.join(base, f))
PY
      )
      return
    fi
  done
  err "Cần lệnh zip (sudo apt install -y zip) hoặc python3 để tạo file zip."
  return 1
}

_setup_disk() {
  local names=(anh nhat-ky tai-lieu video-cu) sizes=(300 700 1100 1500) i j tmp kb
  # Xáo trộn kích thước để thư mục lớn nhất mỗi lần một khác, và không bao giờ hoà nhau
  for ((i = 3; i > 0; i--)); do
    j=$((RANDOM % (i + 1)))
    tmp="${sizes[$i]}"; sizes[$i]="${sizes[$j]}"; sizes[$j]="$tmp"
  done
  for i in "${!names[@]}"; do
    mkdir -p "$LAB_DIR/du-lieu/${names[$i]}"
    kb="${sizes[$i]}"
    head -c $((kb * 1024)) /dev/urandom > "$LAB_DIR/du-lieu/${names[$i]}/data-$i.bin"
    printf 'mô tả %s\n' "${names[$i]}" > "$LAB_DIR/du-lieu/${names[$i]}/README.txt"
  done
}

_setup_web() {
  mkdir -p "$WEB/config" "$LAB_DIR/tmp-build/web/config" "$LAB_DIR/backup"
  local pw_old="Old-$(_rand_hex)" pw_leak="Db-$(_rand_hex)"

  # Bản sao lưu cũ (còn app.conf và một trang đã gỡ)
  printf '<?php echo "Trang chủ"; ?>\n' > "$LAB_DIR/tmp-build/web/index.php"
  printf '[app]\nport=8080\nsecret_key=%s\n' "$(_rand_hex)" > "$LAB_DIR/tmp-build/web/config/app.conf"
  printf '<p>Trang cũ, đã gỡ.</p>\n' > "$LAB_DIR/tmp-build/web/trang-cu.html"
  tar -czf "$OLD_BACKUP" -C "$LAB_DIR/tmp-build" web

  # Thư mục web hiện tại: app.conf đã bị xoá nhầm
  cp "$LAB_DIR/tmp-build/web/index.php" "$WEB/index.php"
  printf '<?php\n$db_user = "web";\n$db_pass = "%s";\n?>\n' "$pw_old" > "$WEB/config.php"
  head -c 2048 /dev/urandom > "$WEB/logo.png"

  # File backup bị bỏ quên trong web root
  cp "$WEB/config.php" "$WEB/config.php.bak"
  printf '<?php echo "Trang chủ (bản cũ)"; ?>\n' > "$WEB/index.php~"
  printf 'INSERT INTO users VALUES (1,"admin","5f4dcc3b5aa765d61d8327deb882cf99");\n' > "$WEB/db.sql.old"
  rm -rf "$LAB_DIR/tmp-build"
  mkdir -p "$LAB_DIR/tmp-build/html"
  printf '<?php\n$db_user = "web";\n$db_pass = "%s";\n?>\n' "$pw_leak" > "$LAB_DIR/tmp-build/html/config.php"
  printf '<?php echo "Trang chủ"; ?>\n' > "$LAB_DIR/tmp-build/html/index.php"
  tar -czf "$WEB/backup.tar.gz" -C "$LAB_DIR/tmp-build" html
  rm -rf "$LAB_DIR/tmp-build"
}

_setup_received() {
  local n=$((RANDOM % 8 + 5)) i
  mkdir -p "$RECV" "$LAB_DIR/tmp-build/goi/scripts" "$LAB_DIR/tmp-build/tai-lieu"
  for ((i = 1; i <= n; i++)); do
    printf 'file %d\n' "$i" > "$LAB_DIR/tmp-build/goi/file-$i.txt"
  done
  printf '#!/bin/sh\necho cai-dat\n' > "$LAB_DIR/tmp-build/goi/scripts/install.sh"
  tar -czf "$RECV/goi-doi-tac.tar.gz" -C "$LAB_DIR/tmp-build" goi

  printf 'FLAG{zip_%s}\n' "$(_rand_hex)" > "$LAB_DIR/tmp-build/tai-lieu/flag.txt"
  printf 'Tài liệu dự án (giả lập)\n' > "$LAB_DIR/tmp-build/tai-lieu/ghi-chu.txt"
  _make_zip "$RECV/tai-lieu.zip" "$LAB_DIR/tmp-build/tai-lieu"
  rm -rf "$LAB_DIR/tmp-build"
}

do_setup() {
  _setup_disk
  _setup_web
  _setup_received
  cat > "$LAB_DIR/README-LAB.txt" <<'EOF'
Lab c4-b6: nén, sao lưu và dung lượng đĩa. Làm theo lab.md.
Câu trả lời ghi vào answers/q1.txt, q2.txt, q3.txt, q5.txt, q6.txt, q7.txt.
EOF
}

# --- Hàm chấm riêng của bài -------------------------------------------
_biggest_dir() { du -s "$LAB_DIR/du-lieu"/* | sort -n | tail -n 1 | sed 's#.*/##'; }

_mount_point() {
  df -P "$LAB_DIR" | awk 'NR == 2 { for (i = 6; i <= NF; i++) printf "%s%s", $i, (i < NF ? " " : "\n") }'
}

_my_backup_ok() {
  local f="$LAB_DIR/sao-luu/web.tar.gz"
  [[ -s "$f" ]] && gzip -t "$f" && tar -tzf "$f" | grep -qE '^(\./)?web/index\.php$'
}

_partner_files() { tar -tzvf "$RECV/goi-doi-tac.tar.gz" | grep -c '^-'; }

_restore_ok() {
  [[ -f "$WEB/config/app.conf" ]] || return 1
  tar -xzOf "$OLD_BACKUP" web/config/app.conf | cmp -s - "$WEB/config/app.conf" &&
    [[ ! -e "$WEB/trang-cu.html" ]]
}

_zip_flag() { unzip -p "$RECV/tai-lieu.zip" tai-lieu/flag.txt 2>/dev/null | tr -d '\r'; }

_exposed_list() { printf '%s\n' "${EXPOSED[@]}"; }

_leak_pw() {
  local f
  for f in "$WEB/backup.tar.gz" "$LAB_DIR/thu-hoi/backup.tar.gz"; do
    if [[ -f "$f" ]]; then
      tar -xzOf "$f" html/config.php 2>/dev/null | sed -n 's/.*db_pass = "\(.*\)";.*/\1/p'
      return
    fi
  done
}

_cleanup_ok() {
  local n
  for n in "${EXPOSED[@]}"; do
    [[ ! -e "$WEB/$n" ]] || return 1
    perm_is "$LAB_DIR/thu-hoi/$n" 600 || return 1
  done
}

# _eq FILE "giá trị" — như ans_eq nhưng đáp án mong đợi không được rỗng.
_eq() { [[ -n "$2" ]] && ans_eq "$1" "$2"; }

do_check() {
  check "NV1a: Thư mục con lớn nhất trong du-lieu/" \
    "du -sh ~/lab/c4-b6/du-lieu/* | sort -h; chỉ ghi tên thư mục" \
    _eq q1.txt "$(_biggest_dir)"

  check "NV1b: Điểm gắn kết (Mounted on) của phân vùng chứa ~/lab" \
    "df -h ~/lab rồi đọc cột cuối" \
    _eq q2.txt "$(_mount_point)"

  check "NV2: Đã tạo sao-luu/web.tar.gz chứa thư mục web/" \
    "cd ~/lab/c4-b6 && mkdir -p sao-luu && tar -czf sao-luu/web.tar.gz web/" \
    _my_backup_ok

  check "NV3: Số file (không tính thư mục) trong goi-doi-tac.tar.gz" \
    "tar -tzvf nhan-duoc/goi-doi-tac.tar.gz; dòng bắt đầu bằng - là file" \
    ans_num q3.txt "$(_partner_files)"

  check "NV4: Đã khôi phục đúng một file web/config/app.conf" \
    "tar -tzf backup/web-2025-11-01.tar.gz rồi tar -xzf ... web/config/app.conf (đứng ở ~/lab/c4-b6)" \
    _restore_ok

  check "NV5: Flag trong tai-lieu.zip" \
    "unzip -l nhan-duoc/tai-lieu.zip rồi unzip -p ... tai-lieu/flag.txt" \
    _eq q5.txt "$(_zip_flag)"

  check "NV6: Các file backup bị lộ trong web/" \
    "find web -type f \\( -name '*.bak' -o -name '*~' -o -name '*.old' -o -name '*.tar.gz' \\) ; mỗi tên một dòng" \
    ans_set_eq q6.txt "$(_exposed_list)"

  check "NV7: Mật khẩu DB trong backup.tar.gz bị lộ" \
    "tar -tzf web/backup.tar.gz rồi tar -xzOf web/backup.tar.gz html/config.php" \
    _eq q7.txt "$(_leak_pw)"

  check "NV8: Đã chuyển 4 file backup sang thu-hoi/ với quyền 600" \
    "mkdir -p thu-hoi && mv web/<file> thu-hoi/ && chmod 600 thu-hoi/*" \
    _cleanup_ok
}

lab_main "$@"
