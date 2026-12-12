#!/usr/bin/env bash
# Lab c7-b3 — Chính sách mật khẩu và khoá tài khoản (PAM)
# Cách dùng: bash lab.sh setup | check | reset

LAB_ID="c7-b3"
LAB_TITLE="Chính sách mật khẩu và khoá tài khoản (PAM)"
source "$(dirname "${BASH_SOURCE[0]}")/../lib/lab-common.sh"

MOCK="$LAB_DIR/web01"
NEW_CONF="$LAB_DIR/pwquality.conf"
LAB_USER="labuser7"
EXPIRE_DATE="2027-06-30"
ORPHAN="hoa.vu"
BAD_SVC="svc_report"
# 5 thiết lập trái với NIST SP 800-63B-4 trong bản sao của web-01 (viết thường)
NIST_BAD=$'dictcheck\nminclass\nminlen\npass_max_days\nusercheck'
# Danh sách mật khẩu mẫu để thử bằng pwscore (đều là mật khẩu giả lập)
PW_LIST=(
  '123456'
  'password'
  'Summer2026!'
  'qwertyuiop'
  'Xk7.pQ2m'
  'correct horse battery staple'
  'hoa-sen-no-tren-ho-tay-luc-binh-minh'
)

do_setup() {
  mkdir -p "$MOCK"

  cat > "$MOCK/pwquality.conf" <<'EOF'
# BẢN SAO /etc/security/pwquality.conf của máy chủ web-01 (chỉ để audit, KHÔNG phải file thật)
# Ghi chú của admin cũ: "chuẩn bảo mật từ năm 2015, cấm sửa"
minlen = 8
minclass = 4
dictcheck = 0
usercheck = 0
retry = 3
enforce_for_root
EOF

  cat > "$MOCK/login.defs" <<'EOF'
# BẢN SAO /etc/login.defs của máy chủ web-01 (rút gọn, chỉ để audit)
PASS_MAX_DAYS   30
ENCRYPT_METHOD  YESCRYPT
UID_MIN         1000
EOF

  cat > "$MOCK/passwd" <<'EOF'
root:x:0:0:root:/root:/bin/bash
daemon:x:1:1:daemon:/usr/sbin:/usr/sbin/nologin
bin:x:2:2:bin:/bin:/usr/sbin/nologin
sync:x:4:65534:sync:/bin:/bin/sync
backup:x:34:34:backup:/var/backups:/usr/sbin/nologin
www-data:x:33:33:www-data:/var/www:/usr/sbin/nologin
sshd:x:105:65534::/run/sshd:/usr/sbin/nologin
mysql:x:110:115:MySQL Server,,,:/nonexistent:/bin/false
svc_monitor:x:996:996:Agent giam sat (team SOC):/opt/monitor:/usr/sbin/nologin
svc_report:x:997:997:Dich vu xuat bao cao (cron):/opt/report:/bin/bash
an.nguyen:x:1001:1001:Nguyen Van An,,,:/home/an.nguyen:/bin/bash
binh.tran:x:1002:1002:Tran Thi Binh,,,:/home/binh.tran:/usr/bin/zsh
dung.pham:x:1004:1004:Pham Thi Dung,,,:/home/dung.pham:/bin/bash
hoa.vu:x:1005:1005:Vu Thi Hoa,,,:/home/hoa.vu:/bin/bash
khanh.do:x:1006:1006:Do Minh Khanh,,,:/home/khanh.do:/bin/bash
breakglass:x:1090:1090:Tai khoan khan cap,,,:/home/breakglass:/bin/bash
nobody:x:65534:65534:nobody:/nonexistent:/usr/sbin/nologin
EOF

  cat > "$MOCK/dang-nhap-cuoi.txt" <<'EOF'
# Lần đăng nhập cuối của từng tài khoản trên web-01 (xuất từ lastlog ngày 2026-12-12)
Username         Port     From             Latest
root                                       **Never logged in**
daemon                                     **Never logged in**
svc_monitor                                **Never logged in**
svc_report       pts/3    203.0.113.45     Tue Dec  8 02:13:44 +0700 2026
an.nguyen        pts/0    10.10.1.21       Fri Dec 11 08:42:10 +0700 2026
binh.tran        pts/1    10.10.1.35       Thu Dec 10 14:05:51 +0700 2026
dung.pham        pts/0    10.10.1.22       Fri Dec 11 09:15:02 +0700 2026
hoa.vu           pts/2    10.10.1.40       Fri Mar 28 17:30:12 +0700 2025
khanh.do         pts/1    10.10.1.51       Wed Dec  9 10:20:33 +0700 2026
breakglass                                 **Never logged in**
EOF

  cat > "$LAB_DIR/nhan-su.csv" <<'EOF'
ma_nv,ho_ten,username,phong_ban,trang_thai
NV001,Nguyen Van An,an.nguyen,IT,dang-lam
NV002,Tran Thi Binh,binh.tran,Ke toan,dang-lam
NV004,Pham Thi Dung,dung.pham,IT,dang-lam
NV006,Do Minh Khanh,khanh.do,Kinh doanh,dang-lam
NV007,Le Thu Trang,trang.le,Nhan su,dang-lam
EOF

  cat > "$LAB_DIR/tai-khoan-dac-biet.txt" <<'EOF'
# Tài khoản đặc biệt đã được phê duyệt (cập nhật 2026-10-01)
# tài khoản   | loại        | chủ sở hữu (owner) | ghi chú
breakglass    | break-glass | Trưởng phòng IT    | mật khẩu niêm phong trong két, có cảnh báo khi đăng nhập
svc_monitor   | service     | Team SOC           | agent giám sát, không đăng nhập tương tác
svc_report    | service     | Team BI            | chạy cron xuất báo cáo, không đăng nhập tương tác
EOF

  printf '%s\n' "${PW_LIST[@]}" > "$LAB_DIR/mat-khau-mau.txt"

  cat > "$LAB_DIR/README-LAB.txt" <<'EOF'
Lab c7-b3
- web01/ chứa BẢN SAO cấu hình và danh sách tài khoản của máy chủ web-01 để audit.
- Viết cấu hình mới vào ~/lab/c7-b3/pwquality.conf (KHÔNG sửa /etc/security/pwquality.conf thật).
- KHÔNG sửa bất kỳ file nào trong /etc/pam.d hay /etc/security: sai một dòng có thể khoá bạn khỏi máy.
- Câu trả lời ghi vào answers/q1.txt ... q6.txt.
- Nhiệm vụ 6 tạo user thật labuser7 (cần sudo). reset sẽ xoá nó.
EOF

  if ! command -v pwscore >/dev/null 2>&1; then
    warn "Chưa có pwscore (cần cho Nhiệm vụ 3). Cài: sudo apt update && sudo apt install -y libpwquality-tools cracklib-runtime"
  fi
  if command -v getent >/dev/null 2>&1 && getent passwd "$LAB_USER" >/dev/null 2>&1; then
    warn "User $LAB_USER đã có sẵn trên máy (có thể từ lần làm trước). 'bash lab.sh reset' sẽ xoá nó."
  fi
}

