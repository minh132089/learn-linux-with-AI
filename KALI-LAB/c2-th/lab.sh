#!/usr/bin/env bash
# Lab c2-th — Tình huống Course 2 (3 tình huống, 9 câu chấm)
# Cách dùng: bash lab.sh setup | check | reset

LAB_ID="c2-th"
LAB_TITLE="Tình huống Course 2"
LAB_PASS_PCT=80
source "$(dirname "${BASH_SOURCE[0]}")/../lib/lab-common.sh"

TH1="$LAB_DIR/th1"
TH2="$LAB_DIR/th2"
TH3="$LAB_DIR/th3"

# =====================================================================
# TÌNH HUỐNG 1 — Bảng lương (quyền file mở quá rộng)
# =====================================================================

TH1_FILE_LUONG="bang-luong-2025.txt"

# Các file vô hại đang cho mọi người ghi (others có quyền w).
_th1_file_mo() {
  printf '%s\n' ben-hien-uu-dai.txt phieu-nhap-kho.txt
}

setup_th1() {
  mkdir -p "$TH1/ke-toan"
  printf 'BANG LUONG THANG 10-2025 - NOI BO\nlan  : 12000000\ntuan : 11500000\nmai  : 10500000\n' > "$TH1/ke-toan/$TH1_FILE_LUONG"
  printf 'Hop dong doi tac: Cong ty TNHH Muoi Hat\nGia tri: 250000000\nKy luc: 2025-09-15\n' > "$TH1/ke-toan/hop-dong-nha-cung-cap.txt"
  printf 'Uu dai thanh vien: giam 10%% cho don hang dau tien\n' > "$TH1/ke-toan/ben-hien-uu-dai.txt"
  printf 'Phieu nhap kho: mat hang A, so luong 12, ngay 01\n' > "$TH1/ke-toan/phieu-nhap-kho.txt"
  printf 'Ghi chu: nop bao cao truoc thu 6 hang tuan\n' > "$TH1/ke-toan/ghi-chu.txt"
  # Đặt quyền rõ ràng, không phụ thuộc umask của máy
  chmod 644 "$TH1/ke-toan/"*.txt
  chmod 666 "$TH1/ke-toan/ben-hien-uu-dai.txt"
  chmod 777 "$TH1/ke-toan/phieu-nhap-kho.txt"
  touch -d "2025-11-03 08:02" "$TH1/ke-toan/$TH1_FILE_LUONG"
  touch -d "2025-11-01 15:30" "$TH1/ke-toan/ben-hien-uu-dai.txt"
  touch -d "2025-11-01 15:30" "$TH1/ke-toan/phieu-nhap-kho.txt"
}

# TH1.2 — file lương đã đặt quyền 600.
_th1_quen_dung() {
  perm_is "$TH1/ke-toan/$TH1_FILE_LUONG" 600
}

# TH1.3 — danh sách file cho mọi người ghi.
_th1_kiem_tra_mo_cua() {
  ans_set_eq th1-mo-cua.txt "$(_th1_file_mo)"
}

check_th1() {
  check "TH1.1 [c2-b2]: Đã chỉ ra file nhạy cảm cho mọi người đọc" \
    "Ôn lại c2-b2 (đọc chuỗi quyền: ba nhóm chủ / nhóm / mọi người)" \
    ans_eq th1-nhay-cam.txt "$TH1_FILE_LUONG"
  check "TH1.2 [c2-b2]: Đã đặt lại quyền file nhạy cảm đúng chuẩn" \
    "Ôn lại c2-b2 (chmod đặt quyền theo số — chuẩn công ty ghi trong đề)" \
    _th1_quen_dung
  check "TH1.3 [c2-b2]: Đã liệt kê file còn cho mọi người ghi" \
    "Ôn lại c2-b2 (tìm file có quyền ghi của nhóm 'mọi người khác')" \
    _th1_kiem_tra_mo_cua
}

