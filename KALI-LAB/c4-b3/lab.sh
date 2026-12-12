#!/usr/bin/env bash
# Lab c4-b3 — Nhật ký hệ thống
# Cách dùng: bash lab.sh setup | check | reset

LAB_ID="c4-b3"
LAB_TITLE="Nhật ký hệ thống"
source "$(dirname "${BASH_SOURCE[0]}")/../lib/lab-common.sh"

TAG="lab-c4b3"
MY_TAG="lab-c4b3-me"
ERR_CODE="E-DB-0423"
INCIDENT_ID="INC-7781-KALI"

do_setup() {
  need_cmd logger journalctl || exit 1

  # Ghi một loạt log giả lập của "công việc sao lưu đêm" vào journal.
  logger -t "$TAG" -p user.info    "backup job started (job=nightly-db)"
  logger -t "$TAG" -p user.info    "backup job: dumping database 'customers'"
  logger -t "$TAG" -p user.info    "retrying upload (previous code E-NET-0100 cleared)"
  logger -t "$TAG" -p user.warning "disk usage on /var at 88%"
  logger -t "$TAG" -p user.err     "backup job failed with code $ERR_CODE"
  logger -t "$TAG" -p user.notice  "unusual login for user 'svc-backup' from 10.13.37.5, incident $INCIDENT_ID opened"
  logger -t "$TAG" -p user.info    "backup job finished with errors"
  sleep 1

  if ! journalctl -t "$TAG" --no-pager -q -o cat 2>/dev/null | grep -q 'nightly-db'; then
    warn "Chưa đọc được log vừa ghi. Kiểm tra quyền: id (cần nhóm adm) hoặc thử: sudo journalctl -t $TAG"
  fi
  info "Đã ghi 7 dòng log với tag '$TAG' vào journal."
}

# --- Hàm hỗ trợ chấm ---------------------------------------------------
_boot_count() {
  journalctl --list-boots --no-pager -q 2>/dev/null | grep -cE '^[[:space:]]*-?[0-9]+[[:space:]]'
}

_ans_auth_log() {
  if [[ -e /var/log/auth.log ]]; then
    ans_has q6.txt '^(co|có|yes|y)$'
  else
    ans_has q6.txt '^(khong|không|no|n)$'
  fi
}

_my_entry_exists() {
  journalctl -t "$MY_TAG" -p warning..warning -o cat --no-pager -q 2>/dev/null \
    | grep -qv '^-- No entries --$'
}

do_check() {
  check "Q1: Mã lỗi của dòng log mức err" \
    "journalctl -t $TAG -p err; cẩn thận, có một mã khác ở mức info để đánh lạc hướng" \
    ans_eq_ci q1.txt "$ERR_CODE"

  check "Q2: Mã sự cố trong dòng log đăng nhập bất thường" \
    "journalctl -t $TAG rồi tìm chữ 'unusual login'" \
    ans_eq_ci q2.txt "$INCIDENT_ID"

  check "Q3: Trường PRIORITY của dòng cảnh báo dung lượng đĩa" \
    "journalctl -t $TAG -p warning..warning -o verbose, tìm dòng PRIORITY=" \
    ans_num q3.txt 4

  local boots
  boots="$(_boot_count)"
  if [[ -n "$boots" && "$boots" -gt 0 ]]; then
    check "Q4: Số lần khởi động mà journal còn lưu" \
      "journalctl --list-boots; đếm số dòng boot, đừng tính dòng tiêu đề IDX BOOT ID..." \
      ans_num q4.txt "$boots"
  else
    warn "Không đọc được danh sách boot (thiếu quyền?), bỏ qua Q4."
  fi

  check "Q5: Tên unit của SSH server trên Kali" \
    "Xem mục 6 bài học, hoặc: systemctl list-unit-files | grep -i ssh" \
    ans_has q5.txt '^sshd?(\.service)?$'

  check "Q6: /var/log/auth.log có tồn tại trên máy bạn không? (co/khong)" \
    "ls -l /var/log/auth.log rồi ghi co hoặc khong" \
    _ans_auth_log

  check "Q7: Lệnh journalctl xem log trong 1 giờ gần nhất" \
    "Dùng tuỳ chọn --since với chuỗi thời gian đặt trong ngoặc kép" \
    ans_has q7.txt 'journalctl.*(--since|-S)'

  check "Nhiệm vụ 7: Bạn đã ghi log với tag '$MY_TAG', mức warning" \
    "logger -t $MY_TAG -p user.warning \"noi dung\" rồi kiểm tra: journalctl -t $MY_TAG" \
    _my_entry_exists
}

lab_main "$@"