# --- Q1: thiết lập trái NIST -------------------------------------------
# Lấy tên thiết lập ở đầu mỗi dòng (bỏ "= giá trị", bỏ gạch đầu dòng), viết thường.
_ans_keys() {
  ans "$1" | tr '[:upper:]' '[:lower:]' |
    sed -E 's/^[-*][[:space:]]*//; s/[[:space:]]*=.*$//; s/[[:space:]].*$//' |
    grep -v '^$' | LC_ALL=C sort -u
}

_q1_ok() {
  [[ "$(_ans_keys q1.txt)" == "$(printf '%s\n' "$NIST_BAD" | LC_ALL=C sort -u)" ]]
}

# --- Nhiệm vụ 2: pwquality.conf mới ------------------------------------
# _conf_val FILE KEY — giá trị cuối cùng của KEY (bỏ chú thích và khoảng trắng).
_conf_val() {
  awk -v k="$2" '
    { sub(/\r$/, ""); sub(/#.*/, ""); line = $0; gsub(/[ \t]/, "", line) }
    index(line, k "=") == 1 { v = substr(line, length(k) + 2) }
    END { if (v != "") print v }' "$1"
}

# _conf_flag FILE KEY — có dòng chỉ chứa KEY (cờ không có giá trị).
_conf_flag() {
  awk -v k="$2" '
    { sub(/\r$/, ""); sub(/#.*/, ""); gsub(/^[ \t]+|[ \t]+$/, "") }
    $0 == k { found = 1 }
    END { exit !found }' "$1"
}

# In từng điểm còn thiếu của pwquality.conf mới; không in gì = đạt.
_pwq_problems() {
  local f="$NEW_CONF" v k
  if [[ ! -f "$f" ]]; then
    echo "chưa có file ~/lab/c7-b3/pwquality.conf"
    return
  fi
  v="$(_conf_val "$f" minlen)"
  [[ "$v" =~ ^[0-9]+$ ]] && ((v >= 15)) || echo "minlen phải từ 15 trở lên"
  v="$(_conf_val "$f" minclass)"
  [[ -z "$v" || "$v" == "0" ]] || echo "minclass phải = 0 (hoặc bỏ dòng này)"
  for k in dcredit ucredit lcredit ocredit; do
    v="$(_conf_val "$f" "$k")"
    [[ -z "$v" || "$v" == "0" ]] || echo "$k phải = 0 (hoặc bỏ dòng này)"
  done
  [[ "$(_conf_val "$f" dictcheck)" == "1" ]] || echo "cần dictcheck = 1"
  [[ "$(_conf_val "$f" usercheck)" == "1" ]] || echo "cần usercheck = 1"
  _conf_flag "$f" enforce_for_root || echo "cần dòng enforce_for_root"
}

# --- Nhiệm vụ 3: pwscore (đáp án tính lúc chấm, theo cấu hình thật của máy) --
_have_pwscore() { command -v pwscore >/dev/null 2>&1; }

# _pw_score MK — in điểm (0-100) nếu pwscore chấp nhận; mã thoát khác 0 nếu bị từ chối.
_pw_score() { printf '%s\n' "$1" | LC_ALL=C pwscore 2>/dev/null; }

_pw_rejected() {
  local p
  for p in "${PW_LIST[@]}"; do
    _pw_score "$p" >/dev/null || printf '%s\n' "$p"
  done
}

# Mọi mật khẩu được chấp nhận có điểm thấp nhất (có thể hơn một nếu bằng điểm).
_pw_lowest() {
  local p s min=101 out=""
  for p in "${PW_LIST[@]}"; do
    s="$(_pw_score "$p")" || continue
    [[ "$s" =~ ^[0-9]+$ ]] || continue
    if ((s < min)); then
      min=$s
      out="$p"
    elif ((s == min)); then
      out+=$'\n'"$p"
    fi
  done
  [[ -n "$out" ]] && printf '%s\n' "$out"
}

_q4_ok() {
  local got
  got="$(ans q4.txt | head -n 1)"
  [[ -n "$got" ]] && _pw_lowest | grep -qxF -- "$got"
}

# --- Nhiệm vụ 6: labuser7 trên máy thật --------------------------------
SHADOW_LINE=""
_user_exists() { getent passwd "$LAB_USER" >/dev/null 2>&1; }
_load_shadow() { SHADOW_LINE="$(sudo getent shadow "$LAB_USER" 2>/dev/null)"; }

_expire_ok() {
  local d e
  _user_exists || return 1
  d="$(cut -d: -f8 <<<"$SHADOW_LINE")"
  e=$(( $(date -u -d "$EXPIRE_DATE" +%s) / 86400 ))
  [[ "$d" =~ ^[0-9]+$ ]] && ((d >= e - 1 && d <= e + 1))
}

# Bị khoá nhưng vẫn còn hash thật phía sau dấu ! (tức là đã đặt mật khẩu rồi mới khoá).
_locked_with_pw() {
  local h re='^!+[$]'
  _user_exists || return 1
  h="$(cut -d: -f2 <<<"$SHADOW_LINE")"
  [[ $h =~ $re ]]
}

_lock_hint() {
  local h
  if ! _user_exists; then
    echo "Chưa có user $LAB_USER: sudo useradd -m -s /bin/bash $LAB_USER"
    return
  fi
  h="$(cut -d: -f2 <<<"$SHADOW_LINE")"
  case "$h" in
    '!'[$]*|'!!'[$]*) echo "Đã đạt" ;;
    '$'*) echo "Đã có mật khẩu nhưng chưa khoá: sudo usermod -L $LAB_USER" ;;
    *) echo "$LAB_USER chưa có mật khẩu (trường hash chỉ là '$h'). Đặt trước: sudo passwd $LAB_USER, rồi mới khoá: sudo usermod -L $LAB_USER" ;;
  esac
}

do_check() {
  check "Q1: 5 thiết lập của web-01 trái với NIST SP 800-63B-4" \
    "Đối chiếu bảng NIST ở mục 4 bài học. 4 tên trong pwquality.conf, 1 tên trong login.defs, mỗi dòng chỉ ghi tên thiết lập" \
    _q1_ok

  local probs
  probs="$(_pwq_problems | paste -sd ';' - | sed 's/;/; /g')"
  check "Nhiệm vụ 2: ~/lab/c7-b3/pwquality.conf đạt yêu cầu" \
    "Còn thiếu: ${probs:-không}" \
    test -z "$probs"

  if _have_pwscore; then
    if ! _pw_score 'hoa-sen-no-tren-ho-tay-luc-binh-minh' >/dev/null; then
      warn "pwscore từ chối cả passphrase dài. Có thể máy thiếu từ điển cracklib: sudo apt install -y cracklib-runtime"
    fi
    check "Q3: Các mật khẩu bị pwscore từ chối" \
      "Thử từng dòng của mat-khau-mau.txt: printf '%s\\n' 'mật-khẩu' | pwscore. Dòng nào in lỗi 'Password quality check failed' là bị từ chối" \
      ans_set_eq q3.txt "$(_pw_rejected)"
    check "Q4: Mật khẩu được chấp nhận nhưng có điểm thấp nhất" \
      "Chỉ xét các mật khẩu pwscore in ra một con số; ghi nguyên văn mật khẩu có số nhỏ nhất" \
      _q4_ok
  else
    local h="Chưa có pwscore. Cài: sudo apt install -y libpwquality-tools cracklib-runtime"
    check "Q3: Các mật khẩu bị pwscore từ chối" "$h" false
    check "Q4: Mật khẩu được chấp nhận nhưng có điểm thấp nhất" "$h" false
  fi

  check "Q5: Tài khoản mồ côi (orphaned) trên web-01" \
    "Tài khoản người (UID >= 1000, shell thật) không có trong nhan-su.csv và cũng không có trong tai-khoan-dac-biet.txt" \
    ans_eq q5.txt "$ORPHAN"

  check "Q6: Tài khoản dịch vụ bị cấu hình sai" \
    "UID < 1000, không phải root, nhưng shell lại là shell đăng nhập thật (không phải nologin/false/sync)" \
    ans_eq q6.txt "$BAD_SVC"

  if command -v getent >/dev/null 2>&1; then
    if _user_exists; then
      need_sudo "đọc dòng của $LAB_USER trong /etc/shadow (hạn dùng và trạng thái khoá)"
      _load_shadow
    fi
    check "Nhiệm vụ 6: $LAB_USER tồn tại và hết hạn tài khoản ngày $EXPIRE_DATE" \
      "sudo useradd -m -s /bin/bash $LAB_USER; sudo chage -E $EXPIRE_DATE $LAB_USER; kiểm tra: sudo chage -l $LAB_USER" \
      _expire_ok
    check "Nhiệm vụ 6: $LAB_USER có mật khẩu và đã bị khoá (passwd -S báo L)" \
      "$(_lock_hint)" \
      _locked_with_pw
  else
    warn "Máy không có 'getent' (không phải Linux thật?) — bỏ qua 2 mục chấm của Nhiệm vụ 6."
  fi
}

do_reset_extra() {
  command -v getent >/dev/null 2>&1 || return 0
  getent passwd "$LAB_USER" >/dev/null 2>&1 || return 0
  need_sudo "xoá user $LAB_USER đã tạo trong lab"
  sudo userdel -r "$LAB_USER" >/dev/null 2>&1 || sudo userdel "$LAB_USER" >/dev/null 2>&1
  if getent group "$LAB_USER" >/dev/null 2>&1; then
    sudo groupdel "$LAB_USER" >/dev/null 2>&1
  fi
  if getent passwd "$LAB_USER" >/dev/null 2>&1; then
    warn "Chưa xoá được $LAB_USER. Thử tay: sudo userdel -r $LAB_USER"
  else
    info "Đã xoá user $LAB_USER."
  fi
}

lab_main "$@"
