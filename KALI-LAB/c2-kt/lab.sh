#!/usr/bin/env bash
# Lab c2-kt — Kiểm tra tổng hợp Course 2
# Cách dùng: bash lab.sh setup | check | reset

LAB_ID="c2-kt"
LAB_TITLE="Kiểm tra tổng hợp Course 2"
LAB_PASS_PCT=80
source "$(dirname "${BASH_SOURCE[0]}")/../lib/lab-common.sh"

# =====================================================================
#  Các bài: c2-b1, c2-b2, c2-b3, c2-b4, c2-b6.
#  Tình huống: bạn tiếp nhận máy chủ dùng chung của nhóm "devteam".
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

}

# --- Hàm chấm riêng (đáp án tính động, có chặn rỗng) --------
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

}

lab_main "$@"
