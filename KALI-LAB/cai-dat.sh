#!/usr/bin/env bash
# =====================================================================
#  cai-dat.sh — Cài bộ lab "Linux cho Cybersecurity" vào máy Kali
#
#  Cách dùng:  bash cai-dat.sh             (cài vào ~/learn-linux)
#              bash cai-dat.sh /thu/muc/khac
#  Chạy bằng user thường, KHÔNG dùng sudo.
#  Chạy lại bao nhiêu lần cũng được: bài làm của bạn nằm ở ~/lab nên không mất.
# =====================================================================
set -u

if [[ $EUID -eq 0 ]]; then
  echo "Đừng chạy bằng sudo/root. Chạy: bash cai-dat.sh" >&2
  exit 1
fi

SRC="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST="${1:-$HOME/learn-linux}"

echo "== Cài bộ lab vào $DEST =="
mkdir -p "$DEST" || { echo "Không tạo được $DEST" >&2; exit 1; }
DEST="$(cd "$DEST" && pwd)"
if [[ "$SRC" != "$DEST" ]]; then
  cp -r "$SRC"/. "$DEST"/ || { echo "Chép file thất bại" >&2; exit 1; }
fi

# Phòng khi file bị đổi sang xuống dòng Windows (CRLF) lúc chép.
if ! find "$DEST" -type f \( -name '*.sh' -o -name '*.md' \) -exec sed -i 's/\r$//' {} + 2>/dev/null; then
  echo "[!] Không sửa được xuống dòng (thư mục chỉ đọc?). Nên cài vào ~/learn-linux." >&2
fi
find "$DEST" -type f -name '*.sh' -exec chmod +x {} + 2>/dev/null
mkdir -p "$HOME/lab"

# --- Kiểm tra công cụ các lab cần ----------------------------------------
declare -A PKG=(
  [python3]=python3 [curl]=curl [wget]=wget [file]=file [strings]=binutils
  [tree]=tree [lsof]=lsof [ss]=iproute2 [dig]=bind9-dnsutils
  [nc]=netcat-traditional [nmap]=nmap [tcpdump]=tcpdump [john]=john
  [openssl]=openssl [mkpasswd]=whois [crontab]=cron [iptables]=iptables
  [sshd]=openssh-server [ssh-keygen]=openssh-client [visudo]=sudo
  [nano]=nano [vim]=vim [xxd]=xxd [gpg]=gnupg [zip]=zip [unzip]=unzip
  [lynis]=lynis [auditctl]=auditd [pwscore]=libpwquality-tools
)

has_cmd() {
  command -v "$1" >/dev/null 2>&1 || [[ -x "/usr/sbin/$1" || -x "/sbin/$1" ]]
}

missing=()
for tool in "${!PKG[@]}"; do
  has_cmd "$tool" || missing+=("${PKG[$tool]}")
done

echo
if ((${#missing[@]} == 0)); then
  echo "[✓] Đủ công cụ cho mọi lab."
else
  mapfile -t missing < <(printf '%s\n' "${missing[@]}" | sort -u)
  echo "[!] Thiếu một số gói. Cài bằng lệnh:"
  echo "    sudo apt update && sudo apt install -y ${missing[*]}"
fi

cat <<EOF

[✓] Cài xong tại: $DEST
    Đề bài và script:  $DEST/<mã bài>/lab.md, lab.sh
    Nơi bạn làm bài:   ~/lab/<mã bài>   (lab.sh setup sẽ tạo)
    Kết quả chấm điểm: ~/lab/ket-qua-lab.csv

Bắt đầu bài đầu tiên:
    cd $DEST/c1-b1
    less lab.md            # đọc đề (bấm q để thoát)
    bash lab.sh setup
EOF