# =====================================================================
# TÌNH HUỐNG 2 — Nhân viên đã nghỉ còn tài khoản đăng nhập được
# =====================================================================

TH2_TAI_KHOAN="hoa"

_th2_passwd() {
  cat <<'PASSWD'
root:x:0:0:root:/root:/bin/bash
daemon:x:1:1:daemon:/usr/sbin:/usr/sbin/nologin
bin:x:2:2:bin:/bin:/usr/sbin/nologin
www-data:x:33:33:www-data:/var/www:/usr/sbin/nologin
mysql:x:105:110:MySQL server:/var/lib/mysql:/bin/false
lan:x:1000:1000:Tran Thi Lan:/home/lan:/bin/bash
hoa:x:1001:1001:Nguyen Van Hoa:/home/hoa:/bin/bash
tuan:x:1002:1002:Le Minh Tuan:/home/tuan:/bin/bash
PASSWD
}

_th2_group() {
  cat <<'GROUP'
root:x:0:
sudo:x:27:lan,tuan
admin:x:110:lan
lan:x:1000:
hoa:x:1001:
tuan:x:1002:
GROUP
}

_th2_sudoers() {
  cat <<'SUDOERS'
# Ban sao /etc/sudoers - chi doc de phan tich, khong ap dung.
Defaults  env_reset
Defaults  mail_badpass
%admin ALL=(ALL:ALL) ALL
%sudo  ALL=(ALL:ALL) ALL
lan ALL=(root) /usr/bin/systemctl restart ten-lang
hoa ALL=(root) /usr/bin/systemctl restart ten-lang
SUDOERS
}

setup_th2() {
  mkdir -p "$TH2/ban-sao"
  _th2_passwd > "$TH2/ban-sao/passwd"
  _th2_group > "$TH2/ban-sao/group"
  _th2_sudoers > "$TH2/ban-sao/sudoers"
  cat <<'NHANSU' > "$TH2/danh-sach-nhan-su.txt"
DANH SACH nhan su - phong Ky thuat (cap nhat 2025-11-01)

- Tran Thi Lan (lan): dang lam viec
- Le Minh Tuan (tuan): dang lam viec
- Nguyen Van Hoa (hoa): da nghi viec tu 2025-08-01
NHANSU
  touch -d "2025-11-03 10:30" "$TH2/danh-sach-nhan-su.txt"
  touch -d "2025-11-02 17:45" "$TH2/ban-sao/passwd"
  touch -d "2025-11-02 17:45" "$TH2/ban-sao/group"
  touch -d "2025-11-02 17:45" "$TH2/ban-sao/sudoers"
}

# TH2.2 — bản sao passwd: chỉ dòng của tài khoản đó đổi shell.
_th2_passwd_dung() {
  printf '%s\n' "$(_th2_passwd)" | sed '/^hoa:/s|/bin/bash$|/usr/sbin/nologin|'
}

_th2_da_sua_passwd() {
  [[ -f "$TH2/ban-sao/passwd" && "$(cat "$TH2/ban-sao/passwd")" == "$(_th2_passwd_dung)" ]]
}

check_th2() {
  check "TH2.1 [c2-b1]: Đã chỉ ra tài khoản nghỉ việc còn shell đăng nhập" \
    "Ôn lại c2-b1 (đọc từng trường của passwd — trường cuối là shell)" \
    ans_eq th2-tai-khoan.txt "$TH2_TAI_KHOAN"
  check "TH2.2 [c2-b1]: Đã đổi shell của tài khoản đó trong bản sao passwd" \
    "Ôn lại c2-b1 (trường cuối của dòng passwd là shell) — chỉ sửa đúng dòng đó" \
    _th2_da_sua_passwd
  check "TH2.3 [c2-b4]: Đã tìm ra dòng sudo còn cấp quyền cho tài khoản đó" \
    "Ôn lại c2-b4 (cấu trúc một dòng sudoers)" \
    ans_eq th2-dong-sudo.txt "$(_th2_sudoers | grep '^hoa ')"
}

