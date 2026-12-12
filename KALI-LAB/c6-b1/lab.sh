#!/usr/bin/env bash
# Lab c6-b1 — Bash cơ bản: biến, điều kiện, tham số
# Cách dùng: bash lab.sh setup | check | reset

LAB_ID="c6-b1"
LAB_TITLE="Bash cơ bản: biến, điều kiện, tham số"
source "$(dirname "${BASH_SOURCE[0]}")/../lib/lab-common.sh"

SCRIPT="$LAB_DIR/thong-tin-file.sh"
TEST_DIR="$LAB_DIR/test"

do_setup() {
  mkdir -p "$TEST_DIR/thu-muc-mau"
  printf 'LHOST=10.10.14.5\nLPORT=4444\n' > "$TEST_DIR/muc-tieu.conf"
  chmod 640 "$TEST_DIR/muc-tieu.conf"
  printf 'Báo cáo pentest nội bộ, chỉ trưởng nhóm được đọc.\n' > "$TEST_DIR/bao cao.txt"
  chmod 600 "$TEST_DIR/bao cao.txt"
  cat > "$LAB_DIR/README-LAB.txt" <<'EOF'
Lab c6-b1: viết script ~/lab/c6-b1/thong-tin-file.sh theo yêu cầu trong lab.md.
Thư mục test/ chứa file và thư mục mẫu để thử script.
Câu trả lời dạng chữ ghi vào answers/ (q1.txt).
EOF
}

# Dòng 1 của script là shebang gọi bash hoặc sh.
_has_shebang() {
  [[ -f "$SCRIPT" ]] && head -n 1 "$SCRIPT" | grep -qE '^#!.*(bash|sh)'
}

# _run_case MÃ_MONG_ĐỢI "regex hoặc rỗng" [đối số...]
#   Chạy script của học viên, so mã thoát và (nếu có) mẫu trong output.
_run_case() {
  local want="$1" pat="$2" out code
  shift 2
  [[ -f "$SCRIPT" ]] || return 1
  out="$(cd "$LAB_DIR" && timeout 5 bash "$SCRIPT" "$@" 2>&1 </dev/null)"
  code=$?
  [[ "$code" == "$want" ]] || return 1
  if [[ -n "$pat" ]]; then
    grep -qE -- "$pat" <<<"$out"
  fi
}

do_check() {
  local ls_code p1 p2
  ls /khong-co-thu-muc-nay >/dev/null 2>&1
  ls_code=$?

  check "Q1: Mã thoát của ls khi thư mục không tồn tại" \
    "Chạy lệnh ls rồi echo \$? ngay sau đó" \
    ans_num q1.txt "$ls_code"

  check "Script có shebang ở dòng 1" \
    "Dòng đầu tiên phải là #!/usr/bin/env bash, không có dòng trống hay khoảng trắng phía trước" \
    _has_shebang

  check "Script có quyền thực thi" \
    "chmod +x ~/lab/c6-b1/thong-tin-file.sh" \
    test -x "$SCRIPT"

  check "Không có đối số: in hướng dẫn và thoát mã 3" \
    "Kiểm tra [[ \$# -eq 0 ]], echo dòng 'Cách dùng: ...' rồi exit 3" \
    _run_case 3 '.'

  check "Đường dẫn không tồn tại: thoát mã 1" \
    "Dùng [[ ! -e \"\$1\" ]] rồi exit 1" \
    _run_case 1 '' "$TEST_DIR/khong-co-file-nay"

  check "Thư mục: thoát mã 2" \
    "Dùng [[ -d \"\$1\" ]] rồi exit 2" \
    _run_case 2 '' "$TEST_DIR/thu-muc-mau"

  p1="$(stat -c '%a' "$TEST_DIR/muc-tieu.conf" 2>/dev/null)"
  p2="$(stat -c '%a' "$TEST_DIR/bao cao.txt" 2>/dev/null)"
  p1="${p1:-khong-ro}"
  p2="${p2:-khong-ro}"

  check "File thường: thoát mã 0 và in đúng quyền ($p1)" \
    "Lấy quyền dạng số bằng stat -c '%a' \"\$1\" rồi in ra, cuối cùng exit 0" \
    _run_case 0 "(^|[^0-9])${p1}([^0-9]|$)" "$TEST_DIR/muc-tieu.conf"

  check "Tên file có dấu cách: vẫn xử lý đúng (quyền $p2)" \
    "Đặt mọi biến trong ngoặc kép: \"\$1\", \"\$QUYEN\"... không viết \$1 trần" \
    _run_case 0 "(^|[^0-9])${p2}([^0-9]|$)" "$TEST_DIR/bao cao.txt"
}

lab_main "$@"
