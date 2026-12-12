# Bài 5 · Dự án: điều tra auth.log bị brute-force

> **Course 3: Xử lý văn bản & phân tích log** · Mã bài: `c3-b5` · ⏱ ~2,5 giờ · Độ khó: ★★★☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Đọc được cấu trúc một dòng log kiểu syslog và các thông điệp quan trọng của `sshd`, `sudo`, `useradd`.
- Biết log xác thực nằm ở đâu trên từng loại hệ thống, kể cả Kali (không có sẵn `auth.log`).
- Áp dụng quy trình điều tra 6 bước: phạm vi → kẻ tấn công → mục tiêu → thành công? → hành động sau xâm nhập → báo cáo.
- Kết hợp `grep`, `awk`, `sort`, `uniq` của cả course để trả lời câu hỏi điều tra.
- Viết một **báo cáo sự cố** ngắn có dòng thời gian, IOC và khuyến nghị.

## 🛡️ Vì sao quan trọng với cybersecurity

Máy chủ nào mở cổng 22 ra Internet cũng bị bot dò mật khẩu SSH **mỗi ngày**, thường là hàng nghìn lần. Phần lớn thất bại, nhưng chỉ cần một tài khoản dùng mật khẩu yếu là kẻ tấn công vào được. Khi đó, người trực SOC phải trả lời thật nhanh: **Có ai vào được chưa? Bằng tài khoản nào? Lúc mấy giờ? Sau đó họ đã làm gì?** Câu trả lời nằm trong log xác thực, và công cụ để đọc nó chính là những gì bạn đã học trong course này. Đây cũng là dạng bài rất hay gặp trong các bài thi blue team và CTF mảng forensics.

## 📘 Lý thuyết

### 1. Log xác thực nằm ở đâu?

| Hệ thống | Vị trí |
|---|---|
| Debian, Ubuntu (máy chủ cài rsyslog) | `/var/log/auth.log` (bản cũ: `auth.log.1`, `auth.log.2.gz`...) |
| RHEL, CentOS, Rocky | `/var/log/secure` |
| Kali mới, Debian 12+ (mặc định **không** cài rsyslog) | Không có file. Dùng `journalctl -u ssh` hoặc `journalctl _COMM=sshd` |

> 💡 Trên Kali, nếu muốn có file `auth.log` để luyện tập trên máy thật: `sudo apt install rsyslog`. Course 4 sẽ học kỹ `journalctl`. Bài này dùng file `auth.log` giả lập vì đó là định dạng bạn sẽ gặp nhiều nhất trên máy chủ thực tế.

Log cũ bị nén `.gz` thì đọc bằng `zcat`, `zgrep` thay cho `cat`, `grep`.

### 2. Giải phẫu một dòng log

```text
Dec 10 02:19:02 web01 sshd[1390]: Accepted password for deploy from 185.220.101.47 port 51877 ssh2
└──── thời gian ─┘ └máy┘ └tiến trình[PID]┘ └──────────────────── thông điệp ────────────────────┘
```

Tách theo khoảng trắng bằng `awk`: `$1`=tháng, `$2`=ngày, `$3`=giờ, `$4`=máy, `$5`=tiến trình. Phần thông điệp có độ dài thay đổi, nên **đừng đếm cột cố định** cho IP hay username (xem mục 5).

### 3. Những thông điệp cần nhận ra

| Thông điệp | Ý nghĩa |
|---|---|
| `Failed password for root from IP` | Sai mật khẩu, user **có tồn tại** |
| `Failed password for invalid user oracle from IP` | Sai, user **không tồn tại** (dấu hiệu dò tên) |
| `Invalid user oracle from IP` | Dòng báo trước của trường hợp trên (đừng đếm trùng) |
| `Accepted password for X from IP` | **Đăng nhập thành công** bằng mật khẩu |
| `Accepted publickey for X from IP` | Đăng nhập thành công bằng khoá SSH |
| `Connection closed by ... [preauth]` | Ngắt kết nối trước khi xác thực xong |
| `sudo: X : ... COMMAND=...` | User X chạy lệnh với quyền root |
| `useradd ... new user: name=...` | Có tài khoản mới được tạo |
| `usermod ... add 'X' to group 'sudo'` | Tài khoản X được nâng quyền |

### 4. Quy trình điều tra 6 bước

1. **Phạm vi**: log dài bao nhiêu, từ mấy giờ tới mấy giờ, có bao nhiêu lần thất bại.
2. **Ai tấn công**: IP nào thất bại nhiều nhất, có bao nhiêu IP khác nhau.
3. **Nhắm vào đâu**: những username nào bị thử.
4. **Có thành công không**: có dòng `Accepted` nào từ IP tấn công không, vào bằng tài khoản nào, lúc nào.
5. **Sau khi vào làm gì**: `sudo`, `useradd`, `usermod`, `wget`/`curl` tải file, cron...
6. **Báo cáo**: tóm tắt, dòng thời gian, IOC, khuyến nghị.

> ⚠️ Không phải dòng `Failed password` nào cũng là tấn công. Một nhân viên gõ nhầm mật khẩu một lần rồi vào được ngay bằng khoá là chuyện bình thường. Điều tra là phải phân biệt được hai trường hợp này.

### 5. Công thức trích dữ liệu

Vị trí IP và username trong dòng thay đổi (có hoặc không có `invalid user`). Cách bền vững là **tìm theo từ khoá `from`**: IP đứng ngay **sau** `from`, username đứng ngay **trước** `from`.

