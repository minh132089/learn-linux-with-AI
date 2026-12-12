#!/usr/bin/env bash
# Lab c2-b1 — Người dùng và nhóm
# Cách dùng: bash lab.sh setup | check | reset

LAB_ID="c2-b1"
LAB_TITLE="Người dùng và nhóm"
source "$(dirname "${BASH_SOURCE[0]}")/../lib/lab-common.sh"

# Số tài khoản có shell đăng nhập thật trong passwd.audit (tính sẵn để đối chiếu)
EXPECT_LOGIN_COUNT=5
SUSPECT_UID0="backupadm"

do_setup() {
  cat > "$LAB_DIR/passwd.audit" <<'EOF'
root:x:0:0:root:/root:/bin/bash
daemon:x:1:1:daemon:/usr/sbin:/usr/sbin/nologin
bin:x:2:2:bin:/bin:/usr/sbin/nologin
sync:x:4:65534:sync:/bin:/bin/sync
www-data:x:33:33:www-data:/var/www:/usr/sbin/nologin
backupadm:x:0:0:backup admin:/root:/bin/bash
alice:x:1001:1001:Alice,,,:/home/alice:/bin/bash
bob:x:1002:1002:Bob,,,:/home/bob:/usr/bin/zsh
svc_scan:x:1003:1003:scanner service:/opt/scan:/usr/sbin/nologin
carol:x:1004:1004:Carol,,,:/home/carol:/bin/sh
EOF

  cat > "$LAB_DIR/group.audit" <<'EOF'
root:x:0:
sudo:x:27:alice,bob
adm:x:4:alice
developers:x:1500:alice,bob,carol
scanner:x:1501:svc_scan
EOF

  cat > "$LAB_DIR/README-LAB.txt" <<'EOF'
Lab c2-b1
- Điều tra passwd.audit và group.audit trong thư mục này.
- Ghi câu trả lời vào answers/q1.txt ... q7.txt.
- Nhiệm vụ 6, 7 tạo user/nhóm thật trên máy (cần sudo). reset sẽ xoá chúng.
EOF
}

_user_in_group() {
  id -nG "$1" 2>/dev/null | tr ' ' '\n' | grep -qx "$2"
}

do_check() {
  check "Q1: Số tài khoản có shell đăng nhập thật" \
    "grep -E ':(/bin/bash|/bin/sh|/usr/bin/zsh)\$' passwd.audit | wc -l" \
    ans_num q1.txt "$EXPECT_LOGIN_COUNT"

  check "Q2: Tài khoản UID 0 bất thường" \
    "awk -F: '\$3==0 {print \$1}' passwd.audit — bỏ root" \
    ans_eq q2.txt "$SUSPECT_UID0"

  check "Q3: Thành viên phụ của nhóm developers" \
    "Lấy trường 4 của dòng developers trong group.audit, tách theo dấu phẩy" \
    ans_set_eq q3.txt $'alice\nbob\ncarol'

  check "Q4: UID của chính bạn" \
    "id -u" \
    ans_num q4.txt "$(id -u)"

  check "Q5: Tên nhóm chính của bạn" \
    "id -gn" \
    ans_eq q5.txt "$(id -gn)"

  if command -v getent >/dev/null 2>&1; then
    check "T6: User labuser1 đã tồn tại" \
      "sudo useradd -m -s /bin/bash labuser1" \
      getent passwd labuser1

    check "T7: labuser1 thuộc nhóm labteam" \
      "sudo groupadd labteam; sudo usermod -aG labteam labuser1" \
      _user_in_group labuser1 labteam
  else
    warn "Máy không có 'getent' (không phải Linux thật?) — bỏ qua T6, T7."
  fi
}

do_reset_extra() {
  command -v getent >/dev/null 2>&1 || return 0
  if getent passwd labuser1 >/dev/null 2>&1; then
    need_sudo "xoá user labuser1 đã tạo trong lab"
    sudo userdel -r labuser1 2>/dev/null
  fi
  if getent group labteam >/dev/null 2>&1; then
    need_sudo "xoá nhóm labteam đã tạo trong lab"
    sudo groupdel labteam 2>/dev/null
  fi
}

lab_main "$@"
