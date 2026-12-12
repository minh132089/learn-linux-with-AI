#!/usr/bin/env bash
# Lab c6-b5 — Mã hoá dữ liệu: encoding, openssl, gpg
# Cách dùng: bash lab.sh setup | check | reset

LAB_ID="c6-b5"
LAB_TITLE="Mã hoá dữ liệu: encoding, openssl, gpg"
source "$(dirname "${BASH_SOURCE[0]}")/../lib/lab-common.sh"

GOC="$LAB_DIR/.goc"                 # hash bản rõ, để chấm sau khi bạn đã xoá bản rõ
GPG_HOME="$LAB_DIR/.gnupg-cham"     # keyring tạm chỉ dùng khi chấm

_rand_hex() { od -An -N6 -tx1 /dev/urandom | tr -d ' \n'; }
_sha() { sha256sum | cut -d' ' -f1; }

# _enc PASS IN OUT — mã hoá giống lệnh trong bài học (mật khẩu qua stdin).
_enc() { openssl enc -aes-256-cbc -pbkdf2 -salt -pass stdin -in "$2" -out "$3" <<<"$1" 2>/dev/null; }
# _dec PASS IN — giải mã ra stdout.
_dec() { openssl enc -d -aes-256-cbc -pbkdf2 -pass stdin -in "$2" <<<"$1" 2>/dev/null; }

_setup_encoding() {
  printf 'Hen gap luc 22h, ma xac nhan %s\n' "$(_rand_hex)" | base64 > "$LAB_DIR/tin-nhan.b64"
  printf 'FLAG{hex_%s}' "$(_rand_hex)" | xxd -p > "$LAB_DIR/du-lieu.hex"
  printf 'apiVersion: v1\nkind: Secret\nmetadata:\n  name: db-cred\ntype: Opaque\ndata:\n  username: %s\n  password: %s\n' \
    "$(printf 'app' | base64)" "$(printf 'K8s-%s' "$(_rand_hex)" | base64)" > "$LAB_DIR/secret.yaml"
}

_setup_samples() {
  local kinds=(encoding hash ma-hoa) letters=(a b c) i j tmp
  # Xáo trộn thứ tự ba loại
  for ((i = 2; i > 0; i--)); do
    j=$((RANDOM % (i + 1)))
    tmp="${kinds[$i]}"; kinds[$i]="${kinds[$j]}"; kinds[$j]="$tmp"
  done
  printf 'du lieu mau %s\n' "$(_rand_hex)" > "$LAB_DIR/.mau-ro"
  for i in 0 1 2; do
    case "${kinds[$i]}" in
      encoding) base64 < "$LAB_DIR/.mau-ro" > "$LAB_DIR/mau-${letters[$i]}" ;;
      hash) _sha < "$LAB_DIR/.mau-ro" > "$LAB_DIR/mau-${letters[$i]}" ;;
      ma-hoa) _enc "$(_rand_hex)" "$LAB_DIR/.mau-ro" "$LAB_DIR/mau-${letters[$i]}" ;;
    esac
  done
  rm -f "$LAB_DIR/.mau-ro"
}

_setup_integrity() {
  local d="$LAB_DIR/tai-ve" f bad
  mkdir -p "$d"
  for f in nmap-goi.deb wordlist.txt cong-cu.sh huong-dan.pdf; do
    head -c $((RANDOM % 4000 + 500)) /dev/urandom > "$d/$f"
  done
  (cd "$d" && sha256sum nmap-goi.deb wordlist.txt cong-cu.sh huong-dan.pdf > SHA256SUMS)
  bad=$(ls "$d" | grep -v SHA256SUMS | sed -n "$((RANDOM % 4 + 1))p")
  printf 'X' >> "$d/$bad"     # kẻ tấn công sửa một file sau khi đã có hash
}

_setup_crypto() {
  local pw="Doi-tac-$(_rand_hex)"
  mkdir -p "$GOC"
  printf '%s\n' "$pw" > "$LAB_DIR/kenh-rieng.txt"
  printf 'Báo cáo pentest (giả lập)\nMức độ: cao\nFLAG{openssl_%s}\n' "$(_rand_hex)" > "$LAB_DIR/.bao-cao"
  _enc "$pw" "$LAB_DIR/.bao-cao" "$LAB_DIR/bao-cao.enc"
  rm -f "$LAB_DIR/.bao-cao"

  printf 'Danh sách mật khẩu tạm của khách hàng (giả lập)\nwifi-khach: %s\n' "$(_rand_hex)" > "$LAB_DIR/bi-mat.txt"
  printf 'Nhật ký pentest ngày %s\nĐã quét 127.0.0.1, ghi chú nội bộ %s\n' "$(date +%F)" "$(_rand_hex)" > "$LAB_DIR/nhat-ky.txt"
  _sha < "$LAB_DIR/bi-mat.txt" > "$GOC/bi-mat.sha256"
  _sha < "$LAB_DIR/nhat-ky.txt" > "$GOC/nhat-ky.sha256"
}

do_setup() {
  need_cmd openssl gpg xxd base64 sha256sum || exit 1
  _setup_encoding
  _setup_samples
  _setup_integrity
  _setup_crypto
  cat > "$LAB_DIR/README-LAB.txt" <<'EOF'
Lab c6-b5: encoding, hash và mã hoá. Làm theo lab.md.
Câu trả lời ghi vào answers/q1.txt ... q8.txt.
EOF
}

