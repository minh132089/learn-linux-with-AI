#!/usr/bin/env bash
# Lab c2-b4 — sudo và đặc quyền
# Cách dùng: bash lab.sh setup | check | reset

LAB_ID="c2-b4"
LAB_TITLE="sudo và đặc quyền"
source "$(dirname "${BASH_SOURCE[0]}")/../lib/lab-common.sh"

do_setup() {
  # 4 đoạn sudoers để học viên đánh giá. A và C là quá rộng.
  cat > "$LAB_DIR/snippets.txt" <<'EOF'
# Đọc 4 đoạn cấu hình sudoers dưới đây và đánh giá đoạn nào QUÁ RỘNG.

# [A]
alice   ALL=(ALL) NOPASSWD: ALL

# [B]
bob     ALL=(root) /usr/bin/systemctl restart nginx

# [C]
carol   ALL=(root) NOPASSWD: /usr/bin/vim

# [D]
dan     ALL=(root) /usr/bin/systemctl status ssh
EOF

  cat > "$LAB_DIR/README-LAB.txt" <<'EOF'
Lab c2-b4: cd vào thư mục này.
- Đọc snippets.txt, ghi nhãn các đoạn quá rộng vào answers/q2.txt (mỗi nhãn một dòng).
- Viết quy tắc least-privilege vào answers/least-privilege.sudoers.
- KHÔNG chép đoạn nào vào /etc/sudoers.d/ thật.
EOF
}

_in_sudo_group() { id -nG 2>/dev/null | tr ' ' '\n' | grep -qx sudo; }

do_check() {
  local expect_sudo="no"
  _in_sudo_group && expect_sudo="yes"
  check "Q1: Bạn có thuộc nhóm sudo không (yes/no)" \
    "id -nG rồi tìm chữ 'sudo'" \
    ans_eq_ci q1.txt "$expect_sudo"

  check "Q2: Nhận diện các đoạn sudoers quá rộng" \
    "A = NOPASSWD: ALL; C = cho chạy vim (editor) dưới root" \
    ans_set_eq q2.txt $'A\nC'

  check "T3a: File least-privilege.sudoers có nhắc labuser1" \
    "Viết quy tắc cho user labuser1" \
    file_has "$ANS_DIR/least-privilege.sudoers" 'labuser1'

  check "T3b: Quy tắc cấp đúng lệnh 'systemctl status ssh'" \
    "labuser1 ALL=(root) /usr/bin/systemctl status ssh" \
    file_has "$ANS_DIR/least-privilege.sudoers" 'systemctl[[:space:]]+status[[:space:]]+ssh'

  if command -v visudo >/dev/null 2>&1; then
    check "T4: Cú pháp sudoers hợp lệ (visudo -cf)" \
      "sudo visudo -cf ~/lab/c2-b4/answers/least-privilege.sudoers" \
      _visudo_ok
  else
    warn "Máy không có 'visudo' — bỏ qua T4 (sẽ chấm được trên Kali thật)."
  fi

  check "Q5: Phân biệt su và sudo (có nhắc 'sudo')" \
    "sudo chạy một lệnh với quyền cao; su chuyển sang shell user khác" \
    ans_has q5.txt 'sudo'
}

_visudo_ok() {
  need_sudo "kiểm tra cú pháp file sudoers của bạn (chỉ kiểm, không cài đặt)"
  sudo visudo -cf "$ANS_DIR/least-privilege.sudoers"
}

lab_main "$@"
