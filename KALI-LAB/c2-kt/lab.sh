#!/usr/bin/env bash
# Lab c2-kt — Kiểm tra tổng hợp Course 2
# Cách dùng: bash lab.sh setup | check | reset

LAB_ID="c2-kt"
LAB_TITLE="Kiểm tra tổng hợp Course 2"
LAB_PASS_PCT=80
source "$(dirname "${BASH_SOURCE[0]}")/../lib/lab-common.sh"

# =====================================================================
#  PHẦN A — các bài thuần Linux: c2-b1, c2-b2, c2-b3, c2-b4, c2-b6.
#  Tình huống: bạn tiếp nhận máy chủ dùng chung của nhóm "devteam".
#  Phần A KHÔNG phụ thuộc Phần B: xoá hai hàm của Phần B và hai dòng
#  gọi chúng thì lab vẫn chạy đúng.
# =====================================================================

DUAN="$LAB_DIR/du-an"              # cây thư mục dự án của nhóm
CRON="$LAB_DIR/cron/bao-tri.sh"    # script giả lập root chạy qua cron

do_setup() {
  # --- c2-b1: bản sao passwd / group để kiểm kê tài khoản ---
  cat > "$LAB_DIR/passwd.sao-luu" <<'EOF'
root:x:0:0:root:/root:/bin/bash
daemon:x:1:1:daemon:/usr/sbin:/usr/sbin/nologin
www-data:x:33:33:www-data:/var/www:/usr/sbin/nologin
sshd:x:105:65534::/run/sshd:/usr/sbin/nologin
backup:x:34:34:backup:/var/backups:/usr/sbin/nologin
toor:x:0:0:toor backdoor:/root:/bin/bash
minh:x:1000:1000:Minh,,,:/home/minh:/bin/bash
lan:x:1001:1001:Lan,,,:/home/lan:/usr/bin/zsh
hoa:x:1002:1002:Hoa,,,:/home/hoa:/bin/bash
eve:x:1003:1003:temp dev:/home/eve:/bin/sh
deploy:x:1004:1004:deploy svc:/opt/deploy:/bin/bash
scanner:x:998:998:scanner:/opt/scanner:/usr/sbin/nologin
EOF

  cat > "$LAB_DIR/group.sao-luu" <<'EOF'
root:x:0:
sudo:x:27:minh,lan
devteam:x:1500:minh,hoa,eve
deploy:x:1501:deploy
www-data:x:33:
EOF

  # --- c2-b2 + c2-b3: cây thư mục dự án ---
  mkdir -p "$DUAN/src" "$DUAN/config" "$DUAN/bin" "$DUAN/nhom-du-an"
  printf 'print("ung dung demo")\n' > "$DUAN/src/app.py"
  printf '[app]\nname=devteam-portal\nport=8080\n' > "$DUAN/config/settings.ini"
  # File bí mật (c2-b2 + grep c1-b5): chứa một khoá riêng, đang để quyền lỏng.
  cat > "$DUAN/config/id_deploy" <<'EOF'
-----BEGIN OPENSSH PRIVATE KEY-----
b3BlbnNzaC1rZXktdjEAAAAA (gia lap, khong phai khoa that)
-----END OPENSSH PRIVATE KEY-----
EOF
  chmod 644 "$DUAN/config/id_deploy"

  # Các binary mô phỏng; một số mang bit đặc biệt.
  local b
  for b in backup-tool report-gen deploy-helper archive oldscan; do
    printf '#!/bin/sh\n# mo phong binary %s\n' "$b" > "$DUAN/bin/$b"
    chmod 755 "$DUAN/bin/$b"
  done
  chmod u+s "$DUAN/bin/backup-tool"   # SUID hợp lệ (có trong baseline)
  chmod g+s "$DUAN/bin/archive"       # SGID hợp lệ (có trong baseline)
  chmod u+s "$DUAN/bin/oldscan"       # SUID LẠ — không có trong baseline

  cat > "$DUAN/baseline.txt" <<'EOF'
backup-tool
archive
EOF

  # Bản chụp quyền thư mục bin/ (hiện vật để chấm trên mọi máy, kể cả khi
  # máy không giữ được bit SUID/SGID như Linux thật).
  cat > "$DUAN/quyen-bin.txt" <<'EOF'
# ls -l du-an/bin (trích từ máy chủ devteam)
-rwsr-xr-x 1 minh devteam 7320 2026-01-02 backup-tool
-rwxr-sr-x 1 minh devteam 6210 2026-01-02 archive
-rwxr-xr-x 1 minh devteam 5120 2026-01-02 report-gen
-rwxr-xr-x 1 deploy deploy 4096 2026-01-02 deploy-helper
-rwsr-xr-x 1 eve devteam 8344 2026-01-02 oldscan
EOF

  # --- c2-b4: bản sao sudoers để đánh giá ---
  cat > "$LAB_DIR/sudoers.sao-luu" <<'EOF'
# Bản sao các quy tắc trong /etc/sudoers.d/ của máy chủ devteam.
# Đọc 5 đoạn A..E, chỉ ra đoạn nào QUÁ RỘNG / nguy hiểm.

# [A]
minh    ALL=(ALL:ALL) ALL

# [B]
hoa     ALL=(root) /usr/bin/systemctl restart nginx

# [C]
lan     ALL=(root) NOPASSWD: /usr/bin/less /var/log/syslog

# [D]
deploy  ALL=(root) /usr/bin/apt update

# [E]
eve     ALL=(root) NOPASSWD: ALL
EOF

  # --- c2-b6 (+ c2-b4): script bảo trì chạy bằng root, có PATH nguy hiểm ---
  mkdir -p "$LAB_DIR/cron"
  cat > "$CRON" <<'EOF'
#!/bin/bash
# bao-tri.sh — giả lập script root chạy mỗi đêm qua cron.
# deploy được phép chạy script này dưới quyền root (xem ghi chú trong lab.md).
PATH=/opt/devteam/bin:/usr/bin:/bin

tar czf /backup/du-an.tgz -C /srv/du-an .
rsync -a /srv/du-an/ /backup/mirror/
echo "Bao tri xong."
EOF
  chmod 755 "$CRON"

  # Bản chụp quyền các thư mục trong PATH của script (hiện vật để chấm).
  cat > "$LAB_DIR/cron/quyen-path.txt" <<'EOF'
# ls -ld các thư mục trong dòng PATH= của bao-tri.sh
drwxrwxrwx 2 deploy deploy 4096 2026-01-02 /opt/devteam/bin
drwxr-xr-x 2 root   root   4096 2026-01-02 /usr/bin
drwxr-xr-x 2 root   root   4096 2026-01-02 /bin
EOF

  cat > "$LAB_DIR/README-LAB.txt" <<'EOF'
Lab c2-kt — Kiểm tra tổng hợp Course 2.
Đọc lab.md và làm từng câu. Ghi câu trả lời vào answers/qN.txt.
Hiện vật: passwd.sao-luu, group.sao-luu, du-an/, sudoers.sao-luu, cron/.
EOF

  setup_bao_mat
}