```bash
# IP của mọi lần thất bại
awk '/Failed password/ { for (i = 1; i < NF; i++) if ($i == "from") print $(i+1) }' auth.log

# Username của mọi lần thất bại
awk '/Failed password/ { for (i = 1; i < NF; i++) if ($i == "from") print $(i-1) }' auth.log

# Chỉ xét một IP (dùng -F để dấu chấm trong IP là dấu chấm thật)
grep -F "1.2.3.4" auth.log | grep "Failed password"

# Dòng thời gian các sự kiện quan trọng
grep -E "Accepted|sudo:|useradd|usermod" auth.log
```

Nối thêm `| sort | uniq -c | sort -nr` là ra bảng xếp hạng như bài 3.

### 6. Viết báo cáo sự cố

Một báo cáo tốt thì **ngắn, đúng sự thật, có bằng chứng**:

- **Tóm tắt**: 2–3 câu cho sếp đọc: chuyện gì xảy ra, nghiêm trọng tới đâu.
- **Dòng thời gian**: mỗi sự kiện một dòng, kèm thời điểm lấy từ log.
- **IOC**: IP, tài khoản, file, URL, để đội khác tìm trên các máy còn lại và chặn.
- **Khuyến nghị**: việc cần làm ngay (khoá tài khoản, xoá backdoor, chặn IP) và việc phòng ngừa lâu dài (tắt đăng nhập bằng mật khẩu, dùng khoá SSH, fail2ban, mật khẩu mạnh).

Chỉ ghi điều log chứng minh được. Điều suy đoán thì ghi rõ là "cần xác minh thêm".

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Tác dụng | Ví dụ |
|---|---|---|
| `grep -c 'Failed password'` | Đếm lần thất bại | `grep -c 'Failed password' auth.log` |
| `grep -F IP` | Lọc theo IP (dấu chấm là chữ thường) | `grep -F 10.0.0.5 auth.log` |
| `awk ... $(i+1)` | Lấy từ sau `from` | (xem mục 5) |
| `sort \| uniq -c \| sort -nr` | Xếp hạng | top IP, top user |
| `grep -E 'a\|b\|c'` | Lọc nhiều loại sự kiện | dòng thời gian |
| `zgrep` | grep trong file `.gz` | `zgrep Accepted auth.log.2.gz` |
| `journalctl -u ssh` | Log SSH trên Kali | `journalctl -u ssh --since today` |

## ⚠️ Lỗi hay gặp

- **Đếm trùng**: mỗi lần thử user không tồn tại sinh ra 2 dòng (`Invalid user` và `Failed password for invalid user`). Đếm lần thất bại thì chỉ đếm dòng `Failed password`.
- **Lấy username bằng cột cố định**: `awk '{print $9}'` lúc ra username, lúc ra chữ `invalid`. Dùng cách tìm theo `from`.
- **`grep 185.220.101.47` không dùng `-F`**: dấu chấm khớp mọi ký tự, có thể dính IP khác. Với IP, dùng `grep -F`.
- **Chỉ đọc phần brute-force rồi kết luận**: phần quan trọng nhất thường nằm **sau** dòng `Accepted`: kẻ tấn công đã làm gì.
- **Coi mọi IP có thất bại là kẻ tấn công**: kiểm tra xem IP nội bộ đó có đăng nhập hợp lệ ngay sau đó không.

## ✅ Tự kiểm tra nhanh

1. Khác nhau giữa `Failed password for root` và `Failed password for invalid user oracle`?
   <details><summary>Đáp án</summary>Cái đầu: user <code>root</code> có tồn tại, chỉ sai mật khẩu. Cái sau: user <code>oracle</code> không tồn tại trên máy, kẻ tấn công đang đoán tên user.</details>
2. Trên Kali mới, xem log đăng nhập SSH bằng lệnh nào?
   <details><summary>Đáp án</summary><code>journalctl -u ssh</code> (hoặc <code>journalctl _COMM=sshd</code>), vì Kali mặc định không cài rsyslog nên không có <code>/var/log/auth.log</code>.</details>
3. Sau một dòng `Accepted password` từ IP lạ, bạn sẽ tìm tiếp những gì?
   <details><summary>Đáp án</summary>Các lệnh <code>sudo</code>, tài khoản mới (<code>useradd</code>), thay đổi nhóm (<code>usermod</code>), file được tải về (<code>wget</code>, <code>curl</code>), cron mới, kết nối ra ngoài.</details>
4. Nêu hai biện pháp phòng chống brute-force SSH.
   <details><summary>Đáp án</summary>Tắt đăng nhập bằng mật khẩu và chỉ dùng khoá SSH (<code>PasswordAuthentication no</code>); dùng fail2ban để tự chặn IP thất bại nhiều lần. Ngoài ra: cấm root đăng nhập trực tiếp, mật khẩu mạnh, giới hạn IP được phép vào cổng 22.</details>

## 🔗 Tham khảo thêm

- 🎓 Slide Security+ ở trung tâm: Lesson 12 – Bài thực hành 2: Syslog & SSH Analysis; Lesson 13 – Password Attacks
- LabEx: *The Manuscript Mystery*
- `man journalctl`, `man sshd` (mục LOGIN PROCESS)
- fail2ban: <https://github.com/fail2ban/fail2ban>

---

➡️ **Tiếp theo:** làm [KALI-LAB/c3-b5/lab.md](../../KALI-LAB/c3-b5/lab.md) (trên Kali: `cd ~/learn-linux/c3-b5`)
