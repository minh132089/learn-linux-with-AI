#!/usr/bin/env bash
# Lab c7-b4 — Giám sát host: auditd và kiểm tra toàn vẹn file
# Cách dùng: bash lab.sh setup | check | reset

LAB_ID="c7-b4"
LAB_TITLE="Giám sát host: auditd và kiểm tra toàn vẹn file"
source "$(dirname "${BASH_SOURCE[0]}")/../lib/lab-common.sh"

TAG="lab-c7b4"
WEB="$LAB_DIR/web"
BASELINE="$LAB_DIR/baseline.sha256"
ETC="$LAB_DIR/etc-mau"
MY_BASELINE="$LAB_DIR/etc-mau.sha256"
SECRET="$LAB_DIR/secret.conf"
READER="$LAB_DIR/.bin/kworker-sync"
READER_COMM="kworker-sync"
STAMP="2026-11-01 08:00:00"

F_MODIFIED="web/config/app.conf"
F_DELETED="web/.htaccess"
F_NEW="web/uploads/.thumb.php"

_have_auditctl() {
  command -v auditctl >/dev/null 2>&1 || [[ -x /usr/sbin/auditctl || -x /sbin/auditctl ]]
}

# --- Thiết lập ---------------------------------------------------------
_make_web() {
  mkdir -p "$WEB/config" "$WEB/css" "$WEB/js" "$WEB/uploads"
  cat > "$WEB/index.html" <<'EOF'
<!doctype html>
<html lang="vi">
<head><meta charset="utf-8"><title>Cửa hàng ABC</title><link rel="stylesheet" href="css/style.css"></head>
<body><h1>Chào mừng tới cửa hàng ABC</h1><script src="js/app.js"></script></body>
</html>
EOF
  cat > "$WEB/login.php" <<'EOF'
<?php
// Trang đăng nhập (bản giả lập cho lab c7-b4, không chạy thật)
echo "Đăng nhập";
EOF
  cat > "$WEB/config/app.conf" <<'EOF'
# Cấu hình ứng dụng web
app_name = cua-hang-abc
debug = false
admin_allow = 10.10.1.0/24
session_timeout = 900
EOF
  cat > "$WEB/config/db.conf" <<'EOF'
db_host = 127.0.0.1
db_user = shop
db_pass = lab-khong-phai-mat-khau-that
EOF
  cat > "$WEB/.htaccess" <<'EOF'
# Chặn truy cập trực tiếp vào các file cấu hình
<FilesMatch "\.conf$">
  Require all denied
</FilesMatch>
EOF
  printf 'body { font-family: sans-serif; }\n' > "$WEB/css/style.css"
  printf 'console.log("cua-hang-abc");\n' > "$WEB/js/app.js"
  printf 'ảnh bìa (giả lập)\n' > "$WEB/uploads/anh-bia.txt"
}

# Baseline chụp lúc web/ còn "sạch": đường dẫn tương đối dạng web/...
_make_baseline() {
  (
    cd "$LAB_DIR" || exit 1
    find web -type f | LC_ALL=C sort | while IFS= read -r f; do
      sha256sum "$f"
    done
  ) > "$BASELINE"
  chmod 444 "$BASELINE"
}

# "Kẻ tấn công" ra tay: sửa 1 file, xoá 1 file, thả 1 file mới, rồi giả thời gian.
_tamper() {
  cat > "$WEB/config/app.conf" <<'EOF'
# Cấu hình ứng dụng web
app_name = cua-hang-abc
debug = true
admin_allow = 0.0.0.0/0
session_timeout = 900
EOF
  rm -f "$WEB/.htaccess"
  cat > "$WEB/uploads/.thumb.php" <<'EOF'
<?php
// LAB c7-b4: file giả lập "webshell" bị thả vào uploads/. Không có mã chạy được.
EOF
  find "$WEB" -exec touch -d "$STAMP" {} +
}

_make_etc() {
  mkdir -p "$ETC/ssh" "$ETC/sudoers.d" "$ETC/cron.d" "$ETC/skel"
  printf '127.0.0.1   localhost\n10.10.1.10  web-01\n' > "$ETC/hosts"
  printf 'PermitRootLogin no\nPasswordAuthentication no\n' > "$ETC/ssh/sshd_config"
  printf '%%quantri ALL=(ALL:ALL) ALL\n' > "$ETC/sudoers.d/90-quan-tri"
  printf '0 2 * * * root /usr/local/bin/sao-luu.sh\n' > "$ETC/cron.d/sao-luu"
  printf "alias ll='ls -lah'\n" > "$ETC/skel/.bashrc"
}

_make_reader() {
  mkdir -p "$LAB_DIR/.bin"
  cat > "$READER" <<EOF
#!/bin/bash
# Lab c7-b4: tiến trình "lạ" giả lập, vô hại. Mỗi 5 giây đọc secret.conf một lần.
# Tự thoát khi thư mục lab bị xoá.
while [[ -d "$LAB_DIR" ]]; do
  if [[ -r "$SECRET" ]]; then
    while IFS= read -r _l; do :; done < "$SECRET"
  fi
  sleep 5
done
EOF
  chmod +x "$READER"
}

