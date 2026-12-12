#!/usr/bin/env bash
# Lab c4-b5 — Quản lý gói và công cụ Kali
# Cách dùng: bash lab.sh setup | check | reset

LAB_ID="c4-b5"
LAB_TITLE="Quản lý gói và công cụ Kali"
source "$(dirname "${BASH_SOURCE[0]}")/../lib/lab-common.sh"

STATE="$LAB_DIR/.state"
PKG="sl"

_pkg_installed() {
  [[ "$(dpkg-query -W -f '${Status}' "$1" 2>/dev/null)" == "install ok installed" ]]
}

do_setup() {
  need_cmd dpkg dpkg-query apt-cache || exit 1
  mkdir -p "$STATE"

  # Ghi nhớ gói sl đã có sẵn hay chưa, để reset chỉ gỡ khi chính lab đã cài nó.
  if _pkg_installed "$PKG"; then
    echo "yes" > "$STATE/pkg_preinstalled"
    warn "Gói '$PKG' đã có sẵn trên máy. Nhiệm vụ cài đặt sẽ tự đạt, reset sẽ không gỡ nó."
  else
    echo "no" > "$STATE/pkg_preinstalled"
  fi

  if ! _pkg_installed nmap; then
    warn "Gói nmap chưa được cài. Cài trước khi làm lab: sudo apt update && sudo apt install -y nmap"
  fi
  info "Lab này chủ yếu là tra cứu, chỉ nhiệm vụ cài gói cần sudo và Internet."
}

# --- Hàm hỗ trợ chấm ---------------------------------------------------
_kali_branch() {
  local files=() f b
  [[ -f /etc/apt/sources.list ]] && files+=(/etc/apt/sources.list)
  for f in /etc/apt/sources.list.d/*.list /etc/apt/sources.list.d/*.sources; do
    [[ -f "$f" ]] && files+=("$f")
  done
  if ((${#files[@]} > 0)); then
    b="$(grep -hv '^[[:space:]]*#' "${files[@]}" 2>/dev/null \
      | grep -oE 'kali-(rolling|last-snapshot|experimental|bleeding-edge|dev)' | head -n 1)"
  fi
  printf '%s\n' "${b:-kali-rolling}"
}

_sl_binary() {
  dpkg -L "$PKG" 2>/dev/null | grep -E '/(s?bin|games)/sl$' | head -n 1
}

_ans_sl_binary() {
  local exp
  exp="$(_sl_binary)"
  [[ -n "$exp" ]] && ans_eq q7.txt "$exp"
}

do_check() {
  if _pkg_installed nmap; then
    check "Q1: Gói sở hữu file /usr/bin/nmap" \
      "dpkg -S /usr/bin/nmap; tên gói là phần trước dấu ':'" \
      ans_eq_ci q1.txt "$(dpkg -S /usr/bin/nmap 2>/dev/null | head -n 1 | cut -d: -f1)"

    check "Q2: Phiên bản GÓI nmap đang cài (theo dpkg)" \
      "dpkg-query -W -f '\${Version}\\n' nmap (không phải nmap --version)" \
      ans_eq q2.txt "$(dpkg-query -W -f '${Version}' nmap 2>/dev/null)"

    check "Q3: Số dòng mà dpkg -L nmap in ra" \
      "dpkg -L nmap | wc -l" \
      ans_num q3.txt "$(dpkg -L nmap 2>/dev/null | wc -l | tr -d ' ')"
  else
    warn "nmap chưa được cài, bỏ qua Q1–Q3. Cài: sudo apt install -y nmap"
  fi

  check "Q4: Nhánh kho (suite) mà Kali của bạn đang dùng" \
    "Đọc /etc/apt/sources.list (hoặc file trong /etc/apt/sources.list.d/), bỏ qua dòng bắt đầu bằng #" \
    ans_eq_ci q4.txt "$(_kali_branch)"

  check "Q5: Metapackage chứa bộ công cụ mặc định của Kali" \
    "Xem bảng metapackage trong mục 4 bài học" \
    ans_eq_ci q5.txt "kali-linux-default"

  check "Q6: Metapackage nhóm công cụ crack/tấn công mật khẩu" \
    "apt-cache search kali-tools | grep -i password" \
    ans_eq_ci q6.txt "kali-tools-passwords"

  check "Nhiệm vụ 6: Gói '$PKG' đã được cài" \
    "sudo apt update && sudo apt install -y $PKG; kiểm tra: dpkg -s $PKG" \
    _pkg_installed "$PKG"

  check "Q7: Đường dẫn file chạy của lệnh sl" \
    "dpkg -L $PKG | grep sl\$ (gợi ý: nó không nằm trong /usr/bin)" \
    _ans_sl_binary
}

do_reset_extra() {
  [[ "$(cat "$STATE/pkg_preinstalled" 2>/dev/null)" == "no" ]] || return 0
  command -v dpkg-query >/dev/null 2>&1 || return 0
  _pkg_installed "$PKG" || return 0
  need_sudo "gỡ gói '$PKG' mà bạn đã cài trong lab"
  if sudo apt-get remove -y "$PKG" >/dev/null 2>&1; then
    info "Đã gỡ gói '$PKG'."
  else
    warn "Không gỡ được '$PKG'. Tự gỡ bằng: sudo apt remove $PKG"
  fi
}

lab_main "$@"
