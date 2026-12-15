#!/usr/bin/env bash
# Lab c4-th — Tình huống Course 4 (3 tình huống, 9 câu chấm)
# Cách dùng: bash lab.sh setup | check | reset

LAB_ID="c4-th"
LAB_TITLE="Tình huống Course 4"
LAB_PASS_PCT=80
source "$(dirname "${BASH_SOURCE[0]}")/../lib/lab-common.sh"

TH1="$LAB_DIR/th1"
TH2="$LAB_DIR/th2"
TH3="$LAB_DIR/th3"
STATE="$LAB_DIR/.state"

_eq() { [[ -n "$2" ]] && ans_eq "$1" "$2"; }
_pid() { cat "$STATE/$1" 2>/dev/null; }
_song() { [[ -n "$1" ]] && kill -0 "$1" 2>/dev/null; }

# =====================================================================
# TÌNH HUỐNG 1 — Xoá rồi mà file cứ mọc lại (hai tiến trình nền vô hại)
# =====================================================================

TH1_SCRIPT="tien-ich/.cu/dong-bo-tam.sh"

setup_th1() {
  mkdir -p "$TH1/xuat" "$TH1/tien-ich/.cu" "$STATE"

  # Thủ phạm: cứ 2 giây ghi lại 5 file tạm (số file cố định, không đầy đĩa).
  cat > "$TH1/$TH1_SCRIPT" <<'SH'
#!/usr/bin/env bash
# Script dong bo cu, dung ra phai tat tu thang truoc
while true; do
  for i in 1 2 3 4 5; do
    printf 'file tam so %s, tao luc %s\n' "$i" "$(date +%T)" > "$1/tam-$i.dat"
  done
  sleep 2
done
SH
  # Vô hại: ghi nhịp tim của hệ thống giám sát vào cùng thư mục.
  cat > "$TH1/tien-ich/giam-sat.sh" <<'SH'
#!/usr/bin/env bash
# He thong giam sat: ghi nhip tim moi 2 giay. KHONG DUOC TAT.
while true; do
  date +%T > "$1/nhip-tim.txt"
  sleep 2
done
SH
  printf 'Thu muc tien ich cua phong kinh doanh.\ngiam-sat.sh: bat buoc phai chay lien tuc.\n' > "$TH1/tien-ich/doc-toi.txt"
  printf 'bao cao thang 10: da chot\n' > "$TH1/xuat/bao-cao-thang-10.txt"

  start_bg bash "$TH1/tien-ich/giam-sat.sh" "$TH1/xuat"
  tail -n 1 "$PID_FILE" > "$STATE/giam-sat"
  start_bg bash "$TH1/$TH1_SCRIPT" "$TH1/xuat"
  tail -n 1 "$PID_FILE" > "$STATE/thu-pham"
}

_th1_dung_dung() {
  _song "$(_pid giam-sat)" && [[ -n "$(_pid thu-pham)" ]] && ! _song "$(_pid thu-pham)"
}

_th1_script() {
  local got
  got="$(ans th1-script.txt | head -n 1 | sed 's|^\./||')"
  [[ "$got" == "$TH1_SCRIPT" ]]
}

check_th1() {
  check "TH1.1 [c4-b1]: Tìm ra PID của tiến trình tạo lại file" \
    "Ôn lại c4-b1 (liệt kê tiến trình, đọc cột lệnh đầy đủ)" \
    _eq th1-pid.txt "$(_pid thu-pham)"
  check "TH1.2 [c4-b1]: Đã dừng đúng tiến trình đó, giám sát vẫn chạy" \
    "Ôn lại c4-b1 (gửi tín hiệu cho đúng PID). Nếu lỡ tắt giám sát hoặc đã khởi động lại máy: chạy lại setup" \
    _th1_dung_dung
  check "TH1.3 [c4-b1]: Chỉ ra nơi đặt script gốc" \
    "Ôn lại c4-b1 (dòng lệnh của tiến trình cho biết file nào đang chạy)" \
    _th1_script
}

# =====================================================================
# TÌNH HUỐNG 2 — Sao lưu báo thành công, tới lúc cần thì rỗng
# =====================================================================

NGAY_TOT=4   # ngày cuối cùng còn bản sao lưu dùng được

# Dữ liệu khách hàng của ngày $1 (mỗi ngày nhiều hơn ngày trước 3 dòng).
_th2_khach() {
  local i
  printf 'ma,ten,dien_thoai\n'
  for i in $(seq 1 $((40 + $1 * 3))); do
    printf 'KH%03d,Khach hang %d,09%08d\n' "$i" "$i" $((i * 7919))
  done
}