_reader_alive() {
  local pid
  [[ -f "$PID_FILE" ]] || return 1
  while read -r pid; do
    [[ -n "$pid" ]] && kill -0 "$pid" 2>/dev/null && return 0
  done < "$PID_FILE"
  return 1
}

do_setup() {
  need_cmd sha256sum find sort comm || exit 1
  _make_web
  find "$WEB" -exec touch -d "$STAMP" {} +
  _make_baseline
  _tamper
  _make_etc

  cat > "$SECRET" <<'EOF'
# Bí mật của ứng dụng (giả lập cho lab c7-b4)
API_KEY=lab-c7b4-khong-phai-khoa-that
DB_PASSWORD=lab-khong-phai-mat-khau-that
EOF
  chmod 600 "$SECRET"

  _make_reader
  start_bg "$READER"

  cat > "$LAB_DIR/README-LAB.txt" <<'EOF'
Lab c7-b4
- Phần A (không cần sudo): kiểm tra web/ theo baseline.sha256, lập baseline cho etc-mau/.
- Phần B (cần sudo): theo dõi secret.conf bằng auditd. Mọi rule phải có key: -k lab-c7b4
- Câu trả lời ghi vào answers/q1.txt ... q6.txt. Baseline của bạn: ~/lab/c7-b4/etc-mau.sha256
- reset sẽ gỡ rule auditd có key lab-c7b4 và tắt tiến trình nền của lab.
EOF

  if ! _have_auditctl; then
    warn "Chưa có auditd (cần cho Phần B). Cài: sudo apt update && sudo apt install -y auditd"
  fi
  info "Có thứ gì đó trên máy đang lặng lẽ đọc secret.conf. Phần B sẽ giúp bạn tìm ra nó."
}

# --- Phần A: FIM ---------------------------------------------------------
# _ans_rel FILE — câu trả lời dạng đường dẫn, quy về tương đối so với thư mục lab.
_ans_rel() {
  local got
  got="$(ans "$1" | head -n 1)"
  got="${got%%: *}"
  got="${got%:}"
  [[ "$got" == "~/"* ]] && got="$HOME/${got#\~/}"
  got="${got#"$LAB_DIR"/}"
  got="${got#./}"
  printf '%s\n' "$got"
}

# _ans_path_is FILE web/... — chấp nhận cả dạng có hoặc không có tiền tố web/
_ans_path_is() {
  local got
  got="$(_ans_rel "$1")"
  [[ -n "$got" && ("$got" == "$2" || "web/$got" == "$2") ]]
}

# Đường dẫn trong một file kiểu sha256sum (bỏ hash và dấu cách / dấu * phía trước).
_sum_paths() {
  awk '{ sub(/\r$/, ""); if (sub(/^[0-9a-fA-F]+ [ *]/, "")) print }' "$1"
}

_abs_list() {
  local p
  while IFS= read -r p; do
    realpath -m -- "$p"
  done | LC_ALL=C sort -u
}

# Baseline của bạn: phủ đúng mọi file trong etc-mau/ và sha256sum -c báo OK hết.
# Thử cả hai cách ghi đường dẫn: tương đối từ ~/lab/c7-b4 hoặc từ bên trong etc-mau/.
_baseline_ok() {
  local want got base
  [[ -s "$MY_BASELINE" ]] || return 1
  want="$(cd "$LAB_DIR" && find etc-mau -type f | _abs_list)"
  for base in "$LAB_DIR" "$ETC"; do
    got="$(cd "$base" && _sum_paths "$MY_BASELINE" | _abs_list)"
    [[ -n "$got" && "$got" == "$want" ]] || continue
    (cd "$base" && sha256sum -c --status "$MY_BASELINE") && return 0
  done
  return 1
}

# --- Phần B: auditd ------------------------------------------------------
AUDIT_RULES=""
AUDIT_SC=""

_load_audit() {
  AUDIT_RULES="$(sudo auditctl -l 2>/dev/null)"
  AUDIT_SC="$(sudo ausearch -k "$TAG" -i 2>/dev/null | grep 'type=SYSCALL' | grep -E "key=\"?$TAG")"
}

_rule_ok() {
  grep -F -- "$TAG" <<<"$AUDIT_RULES" | grep -qF -- "$SECRET"
}

# Các comm đã chạm vào secret.conf theo audit log.
_comms() {
  grep -oE 'comm="?[^ "]+' <<<"$AUDIT_SC" | sed -E 's/^comm="?//' | LC_ALL=C sort -u
}

# _exe_of COMM — chương trình thật (exe) của tiến trình có comm đó.
_exe_of() {
  grep -E "comm=\"?$1\"?( |$)" <<<"$AUDIT_SC" | grep -oE 'exe="?[^ "]+' |
    sed -E 's/^exe="?//' | head -n 1
}

_ans_word() {
  local got
  got="$(ans "$1" | head -n 1 | tr -d '"')"
  got="${got#"$2"=}"
  printf '%s\n' "$got"
}

_q4_ok() {
  local a
  a="$(_ans_word q4.txt comm)"
  [[ -n "$a" && "$a" != "$READER_COMM" ]] && _comms | grep -qxF -- "$a"
}

