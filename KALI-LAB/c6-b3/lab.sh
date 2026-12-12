#!/usr/bin/env bash
# Lab c6-b3 — SSH và xác thực bằng khoá
# Cách dùng: bash lab.sh setup | check | reset

LAB_ID="c6-b3"
LAB_TITLE="SSH và xác thực bằng khoá"
source "$(dirname "${BASH_SOURCE[0]}")/../lib/lab-common.sh"

KEY="$LAB_DIR/keys/id_ed25519"
CLIENT_CFG="$LAB_DIR/ssh_config"
SSHD_CFG="$LAB_DIR/sshd_config.lab"
SSHD_BIN="$(command -v sshd 2>/dev/null || echo /usr/sbin/sshd)"
TAG="lab-c6b3"
EFFECTIVE=""

do_setup() {
  need_cmd ssh ssh-keygen || exit 1
  mkdir -p "$LAB_DIR/keys"
  chmod 700 "$LAB_DIR/keys"
  if [[ -r /etc/ssh/sshd_config ]]; then
    cp /etc/ssh/sshd_config "$SSHD_CFG"
  else
    warn "Không thấy /etc/ssh/sshd_config. Cài máy chủ SSH: sudo apt install -y openssh-server"
    cat > "$SSHD_CFG" <<'EOF'
# sshd_config tối thiểu cho lab (máy chưa có openssh-server)
#PermitRootLogin prohibit-password
#MaxAuthTries 6
#PasswordAuthentication yes
KbdInteractiveAuthentication no
UsePAM yes
Subsystem sftp /usr/lib/openssh/sftp-server
EOF
  fi
  chmod 644 "$SSHD_CFG"
  cat > "$LAB_DIR/README-LAB.txt" <<'EOF'
Lab c6-b3:
  keys/            -> tạo cặp khoá ed25519 tại đây
  ssh_config       -> bạn tự tạo, mục Host lab-local
  sshd_config.lab  -> BẢN SAO của /etc/ssh/sshd_config, chỉ sửa file này
Câu trả lời dạng chữ ghi vào answers/ (q1.txt).
EOF
}

do_reset_extra() {
  local ak="$HOME/.ssh/authorized_keys"
  if [[ -f "$ak" ]] && grep -q -- "$TAG" "$ak"; then
    sed -i "/$TAG/d" "$ak"
    info "Đã gỡ khoá $TAG khỏi $ak"
  fi
  if command -v systemctl >/dev/null 2>&1 && systemctl is-active --quiet ssh 2>/dev/null; then
    info "Dịch vụ SSH đang chạy. Nếu bạn bật nó cho lab, tắt bằng: sudo systemctl stop ssh"
  fi
}

_key_is_ed25519() {
  [[ -f "$KEY" && -f "$KEY.pub" ]] &&
    ssh-keygen -l -f "$KEY.pub" 2>/dev/null | grep -q '(ED25519)'
}

_pub_ok() {
  perm_is "$KEY.pub" 644 && file_has "$KEY.pub" "$TAG"
}

_fingerprint() {
  ssh-keygen -l -f "$KEY.pub" 2>/dev/null | awk '{ print $2 }'
}

_fingerprint_ok() {
  local fp
  fp="$(_fingerprint)"
  [[ -n "$fp" ]] && ans_eq q1.txt "$fp"
}

# ssh -G in cấu hình cuối cùng cho Host lab-local, không kết nối thật.
_client_cfg_ok() {
  [[ -f "$CLIENT_CFG" ]] || return 1
  local g rel
  g="$(ssh -G -F "$CLIENT_CFG" lab-local 2>/dev/null)" || return 1
  rel="~${KEY#"$HOME"}"
  grep -qx 'hostname 127.0.0.1' <<<"$g" &&
    grep -qx "user $(whoami)" <<<"$g" &&
    { grep -qxF "identityfile $KEY" <<<"$g" || grep -qxF "identityfile $rel" <<<"$g"; }
}

_sshd_ready() {
  [[ -x "$SSHD_BIN" ]] || return 1
  [[ -d /run/sshd ]] || sudo install -d -m 0755 /run/sshd 2>/dev/null
  return 0
}

_sshd_valid() {
  [[ -f "$SSHD_CFG" ]] && _sshd_ready && sudo "$SSHD_BIN" -t -f "$SSHD_CFG"
}

_eff_has() {
  [[ -n "$EFFECTIVE" ]] && grep -qiE -- "$1" <<<"$EFFECTIVE"
}

_hardening_auth() {
  _eff_has '^permitrootlogin no$' && _eff_has '^passwordauthentication no$'
}

_hardening_limits() {
  local u
  u="$(whoami)"
  _eff_has '^maxauthtries 3$' && _eff_has "^allowusers (.* )?${u}( |$)"
}

do_check() {
  if [[ -x "$SSHD_BIN" ]]; then
    need_sudo "chạy sshd -t / sshd -T trên bản sao sshd_config.lab (sshd cần đọc host key của máy)"
    _sshd_ready
    EFFECTIVE="$(sudo "$SSHD_BIN" -T -f "$SSHD_CFG" 2>/dev/null)"
  else
    warn "Không tìm thấy sshd. Cài bằng: sudo apt install -y openssh-server"
  fi

  check "Cặp khoá ED25519 tồn tại trong keys/" \
    "ssh-keygen -t ed25519 -C \"kali@lab-c6b3\" -f ~/lab/c6-b3/keys/id_ed25519" \
    _key_is_ed25519

  check "Khoá private có quyền 600" \
    "chmod 600 ~/lab/c6-b3/keys/id_ed25519" \
    perm_is "$KEY" 600

  check "Khoá public có quyền 644 và comment chứa $TAG" \
    "chmod 644 cho file .pub; comment đặt bằng ssh-keygen -C (sửa sau bằng ssh-keygen -c -C ... -f khoá)" \
    _pub_ok

  check "Q1: Fingerprint SHA256 của khoá" \
    "ssh-keygen -l -f ~/lab/c6-b3/keys/id_ed25519.pub | awk '{print \$2}'" \
    _fingerprint_ok

  check "ssh_config: Host lab-local → 127.0.0.1, đúng User và IdentityFile" \
    "Kiểm tra: ssh -G -F ~/lab/c6-b3/ssh_config lab-local | grep -E '^(hostname|user|identityfile) '" \
    _client_cfg_ok

  check "sshd_config.lab hợp lệ (sshd -t)" \
    "Chạy: sudo sshd -t -f ~/lab/c6-b3/sshd_config.lab và sửa dòng bị báo lỗi" \
    _sshd_valid

  check "Hardening: PermitRootLogin no và PasswordAuthentication no" \
    "Bỏ dấu # và đổi giá trị; giá trị đầu tiên thắng. Xem thực tế: sudo sshd -T -f ~/lab/c6-b3/sshd_config.lab" \
    _hardening_auth

  check "Hardening: MaxAuthTries 3 và AllowUsers có user của bạn" \
    "Thêm 'MaxAuthTries 3' và 'AllowUsers $(whoami)' vào sshd_config.lab" \
    _hardening_limits
}

lab_main "$@"