_th2_lich_goc() {
  cat <<'CRON'
# Lich chay cua may chu ban hang
# phut gio ngay thang thu  lenh
*/15 * * * * /opt/ban-hang/kiem-tra-ket-noi.sh
2 30 * * * /opt/ban-hang/sao-luu.sh
0 6 * * 1 /opt/ban-hang/bao-cao-tuan.sh
CRON
}

setup_th2() {
  local d tmp="$TH2/.tam"
  mkdir -p "$TH2/sao-luu"
  for d in 1 2 3 4 5 6 7; do
    rm -rf "$tmp"; mkdir -p "$tmp/du-lieu"
    if ((d <= NGAY_TOT)); then _th2_khach "$d" > "$tmp/du-lieu/khach-hang.csv"
    else : > "$tmp/du-lieu/khach-hang.csv"; fi
    printf 'phien ban 2.1\n' > "$tmp/du-lieu/phien-ban.txt"
    (cd "$tmp" && tar -czf "../sao-luu/db-2025-11-0$d.tar.gz" du-lieu)
  done
  rm -rf "$tmp"
  # Bản ngày 5 còn bị cắt cụt giữa chừng.
  head -c 90 "$TH2/sao-luu/db-2025-11-05.tar.gz" > "$TH2/sao-luu/cut" && mv -f "$TH2/sao-luu/cut" "$TH2/sao-luu/db-2025-11-05.tar.gz"
  for d in 1 2 3 4 5 6 7; do
    touch -d "2025-11-0$d 14:30" "$TH2/sao-luu/db-2025-11-0$d.tar.gz"
    printf '2025-11-0%d 14:30:01 bat dau sao luu\n2025-11-0%d 14:30:02 SAO LUU THANH CONG: db-2025-11-0%d.tar.gz\n' "$d" "$d" "$d"
  done > "$TH2/nhat-ky-sao-luu.txt"
  _th2_lich_goc > "$TH2/lich-chay.txt"
}

_th2_khoi_phuc() {
  local f="$TH2/khoi-phuc/khach-hang.csv"
  [[ -f "$f" && "$(cat "$f")" == "$(_th2_khach "$NGAY_TOT")" ]]
}

# Dòng sao lưu phải là 2 giờ 30 sáng mỗi ngày; hai dòng kia giữ nguyên.
_th2_lich() {
  local f="$TH2/lich-chay.txt" p g ng th tu lenh thua
  [[ -f "$f" ]] || return 1
  grep -qxF '*/15 * * * * /opt/ban-hang/kiem-tra-ket-noi.sh' "$f" || return 1
  grep -qxF '0 6 * * 1 /opt/ban-hang/bao-cao-tuan.sh' "$f" || return 1
  [[ "$(grep -v '^[[:space:]]*#' "$f" | grep -c 'sao-luu\.sh')" == 1 ]] || return 1
  read -r p g ng th tu lenh thua < <(grep -v '^[[:space:]]*#' "$f" | grep 'sao-luu\.sh')
  [[ "$p" == 30 && "$g" =~ ^0?2$ && "$ng$th" == '**' && ( "$tu" == '*' || "$tu" == '0-6' ) ]] &&
    [[ "$lenh" == /opt/ban-hang/sao-luu.sh && -z "$thua" ]]
}

check_th2() {
  check "TH2.1 [c4-b6]: Tìm ra bản sao lưu cuối cùng còn dùng được" \
    "Ôn lại c4-b6 (xem bên trong file nén mà không cần giải nén, để ý dung lượng)" \
    ans_eq th2-ban-tot.txt "db-2025-11-0$NGAY_TOT.tar.gz"
  check "TH2.2 [c4-b6]: Đã khôi phục danh sách khách hàng" \
    "Ôn lại c4-b6 (giải nén, chọn nơi đặt file)" \
    _th2_khoi_phuc
  check "TH2.3 [c4-b4]: Lịch sao lưu đã đúng giờ yêu cầu" \
    "Ôn lại c4-b4 (thứ tự 5 trường thời gian)" \
    _th2_lich
}

# =====================================================================
# TÌNH HUỐNG 3 — Dịch vụ không chịu lên sau khi khởi động lại máy
# =====================================================================

