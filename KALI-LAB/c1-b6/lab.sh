#!/usr/bin/env bash
# Lab c1-b6 — Trình soạn thảo nano và vim
# Cách dùng: bash lab.sh setup | check | reset

LAB_ID="c1-b6"
LAB_TITLE="Trình soạn thảo nano và vim"
source "$(dirname "${BASH_SOURCE[0]}")/../lib/lab-common.sh"

GOC="$LAB_DIR/.goc"   # bản gốc để so sánh khi chấm

_rand_hex() { od -An -N8 -tx1 /dev/urandom | tr -d ' \n'; }

do_setup() {
  mkdir -p "$GOC"

  # NV2: file cấu hình cần sửa bằng nano
  cat > "$LAB_DIR/app.conf" <<'EOF'
# Cấu hình dịch vụ nội bộ (giả lập)
name=lab-portal
listen=0.0.0.0
port=8080
debug=true
log_level=info
EOF

  # NV3: file cấu hình dài, api_key nằm ở một dòng ngẫu nhiên
  local n=300 pos=$((RANDOM % 250 + 30)) i
  {
    for ((i = 1; i <= n; i++)); do
      if ((i == pos)); then
        printf 'api_key=%s\n' "$(_rand_hex)"
      else
        printf 'option_%03d=value_%d\n' "$i" "$((RANDOM % 1000))"
      fi
    done
  } > "$LAB_DIR/cau-hinh-dai.conf"

  # NV4: nhật ký dài, một dòng ALERT ở vị trí ngẫu nhiên
  local alert=$((RANDOM % 350 + 40))
  {
    for ((i = 1; i <= 400; i++)); do
      if ((i == alert)); then
        printf 'ALERT: dang nhap root tu 10.10.%d.%d\n' "$((RANDOM % 255))" "$((RANDOM % 255))"
      else
        printf 'INFO: kiem tra dinh ky lan %d ok\n' "$i"
      fi
    done
  } > "$LAB_DIR/nhat-ky.txt"

  # NV5: danh sách mục tiêu dùng http://
  {
    for ((i = 1; i <= 15 + RANDOM % 10; i++)); do
      printf 'http://app%d.lab.local/login\n' "$i"
    done
  } > "$LAB_DIR/targets.txt"
  cp "$LAB_DIR/targets.txt" "$GOC/targets.txt"

  # NV6: danh sách tài khoản, vài tài khoản tạm thời cần xoá
  {
    local names=(an binh chi dung giang hoa khoa lan minh nam)
    for i in "${!names[@]}"; do
      if ((RANDOM % 3 == 0)); then
        printf '%s:tam-thoi\n' "${names[$i]}"
      else
        printf '%s:chinh-thuc\n' "${names[$i]}"
      fi
    done
    printf 'test:tam-thoi\n'
  } > "$LAB_DIR/users.txt"
  cp "$LAB_DIR/users.txt" "$GOC/users.txt"

  cat > "$LAB_DIR/README-LAB.txt" <<'EOF'
Lab c1-b6: luyện nano và vim. Sửa các file trong thư mục này theo lab.md.
Câu trả lời dạng chữ ghi vào answers/q3.txt, q4.txt, q7.txt.
EOF
}

# --- Hàm chấm riêng của bài -------------------------------------------
_note_ok() {
  local f="$LAB_DIR/ghi-chu.txt"
  file_has "$f" '^muc-tieu: 127\.0\.0\.1[[:space:]]*$' &&
    file_has "$f" "^nguoi-lam: $(whoami)[[:space:]]*\$"
}

_conf_ok() {
  local f="$LAB_DIR/app.conf"
  file_has "$f" '^debug=false[[:space:]]*$' &&
    not file_has "$f" '^debug=true' &&
    file_has "$f" '^listen=127\.0\.0\.1[[:space:]]*$' &&
    file_has "$f" '^port=8080' && file_has "$f" '^name=lab-portal'
}

_api_key() { sed -n 's/^api_key=//p' "$LAB_DIR/cau-hinh-dai.conf" | tr -d '\r'; }
_alert_line() { grep -n '^ALERT' "$LAB_DIR/nhat-ky.txt" | cut -d: -f1; }

_targets_ok() {
  [[ -f "$LAB_DIR/targets.txt" ]] || return 1
  [[ "$(tr -d '\r' < "$LAB_DIR/targets.txt")" == "$(sed 's#http://#https://#g' "$GOC/targets.txt")" ]]
}

_users_ok() {
  [[ -f "$LAB_DIR/users.txt" ]] || return 1
  [[ "$(tr -d '\r' < "$LAB_DIR/users.txt")" == "$(grep -v 'tam-thoi' "$GOC/users.txt")" ]]
}

_editor_set() {
  local f
  for f in "$HOME/.zshrc" "$HOME/.bashrc"; do
    file_has "$f" '^[[:space:]]*export[[:space:]]+(EDITOR|VISUAL)=["'\'']?[^[:space:]]+' && return 0
  done
  return 1
}

# _eq FILE "giá trị" — như ans_eq nhưng đáp án mong đợi không được rỗng.
_eq() { [[ -n "$2" ]] && ans_eq "$1" "$2"; }

do_check() {
  check "NV1: ghi-chu.txt tạo bằng nano có đủ 2 dòng" \
    "nano ~/lab/c1-b6/ghi-chu.txt; dòng 1 'muc-tieu: 127.0.0.1', dòng 2 'nguoi-lam: <kết quả whoami>'" \
    _note_ok

  check "NV2: app.conf đã tắt debug và chỉ nghe 127.0.0.1" \
    "Sửa đúng 2 dòng debug= và listen=, giữ nguyên các dòng khác; lưu bằng Ctrl+O" \
    _conf_ok

  check "NV3: Giá trị api_key trong cau-hinh-dai.conf" \
    "nano: Ctrl+W rồi gõ api_key; chỉ ghi phần sau dấu =" \
    _eq q3.txt "$(_api_key)"

  check "NV4: Số dòng chứa ALERT trong nhat-ky.txt" \
    "vim: :set number rồi /ALERT; ghi số dòng ở cột trái" \
    ans_num q4.txt "$(_alert_line)"

  check "NV5: targets.txt đã đổi hết http:// thành https://" \
    "vim: :%s#http://#https://#g rồi :wq (không sửa gì khác)" \
    _targets_ok

  check "NV6: users.txt đã xoá mọi dòng tam-thoi" \
    "vim: :g/tam-thoi/d rồi :wq, hoặc đặt con trỏ từng dòng và bấm dd" \
    _users_ok

  check "NV7: Lệnh thoát vim không lưu" \
    "Bắt đầu bằng dấu hai chấm, có chữ q và dấu chấm than" \
    ans_has q7.txt '^:q!$'

  check "NV8: Đã đặt export EDITOR (hoặc VISUAL) trong ~/.zshrc" \
    "echo 'export EDITOR=nano' >> ~/.zshrc  rồi  source ~/.zshrc" \
    _editor_set
}

lab_main "$@"