_q5_ok() {
  [[ "$(_ans_word q5.txt comm)" == "$READER_COMM" ]] && _comms | grep -qxF -- "$READER_COMM"
}

_q6_ok() {
  local a e
  a="$(_ans_word q6.txt exe)"
  e="$(_exe_of "$READER_COMM")"
  [[ -n "$a" && -n "$e" && "${a#/usr}" == "${e#/usr}" ]]
}

_check_part_a() {
  check "Q1: File bị SỬA so với baseline" \
    "cd ~/lab/c7-b4 && sha256sum -c --quiet baseline.sha256; dòng chỉ ghi 'FAILED' là file bị sửa" \
    _ans_path_is q1.txt "$F_MODIFIED"

  check "Q2: File bị XOÁ so với baseline" \
    "Dòng 'FAILED open or read' là file không còn nữa" \
    _ans_path_is q2.txt "$F_DELETED"

  check "Q3: File MỚI xuất hiện sau baseline" \
    "sha256sum -c không thấy file mới. So hai danh sách: cut -c67- baseline.sha256 | sort và find web -type f | sort, rồi dùng comm -13" \
    _ans_path_is q3.txt "$F_NEW"

  check "Nhiệm vụ 3: etc-mau.sha256 phủ đủ mọi file của etc-mau/ và kiểm tra OK" \
    "Dùng find (thấy cả file ẩn), ví dụ: cd ~/lab/c7-b4 && find etc-mau -type f -exec sha256sum {} + > etc-mau.sha256" \
    _baseline_ok
}

_check_part_b() {
  local h
  if ! _have_auditctl; then
    h="Chưa cài auditd. Cài: sudo apt update && sudo apt install -y auditd, rồi làm lại Phần B"
    warn "Không tìm thấy auditctl, các mục của Phần B sẽ chưa đạt."
    check "Nhiệm vụ 4: Có rule auditd theo dõi secret.conf với key $TAG" "$h" false
    check "Q4: comm của lệnh bạn dùng để đọc secret.conf" "$h" false
    check "Q5: comm của tiến trình lạ đọc secret.conf" "$h" false
    check "Q6: exe (chương trình thật) của tiến trình lạ" "$h" false
    return
  fi

  need_sudo "đọc rule auditd (auditctl -l) và log /var/log/audit/audit.log (ausearch)"
  if command -v systemctl >/dev/null 2>&1 && ! systemctl is-active --quiet auditd 2>/dev/null; then
    warn "Dịch vụ auditd đang không chạy nên sự kiện không được ghi. Bật: sudo systemctl start auditd"
  fi
  if ! _reader_alive; then
    warn "Tiến trình nền của lab đã tắt (có thể do khởi động lại máy). Đang bật lại, đợi vài giây rồi chấm lại."
    rm -f "$PID_FILE"
    [[ -x "$READER" ]] || _make_reader
    start_bg "$READER"
  fi
  _load_audit

  check "Nhiệm vụ 4: Có rule auditd theo dõi secret.conf với key $TAG" \
    "sudo auditctl -w ~/lab/c7-b4/secret.conf -p rwa -k $TAG; kiểm tra: sudo auditctl -l" \
    _rule_ok

  check "Q4: comm của lệnh bạn dùng để đọc secret.conf" \
    "Đọc file SAU khi đã có rule (vd: cat), rồi: sudo ausearch -k $TAG -i | grep SYSCALL, xem trường comm=" \
    _q4_ok

  check "Q5: comm của tiến trình lạ đọc secret.conf" \
    "Trong kết quả ausearch, tìm comm KHÔNG phải lệnh của bạn. Nó đọc file mỗi 5 giây" \
    _q5_ok

  check "Q6: exe (chương trình thật) của tiến trình lạ" \
    "Cùng dòng SYSCALL với comm ở Q5, xem trường exe= (đường dẫn đầy đủ)" \
    _q6_ok
}

do_check() {
  _check_part_a
  _check_part_b
}

# Gỡ mọi rule auditd có key của lab (rule tạo bằng auditctl vốn mất khi khởi động lại).
do_reset_extra() {
  _have_auditctl || return 0
  need_sudo "gỡ các rule auditd có key $TAG mà lab đã thêm"
  if ! sudo auditctl -D -k "$TAG" >/dev/null 2>&1; then
    local rule parts
    while IFS= read -r rule; do
      read -r -a parts <<<"$rule"
      case "${parts[0]}" in
        -w) parts[0]="-W" ;;
        -a) parts[0]="-d" ;;
        *) continue ;;
      esac
      sudo auditctl "${parts[@]}" >/dev/null 2>&1
    done < <(sudo auditctl -l 2>/dev/null | grep -F -- "$TAG")
  fi
  if sudo auditctl -l 2>/dev/null | grep -qF -- "$TAG"; then
    warn "Vẫn còn rule có key $TAG. Xem: sudo auditctl -l"
  else
    info "Đã gỡ các rule auditd có key $TAG (rule khác của máy được giữ nguyên)."
  fi
}

lab_main "$@"