TH3_DONG_SAI="ExecStart=/opt/dat-lich/chay.sh --cong 8080"
TH3_DONG_DUNG="ExecStart=/opt/dat-lich-v2/chay.sh --cong 8080"

_th3_unit_goc() {
  cat <<EOF2
[Unit]
Description=Trang dat lich sua may An Tam
After=network.target

[Service]
User=datlich
WorkingDirectory=/opt/dat-lich-v2
$TH3_DONG_SAI
Restart=on-failure
EOF2
}

_th3_log() {
  local i
  for i in $(seq 1 110); do
    printf 'Nov 03 06:%02d:%02d sv-web CRON[%d]: (root) CMD (/usr/lib/kiem-tra-dia)\n' $((i / 4)) $((i * 13 % 60)) $((1100 + i))
  done
  printf 'Nov 03 06:30:10 sv-web systemd[1]: Failed to start cups.service - CUPS Scheduler.\n'
  printf 'Nov 03 06:31:02 sv-web systemd[1]: Started ssh.service - OpenBSD Secure Shell server.\n'
  for i in 1 2 3 4 5; do
    printf 'Nov 03 06:31:%02d sv-web systemd[1]: Starting dat-lich.service - Trang dat lich sua may An Tam...\n' $((i * 6 + 1))
    printf 'Nov 03 06:31:%02d sv-web (chay.sh)[%d]: dat-lich.service: Failed to locate executable /opt/dat-lich/chay.sh: No such file or directory\n' $((i * 6 + 2)) $((1400 + i))
    printf 'Nov 03 06:31:%02d sv-web systemd[1]: dat-lich.service: Main process exited, code=exited, status=203/EXEC\n' $((i * 6 + 2))
  done
  printf 'Nov 03 06:31:33 sv-web systemd[1]: dat-lich.service: Start request repeated too quickly.\n'
  for i in $(seq 1 110); do
    printf 'Nov 03 %02d:%02d:%02d sv-web sshd[%d]: Connection closed by 10.0.0.%d port %d\n' $((7 + i / 60)) $((i % 60)) $((i * 17 % 60)) $((2000 + i)) $((i % 9 + 2)) $((40000 + i * 31))
  done
}

setup_th3() {
  mkdir -p "$TH3"
  _th3_unit_goc > "$TH3/dat-lich.service"
  _th3_log > "$TH3/nhat-ky.txt"
  cat > "$TH3/ghi-chu-nang-cap.txt" <<'TXT'
Ghi chu nang cap 2025-11-02 (Tuan)
- Da chuyen toan bo chuong trinh dat lich tu thu muc cu sang /opt/dat-lich-v2/
- Ten file chay van la chay.sh, cong 8080 giu nguyen
- Da xoa thu muc cu. Chua khoi dong lai may de thu.
TXT
}

# Unit đúng: ExecStart mới, có [Install] WantedBy=multi-user.target, các dòng khác còn nguyên.
_th3_unit_dung() {
  local f="$TH3/dat-lich.service" dong
  [[ -f "$f" ]] || return 1
  while IFS= read -r dong; do
    [[ -z "$dong" ]] || grep -qxF -- "$dong" "$f" || return 1
  done < <(_th3_unit_goc | grep -v '^ExecStart=')
  [[ "$(grep -c '^ExecStart=' "$f")" == 1 ]] && grep -qxF -- "$TH3_DONG_DUNG" "$f" &&
    awk '/^\[/ { s = $0 } s == "[Install]" && /^WantedBy=multi-user\.target[[:space:]]*$/ { ok = 1 } END { exit !ok }' "$f"
}

check_th3() {
  check "TH3.1 [c4-b2]: Chỉ ra dòng cấu hình sai" \
    "Ôn lại c4-b2 (ý nghĩa từng dòng trong unit file)" \
    _eq th3-dong-sai.txt "$TH3_DONG_SAI"
  check "TH3.2 [c4-b2]: Unit file chạy đúng chương trình và tự lên cùng máy" \
    "Ôn lại c4-b2 (phần nào quyết định lệnh chạy, phần nào để enable có tác dụng)" \
    _th3_unit_dung
  check "TH3.3 [c4-b3]: Thời điểm dịch vụ báo lỗi lần đầu" \
    "Ôn lại c4-b3 (lọc nhật ký theo tên dịch vụ)" \
    _eq th3-luc-loi.txt "$(_th3_log | grep 'dat-lich.service: Failed' | head -n 1 | awk '{print $3}')"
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