# --- Hàm chấm riêng của Phần A (đáp án tính động, có chặn rỗng) --------
_q1_login_count() {
  local n
  n="$(grep -Ec ':(/bin/bash|/bin/sh|/usr/bin/zsh)$' "$LAB_DIR/passwd.sao-luu")"
  [[ "$n" -gt 0 ]] && ans_num q1.txt "$n"
}

_q2_uid0() {
  local s
  s="$(awk -F: '$3==0 && $1!="root"{print $1}' "$LAB_DIR/passwd.sao-luu" | head -n1)"
  [[ -n "$s" ]] && ans_eq q2.txt "$s"
}

_q3_devteam() {
  local exp
  exp="$(awk -F: '$1=="devteam"{print $4}' "$LAB_DIR/group.sao-luu" | tr ',' '\n' | sed '/^$/d')"
  [[ -n "$exp" ]] && ans_set_eq q3.txt "$exp"
}

_secret_file() { grep -rl -- 'PRIVATE KEY' "$DUAN" 2>/dev/null | head -n1; }

_q5_secret_path() {
  local f rel
  f="$(_secret_file)"; [[ -n "$f" ]] || return 1
  rel="${f#"$DUAN"/}"
  ans_eq q5.txt "$rel"
}

_q6_secret_perm() {
  local f
  f="$(_secret_file)"
  [[ -n "$f" ]] && perm_is "$f" 600
}

_q7_suid_find() {
  local exp
  exp="$(find "$DUAN/bin" -maxdepth 1 -type f -perm /6000 -printf '%f\n' 2>/dev/null \
        | grep -vxF -f "$DUAN/baseline.txt" | head -n1)"
  [[ -n "$exp" ]] && ans_eq q7.txt "$exp"
}

# Kẻ khả nghi theo hiện vật quyen-bin.txt (dòng có 's', không nằm trong baseline).
_suspect_from_artifact() {
  awk '$1 ~ /s/ {print $NF}' "$DUAN/quyen-bin.txt" \
    | grep -vxF -f "$DUAN/baseline.txt" | head -n1
}

