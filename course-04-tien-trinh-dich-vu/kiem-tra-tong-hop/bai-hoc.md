# Course 4 · Ôn tập và kiểm tra tổng hợp

Trang này giúp bạn nhìn lại cả Course 4 trên một trang trước khi làm bài lab kiểm tra. Đọc lướt bản đồ kiến thức, tự trả lời các câu hỏi, chỗ nào chưa chắc thì mở lại đúng bài đó. Bài kiểm tra gộp cả 6 bài vào một ca trực đêm trên máy chủ giả lập.

## 🗺️ Bản đồ kiến thức

### c4-b1 · Tiến trình và tín hiệu

| Lệnh | Dùng để làm gì |
|---|---|
| `ps -ef --forest` | Xem mọi tiến trình và quan hệ cha–con |
| `ps -o pid,ppid,cmd -p <PID>` | Xem vài cột của một tiến trình |
| `pgrep -af <mẫu>` | Tìm PID theo cả dòng lệnh, in kèm dòng lệnh |
| `ls -l /proc/<PID>/exe` | File chương trình thật đang chạy |
| `tr '\0' ' ' < /proc/<PID>/cmdline` | Dòng lệnh đầy đủ, không bị cắt |
| `kill -15 <PID>` | Xin tiến trình dừng gọn (SIGTERM) |

⚠️ Lỗi hay gặp: dùng `kill -9` theo phản xạ. Chương trình không kịp dọn dẹp, dữ liệu dễ hỏng.

### c4-b2 · systemd và dịch vụ

| Lệnh | Dùng để làm gì |
|---|---|
| `systemctl status <tên>` | Trạng thái, Main PID, unit file nằm đâu |
| `systemctl is-active` / `is-enabled` | Đang chạy chưa / có tự chạy khi boot không |
| `systemctl cat <tên>` | Xem nội dung unit file |
| `sudo systemctl daemon-reload` | Đọc lại unit file sau khi sửa |
| `[Unit]` `[Service]` `[Install]` | Ba phần của unit file: mô tả, cách chạy, gắn vào target |

⚠️ Lỗi hay gặp: `ExecStart=` dùng đường dẫn tương đối hoặc `~`. systemd cần **đường dẫn tuyệt đối**.

### c4-b3 · Nhật ký hệ thống

| Lệnh | Dùng để làm gì |
|---|---|
| `journalctl -t <tag>` | Log theo tag |
| `journalctl -u <dịch vụ>` | Log của một dịch vụ |
| `journalctl -p err` | Từ mức err trở lên (0–3) |
| `journalctl -p warning..warning` | Đúng một mức |
| `journalctl --since "1 hour ago"` | Lọc theo thời gian |
| `logger -t app -p user.err "..."` | Tự ghi một dòng log |

⚠️ Lỗi hay gặp: nghĩ `-p err` là "chỉ err". Nó lấy cả `crit`, `alert`, `emerg`.

### c4-b4 · Cron và dấu hiệu persistence

| Lệnh / nơi | Dùng để làm gì |
|---|---|
| `crontab -l` / `crontab -e` | Xem / sửa crontab của bạn |
| `phút giờ ngày tháng thứ` | 5 trường lịch; `*/n`, `a-b`, `a,b` |
| `/etc/crontab`, `/etc/cron.d/` | Cron hệ thống, có thêm **trường user** |
| `systemctl list-timers --all` | Liệt kê systemd timer |
| `\%` | Viết `%` trong crontab |

⚠️ Lỗi hay gặp: dùng `crontab -r` để "dọn". Lệnh này xoá sạch cả bảng.

### c4-b5 · Quản lý gói

| Lệnh | Dùng để làm gì |
|---|---|
| `command -v <lệnh>` | Đường dẫn file của một lệnh |
| `dpkg -S <file>` | File thuộc gói nào |
| `dpkg -L <gói>` | Gói cài những file nào |
| `dpkg-query -W -f '${Version}\n' <gói>` | Phiên bản gói đang cài |
| `apt-cache policy <gói>` | Bản đang cài, bản trong kho, kho nguồn |

⚠️ Lỗi hay gặp: lấy phiên bản **chương trình** (`--version`) thay cho phiên bản **gói** của dpkg.

### c4-b6 · Nén, sao lưu và dung lượng

