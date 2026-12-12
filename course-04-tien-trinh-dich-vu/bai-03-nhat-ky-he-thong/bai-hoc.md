# Bài 3 · Nhật ký hệ thống

> **Course 4: Tiến trình, dịch vụ, lịch chạy & nhật ký** · Mã bài: `c4-b3` · ⏱ ~1,5 giờ · Độ khó: ★★☆☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Biết log trên Kali nằm ở đâu: **journald** và thư mục `/var/log`.
- Đọc và lọc log bằng `journalctl` theo dịch vụ, tag, mức độ, thời gian, lần khởi động.
- Đổi định dạng output (`-o verbose`, `-o json`) để thấy mọi trường của một dòng log.
- Tự ghi log bằng `logger`, thứ rất hữu ích trong script.
- Biết tìm các sự kiện bảo mật hay gặp: `sudo`, đăng nhập SSH, đăng nhập thất bại.

## 🛡️ Vì sao quan trọng với cybersecurity

Log là **hiện trường vụ án**. Khi điều tra sự cố, blue team trả lời các câu hỏi *ai, làm gì, lúc nào, từ đâu* chủ yếu bằng log: đăng nhập SSH thất bại liên tục (brute-force), `sudo` lúc 3 giờ sáng, dịch vụ lạ khởi động. Kẻ tấn công biết điều đó nên thường **xoá hoặc sửa log** để xoá dấu vết; một khoảng trống bất thường trong log cũng là manh mối. Với pentester, đọc log giúp biết công cụ của mình để lại dấu vết gì trên máy mục tiêu, và hiểu bên phòng thủ sẽ thấy gì.

## 📘 Lý thuyết

### 1. Log nằm ở đâu?

| Nơi | Nội dung |
|---|---|
| **journald** (`journalctl`) | Log chính của hệ thống systemd: kernel, dịch vụ, `sudo`, SSH... Lưu dạng nhị phân ở `/var/log/journal/` (lưu lâu dài) hoặc `/run/log/journal/` (mất khi tắt máy) |
| `/var/log/apt/history.log` | Lịch sử cài/gỡ gói |
| `/var/log/dpkg.log` | Chi tiết thao tác của dpkg |
| `/var/log/wtmp`, `/var/log/btmp` | Đăng nhập thành công / thất bại (đọc bằng `last`, `sudo lastb`) |
| `/var/log/auth.log`, `/var/log/syslog` | Log dạng văn bản do **rsyslog** ghi. Trên các bản Kali gần đây rsyslog có thể không được cài sẵn, nên hai file này có thể **không tồn tại** |

> 💡 Nhiều hướng dẫn cũ bảo "xem `/var/log/auth.log`". Trên Kali mới, hãy dùng `journalctl` thay thế. Nếu cần file văn bản, cài thêm: `sudo apt install rsyslog`.

Muốn đọc log của toàn hệ thống, user cần thuộc nhóm `adm` (user mặc định của Kali có sẵn) hoặc dùng `sudo`. Kiểm tra bằng lệnh `id`.

### 2. `journalctl` cơ bản

```bash
journalctl                 # toàn bộ log, cũ nhất trước (mở trong less: q để thoát)
journalctl -r              # mới nhất trước
journalctl -n 20           # 20 dòng cuối
journalctl -f              # theo dõi trực tiếp, như tail -f
journalctl -b              # chỉ lần khởi động hiện tại
journalctl -b -1           # lần khởi động trước đó
journalctl --list-boots    # danh sách các lần khởi động còn lưu
journalctl --no-pager      # in thẳng ra, không mở less (hợp khi dùng pipe)
```

Output mẫu:

```text
Dec 11 09:12:44 kali sudo[3120]:     kali : TTY=pts/0 ; PWD=/home/kali ; USER=root ; COMMAND=/usr/bin/apt update
Dec 11 09:12:44 kali sudo[3120]: pam_unix(sudo:session): session opened for user root(uid=0) by kali(uid=1000)
```

Đọc là: *thời gian, tên máy, chương trình[PID]: nội dung*.

### 3. Lọc log

| Lọc theo | Lệnh | Ví dụ |
|---|---|---|
| Dịch vụ (unit) | `-u` | `journalctl -u ssh` |
| Tag (SYSLOG_IDENTIFIER) | `-t` | `journalctl -t sudo` |
| Mức độ | `-p` | `journalctl -p err -b` |
| Thời gian | `--since`, `--until` | `journalctl --since "1 hour ago"` |
| Tên chương trình | `_COMM=` | `journalctl _COMM=sudo` |
| PID, UID | `_PID=`, `_UID=` | `journalctl _UID=1000` |

Các mức độ (priority), số càng nhỏ càng nghiêm trọng:

| Số | Tên | Ý nghĩa |
|---|---|---|
| 0 | `emerg` | Hệ thống không dùng được |
| 1 | `alert` | Phải xử lý ngay |
| 2 | `crit` | Nghiêm trọng |
| 3 | `err` | Lỗi |
| 4 | `warning` | Cảnh báo |
| 5 | `notice` | Bình thường nhưng đáng chú ý |
| 6 | `info` | Thông tin |
| 7 | `debug` | Gỡ lỗi |