# --- Hàm chấm riêng của bài -------------------------------------------
_q1() { base64 -d < "$LAB_DIR/tin-nhan.b64"; }
_q2() { xxd -r -p < "$LAB_DIR/du-lieu.hex"; }

_kind_of() {
  local f="$1"
  if [[ "$(head -c 8 "$f")" == "Salted__" ]]; then echo ma-hoa
  elif grep -qxE '[0-9a-f]{64}' "$f"; then echo hash
  else echo encoding
  fi
}
_q3() { local l; for l in a b c; do printf '%s=%s\n' "$l" "$(_kind_of "$LAB_DIR/mau-$l")"; done; }

_q4() { (cd "$LAB_DIR/tai-ve" && sha256sum -c SHA256SUMS 2>/dev/null | grep 'FAILED' | cut -d: -f1); }

_q5() { _dec "$(tr -d '\r' < "$LAB_DIR/kenh-rieng.txt")" "$LAB_DIR/bao-cao.enc" | grep -o 'FLAG{[^}]*}'; }

_openssl_ok() {
  local f="$LAB_DIR/bi-mat.txt.enc" pw
  pw="$(ans q6.txt)" || return 1
  [[ -n "$pw" && -f "$f" && "$(head -c 8 "$f")" == "Salted__" ]] || return 1
  [[ "$(_dec "$pw" "$f" | _sha)" == "$(cat "$GOC/bi-mat.sha256")" ]]
}

_gpg_dec() {
  local pw="$1" f="$2" out
  mkdir -p "$GPG_HOME" && chmod 700 "$GPG_HOME"
  out="$(printf '%s\n' "$pw" | GNUPGHOME="$GPG_HOME" gpg --batch --yes --quiet \
    --pinentry-mode loopback --passphrase-fd 0 -d "$f" 2>/dev/null | _sha)"
  gpgconf --homedir "$GPG_HOME" --kill gpg-agent >/dev/null 2>&1
  printf '%s\n' "$out"
}

_gpg_ok() {
  local f="$LAB_DIR/nhat-ky.txt.gpg" pw
  pw="$(ans q7.txt)" || return 1
  [[ -n "$pw" && -f "$f" ]] || return 1
  [[ "$(_gpg_dec "$pw" "$f")" == "$(cat "$GOC/nhat-ky.sha256")" ]]
}

_q8() { sed -n 's/^  password: //p' "$LAB_DIR/secret.yaml" | base64 -d; }

# _eq FILE "giá trị" — như ans_eq nhưng đáp án mong đợi không được rỗng.
_eq() { [[ -n "$2" ]] && ans_eq "$1" "$2"; }

do_check() {
  check "NV1: Nội dung tin-nhan.b64" \
    "base64 -d tin-nhan.b64" \
    _eq q1.txt "$(_q1)"

  check "NV2: Flag trong du-lieu.hex" \
    "xxd -r -p du-lieu.hex" \
    _eq q2.txt "$(_q2)"

  check "NV3: Phân loại mau-a, mau-b, mau-c" \
    "Mỗi dòng dạng a=encoding|hash|ma-hoa. Dùng file, xxd | head -1, cat; nhớ dấu hiệu Salted__ và 64 ký tự hex" \
    ans_set_eq q3.txt "$(_q3)"

  check "NV4: File bị sửa trong tai-ve/" \
    "cd tai-ve && sha256sum -c SHA256SUMS; ghi tên file báo FAILED" \
    _eq q4.txt "$(_q4)"

  check "NV5: Flag trong bao-cao.enc" \
    "openssl enc -d -aes-256-cbc -pbkdf2 -in bao-cao.enc (mật khẩu trong kenh-rieng.txt)" \
    _eq q5.txt "$(_q5)"

  check "NV6a: bi-mat.txt.enc giải mã được bằng mật khẩu trong q6.txt" \
    "openssl enc -aes-256-cbc -pbkdf2 -salt -in bi-mat.txt -out bi-mat.txt.enc; ghi mật khẩu vào q6.txt" \
    _openssl_ok
  check "NV6b: Đã xoá bản rõ bi-mat.txt" \
    "Chỉ xoá sau khi NV6a đạt: shred -u bi-mat.txt" \
    not test -e "$LAB_DIR/bi-mat.txt"

  check "NV7a: nhat-ky.txt.gpg giải mã được bằng mật khẩu trong q7.txt" \
    "gpg -c nhat-ky.txt; ghi mật khẩu vào q7.txt" \
    _gpg_ok
  check "NV7b: Đã xoá bản rõ nhat-ky.txt" \
    "Chỉ xoá sau khi NV7a đạt: shred -u nhat-ky.txt" \
    not test -e "$LAB_DIR/nhat-ky.txt"

  check "NV8: Mật khẩu trong secret.yaml (Kubernetes Secret)" \
    "Giá trị dưới data: chỉ là base64. Lấy dòng password: rồi base64 -d" \
    _eq q8.txt "$(_q8)"
}

do_reset_extra() {
  if [[ -d "$GPG_HOME" ]] && command -v gpgconf >/dev/null 2>&1; then
    gpgconf --homedir "$GPG_HOME" --kill gpg-agent >/dev/null 2>&1
  fi
  return 0
}

lab_main "$@"
