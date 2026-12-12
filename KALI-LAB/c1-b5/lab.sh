#!/usr/bin/env bash
# Lab c1-b5 — Tìm kiếm file và nội dung
# Cách dùng: bash lab.sh setup | check | reset

LAB_ID="c1-b5"
LAB_TITLE="Tìm kiếm file và nội dung"
source "$(dirname "${BASH_SOURCE[0]}")/../lib/lab-common.sh"

SRV="$LAB_DIR/srv"
WEB="$SRV/var/www/html"
REF="$SRV/.moc-su-co"

do_setup() {
  mkdir -p "$WEB/uploads" "$SRV/etc/app" "$SRV/home/dev" "$SRV/opt/scripts" "$SRV/tmp"

  # --- Web ---
  printf '<?php echo "Trang chủ"; ?>\n' > "$WEB/index.php"
  printf '<?php echo "Liên hệ"; ?>\n' > "$WEB/contact.php"
  printf '<?php\n$db_user = "web";\n$db_password="Lab@2025";\n?>\n' > "$WEB/config.php"
  printf 'JPG giả lập\n' > "$WEB/uploads/avatar1.jpg"
  printf 'PNG giả lập\n' > "$WEB/uploads/avatar2.png"
  printf 'GIF giả lập\n' > "$WEB/uploads/banner.gif"
  printf '<?php /* webshell giả lập cho lab, vô hại */ echo "pwned"; ?>\n' > "$WEB/uploads/.thumb.php"

  # --- Cấu hình ---
  printf '[app]\nport=8080\nadmin_password=changeme\n' > "$SRV/etc/app/app.conf"
  printf '[db]\nhost=10.0.0.5\npassword=OldPass123\n' > "$SRV/etc/app/db.conf.bak"
  printf '[ui]\ntheme=dark\n' > "$SRV/etc/app/settings.ini"

  # --- Home ---
  printf 'Nhớ đổi mật khẩu DB tuần sau\n' > "$SRV/home/dev/notes.txt"
  printf 'API_TOKEN=abc123\nDB_PASSWORD=secret\n' > "$SRV/home/dev/.env"
  yes 'backup-data' | head -c 600000 > "$SRV/home/dev/backup.tar.bak"

  # --- Script ---
  printf '#!/bin/bash\necho "Dọn cache (giả lập)"\n' > "$SRV/opt/scripts/cleanup.sh"
  printf '#!/bin/bash\necho "Báo cáo (giả lập)"\n' > "$SRV/opt/scripts/report.sh"
  chmod 755 "$SRV/opt/scripts/report.sh"
  chmod 777 "$SRV/opt/scripts/cleanup.sh"

  # --- tmp ---
  yes 'INSERT INTO users VALUES (1,"admin","x");' | head -c 1500000 > "$SRV/tmp/dump.sql"
  printf 'sess\n' > "$SRV/tmp/sess_01"

  # --- Thời gian: mọi file cũ, rồi mốc sự cố, rồi 3 file bị sửa sau sự cố ---
  find "$SRV" -type f -exec touch -d "2025-06-01 09:00" {} +
  touch -d "2025-11-01 00:00" "$REF"
  touch -d "2025-11-03 02:13" "$WEB/uploads/.thumb.php" "$SRV/opt/scripts/cleanup.sh" "$SRV/etc/app/app.conf"
}

_names() { sed 's#.*/##'; }   # đường dẫn → chỉ tên file

# _eq FILE "giá trị" — như ans_eq nhưng đáp án mong đợi không được rỗng.
_eq() { [[ -n "$2" ]] && ans_eq "$1" "$2"; }

do_check() {
  check "Q1: Số file .php trong srv/" \
    "find srv -type f -name \"*.php\" | wc -l (find thấy cả file ẩn)" \
    ans_num q1.txt "$(find "$SRV" -type f -name '*.php' | wc -l | tr -d ' ')"

  check "Q2: File lớn hơn 1 MB" \
    "find srv -type f -size +1M -printf '%f\\n'" \
    _eq q2.txt "$(find "$SRV" -type f -size +1M | _names)"

  check "Q3: Các file bị sửa sau mốc sự cố" \
    "find srv -type f -newer srv/.moc-su-co; ghi mỗi tên một dòng" \
    ans_set_eq q3.txt "$(find "$SRV" -type f -newer "$REF" | _names)"

  check "Q4: Script mà ai cũng ghi được" \
    "find srv -type f -perm -o+w" \
    _eq q4.txt "$(find "$SRV" -type f -perm -o+w | _names)"

  check "Q5: Các file .bak" \
    "find srv -type f -name \"*.bak\"; ghi mỗi tên một dòng" \
    ans_set_eq q5.txt "$(find "$SRV" -type f -name '*.bak' | _names)"

  check "Q6: Các file chứa password= (không phân biệt hoa/thường)" \
    "grep -ril \"password=\" srv; chỉ ghi tên file, mỗi tên một dòng" \
    ans_set_eq q6.txt "$(grep -ril 'password=' "$SRV" | _names)"

  check "Q7: Đường dẫn của nmap trên Kali" \
    "which -p nmap (zsh) hoặc whereis nmap" \
    ans_has q7.txt '^(/usr)?/bin/nmap$'

  check "Q8: File PHP nấp trong uploads/" \
    "find srv/var/www/html/uploads -name \"*.php\"" \
    _eq q8.txt "$(find "$WEB/uploads" -type f -name '*.php' | _names)"
}

lab_main "$@"