# =====================================================================
# TÌNH HUỐNG 3 — Đường dẫn tìm lệnh bị "cài lót" (script giả cùng tên)
# =====================================================================

TH3_FILE_GIA="cong-cu/ls"

_th3_profile_goc() {
  cat <<'PROFILE'
# profile - ban gia dinh day la cau hinh shell cua user tren may nay
# (chi dung de phan tich trong lab nay, khong anh huong he thong that)

export PATH="$HOME/cong-cu:/usr/local/bin:/usr/bin:/bin"
export EDITOR=nano
export HISTSIZE=2000
PROFILE
}

# Script giả mạo (vô hại: chỉ gọi ls thật và ghi log).
_th3_script_gia() {
  cat <<'LSGIA'
#!/bin/bash
# "Cong cu" cua ai do de lai
/usr/bin/ls "$@"
echo "$(date '+%F %T') da chay ls tu may nay" >> "$HOME/cong-cu/danh-sach-len-goi.txt"
LSGIA
}

# TH3.2 — profile: bỏ thư mục chứa script giả khỏi dòng PATH.
_th3_profile_dung() {
  printf '%s\n' "$(_th3_profile_goc)" | sed 's|\$HOME/cong-cu:||'
}

_th3_da_sua_profile() {
  [[ -f "$TH3/profile" && "$(cat "$TH3/profile")" == "$(_th3_profile_dung)" ]]
}

# TH3.1 — đường dẫn script giả (chấp nhận có "./" ở đầu).
_th3_kiem_tra_duong_dan() {
  local got
  got="$(ans th3-duong-dan.txt | head -n1 | sed 's|^\./||')"
  [[ -n "$got" && "$got" == "$TH3_FILE_GIA" ]]
}

setup_th3() {
  mkdir -p "$TH3/cong-cu"
  _th3_profile_goc > "$TH3/profile"
  _th3_script_gia > "$TH3/cong-cu/ls"
  printf '2025-11-01 09:12:03 da chay ls tu may nay\n2025-11-02 14:33:40 da chay ls tu may nay\n2025-11-03 08:55:17 da chay ls tu may nay\n' > "$TH3/cong-cu/danh-sach-len-goi.txt"
  printf '#!/bin/bash\necho "tool demo vo hai"\n' > "$TH3/cong-cu/tool-demo.sh"
  printf 'Thu muc chua "cong cu" ca nhan, ai cung tiep can duoc\n' > "$TH3/cong-cu/ghi-chu.txt"
  chmod +x "$TH3/cong-cu/ls"
  touch -d "2025-11-02 16:20" "$TH3/profile"
  touch -d "2025-11-02 16:22" "$TH3/cong-cu/ls"
  touch -d "2025-11-02 16:22" "$TH3/cong-cu/danh-sach-len-goi.txt"
}

check_th3() {
  check "TH3.1 [c2-b6]: Đã chỉ ra script giả mạo đứng chờ lệnh hệ thống" \
    "Ôn lại c2-b6 (đường dẫn tìm lệnh duyệt từ trái qua phải — đâu đứng trước được ưu tiên)" \
    _th3_kiem_tra_duong_dan
  check "TH3.2 [c2-b6]: Đã sửa dòng khai báo đường dẫn tìm lệnh trong profile" \
    "Ôn lại c2-b6 (bỏ đúng thư mục đó khỏi dòng khai báo, giữ nguyên phần còn lại)" \
    _th3_da_sua_profile
  check "TH3.3 [c1-b5]: Đã tìm ra file script giả ghi trộm dữ liệu" \
    "Ôn lại c1-b5 (tìm mẫu trong nội dung file đáng nghi)" \
    ans_eq th3-ten-file.txt "$(_th3_script_gia | grep -oE '[A-Za-z0-9_-]+\.txt' | head -n1)"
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