_q8_suid_owner() {
  local sus owner
  sus="$(_suspect_from_artifact)"; [[ -n "$sus" ]] || return 1
  owner="$(awk -v n="$sus" '$NF==n{print $3}' "$DUAN/quyen-bin.txt" | head -n1)"
  # Chủ sở hữu phải là một tài khoản có thật trong passwd.sao-luu.
  [[ -n "$owner" ]] || return 1
  grep -qE "^${owner}:" "$LAB_DIR/passwd.sao-luu" || return 1
  ans_eq q8.txt "$owner"
}

_q9_hijack_cmd() {
  local exp
  exp="$(grep -vE '^[[:space:]]*#' "$CRON" \
        | grep -vE '^[[:space:]]*(PATH=|echo|$)' \
        | awk '{print $1}' \
        | grep -E '^(tar|rsync|cp|cat|gzip|find|chmod|chown)$' | head -n1)"
  [[ -n "$exp" ]] && ans_eq_ci q9.txt "$exp"
}

do_check() {
  check "Câu 1 [c2-b1]: Số tài khoản đăng nhập được trong passwd.sao-luu" \
    "Ôn c2-b1 (các trường của passwd, trường shell) và grep/wc" \
    _q1_login_count

  check "Câu 2 [c2-b1]: Tài khoản UID 0 bất thường (ngoài root)" \
    "Ôn c2-b1 (ý nghĩa UID, lọc theo trường bằng awk -F:)" \
    _q2_uid0

  check "Câu 3 [c2-b1]: Thành viên phụ của nhóm devteam" \
    "Ôn c2-b1 (cấu trúc file group)" \
    _q3_devteam

  check "Câu 4 [c2-b2]: Quyền thư mục mới với umask 027 (số)" \
    "Ôn c2-b2 (umask và quyền mặc định)" \
    ans_num q4.txt 750

  check "Câu 5 [c1-b5 + c2-b2]: Đường dẫn file chứa khoá riêng trong du-an/" \
    "Ôn c1-b5 (tìm theo nội dung, đệ quy) và c2-b2" \
    _q5_secret_path

  check "Câu 6 [c1-b5 + c2-b2]: Đã siết quyền file bí mật đó về 600" \
    "Ôn c2-b2 (chmod dạng số, quyền cho file bí mật)" \
    _q6_secret_perm

  check "Câu 7 [c2-b3]: Tên binary SUID/SGID lạ trong du-an/bin (ngoài baseline)" \
    "Ôn c2-b3 (SUID/SGID, find -perm) và so với baseline" \
    _q7_suid_find

  check "Câu 8 [c2-b1 + c2-b3]: Chủ sở hữu của binary lạ đó (một tài khoản trong passwd)" \
    "Ôn c2-b3 (đọc chủ sở hữu) và c2-b1 (UID ↔ tên trong passwd)" \
    _q8_suid_owner

  check "Câu 9 [c2-b4 + c2-b6]: Lệnh đầu tiên trong bao-tri.sh có thể bị chiếm qua PATH" \
    "Ôn c2-b6 (PATH, thứ tự tìm lệnh) và c2-b4" \
    _q9_hijack_cmd

  check "Câu 10 [c2-b4]: Các đoạn sudoers quá rộng trong sudoers.sao-luu" \
    "Ôn c2-b4 (đọc cú pháp sudoers, quyền nào là quá rộng)" \
    ans_set_eq q10.txt $'A\nC\nE'

  check_bao_mat
}