| Lệnh | Dùng để làm gì |
|---|---|
| `du -s dir/* \| sort -n` | Thư mục con nào lớn nhất |
| `df -h <thư mục>` | Dung lượng phân vùng |
| `tar -czf f.tar.gz -C cha thư-mục` | Đóng gói, chọn chỗ đứng |
| `tar ... --exclude='mẫu'` | Bỏ qua file/thư mục |
| `tar -tzf` / `tar -xzOf f.tar.gz đường/dẫn` | Liệt kê / in một file ra màn hình |
| `gzip`, `gzip -t`, `zcat`, `zgrep` | Nén, kiểm tra, đọc file `.gz` |

⚠️ Lỗi hay gặp: giải nén cả gói khi chỉ cần một file, làm file cũ đã gỡ quay lại.

## ✅ Tự hỏi mình trước khi làm

1. `ps` hiện tên `nginx-cache` nhưng bạn nghi nó không phải nginx. Xem file thật ở đâu?
   <details><summary>Đáp án</summary><code>ls -l /proc/&lt;PID&gt;/exe</code>. Tên hiển thị do chương trình tự đặt.</details>
2. Lấy PPID của một tiến trình bằng hai cách?
   <details><summary>Đáp án</summary><code>ps -o ppid= -p &lt;PID&gt;</code> hoặc dòng <code>PPid:</code> trong <code>/proc/&lt;PID&gt;/status</code>.</details>
3. Một tiến trình đang ghi log. Nên nén log trước hay dừng tiến trình trước? Vì sao?
   <details><summary>Đáp án</summary>Dừng trước. Nếu nén trước, tiến trình vẫn ghi tiếp và tạo lại file log, hoặc giữ file cũ mở nên đĩa không được giải phóng.</details>
4. `enable` và `start` khác nhau thế nào?
   <details><summary>Đáp án</summary><code>start</code> chạy ngay bây giờ. <code>enable</code> chỉ hẹn tự chạy ở lần khởi động sau.</details>
5. `systemctl is-enabled` in ra `static` nghĩa là gì?
   <details><summary>Đáp án</summary>Unit không có phần <code>[Install]</code> để enable; nó được unit khác kéo lên khi cần.</details>
6. Lọc log của tag `app` ở đúng mức `err`, không lấy `crit`?
   <details><summary>Đáp án</summary><code>journalctl -t app -p err..err</code></details>
7. Đọc và tìm chữ trong `syslog.2.gz` mà không giải nén ra đĩa?
   <details><summary>Đáp án</summary><code>zcat syslog.2.gz | grep ...</code> hoặc <code>zgrep ... syslog.2.gz</code>.</details>
8. Lịch cron "8 giờ sáng thứ 2 và thứ 5" viết thế nào?
   <details><summary>Đáp án</summary><code>0 8 * * 1,4</code></details>
9. Vì sao script chạy bằng root từ cron mà nằm trong thư mục quyền `777` là nguy hiểm?
   <details><summary>Đáp án</summary>Ai cũng thay được script, và lần chạy kế tiếp nó sẽ chạy bằng quyền root. Sửa bằng <code>chmod o-w</code> (hoặc 755) cho thư mục.</details>
10. File `/usr/bin/xyz` thuộc gói nào? Nếu dpkg báo `no path found` thì sao?
    <details><summary>Đáp án</summary><code>dpkg -S /usr/bin/xyz</code>. Không thuộc gói nào: file được thêm tay, cần xem kỹ. Thử thêm <code>readlink -f</code> nếu nó là symlink.</details>
11. Tạo `site.tar.gz` từ `/srv/site` sao cho bên trong bắt đầu bằng `site/` và bỏ `site/tmp`?
    <details><summary>Đáp án</summary><code>tar -czf site.tar.gz -C /srv --exclude='site/tmp' site</code></details>
12. Bản sao lưu chứa `old/web/a.conf`, bạn cần nó ở `web/a.conf`. Làm sao chỉ lấy đúng file đó?
    <details><summary>Đáp án</summary><code>tar -xzOf backup.tar.gz old/web/a.conf &gt; web/a.conf</code></details>

## 🧪 Bài lab kiểm tra

👉 [Lab c4-kt · Kiểm tra tổng hợp Course 4](../../KALI-LAB/c4-kt/lab.md)

- 14 câu, gợi ý 60–90 phút, làm trên Kali, không cần sudo.
- Đạt từ **80%** là qua Course 4. Dưới mức đó, ôn lại các bài có nhãn ở mục ✗ rồi làm lại.