`-p err` nghĩa là "từ `err` trở lên" (gồm 0–3). Muốn đúng một mức thì dùng khoảng: `-p warning..warning`.

Ví dụ thời gian:

```bash
journalctl --since "2026-12-11 08:00" --until "2026-12-11 09:00"
journalctl --since today
journalctl --since "30 min ago"
```

### 4. Định dạng output

```bash
journalctl -t sudo -n 1 -o verbose   # mọi trường của dòng log
journalctl -t sudo -n 1 -o json-pretty
journalctl -u ssh -o cat             # chỉ nội dung, bỏ thời gian/tên máy
```

Với `-o verbose`, bạn sẽ thấy các trường như `PRIORITY=`, `SYSLOG_IDENTIFIER=`, `_PID=`, `_UID=`, `_COMM=`, `MESSAGE=`. Các trường bắt đầu bằng `_` do journald tự ghi nên **khó giả mạo** hơn nội dung tin nhắn.

### 5. Tự ghi log với `logger`

```bash
logger "Xin chao journal"                          # mức mặc định: user.notice
logger -t scan-script -p user.warning "Phat hien cong 4444 dang mo"
journalctl -t scan-script -n 5
```

Script bảo mật của bạn (Course 6) nên ghi log kiểu này để sau này tra lại được.

### 6. Tìm sự kiện bảo mật

```bash
journalctl _COMM=sudo --since today          # ai đã dùng sudo hôm nay
journalctl -u ssh | grep -i "failed password" # đăng nhập SSH sai mật khẩu
last -n 10                                    # 10 lần đăng nhập gần nhất
sudo lastb -n 10                              # đăng nhập thất bại
journalctl --disk-usage                       # journal đang chiếm bao nhiêu dung lượng
```

> 🛡️ Trên Kali, dịch vụ SSH server tên là `ssh` (`ssh.service`), nên lệnh là `journalctl -u ssh`.

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Tác dụng | Ví dụ |
|---|---|---|
| `journalctl -n / -r / -f` | Dòng cuối / đảo ngược / theo dõi | `journalctl -f` |
| `journalctl -u` | Log của một dịch vụ | `journalctl -u ssh` |
| `journalctl -t` | Log theo tag | `journalctl -t sudo` |
| `journalctl -p` | Lọc theo mức độ | `journalctl -p err -b` |
| `journalctl --since` | Lọc theo thời gian | `--since "1 hour ago"` |
| `journalctl -b` / `--list-boots` | Theo lần khởi động | `journalctl -b -1` |
| `journalctl -o` | Định dạng output | `-o verbose` |
| `logger` | Ghi một dòng log | `logger -t app -p user.err "loi"` |
| `last` / `lastb` | Lịch sử đăng nhập | `last -n 5` |

## ⚠️ Lỗi hay gặp

- **`No journal files were opened due to insufficient permissions`**: user không thuộc nhóm `adm`/`systemd-journal`. Dùng `sudo journalctl` hoặc thêm user vào nhóm `adm`.
- **Đi tìm `/var/log/auth.log` mà không thấy**: Kali mới có thể không có rsyslog. Dùng `journalctl`.
- **`journalctl` mở trong `less` làm pipe khó đọc**: thêm `--no-pager`.
- **Nhầm `-p err` là "chỉ err"**: nó gồm cả `crit`, `alert`, `emerg`. Dùng khoảng `err..err` nếu cần đúng một mức.
- **Gõ `--since 1 hour ago` không có ngoặc kép**: shell tách thành nhiều đối số. Viết `--since "1 hour ago"`.

## ✅ Tự kiểm tra nhanh

1. Trên Kali mới, nếu không có `/var/log/auth.log`, bạn xem log đăng nhập SSH ở đâu?
   <details><summary>Đáp án</summary><code>journalctl -u ssh</code> (hoặc <code>journalctl _COMM=sshd</code>).</details>
2. `journalctl -p warning` hiện những mức nào?
   <details><summary>Đáp án</summary>Từ <code>warning</code> (4) trở lên nghiêm trọng: 0, 1, 2, 3, 4.</details>
3. Làm sao xem mọi trường (PRIORITY, _PID, _UID...) của một dòng log?
   <details><summary>Đáp án</summary>Thêm <code>-o verbose</code> (hoặc <code>-o json-pretty</code>).</details>
4. Vì sao một khoảng trống bất thường trong log là đáng ngờ?
   <details><summary>Đáp án</summary>Kẻ tấn công thường xoá log để che dấu vết; máy chạy bình thường hiếm khi im lặng hoàn toàn trong nhiều giờ.</details>

## 🔗 Tham khảo thêm

- 🎓 Slide Security+ ở trung tâm: Lesson 12 – Syslog (mức severity), Linux Logs & dấu hiệu đáng chú ý
- LabEx: *Managing Processes and Logs in Kali*
- `man journalctl`, `man logger`, `man systemd.journal-fields`

---

➡️ **Tiếp theo:** làm [KALI-LAB/c4-b3/lab.md](../../KALI-LAB/c4-b3/lab.md) (trên Kali: `cd ~/learn-linux/c4-b3`)
