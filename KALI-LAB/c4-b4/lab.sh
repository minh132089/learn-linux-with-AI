#!/usr/bin/env bash
# Lab c4-b4 — Cron và dấu hiệu persistence
# Cách dùng: bash lab.sh setup | check | reset

LAB_ID="c4-b4"
LAB_TITLE="Cron và dấu hiệu persistence"
source "$(dirname "${BASH_SOURCE[0]}")/../lib/lab-common.sh"

STATE="$LAB_DIR/.state"
EVIL="$LAB_DIR/.cache/.sys-update.sh"
SINK="$LAB_DIR/data/.sync.dat"
LEGIT_MARK="lab-c4b4-legit"

do_setup() {
  need_cmd crontab || exit 1
  mkdir -p "$STATE" "$LAB_DIR/.cache" "$LAB_DIR/data" "$LAB_DIR/notes" "$LAB_DIR/backup"

  printf 'Ca truc 01: kiem tra canh bao dung luong o dia.\n' > "$LAB_DIR/notes/ca-truc-01.txt"
  printf 'Ca truc 02: file trong data/ tang lien tuc, chua ro nguyen nhan.\n' > "$LAB_DIR/notes/ca-truc-02.txt"
  printf 'id,ten\n1,report-q3\n' > "$LAB_DIR/data/khach-hang.csv"

  # Script "persistence" giả lập: vô hại, chỉ ghi thêm một dòng mỗi lần chạy.
  cat > "$EVIL" <<EOF
#!/bin/bash
# system update helper
echo "\$(date '+%F %T') sync chunk \$RANDOM\$RANDOM" >> "$SINK"
EOF
  chmod +x "$EVIL"

  # Lưu crontab hiện có của bạn (để chấm "không xoá nhầm") rồi thêm job lạ vào cuối.
  crontab -l 2>/dev/null | grep -vF -e "lab-c4b4" -e "$LAB_DIR" > "$STATE/crontab.orig"
  if ! { cat "$STATE/crontab.orig"; echo "* * * * * /bin/bash $EVIL >/dev/null 2>&1"; } | crontab -; then
    err "Không ghi được crontab. Kiểm tra: crontab -l"
    exit 1
  fi

  if command -v systemctl >/dev/null 2>&1 && ! systemctl is-active --quiet cron 2>/dev/null; then
    warn "Dịch vụ cron đang không chạy, nên job lạ chưa thực thi (nhưng vẫn là persistence)."
    warn "Muốn thấy nó chạy thật: sudo systemctl start cron (không bắt buộc cho lab)."
  fi
  info "Có thứ gì đó đang làm thư mục ~/lab/c4-b4/data/ phình to dần. Hãy điều tra!"
}

# --- Hàm hỗ trợ chấm ---------------------------------------------------
_cron() { crontab -l 2>/dev/null; }

_ans_schedule() {
  local got
  got="$(ans q1.txt | head -n 1 | tr -s ' \t' ' ')"
  [[ "$got" == "* * * * *" ]]
}

# _ans_path FILE đường_dẫn — chấp nhận cả dạng ~/...
_ans_path() {
  local got
  got="$(ans "$1" | head -n 1)"
  [[ "$got" == "~/"* ]] && got="$HOME/${got#\~/}"
  [[ -n "$got" && "$got" == "$2" ]]
}

_evil_present() { _cron | grep -qF '.sys-update.sh'; }

_orig_preserved() {
  local cur line
  cur="$(_cron)"
  [[ -f "$STATE/crontab.orig" ]] || return 1
  while IFS= read -r line; do
    [[ -z "${line//[[:space:]]/}" || "$line" =~ ^[[:space:]]*# ]] && continue
    grep -qxF -- "$line" <<<"$cur" || return 1
  done < "$STATE/crontab.orig"
  return 0
}

_legit_job() {
  _cron | grep -qE "^[[:space:]]*\*/30[[:space:]]+\*[[:space:]]+\*[[:space:]]+\*[[:space:]]+\*[[:space:]]+.*tar.*notes.*#[[:space:]]*${LEGIT_MARK}[[:space:]]*$"
}

_has_archive() { compgen -G "$LAB_DIR/backup/*.tar.gz" >/dev/null; }

do_check() {
  check "Q1: Lịch chạy (5 trường thời gian) của job lạ" \
    "crontab -l; ghi đúng 5 trường đầu của dòng đáng ngờ" \
    _ans_schedule

  check "Q2: Đường dẫn đầy đủ của script mà job lạ chạy" \
    "Đường dẫn nằm ngay sau /bin/bash trong dòng crontab đó" \
    _ans_path q2.txt "$EVIL"

  check "Q3: File mà script đó ghi vào" \
    "cat script ở Q2; file đích nằm sau dấu >>" \
    _ans_path q3.txt "$SINK"

  check "Q4: Job lạ chạy bao nhiêu lần mỗi giờ" \
    "* ở trường phút nghĩa là mọi phút" \
    ans_num q4.txt 60

  check "Nhiệm vụ 4: Đã gỡ job lạ khỏi crontab" \
    "crontab -e rồi xoá đúng dòng chứa .sys-update.sh, lưu lại" \
    not _evil_present

  check "Nhiệm vụ 4: Các job có sẵn của bạn vẫn còn nguyên" \
    "Đừng dùng crontab -r! Nếu lỡ xoá, xem lại $STATE/crontab.orig và thêm lại" \
    _orig_preserved

  check "Nhiệm vụ 5: Có job sao lưu notes mỗi 30 phút, gắn nhãn # $LEGIT_MARK" \
    "Dạng: */30 * * * * tar -czf ... notes # $LEGIT_MARK (nhớ escape % thành \\%)" \
    _legit_job

  check "Nhiệm vụ 5: Đã chạy thử lệnh sao lưu, có file .tar.gz trong backup/" \
    "Chạy tay đúng lệnh tar bạn đặt trong crontab (nhớ bỏ dấu \\ trước % khi chạy ngoài cron)" \
    _has_archive

  check "Q5: Lệnh liệt kê mọi systemd timer" \
    "Xem mục 4 bài học" \
    ans_has q5.txt 'systemctl[[:space:]]+list-timers'

  check "Q6: Thư mục chứa file cron do gói phần mềm cài vào" \
    "Xem mục 3 bài học; ghi đường dẫn thư mục" \
    ans_has q6.txt '^/etc/cron\.d/?$'
}

do_reset_extra() {
  command -v crontab >/dev/null 2>&1 || return 0
  local cur rest
  cur="$(crontab -l 2>/dev/null)" || return 0
  grep -qF -e "lab-c4b4" -e "$LAB_DIR" <<<"$cur" || return 0
  rest="$(grep -vF -e "lab-c4b4" -e "$LAB_DIR" <<<"$cur")"
  if [[ -n "${rest//[[:space:]]/}" ]]; then
    printf '%s\n' "$rest" | crontab -
  else
    crontab -r 2>/dev/null
  fi
  info "Đã gỡ các dòng crontab của lab c4-b4 (job khác của bạn được giữ nguyên)."
}

lab_main "$@"
