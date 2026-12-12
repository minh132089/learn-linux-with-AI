# Bài 4 · Cron và dấu hiệu persistence

> **Course 4: Tiến trình, dịch vụ, lịch chạy & nhật ký** · Mã bài: `c4-b4` · ⏱ ~2 giờ · Độ khó: ★★★☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Đọc và viết lịch chạy cron (5 trường thời gian).
- Quản lý crontab của user bằng `crontab -l/-e`, và biết các nơi chứa cron toàn hệ thống.
- Biết systemd timer và `at`, hai cách hẹn giờ khác.
- Điều tra một máy để tìm **persistence** (bám trụ) qua cron, và gỡ nó mà không làm hỏng job hợp lệ.

## 🛡️ Vì sao quan trọng với cybersecurity

Sau khi xâm nhập, kẻ tấn công muốn **quay lại được** kể cả khi máy khởi động lại hay tiến trình bị giết. Cron là cách đơn giản và phổ biến nhất: thêm một dòng chạy mỗi phút để mở lại kết nối ngược (reverse shell), tải lại mã đào coin, hay hồi sinh tiến trình đã bị diệt. Trong khung MITRE ATT&CK, kỹ thuật này có mã **T1053.003 – Scheduled Task/Job: Cron**. Người phòng thủ phải biết soi mọi chỗ cron có thể nằm; người làm pentest cần hiểu nó để mô phỏng tấn công và viết khuyến nghị khắc phục.

## 📘 Lý thuyết

### 1. Cú pháp lịch chạy

```text
┌───────── phút        (0-59)
│ ┌─────── giờ         (0-23)
│ │ ┌───── ngày tháng  (1-31)
│ │ │ ┌─── tháng       (1-12)
│ │ │ │ ┌─ thứ         (0-7, 0 và 7 đều là Chủ nhật)
│ │ │ │ │
* * * * *  lệnh cần chạy
```

| Ký hiệu | Ý nghĩa | Ví dụ |
|---|---|---|
| `*` | Mọi giá trị | `* * * * *` = mỗi phút |
| `*/n` | Mỗi n đơn vị | `*/15 * * * *` = mỗi 15 phút |
| `a,b` | Danh sách | `0 8,17 * * *` = 8h và 17h |
| `a-b` | Khoảng | `0 9 * * 1-5` = 9h sáng thứ 2 đến thứ 6 |
| `@reboot` | Mỗi lần khởi động | `@reboot /opt/x.sh` |
| `@daily`, `@hourly` | Viết tắt | `@daily` = `0 0 * * *` |

> 💡 Trang <https://crontab.guru> giúp đọc nhanh một lịch cron. Hãy tự đoán trước rồi mới kiểm tra.

### 2. Crontab của user

```bash
crontab -l        # xem crontab của bạn
crontab -e        # sửa (lần đầu sẽ hỏi chọn trình soạn thảo, chọn nano cho dễ)
crontab -r        # XOÁ TOÀN BỘ crontab, cẩn thận!
sudo crontab -l -u www-data   # xem crontab của user khác (cần sudo)
```

Crontab của từng user được lưu ở `/var/spool/cron/crontabs/<user>`. Đừng sửa file đó trực tiếp, hãy dùng `crontab -e`.

Thêm một dòng mà không mở trình soạn thảo:

```bash
( crontab -l 2>/dev/null; echo '0 2 * * * /home/kali/backup.sh' ) | crontab -
```

### 3. Cron toàn hệ thống

| Nơi | Đặc điểm |
|---|---|
| `/etc/crontab` | Có thêm **trường user** sau 5 trường thời gian |
| `/etc/cron.d/` | File cron do gói phần mềm cài vào, cùng định dạng có trường user |
| `/etc/cron.hourly/`, `cron.daily/`, `cron.weekly/`, `cron.monthly/` | Chứa **script**, chạy theo chu kỳ tương ứng |

Ví dụ một dòng trong `/etc/cron.d/`:

```text
*/5 * * * * root /usr/local/bin/cleanup.sh
```

### 4. Các cách hẹn giờ khác

**systemd timer** là "cron đời mới", gồm một file `.timer` đi kèm một `.service`:

```bash
systemctl list-timers --all      # mọi timer, lần chạy trước và kế tiếp
systemctl cat apt-daily.timer    # xem nội dung một timer
```

**at** chạy một lần vào thời điểm định trước (cần gói `at` và dịch vụ `atd`):

```bash
echo "touch /tmp/hello" | at now + 5 minutes
atq        # xem hàng đợi
atrm 3     # huỷ job số 3
```

### 5. Săn persistence: soi ở đâu?

Danh sách kiểm tra khi điều tra một máy:

```bash
crontab -l                                   # crontab của user hiện tại
sudo ls -la /var/spool/cron/crontabs/        # crontab của mọi user
cat /etc/crontab
ls -la /etc/cron.d/ /etc/cron.{hourly,daily,weekly,monthly}/
systemctl list-timers --all
systemctl list-unit-files --state=enabled    # service tự chạy (bài 2)
atq                                          # job at đang chờ
```

Dấu hiệu đáng ngờ:

- Chạy **mỗi phút** (`* * * * *`) hoặc `@reboot`.
- Script nằm ở chỗ lạ: `/tmp`, `/dev/shm`, thư mục hoặc file **ẩn** (tên bắt đầu bằng `.`).
- Tên giả vờ vô hại: `.sys-update.sh`, `kworker`, `dbus-helper`.
- Có `curl ... | bash`, `wget`, `nc`, `base64 -d`, hoặc output bị đổ hết vào `/dev/null`.

> 🛡️ Gỡ persistence đúng quy trình: **ghi lại bằng chứng trước** (lịch, đường dẫn, nội dung script), rồi mới xoá **đúng dòng** độc hại, cuối cùng kiểm tra lại. Đừng `crontab -r` cả bảng, vì làm vậy sẽ xoá luôn job hợp lệ của người dùng.

### 6. Ký tự `%` trong crontab

Trong crontab, `%` có nghĩa là **xuống dòng**. Muốn dùng `date +%F` phải viết `date +\%F`:

```text
0 1 * * * tar -czf /home/kali/bk-$(date +\%F).tar.gz /home/kali/notes
```

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Tác dụng | Ví dụ |
|---|---|---|
| `crontab -l` | Xem crontab | `crontab -l` |
| `crontab -e` | Sửa crontab | `crontab -e` |
| `crontab -r` | Xoá cả crontab (nguy hiểm) | `crontab -r` |
| `crontab -` | Nạp crontab từ stdin | `... \| crontab -` |
| `/etc/crontab`, `/etc/cron.d/` | Cron toàn hệ thống | `cat /etc/crontab` |
| `systemctl list-timers` | Liệt kê systemd timer | `systemctl list-timers --all` |
| `at` / `atq` / `atrm` | Hẹn chạy một lần | `atq` |

## ⚠️ Lỗi hay gặp

- **Dùng `crontab -r` để "dọn"**: mất sạch mọi job, kể cả job hợp lệ. Hãy `crontab -e` và xoá đúng dòng.
- **Script chạy tay được nhưng cron không chạy**: cron có biến `PATH` rất ngắn và không đọc `.zshrc`. Luôn dùng **đường dẫn tuyệt đối** trong job.
- **Quên escape `%`**: lệnh bị cắt ngang ở chỗ `%`. Viết `\%`.
- **Viết dòng `/etc/crontab` thiếu trường user**: dòng đó sẽ lỗi. Crontab của user thì **không có** trường user.
- **Cron không chạy gì cả**: kiểm tra dịch vụ bằng `systemctl status cron`.

## ✅ Tự kiểm tra nhanh

1. `30 2 * * 0` chạy khi nào?
   <details><summary>Đáp án</summary>2 giờ 30 sáng mỗi Chủ nhật.</details>
2. `*/10 * * * *` chạy bao nhiêu lần mỗi giờ?
   <details><summary>Đáp án</summary>6 lần (phút 0, 10, 20, 30, 40, 50).</details>
3. Khác nhau giữa dòng trong `/etc/crontab` và dòng trong `crontab -e`?
   <details><summary>Đáp án</summary>Dòng trong <code>/etc/crontab</code> (và <code>/etc/cron.d/</code>) có thêm trường <b>user</b> sau 5 trường thời gian.</details>
4. Kể 3 dấu hiệu một cron job có thể là persistence độc hại.
   <details><summary>Đáp án</summary>Chạy mỗi phút hoặc <code>@reboot</code>; script ẩn hoặc nằm trong <code>/tmp</code>, <code>/dev/shm</code>; tải và chạy code từ mạng (<code>curl | bash</code>); output bị giấu vào <code>/dev/null</code>.</details>

## 🔗 Tham khảo thêm

- 🎓 Slide Security+ ở trung tâm: Lesson 13 – Persistence, Tình huống 5; Lesson 12 – dấu hiệu "cron job mới"
- LabEx: *Removing a Process That Keeps Coming Back*
- MITRE ATT&CK T1053.003: <https://attack.mitre.org/techniques/T1053/003/>
- `man 5 crontab`, `man crontab`, `man systemd.timer`

---

➡️ **Tiếp theo:** làm [KALI-LAB/c4-b4/lab.md](../../KALI-LAB/c4-b4/lab.md) (trên Kali: `cd ~/learn-linux/c4-b4`)
