#!/usr/bin/env bash
# Lab c1-b1 — Làm quen Kali và terminal
# Cách dùng: bash lab.sh setup | check | reset

LAB_ID="c1-b1"
LAB_TITLE="Làm quen Kali và terminal"
source "$(dirname "${BASH_SOURCE[0]}")/../lib/lab-common.sh"

LONG_DIR="thu-muc-co-ten-rat-rat-dai-de-ban-luyen-phim-tab-cho-quen-tay"
FLAG="FLAG{tab_completion_saves_time}"

do_setup() {
  mkdir -p "$LAB_DIR/$LONG_DIR"
  printf '%s\n' "$FLAG" > "$LAB_DIR/$LONG_DIR/flag.txt"
  cat > "$LAB_DIR/README-LAB.txt" <<'EOF'
Lab c1-b1: mỗi câu trả lời ghi vào một file trong answers/ (q1.txt ... q7.txt).
Ví dụ: whoami > ~/lab/c1-b1/answers/q1.txt
EOF
}

_os_version_id() {
  ( . /etc/os-release 2>/dev/null && printf '%s\n' "${VERSION_ID:-}" )
}

do_check() {
  check "Q1: Tên user hiện tại" \
    "Dùng lệnh whoami" \
    ans_eq q1.txt "$(whoami)"

  check "Q2: Phiên bản kernel" \
    "uname -r chỉ in phiên bản kernel" \
    ans_eq q2.txt "$(uname -r)"

  local vid
  vid="$(_os_version_id)"
  if [[ -n "$vid" ]]; then
    check "Q3: VERSION_ID của hệ điều hành" \
      "Đọc /etc/os-release, chỉ ghi giá trị, bỏ dấu ngoặc kép" \
      ans_eq q3.txt "$vid"
  else
    warn "Máy không có VERSION_ID trong /etc/os-release, bỏ qua Q3."
  fi

  check "Q4: Tên shell mặc định" \
    "echo \$SHELL rồi lấy phần cuối đường dẫn (vd: /usr/bin/zsh → zsh)" \
    ans_eq_ci q4.txt "$(basename "${SHELL:-bash}")"

  check "Q5: Tuỳ chọn ls sắp xếp theo thời gian sửa đổi" \
    "Tìm 'modification' trong man ls; đáp án là một tuỳ chọn một chữ cái" \
    ans_has q5.txt '^-?t$'

  check "Q6: Flag trong thư mục tên dài" \
    "Dùng Tab để hoàn thành tên thư mục, rồi cat flag.txt" \
    ans_eq q6.txt "$FLAG"

  check "Q7: Đường dẫn đầy đủ của lệnh ls" \
    "Trên zsh dùng: which -p ls (which thường sẽ báo alias). Trên bash: type -P ls" \
    ans_has q7.txt '^(/usr)?/bin/ls$'
}

lab_main "$@"
