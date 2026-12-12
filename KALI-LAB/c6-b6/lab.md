# Lab c6-b6 · Dự án cuối: script audit bảo mật

> 📖 Lý thuyết của bài: [bai-hoc.md](../../course-06-bash-va-hardening/bai-06-du-an-script-audit/bai-hoc.md) · Chạy lab trên Kali tại `~/learn-linux/c6-b6`

> Tình huống: một máy chủ nghi bị xâm nhập. Người quản trị chép cho bạn file `passwd` và một phần hệ thống tệp. Hãy viết `audit.sh` tự động kiểm tra 6 hạng mục và xuất báo cáo Markdown. Trong dữ liệu có cài sẵn vài "bằng chứng" xâm nhập, script của bạn phải tìm ra hết.

## Chuẩn bị

Trên Kali, mở terminal rồi chạy:

```bash
cd ~/learn-linux/c6-b6
bash lab.sh setup
```

- Môi trường lab nằm ở `~/lab/c6-b6`:
  - `mock/passwd`: bản sao file passwd của máy nghi bị xâm nhập.
  - `scan/`: một phần hệ thống tệp cần quét.
- Script bạn viết phải nằm ở: `~/lab/c6-b6/audit.sh`, chạy như sau:

```bash
cd ~/lab/c6-b6
./audit.sh mock/passwd scan
```

- Script phải tự ghi báo cáo vào file **`bao-cao-audit.md` trong thư mục hiện tại**.
- Lab này không có câu hỏi dạng chữ: toàn bộ điểm đến từ script và báo cáo.

> 🔓 **Không cần sudo**: mọi hạng mục đều làm được bằng user thường.

> ⚠️ Đừng mở `lab.sh` để xem đáp án, vì như vậy là tự lừa mình. Kẹt thì mở gợi ý từng bước.

## Yêu cầu báo cáo

Báo cáo phải có **đủ 6 mục**, tiêu đề **đúng chính tả** như dưới đây (hãy copy để khỏi lệch dấu). Mục nào không có kết quả thì ghi `(không có)`, không được bỏ trống.

```markdown
## Tài khoản UID 0
## User có shell đăng nhập
## File SUID/SGID
## File ai cũng ghi được
## Cổng đang lắng nghe
## Cron của user
```

## Khung script

Chép khung này vào `~/lab/c6-b6/audit.sh`, rồi điền các chỗ `TODO`:

```bash
#!/usr/bin/env bash
# audit.sh: kiểm tra nhanh các dấu hiệu bảo mật
# Cách dùng: ./audit.sh <file-passwd> <thư-mục-cần-quét>

PASSWD_FILE="${1:-/etc/passwd}"
SCAN_DIR="${2:-/}"
OUT="bao-cao-audit.md"

if [[ ! -r "$PASSWD_FILE" || ! -d "$SCAN_DIR" ]]; then
  echo "Cách dùng: $0 <file-passwd> <thư-mục-cần-quét>" >&2
  exit 1
fi

# In dữ liệu nhận qua pipe, hoặc "(không có)" nếu rỗng
hoac_khong_co() {
  local data
  data="$(cat)"
  if [[ -n "$data" ]]; then echo "$data"; else echo "(không có)"; fi
}

kiem_tra_uid0() {
  # TODO: in tên các tài khoản có UID (cột 3) bằng 0 trong "$PASSWD_FILE"
  :
}

kiem_tra_shell() {
  # TODO: in tài khoản có shell (cột 7) KHÔNG kết thúc bằng nologin, false hoặc sync
  :
}

kiem_tra_suid() {
  # TODO: tìm file thường trong "$SCAN_DIR" có bit SUID hoặc SGID
  :
}

kiem_tra_ghi_duoc() {
  # TODO: tìm file thường trong "$SCAN_DIR" mà others có quyền ghi
  :
}

kiem_tra_cong() {
  # TODO: liệt kê cổng TCP/UDP đang lắng nghe (không cần sudo)
  :
}

kiem_tra_cron() {
  # TODO: in crontab của user hiện tại, không để script lỗi khi chưa có crontab
  :
}

{
  echo "# Báo cáo audit: $(hostname), $(date '+%Y-%m-%d %H:%M')"
  echo
  echo "## Tài khoản UID 0"
  kiem_tra_uid0 | hoac_khong_co
  echo
  echo "## User có shell đăng nhập"
  kiem_tra_shell | hoac_khong_co
  echo
  echo "## File SUID/SGID"
  kiem_tra_suid | hoac_khong_co
  echo
  echo "## File ai cũng ghi được"
  kiem_tra_ghi_duoc | hoac_khong_co
  echo
  echo "## Cổng đang lắng nghe"
  kiem_tra_cong | hoac_khong_co
  echo
  echo "## Cron của user"
  kiem_tra_cron | hoac_khong_co
} > "$OUT"

echo "Đã ghi báo cáo vào $OUT"
```

## Nhiệm vụ

### Nhiệm vụ 1: Dựng khung và chạy được

Chép khung vào `~/lab/c6-b6/audit.sh`, cấp quyền thực thi, chạy thử và mở báo cáo:

```bash
cd ~/lab/c6-b6
chmod +x audit.sh
./audit.sh mock/passwd scan && cat bao-cao-audit.md
```

Lúc này mọi mục đều là `(không có)`. Đó là điểm xuất phát đúng.

<details><summary>💡 Gợi ý</summary>Mở file bằng <code>nano ~/lab/c6-b6/audit.sh</code>, dán khung (<code>Ctrl+Shift+V</code> trong terminal), lưu bằng <code>Ctrl+O</code>, thoát bằng <code>Ctrl+X</code>.</details>

### Nhiệm vụ 2: Tài khoản UID 0 và shell đăng nhập

