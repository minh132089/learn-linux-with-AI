#!/usr/bin/env bash
# Lab c6-th — Tình huống Course 6 (3 tình huống, 9 câu chấm)
# Cách dùng: bash lab.sh setup | check | reset

LAB_ID="c6-th"
LAB_TITLE="Tình huống Course 6"
LAB_PASS_PCT=80
source "$(dirname "${BASH_SOURCE[0]}")/../lib/lab-common.sh"

TH1="$LAB_DIR/th1"
TH2="$LAB_DIR/th2"
TH3="$LAB_DIR/th3"

_eq() { [[ -n "$2" ]] && ans_eq "$1" "$2"; }

# =====================================================================
# TÌNH HUỐNG 1 — Script dọn rác xoá nhầm (thiếu ngoặc kép quanh biến)
# =====================================================================

TH1_BI_XOA="hop"

_th1_script_goc() {
  cat <<'SH'
#!/usr/bin/env bash
# don-rac.sh - xoa cac file .tam trong mot thu muc
# Cach dung: bash don-rac.sh THU_MUC

thu_muc="$1"

if [[ ! -d "$thu_muc" ]]; then
  echo "Khong thay thu muc: $thu_muc" >&2
  exit 1
fi

dem=0
for f in "$thu_muc"/*.tam; do
  [[ -e "$f" ]] || continue
  rm -f $f
  dem=$((dem + 1))
done

echo "Da don $dem file"
SH
}

_th1_log() {
  local i
  for i in $(seq 1 130); do printf "removed 'kho/phien-%03d.tam'\n" "$i"; done
  printf "removed 'kho/hoa-don-nhap.tam'\nremoved 'kho/%s'\n" "$TH1_BI_XOA"
  for i in $(seq 131 240); do printf "removed 'kho/phien-%03d.tam'\n" "$i"; done
}

setup_th1() {
  mkdir -p "$TH1/kho-thu"
  _th1_script_goc > "$TH1/don-rac.sh"
  _th1_log > "$TH1/nhat-ky-don.txt"
  # Thư mục nhỏ để người học chạy thử.
  printf 'x\n' > "$TH1/kho-thu/phien-001.tam"
  printf 'x\n' > "$TH1/kho-thu/hop dong thang 11.tam"
  printf 'Danh sach hop dong, KHONG DUOC XOA\n' > "$TH1/kho-thu/hop"
  printf 'bang gia\n' > "$TH1/kho-thu/bang-gia.txt"
}

# Chạy script của người học trên dữ liệu khác, trong thư mục tạm riêng.
_th1_script_dung() {
  local f="$TH1/don-rac.sh" t kq=1
  [[ -f "$f" ]] || return 1
  t="$(mktemp -d)" || return 1
  mkdir -p "$t/du lieu"
  touch "$t/du lieu/a.tam" "$t/du lieu/khach hang moi.tam" "$t/du lieu/khach" "$t/du lieu/ghi chu.txt" "$t/du lieu/b.tam.bak"
  (cd "$t" && timeout 10 bash "$f" "$t/du lieu") </dev/null >/dev/null 2>&1
  if [[ ! -e "$t/du lieu/a.tam" && ! -e "$t/du lieu/khach hang moi.tam" &&
        -e "$t/du lieu/khach" && -e "$t/du lieu/ghi chu.txt" && -e "$t/du lieu/b.tam.bak" ]]; then kq=0; fi
  rm -rf -- "$t"
  return "$kq"
}

check_th1() {
  check "TH1.1 [c6-b1]: Chỉ ra file bị xoá oan" \
    "Ôn lại c3-b2 (lọc bỏ những dòng bình thường, xem còn lại gì)" \
    _eq th1-bi-xoa.txt "$TH1_BI_XOA"
  check "TH1.2 [c6-b1]: Chỉ ra dòng lỗi trong script" \
    "Ôn lại c6-b1 (biến và ngoặc kép, tên file có dấu cách)" \
    _eq th1-dong-loi.txt "$(_th1_script_goc | grep -nF 'rm -f $f' | cut -d: -f1)"
  check "TH1.3 [c6-b1]: Script đã sửa, chạy đúng trên dữ liệu khác" \
    "Ôn lại c6-b1 (biến và ngoặc kép). Thử với file có dấu cách trong tên" \
    _th1_script_dung
}

# =====================================================================
# TÌNH HUỐNG 2 — 50 máy, không thể kiểm tra bằng tay
# =====================================================================

_th2_danh_sach() {
  local i
  printf '# ten-may phan-tram-o-dia\n'
  for i in $(seq 1 50); do
    printf 'may-%02d %d\n' "$i" $((i * 37 % 97 + 2))
    ((i % 10 == 0)) && printf '\n# khu %d\n' $((i / 10 + 1))
  done
  return 0
}

setup_th2() {
  mkdir -p "$TH2"
  _th2_danh_sach > "$TH2/danh-sach.txt"
}

# _th2_chay FILE — chạy script người học, in stdout, trả mã thoát của script.
_th2_chay() { timeout 10 bash "$TH2/kiem-tra.sh" "$@" </dev/null 2>/dev/null; }

_th2_phan_loai() {
  local t kq=1 out
  [[ -f "$TH2/kiem-tra.sh" ]] || return 1
  t="$(mktemp -d)" || return 1
  printf 'ke-toan 79\nkho 80\nthu-ngan 89\nweb 90\nmail 7\ndb 100\n' > "$t/ds.txt"
  out="$(_th2_chay "$t/ds.txt")"
  [[ "$out" == $'ke-toan OK\nkho CANH-BAO\nthu-ngan CANH-BAO\nweb NGUY-HIEM\nmail OK\ndb NGUY-HIEM' ]] && kq=0
  rm -rf -- "$t"
  return "$kq"
}

_th2_bo_qua() {
  local t kq=1 out
  [[ -f "$TH2/kiem-tra.sh" ]] || return 1
  t="$(mktemp -d)" || return 1
  printf '# khu A\n\nmay-a 10\n\n# khu B\nmay-b 85\n' > "$t/ds.txt"
  out="$(_th2_chay "$t/ds.txt")"
  [[ "$out" == $'may-a OK\nmay-b CANH-BAO' ]] && kq=0
  rm -rf -- "$t"
  return "$kq"
}

_th2_ma_thoat() {
  local t kq=1 a b c d
  [[ -f "$TH2/kiem-tra.sh" ]] || return 1
  t="$(mktemp -d)" || return 1
  printf 'x 10\ny 85\n' > "$t/tot.txt"
  printf 'x 95\ny 10\n' > "$t/xau.txt"
  _th2_chay "$t/tot.txt" >/dev/null; a=$?
  _th2_chay "$t/xau.txt" >/dev/null; b=$?
  _th2_chay >/dev/null; c=$?
  _th2_chay "$t/khong-co.txt" >/dev/null; d=$?
  [[ "$a $b $c $d" == "0 1 2 2" ]] && kq=0
  rm -rf -- "$t"
  return "$kq"
}

check_th2() {
  check "TH2.1 [c6-b2]: Phân loại đúng trên danh sách khác" \
    "Ôn lại c6-b2 (đọc file từng dòng) và c6-b1 (so sánh số). Thử cả các số 79, 80, 89, 90" \
    _th2_phan_loai
  check "TH2.2 [c6-b2]: Bỏ qua dòng trống và dòng ghi chú" \
    "Ôn lại c6-b2 (bỏ qua một dòng trong vòng lặp)" \
    _th2_bo_qua
  check "TH2.3 [c6-b1]: Mã thoát đúng trong mọi trường hợp" \
    "Ôn lại c6-b1 (exit code, kiểm tra tham số). Xem mã thoát bằng echo \$?" \
    _th2_ma_thoat
}

# =====================================================================
# TÌNH HUỐNG 3 — Siết bảo mật xong thì nhốt luôn cả mình ở ngoài
# =====================================================================

MANG_QT="10.40.0.0/24"
TH3_RULE_SAI="-A INPUT -p tcp -m tcp --dport 22 -j DROP"

_th3_rules() {
  cat <<EOF2
# Generated by iptables-save
*filter
:INPUT DROP [0:0]
:FORWARD DROP [0:0]
:OUTPUT ACCEPT [0:0]
-A INPUT -i lo -j ACCEPT
-A INPUT -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT
-A INPUT -s 10.66.0.0/16 -j DROP
$TH3_RULE_SAI
-A INPUT -s $MANG_QT -p tcp -m tcp --dport 22 -j ACCEPT
-A INPUT -p tcp -m tcp --dport 443 -j ACCEPT
-A INPUT -p tcp -m tcp --dport 3306 -j DROP
COMMIT
EOF2
}

_th3_sshd() {
  cat <<'CONF'
# sshd_config - may chu web An Tam
Port 22
PermitRootLogin yes
PubkeyAuthentication no
PasswordAuthentication no
X11Forwarding no
AllowUsers quantr lan
Subsystem sftp /usr/lib/openssh/sftp-server
CONF
}

setup_th3() {
  mkdir -p "$TH3"
  _th3_rules > "$TH3/rules.v4"
  _th3_sshd > "$TH3/sshd_config"
  cat > "$TH3/yeu-cau.txt" <<EOF2
YEU CAU BAO MAT MAY CHU WEB
1. SSH cong 22: chi mang quan tri $MANG_QT duoc vao. Noi khac bi chan.
2. Web cong 443: ai cung vao duoc.
3. Mang 10.66.0.0/16 (khach dung Wi-Fi) bi chan hoan toan.
4. Dang nhap SSH chi bang khoa, khong dung mat khau.
5. Khong cho root dang nhap SSH.
6. Chi hai tai khoan duoc SSH: quantri va lan.
EOF2
}

# _th3_xet NGUỒN CỔNG — in kết quả của rule đầu tiên khớp gói TCP mới (không qua lo).
#   NGUỒN là nhãn: qt (mạng quản trị), wifi (10.66.x.x), ngoai (nơi khác).
_th3_xet() {
  awk -v src="$1" -v port="$2" -v qt="$MANG_QT" '
    /^:INPUT / { policy = $2 }
    /^-A INPUT / {
      s = ""; dp = ""; j = ""; bo = 0
      for (i = 3; i <= NF; i++) {
        if ($i == "-s") s = $(i + 1)
        else if ($i == "--dport") dp = $(i + 1)
        else if ($i == "-j") j = $(i + 1)
        else if ($i == "-i" || $i == "--ctstate" || $i == "--state") bo = 1
        else if ($i == "-p" && $(i + 1) != "tcp") bo = 1
      }
      if (bo) next
      if (dp != "" && dp != port) next
      if (s == qt && src != "qt") next
      if (s == "10.66.0.0/16" && src != "wifi") next
      if (s != "" && s != "0.0.0.0/0" && s != qt && s != "10.66.0.0/16") next
      print j; xong = 1; exit
    }
    END { if (!xong) print policy }' "$TH3/rules.v4"
}

_chan() { [[ "$1" == DROP || "$1" == REJECT ]]; }

_th3_rules_dung() {
  local f="$TH3/rules.v4"
  [[ -f "$f" ]] || return 1
  grep -q '^:INPUT DROP' "$f" && grep -q '^\*filter' "$f" && grep -q '^COMMIT' "$f" || return 1
  grep -qxF -- '-A INPUT -i lo -j ACCEPT' "$f" || return 1
  grep -qxF -- '-A INPUT -m conntrack --ctstate RELATED,ESTABLISHED -j ACCEPT' "$f" || return 1
  [[ "$(_th3_xet qt 22)" == ACCEPT && "$(_th3_xet ngoai 443)" == ACCEPT && "$(_th3_xet qt 443)" == ACCEPT ]] || return 1
  _chan "$(_th3_xet ngoai 22)" && _chan "$(_th3_xet wifi 22)" && _chan "$(_th3_xet wifi 443)" && _chan "$(_th3_xet ngoai 3306)"
}

# sshd lấy giá trị xuất hiện đầu tiên của mỗi tuỳ chọn.
_sshd() { awk -v k="$1" 'tolower($1) == tolower(k) { $1 = ""; sub(/^ /, ""); print; exit }' "$TH3/sshd_config" | tr -d '\r'; }

_th3_sshd_dung() {
  [[ -f "$TH3/sshd_config" ]] || return 1
  local pub
  pub="$(_sshd PubkeyAuthentication)"
  [[ "${pub:-yes}" == yes && "$(_sshd PasswordAuthentication)" == no && "$(_sshd PermitRootLogin)" == no ]] || return 1
  [[ "$(_sshd AllowUsers | tr ' ' '\n' | grep . | sort | tr '\n' ' ')" == "lan quantri " ]] || return 1
  [[ "$(_sshd Port)" == 22 ]]
}

check_th3() {
  check "TH3.1 [c6-b4]: Chỉ ra rule chặn nhầm" \
    "Ôn lại c6-b4 (rule được xét từ trên xuống, gặp cái khớp đầu tiên là dừng)" \
    _eq th3-rule-sai.txt "$TH3_RULE_SAI"
  check "TH3.2 [c6-b4]: Bộ rule đã đúng mọi yêu cầu 1, 2, 3" \
    "Ôn lại c6-b4 (thứ tự rule, policy). Thử tự đi từng rule với từng loại khách" \
    _th3_rules_dung
  check "TH3.3 [c6-b3]: sshd_config đã đúng các yêu cầu 4, 5, 6" \
    "Ôn lại c6-b3 (các dòng quyết định ai được vào và vào bằng cách nào)" \
    _th3_sshd_dung
}

do_setup() {
  setup_th1
  setup_th2
  setup_th3
}

do_check() {
  check_th1
  check_th2
  check_th3
}

lab_main "$@"
