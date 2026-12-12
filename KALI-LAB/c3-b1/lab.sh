#!/usr/bin/env bash
# Lab c3-b1 — Chuyển hướng và pipe
# Cách dùng: bash lab.sh setup | check | reset

LAB_ID="c3-b1"
LAB_TITLE="Chuyển hướng và pipe"
source "$(dirname "${BASH_SOURCE[0]}")/../lib/lab-common.sh"

KEEP_FILES=(creds.txt hashes.txt notes.md nmap-full.txt screenshot-01.png screenshot-02.png report-draft.md)
DELETE_FILES=(tmp-001.tmp tmp-002.tmp scan.partial core.dump cache.bin)

do_setup() {
  # Công cụ quét giả lập: kết quả ra stdout, cảnh báo ra stderr.
  cat > "$LAB_DIR/tool.sh" <<'EOF'
#!/usr/bin/env bash
# Công cụ quét giả lập cho lab c3-b1 (không gửi gói tin nào ra mạng).
echo "[+] 10.10.10.5:22 open ssh"
echo "[!] 10.10.10.5:23 timeout" >&2
echo "[+] 10.10.10.5:80 open http"
echo "[-] 10.10.10.5:443 closed"
echo "[!] 10.10.10.7: host unreachable" >&2
echo "[+] 10.10.10.8:3306 open mysql"
echo "[-] 10.10.10.8:8080 closed"
echo "[!] rate limit reached, slowing down" >&2
echo "[+] 10.10.10.9:445 open microsoft-ds"
EOF
  chmod +x "$LAB_DIR/tool.sh"

  cat > "$LAB_DIR/targets.txt" <<'EOF'
10.10.10.5
10.10.10.6
10.10.10.7
10.10.10.8
10.10.10.9
10.10.10.10
10.10.10.11
10.10.10.12
10.10.10.20
10.10.10.21
10.10.10.22
10.10.10.30
EOF

  mkdir -p "$LAB_DIR/loot"
  local f
  for f in "${KEEP_FILES[@]}" "${DELETE_FILES[@]}"; do
    printf 'dữ liệu giả lập: %s\n' "$f" > "$LAB_DIR/loot/$f"
  done
  printf '%s\n' "${DELETE_FILES[@]}" > "$LAB_DIR/danh-sach-xoa.txt"
}

_tool_out() { bash "$LAB_DIR/tool.sh" 2>/dev/null; }
_tool_err() { bash "$LAB_DIR/tool.sh" 2>&1 >/dev/null; }

# tich-luy.txt phải là đúng 2 bản stdout nối nhau.
_twice_ok() {
  local got exp out
  got="$(ans tich-luy.txt)" || return 1
  out="$(_tool_out)"
  exp="$(printf '%s\n%s\n' "$out" "$out" | _norm)"
  [[ "$got" == "$exp" ]]
}

_deleted_ok() {
  local f
  for f in "${DELETE_FILES[@]}"; do
    [[ -e "$LAB_DIR/loot/$f" ]] && return 1
  done
  return 0
}

_kept_ok() {
  local f
  for f in "${KEEP_FILES[@]}"; do
    [[ -f "$LAB_DIR/loot/$f" ]] || return 1
  done
  return 0
}

do_check() {
  check "Nhiệm vụ 1a: ket-qua.txt chỉ chứa stdout" \
    "lệnh > answers/ket-qua.txt 2> answers/loi.txt" \
    ans_set_eq ket-qua.txt "$(_tool_out)"

  check "Nhiệm vụ 1b: loi.txt chỉ chứa stderr" \
    "Dùng 2> để ghi riêng luồng lỗi (luồng số 2)" \
    ans_set_eq loi.txt "$(_tool_err)"

  check "Nhiệm vụ 2: tich-luy.txt có đúng 2 bản kết quả nối nhau" \
    "Dùng >> hai lần. Lỡ tay thì xoá file rồi làm lại" \
    _twice_ok

  check "Nhiệm vụ 3: tat-ca.txt chứa cả kết quả lẫn cảnh báo" \
    "Dùng &> hoặc > file 2>&1" \
    ans_set_eq tat-ca.txt "$(bash "$LAB_DIR/tool.sh" 2>&1)"

  check "Nhiệm vụ 4: Số file .conf trong /etc" \
    "find /etc -name \"*.conf\" 2>/dev/null | wc -l" \
    ans_num q4.txt "$(find /etc -name '*.conf' 2>/dev/null | awk 'END { print NR }')"

  check "Nhiệm vụ 5: open.txt chỉ chứa các dòng 'open'" \
    "bash tool.sh | grep open | tee answers/open.txt" \
    ans_set_eq open.txt "$(_tool_out | grep open)"

  check "Nhiệm vụ 6a: Các file tạm trong danh sách đã bị xoá" \
    "cd ~/lab/c3-b1/loot && xargs rm < ../danh-sach-xoa.txt" \
    _deleted_ok

  check "Nhiệm vụ 6b: Các file khác trong loot/ vẫn còn nguyên" \
    "Chỉ xoá file có tên trong danh-sach-xoa.txt. Lỡ xoá nhầm thì chạy lại setup" \
    _kept_ok

  check "Nhiệm vụ 7: q7.txt chỉ chứa con số dòng của targets.txt" \
    "wc -l < targets.txt (dấu < làm wc không biết tên file)" \
    ans_eq q7.txt "$(awk 'END { print NR }' "$LAB_DIR/targets.txt")"
}

lab_main "$@"
