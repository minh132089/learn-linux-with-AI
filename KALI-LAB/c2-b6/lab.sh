#!/usr/bin/env bash
# Lab c2-b6 — Biến môi trường và PATH
# Cách dùng: bash lab.sh setup | check | reset

LAB_ID="c2-b6"
LAB_TITLE="Biến môi trường và PATH"
source "$(dirname "${BASH_SOURCE[0]}")/../lib/lab-common.sh"

SHARE="$LAB_DIR/chia-se"          # thư mục "ai cũng ghi được"
SCRIPT="$LAB_DIR/sao-luu.sh"      # script giả lập chạy bằng root qua cron
MARK="$LAB_DIR/.bi-chiem-quyen"   # file mà lệnh giả mạo để lại
WORKER="$LAB_DIR/dich-vu/lab-c2b6-worker.sh"

_rand_hex() { od -An -N6 -tx1 /dev/urandom | tr -d ' \n'; }

_setup_path_tasks() {
  mkdir -p "$LAB_DIR/bin"
  cat > "$LAB_DIR/bin/chao-lab" <<EOF
#!/usr/bin/env bash
# Chỉ ghi nhận khi được gọi qua PATH (gõ đúng tên: chao-lab)
if [[ "\$0" == /* ]] && [[ "\$(command -v chao-lab)" == "$LAB_DIR/bin/chao-lab" ]]; then
  echo "ok" > "$LAB_DIR/.path-ok"
  echo "Chào! Bạn đã gọi chao-lab qua PATH."
else
  echo "Bạn đang gọi bằng đường dẫn. Hãy thêm $LAB_DIR/bin vào PATH rồi chỉ gõ: chao-lab"
fi
EOF
  chmod +x "$LAB_DIR/bin/chao-lab"

  _rand_hex > "$LAB_DIR/gia-tri.txt"
  cat > "$LAB_DIR/kiem-tra-bien.sh" <<EOF
#!/usr/bin/env bash
# Kiểm tra biến môi trường LAB_KEY có bằng nội dung gia-tri.txt không
want="\$(cat "$LAB_DIR/gia-tri.txt")"
if [[ -z "\${LAB_KEY:-}" ]]; then
  echo "Script KHÔNG thấy biến LAB_KEY. (Bạn đã export chưa?)"
elif [[ "\$LAB_KEY" == "\$want" ]]; then
  echo "\$want" > "$LAB_DIR/.bien-ok"
  echo "Script đã thấy LAB_KEY đúng giá trị. Tốt!"
else
  echo "Script thấy LAB_KEY nhưng sai giá trị."
fi
EOF
}

_setup_hijack() {
  mkdir -p "$SHARE" "$LAB_DIR/cong-cu" "$LAB_DIR/web" "$LAB_DIR/backup"
  chmod 777 "$SHARE"
  chmod 755 "$LAB_DIR/cong-cu"
  printf '<h1>Trang web nội bộ</h1>\n' > "$LAB_DIR/web/index.html"
  printf 'Thư mục dùng chung của nhóm. Ai cũng ghi được.\n' > "$SHARE/notes.txt"
  cat > "$SHARE/tar" <<EOF
#!/bin/sh
# Lệnh tar GIẢ MẠO (vô hại, chỉ để lab). Kẻ tấn công đặt ở đây.
echo "[giả lập] lệnh giả mạo đã chạy với quyền của script sao-luu.sh (id: \$(id -un))" > "$MARK"
EOF
  chmod 755 "$SHARE/tar"
  cat > "$SCRIPT" <<EOF
#!/bin/bash
# sao-luu.sh: giả lập script mà root chạy mỗi 5 phút qua cron.
# Sao lưu thư mục web vào backup/web.tgz
PATH=$SHARE:$LAB_DIR/cong-cu:/usr/local/bin:/usr/bin:/bin

tar czf "$LAB_DIR/backup/web.tgz" -C "$LAB_DIR" web
echo "Sao lưu xong."
EOF
}

do_setup() {
  _setup_path_tasks
  _setup_hijack

  # NV7: dịch vụ giả lập nhận mật khẩu qua biến môi trường
  mkdir -p "$(dirname "$WORKER")"
  printf '#!/bin/bash\n# Dịch vụ giả lập của lab c2-b6, không làm gì ngoài chờ.\nwhile true; do sleep 2; done\n' > "$WORKER"
  start_bg env DB_USER=app_lab DB_PASSWORD="Lab-$(_rand_hex)" bash "$WORKER"
  info "Đã chạy dịch vụ giả lập lab-c2b6-worker (reset sẽ tắt)."

  cat > "$LAB_DIR/README-LAB.txt" <<'EOF'
Lab c2-b6: biến môi trường và PATH. Làm theo lab.md.
Câu trả lời ghi vào answers/q1.txt, q4.txt, q5.txt, q7.txt.
EOF
}

# --- Hàm chấm riêng của bài -------------------------------------------
# NV1: chấp nhận đếm có/không có phần tử rỗng, trước/sau khi thêm bin/ ở NV3.
_path_count_ok() {
  local list n
  list="$(printf '%s\n' "$PATH" | tr ':' '\n')"
  for n in "$(wc -l <<<"$list")" "$(grep -c . <<<"$list")" \
           "$(grep -vcxF "$LAB_DIR/bin" <<<"$list")"; do
    ans_num q1.txt "$(tr -d ' ' <<<"$n")" && return 0
  done
  return 1
}

_bien_ok() { [[ -f "$LAB_DIR/.bien-ok" ]] && [[ "$(cat "$LAB_DIR/.bien-ok")" == "$(cat "$LAB_DIR/gia-tri.txt")" ]]; }

# Thư mục trong PATH gốc của script mà ai cũng ghi được (tính từ hệ thống tệp).
_ww_dir() {
  local d
  for d in "$SHARE" "$LAB_DIR/cong-cu"; do
    [[ -n "$(find "$d" -maxdepth 0 -perm -0002 2>/dev/null)" ]] && basename "$d"
  done
}
_ww_answer_ok() {
  local want
  want="$(_ww_dir)"
  [[ -n "$want" ]] && ans_has q4.txt "(^|/)${want}/?\$"
}

# Lệnh bị giả mạo: file chạy được trong chia-se/ mà script có gọi tới.
_hijacked_cmd() {
  local f n
  for f in "$SHARE"/*; do
    n="$(basename "$f")"
    [[ -x "$f" && -f "$f" ]] && grep -v '^[[:space:]]*#' "$SCRIPT" | grep -qw -- "$n" && printf '%s\n' "$n"
  done
}
_hijack_answer_ok() {
  local want
  want="$(_hijacked_cmd)"
  [[ -n "$want" ]] && ans_eq_ci q5.txt "$want"
}

# NV6: chạy thử script với môi trường sạch: phải sao lưu được và lệnh giả không chạy.
_script_fixed() {
  [[ -f "$SCRIPT" && -x "$SHARE/tar" ]] || return 1
  grep -v '^[[:space:]]*#' "$SCRIPT" | grep -qF "$SHARE" && return 1
  rm -f "$MARK" "$LAB_DIR/backup/web.tgz"
  env -i HOME="$HOME" PATH=/usr/bin:/bin "$BASH" "$SCRIPT" >/dev/null 2>&1   # PATH mặc định của cron
  [[ ! -e "$MARK" && -s "$LAB_DIR/backup/web.tgz" ]]
}

_worker_pid() {
  local pid
  [[ -f "$PID_FILE" ]] || return 1
  pid="$(head -n 1 "$PID_FILE")"
  [[ -n "$pid" && -r "/proc/$pid/environ" ]] && printf '%s\n' "$pid"
}
_secret_ok() {
  local pid pw
  pid="$(_worker_pid)" || return 1
  pw="$(tr '\0' '\n' < "/proc/$pid/environ" | sed -n 's/^DB_PASSWORD=//p')"
  [[ -n "$pw" ]] && ans_eq q7.txt "$pw"
}

do_check() {
  check "NV1: Số thư mục trong PATH" \
    "echo \$PATH | tr ':' '\\n' | wc -l" \
    _path_count_ok

  check "NV2: kiem-tra-bien.sh đã thấy LAB_KEY" \
    "export LAB_KEY=\"\$(cat ~/lab/c2-b6/gia-tri.txt)\" rồi bash kiem-tra-bien.sh" \
    _bien_ok

  check "NV3: Đã gọi chao-lab qua PATH" \
    "export PATH=\"\$PATH:\$HOME/lab/c2-b6/bin\" rồi gõ: chao-lab" \
    test -f "$LAB_DIR/.path-ok"

  check "NV4: Thư mục ai cũng ghi được trong PATH của sao-luu.sh" \
    "Tách dòng PATH= của script, ls -ld từng thư mục, tìm quyền drwxrwxrwx" \
    _ww_answer_ok

  check "NV5: Lệnh bị giả mạo trong thư mục đó" \
    "ls -l thư mục ở NV4; file nào chạy được và trùng tên lệnh mà script gọi?" \
    _hijack_answer_ok

  check "NV6: sao-luu.sh đã an toàn (vẫn sao lưu, lệnh giả không chạy)" \
    "Sửa dòng PATH= chỉ còn thư mục hệ thống (vd PATH=/usr/sbin:/usr/bin:/sbin:/bin), hoặc gọi /usr/bin/tar; giữ nguyên chia-se/tar làm bằng chứng" \
    _script_fixed

  if _worker_pid >/dev/null; then
    check "NV7: Mật khẩu DB lộ trong môi trường của lab-c2b6-worker" \
      "pgrep -f lab-c2b6-worker → PID; tr '\\0' '\\n' < /proc/PID/environ" \
      _secret_ok
  else
    check "NV7: Dịch vụ lab-c2b6-worker phải đang chạy" \
      "Dịch vụ đã tắt (khởi động lại máy?). Chạy lại: bash lab.sh setup" \
      false
  fi
}

lab_main "$@"