Điền `kiem_tra_uid0` và `kiem_tra_shell`. Mở `mock/passwd` ra xem: có tài khoản nào UID 0 mà **không phải** `root` không?

<details><summary>💡 Gợi ý 1</summary><code>awk -F:</code> tách cột theo dấu <code>:</code>. Cột 3 là UID (<code>$3</code>), cột 7 là shell (<code>$7</code>).</details>
<details><summary>💡 Gợi ý 2</summary>UID 0: <code>awk -F: '$3 == 0 { print $1 }' "$PASSWD_FILE"</code>. Shell: dùng điều kiện <code>$7 !~ /(nologin|false|sync)$/</code>.</details>

### Nhiệm vụ 3: SUID/SGID và file ai cũng ghi được

Điền `kiem_tra_suid` và `kiem_tra_ghi_duoc`. Chỉ quét trong `"$SCAN_DIR"`, chỉ lấy **file thường**.

<details><summary>💡 Gợi ý 1</summary>Ôn lại Course 2: <code>-perm -4000</code> (SUID), <code>-perm -2000</code> (SGID), <code>-perm -0002</code> (others ghi được). Ghép hai điều kiện "hoặc" trong find: <code>\( điều-kiện-1 -o điều-kiện-2 \)</code>.</details>
<details><summary>💡 Gợi ý 2</summary><code>find "$SCAN_DIR" -type f \( -perm -4000 -o -perm -2000 \) 2&gt;/dev/null</code>. Thêm <code>-exec ls -l {} +</code> nếu muốn báo cáo hiện cả quyền.</details>

### Nhiệm vụ 4: Cổng và cron

Điền `kiem_tra_cong` và `kiem_tra_cron`. Script **không được lỗi** khi user chưa có crontab.

<details><summary>💡 Gợi ý</summary><code>ss -tuln</code> cho cổng. Với cron: <code>crontab -l 2&gt;/dev/null</code>. Nếu rỗng, <code>hoac_khong_co</code> sẽ tự in <code>(không có)</code>.</details>

### Nhiệm vụ 5: Đọc báo cáo như một người điều tra

Chạy lại script và đọc `bao-cao-audit.md`. Bạn phải thấy được: một tài khoản UID 0 lạ, một file SUID, một file SGID và một file cấu hình ai cũng ghi được. Ghi nhận xét của bạn (mỗi phát hiện nguy hiểm thế nào, nên xử lý ra sao) vào file riêng `~/lab/c6-b6/nhan-xet.md`.

> 💡 Đừng ghi nhận xét vào `bao-cao-audit.md`: mỗi lần chấm, `lab.sh` chạy lại script nên file báo cáo bị ghi đè.

> 🔎 Khi chấm, `lab.sh` còn chạy script của bạn với **một file passwd khác**. Nếu bạn ghi cứng tên tài khoản hay đường dẫn, mục đó sẽ ✗.

## 🏆 Thử thách thêm (không chấm điểm)

1. Chạy trên máy thật: `./audit.sh /etc/passwd /usr/bin`. So danh sách SUID với <https://gtfobins.github.io/>: binary nào có thể bị lạm dụng nếu cấu hình sai?
2. Thêm mục "## Khoá SSH được phép": liệt kê nội dung `~/.ssh/authorized_keys` (nối với Bài 3).
3. Thêm tuỳ chọn `-o FILE` để chọn nơi ghi báo cáo (dùng `getopts`).
4. Cài `lynis` và chạy `sudo lynis audit system`. So kết quả với báo cáo của bạn: Lynis kiểm tra thêm những gì?

## Chấm điểm

```bash
bash lab.sh check
```

Lab có 8 mục chấm. Mục nào ✗ thì đọc gợi ý, sửa script rồi chấm lại, bao nhiêu lần cũng được.

## Dọn dẹp

```bash
bash lab.sh reset
```

> 💡 Đây là công cụ của riêng bạn, hãy giữ lại trước khi reset: `mkdir -p ~/scripts && cp ~/lab/c6-b6/audit.sh ~/scripts/`.

## Sau khi xong

Trên máy Windows, mở `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx`, sheet **Bài học**, dòng `c6-b6`:

- Trạng thái: **✅ Xong**
- Điểm lab (%), Độ khó (1-5), Tự tin (1-5), Giờ thực tế
- **Chỗ vướng / ghi chú**: ghi thật lòng chỗ nào khó hiểu. AI dựa vào đây để đánh giá sau mỗi course.

---

<details><summary>🔒 Lời giải tham khảo (Chỉ mở khi đã cố gắng)</summary>

Thay 6 hàm trong khung bằng:

```bash
kiem_tra_uid0() {
  awk -F: '$3 == 0 { print $1 }' "$PASSWD_FILE"
}

kiem_tra_shell() {
  awk -F: '$7 !~ /(nologin|false|sync)$/ { print $1 " -> " $7 }' "$PASSWD_FILE"
}

kiem_tra_suid() {
  find "$SCAN_DIR" -type f \( -perm -4000 -o -perm -2000 \) -exec ls -l {} + 2>/dev/null
}

kiem_tra_ghi_duoc() {
  find "$SCAN_DIR" -type f -perm -0002 -exec ls -l {} + 2>/dev/null
}

kiem_tra_cong() {
  ss -tuln 2>/dev/null | tail -n +2
}

kiem_tra_cron() {
  crontab -l 2>/dev/null | grep -vE '^[[:space:]]*(#|$)'
}
```

</details>

🎉 Đây là bài học cuối của Course 6. Tiếp theo, làm [🧪 bài kiểm tra tổng hợp Course 6](../c6-kt/lab.md) (đạt từ 80% là qua), ghi điểm vào Excel, rồi mở Claude Code tại `D:\learn linux` và gõ `/danh-gia-course 6`.
