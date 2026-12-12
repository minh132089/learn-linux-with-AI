#!/usr/bin/env bash
# Lab c2-b5 — Mật khẩu và hash
# Cách dùng: bash lab.sh setup | check | reset

LAB_ID="c2-b5"
LAB_TITLE="Mật khẩu và hash"
source "$(dirname "${BASH_SOURCE[0]}")/../lib/lab-common.sh"

# Mật khẩu yếu được "gieo" vào hashes.txt (đáp án của nhiệm vụ 5).
WEAK_PWS=("password" "123456" "iloveyou")

do_setup() {
  need_cmd openssl || { err "Cần openssl để tạo hash lab."; exit 1; }

  # Sinh hashes.txt dạng user:hash (SHA-512-crypt).
  : > "$LAB_DIR/hashes.txt"
  local i=1 pw
  for pw in "${WEAK_PWS[@]}"; do
    local h
    h="$(openssl passwd -6 -salt "salt$i" "$pw")"
    printf 'user%d:%s\n' "$i" "$h" >> "$LAB_DIR/hashes.txt"
    i=$((i + 1))
  done
  # Một tài khoản mật khẩu MẠNH (không nằm trong wordlist) để minh hoạ.
  local strong
  strong="$(openssl passwd -6 -salt "saltZ" 'Tr0ub4dour&3-xkcd!')"
  printf 'user4:%s\n' "$strong" >> "$LAB_DIR/hashes.txt"

  # Wordlist nhỏ: chứa 3 mật khẩu yếu + vài mồi nhử.
  cat > "$LAB_DIR/wordlist.txt" <<'EOF'
qwerty
letmein
password
dragon
123456
monkey
iloveyou
football
admin
sunshine
EOF

  # Vài hash mẫu để nhận diện thuật toán.
  cat > "$LAB_DIR/samples.txt" <<'EOF'
# Nhận diện thuật toán qua tiền tố:
$1$abcd$XxxxxxxxxxxxxxxxxxxxX.      # mẫu loại 1
$5$efgh$YyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyyY   # mẫu loại 2
$6$ijkl$Zzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzzz0  # mẫu loại 3
$y$j9T$mnop$Wwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwww   # mẫu loại 4
EOF

  cat > "$LAB_DIR/README-LAB.txt" <<'EOF'
Lab c2-b5: cd vào thư mục này.
- hashes.txt: user:hash (do lab tự sinh). Phá bằng: john --wordlist=wordlist.txt hashes.txt
- Trả lời lý thuyết ghi answers/q1.txt..q6.txt, hash tự tạo ghi q4.txt, mật khẩu khôi phục ghi q5.txt.
EOF
}

do_check() {
  check "Q1: Thuật toán của tiền tố \$6\$" \
    "Họ SHA-512 (sha512crypt)" \
    ans_has q1.txt 'sha.?-?512'

  check "Q2: Tiền tố của yescrypt" \
    "Ba ký tự dạng \$y\$" \
    ans_has q2.txt 'y\$'

  check "Q3: Số trường của /etc/shadow" \
    "Đếm dấu ':' + 1" \
    ans_num q3.txt 9

  if command -v openssl >/dev/null 2>&1; then
    check "Q4: Hash SHA-512-crypt của 'kali' với salt 'labsalt'" \
      "openssl passwd -6 -salt labsalt kali" \
      ans_eq q4.txt "$(openssl passwd -6 -salt labsalt kali)"
  else
    warn "Máy không có openssl — bỏ qua Q4."
  fi

  check "Q5: Các mật khẩu yếu khôi phục được" \
    "john --wordlist=wordlist.txt hashes.txt; rồi john --show hashes.txt" \
    ans_set_eq q5.txt "$(printf '%s\n' "${WEAK_PWS[@]}")"

  check "Q6: Lý do cần chính sách mật khẩu mạnh" \
    "Nhắc tới tấn công từ điển / brute-force / mật khẩu yếu bị khôi phục nhanh" \
    _q6_valid
}

_q6_valid() {
  ans_has q6.txt 'tu dien|từ điển|dictionary|brute|wordlist|yếu|yeu|đoán|doan|dài|dai'
}

lab_main "$@"