# =====================================================================
#  PHẦN B — c2-b5 (Mật khẩu và hash). Góc nhìn quản trị viên kiểm toán
#  chính sách mật khẩu trên một bản sao /etc/shadow giả lập do lab tạo.
#  Toàn bộ mã của phần này nằm gọn trong hai hàm dưới đây.
# =====================================================================
setup_bao_mat() {
  if ! need_cmd openssl; then
    warn "Không có openssl — bỏ qua Phần B (Phần A vẫn làm bình thường)."
    return 0
  fi
  command -v john >/dev/null 2>&1 || \
    warn "Máy chưa có 'john' — Câu 14 sẽ chấm được khi làm trên Kali (apt install john)."

  local WEAK_PWS=("iloveyou" "qwerty123" "admin2024")

  # Bản sao shadow giả lập: hash do openssl tạo với salt cố định (lặp lại được),
  # kèm tài khoản khoá (!/*) và tài khoản không có mật khẩu.
  local h_root h_minh h_hoa h_legacy h_devops
  h_root="$(openssl passwd -6 -salt rootsalt 'S3rver!root' )"
  h_minh="$(openssl passwd -6 -salt minhsalt 'M1nh-devteam' )"
  h_hoa="$(openssl passwd -6 -salt hoasalt 'H0a-portal' )"
  h_legacy="$(openssl passwd -1 -salt oldsalt 'legacy123' )"   # MD5-crypt ($1$): cũ, yếu
  h_devops="$(openssl passwd -6 -salt labshadow 'DevOps2024' )"

  {
    printf 'root:%s:19800:0:99999:7:::\n' "$h_root"
    printf 'minh:%s:19810:0:99999:7:::\n' "$h_minh"
    # lan dùng yescrypt ($y$ — tiền tố mặc định trên Kali mới; chuỗi minh hoạ).
    printf 'lan:$y$j9T$LabYescryptSaltAAAA$0123456789abcdefLabHashOnlyForDemoZz:19810:0:99999:7:::\n'
    printf 'hoa:%s:19700:0:99999:7:::\n' "$h_hoa"
    printf 'legacy:%s:17500:0:99999:7:::\n' "$h_legacy"
    printf 'devops:%s:19820:0:99999:7:::\n' "$h_devops"
    printf 'guest::18000:0:99999:7:::\n'          # không có mật khẩu
    printf 'deploy:!:19000:0:99999:7:::\n'         # bị khoá
    printf 'backup:*:0:0:99999:7:::\n'             # bị khoá
  } > "$LAB_DIR/shadow.sao-luu"

  # Tập hash yếu để kiểm tra bằng john (user:hash, SHA-512-crypt).
  : > "$LAB_DIR/hash-yeu.txt"
  local i=1 pw
  for pw in "${WEAK_PWS[@]}"; do
    printf 'dev%d:%s\n' "$i" "$(openssl passwd -6 -salt "w$i" "$pw")" >> "$LAB_DIR/hash-yeu.txt"
    i=$((i + 1))
  done
  # Một tài khoản mật khẩu MẠNH (không có trong từ điển) để minh hoạ.
  printf 'dev9:%s\n' "$(openssl passwd -6 -salt wZ 'c0rrect~horse~Battery9')" >> "$LAB_DIR/hash-yeu.txt"

  # Từ điển nhỏ: 3 mật khẩu yếu + mồi nhử.
  cat > "$LAB_DIR/tu-dien.txt" <<'EOF'
password
letmein
iloveyou
dragon
qwerty123
monkey
admin2024
sunshine
football
hunter2
EOF
}

check_bao_mat() {
  [[ -f "$LAB_DIR/shadow.sao-luu" ]] || { warn "Phần B chưa được tạo (thiếu openssl lúc setup)."; return 0; }

  local WEAK_PWS=("iloveyou" "qwerty123" "admin2024")

  _q11_md5_user() {
    local u
    u="$(awk -F: '$2 ~ /^\$1\$/ {print $1}' "$LAB_DIR/shadow.sao-luu" | head -n1)"
    [[ -n "$u" ]] && ans_eq q11.txt "$u"
  }
  _q13_locked() {
    local exp
    exp="$(awk -F: '$2=="" || $2=="!" || $2=="*" {print $1}' "$LAB_DIR/shadow.sao-luu")"
    [[ -n "$exp" ]] && ans_set_eq q13.txt "$exp"
  }

  check "Câu 11 [c2-b5]: Tài khoản dùng thuật toán băm cũ/yếu (tiền tố \$1\$)" \
    "Ôn c2-b5 (nhận diện thuật toán qua tiền tố hash)" \
    _q11_md5_user

  if command -v openssl >/dev/null 2>&1; then
    check "Câu 12 [c2-b5]: Tạo lại hash của 'DevOps2024' (salt labshadow) khớp dòng devops" \
      "Ôn c2-b5 (openssl passwd với đúng thuật toán và salt)" \
      ans_eq q12.txt "$(openssl passwd -6 -salt labshadow 'DevOps2024')"
  else
    warn "Máy không có openssl — bỏ qua Câu 12."
  fi

  check "Câu 13 [c2-b5]: Tài khoản bị khoá (!/*) hoặc không có mật khẩu" \
    "Ôn c2-b5 (ý nghĩa trường mật khẩu trong shadow)" \
    _q13_locked

  check "Câu 14 [c2-b5]: Mật khẩu yếu khôi phục được từ hash-yeu.txt bằng john" \
    "Ôn c2-b5 (john với wordlist, xem kết quả đã khôi phục)" \
    ans_set_eq q14.txt "$(printf '%s\n' "${WEAK_PWS[@]}")"
}

lab_main "$@"
