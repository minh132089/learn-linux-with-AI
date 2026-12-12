# Bài 2 · Cổng và kết nối mạng

> **Course 5: Mạng trên Linux cho pentest** · Mã bài: `c5-b2` · ⏱ ~1,5 giờ · Độ khó: ★★☆☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Hiểu cổng (port), socket, TCP/UDP và các trạng thái `LISTEN`, `ESTABLISHED`.
- Dùng `ss -tulpn` để liệt kê dịch vụ đang lắng nghe và tiến trình đứng sau mỗi cổng.
- Lần từ cổng → PID → lệnh đầy đủ bằng `ps`, `/proc` và `lsof`.
- Biết phân biệt dịch vụ chỉ mở trong máy (`127.0.0.1`) với dịch vụ lộ ra mạng (`0.0.0.0`).

## 🛡️ Vì sao quan trọng với cybersecurity

Mỗi cổng đang mở là một **cánh cửa** vào máy. Pentester quét cổng từ bên ngoài để tìm cửa; quản trị viên và blue team chạy `ss -tulpn` từ bên trong để biết mình đang mở cửa nào. Một cổng lạ đang `LISTEN` (ví dụ `4444`, cổng mặc định của Metasploit) là dấu hiệu kinh điển của **backdoor**. Kỹ năng "từ cổng lần ra tiến trình, từ tiến trình lần ra file" dùng hằng ngày khi điều tra sự cố.

## 📘 Lý thuyết

### 1. Cổng, socket, TCP và UDP

- **Địa chỉ IP** giống địa chỉ toà nhà; **cổng** giống số phòng. Một máy có 65.535 cổng TCP và 65.535 cổng UDP.
- **Socket** = IP + cổng, ví dụ `127.0.0.1:8080`.
- **TCP**: có bắt tay, đảm bảo dữ liệu tới nơi đúng thứ tự (web, SSH, mail). **UDP**: gửi luôn, không bắt tay (DNS, DHCP, VoIP).

| Dải cổng | Tên gọi | Ghi chú |
|---|---|---|
| 0–1023 | Well-known | Cần quyền root để mở. Ví dụ 22 (SSH), 80 (HTTP), 443 (HTTPS) |
| 1024–49151 | Registered | Ứng dụng đăng ký. Ví dụ 3306 (MySQL), 5432 (PostgreSQL) |
| 32768–60999 | Ephemeral (Linux) | Cổng tạm cho phía client khi kết nối ra ngoài |

Trạng thái thường gặp:

| Trạng thái | Ý nghĩa |
|---|---|
| `LISTEN` | Dịch vụ đang chờ kết nối tới |
| `ESTABLISHED` | Kết nối đang hoạt động |
| `TIME-WAIT` | Kết nối vừa đóng, đang chờ dọn dẹp |

### 2. `/etc/services`: bảng tra tên ↔ cổng

```bash
grep -w 22/tcp /etc/services
getent services ssh
```

```text
ssh             22/tcp                          # SSH Remote Login Protocol
```

Đây chỉ là **quy ước**. Dịch vụ nào cũng có thể chạy ở cổng bất kỳ: SSH ở cổng 2222, web ở cổng 4444. Vì vậy luôn kiểm tra tiến trình thật đứng sau cổng.

### 3. `ss`: xem socket đang mở

```bash
ss -tln        # TCP (-t), đang lắng nghe (-l), hiện số thay vì tên (-n)
ss -tlnp       # thêm -p: tiến trình nào giữ cổng
ss -tulpn      # cả TCP và UDP
ss -tn         # các kết nối TCP đang hoạt động
sudo ss -tlnp  # thấy cả tiến trình của user khác (root, dịch vụ hệ thống)
```

Output mẫu:

```text
State  Recv-Q Send-Q Local Address:Port  Peer Address:Port Process
LISTEN 0      5          127.0.0.1:8000       0.0.0.0:*     users:(("python3",pid=2345,fd=3))
LISTEN 0      128          0.0.0.0:22         0.0.0.0:*     users:(("sshd",pid=611,fd=3))
```

Đọc cột **Local Address**:

| Giá trị | Ý nghĩa bảo mật |
|---|---|
| `127.0.0.1:8000` | Chỉ máy này kết nối được, an toàn hơn |
| `0.0.0.0:22` hoặc `*:22` | Lắng nghe trên **mọi** interface, máy khác trong mạng kết nối được |
| `[::]:22` | Giống trên nhưng cho IPv6 |

Cột **Process** cho biết tên chương trình (`python3`) và **PID** (`2345`).

> 💡 Không có `sudo`, `ss -p` chỉ hiện tiến trình của chính bạn. Tiến trình của root sẽ có cột Process trống.

### 4. Từ PID lần ra "thủ phạm"

Tên `python3` chưa nói lên gì. Cần xem **lệnh đầy đủ**:

```bash
ps -p 2345 -o pid,user,args      # user và lệnh đầy đủ
cat /proc/2345/cmdline | tr '\0' ' '; echo
ls -l /proc/2345/cwd             # thư mục làm việc của tiến trình
ls -l /proc/2345/exe             # file chương trình thật
```

```text
    PID USER     COMMAND
   2345 kali     python3 /tmp/.cache/updater.py 8000
```

Một script nằm trong thư mục ẩn ở `/tmp` và tự đặt tên "updater" là chuyện rất đáng ngờ.

### 5. `lsof`: "list open files"

Trên Linux, socket cũng là một loại file. `lsof` liệt kê file đang mở, kể cả socket:

```bash
lsof -i :8000          # ai đang dùng cổng 8000
lsof -i -P -n          # mọi kết nối mạng, hiện số (-P cổng, -n IP)
sudo lsof -i TCP -s TCP:LISTEN
```

```text
COMMAND  PID USER   FD   TYPE DEVICE SIZE/OFF NODE NAME
python3 2345 kali    3u  IPv4  41234      0t0  TCP localhost:8000 (LISTEN)
```

Cột `USER` cho biết tiến trình chạy dưới quyền ai. Một dịch vụ lạ chạy bằng `root` nguy hiểm hơn nhiều so với chạy bằng user thường.

### 6. Dừng một dịch vụ lạ

```bash
kill 2345        # gửi SIGTERM: yêu cầu dừng lịch sự
kill -9 2345     # SIGKILL: buộc dừng nếu tiến trình không chịu thoát
```

Trong điều tra sự cố thật, **ghi lại bằng chứng trước** (lệnh đầy đủ, file script, hash), rồi mới kill. Sau đó tìm cơ chế tự khởi động lại như cron hay systemd (Course 4), nếu không backdoor sẽ quay lại.

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Tác dụng | Ví dụ |
|---|---|---|
| `ss -tlnp` | Cổng TCP đang lắng nghe + tiến trình | `ss -tlnp \| grep 127.0.0.1` |
| `ss -tulpn` | TCP + UDP | `sudo ss -tulpn` |
| `ss -tn` | Kết nối TCP đang hoạt động | `ss -tn state established` |
| `lsof -i` | Socket theo cổng/giao thức | `lsof -i :8000` |
| `ps -p PID -o` | Thông tin một tiến trình | `ps -p 2345 -o user,args` |
| `/proc/PID/` | Chi tiết tiến trình | `ls -l /proc/2345/cwd` |
| `getent services` | Tra tên dịch vụ ↔ cổng | `getent services 443` |
| `kill` | Dừng tiến trình | `kill 2345` |

## ⚠️ Lỗi hay gặp

- **Cột Process trống**: tiến trình thuộc user khác. Chạy lại với `sudo`.
- **Nhầm `-n` với "name"**: `-n` là *numeric*, hiện số cổng thay vì tên. Không có `-n` thì `:80` sẽ hiện thành `:http`.
- **`netstat: command not found`**: `netstat` thuộc gói cũ `net-tools`. Dùng `ss` thay thế.
- **Kill nhầm dịch vụ hợp lệ**: luôn đối chiếu PID với cổng **hai lần** trước khi kill.

## ✅ Tự kiểm tra nhanh

1. Dịch vụ lắng nghe ở `0.0.0.0:3306` khác gì `127.0.0.1:3306`?
   <details><summary>Đáp án</summary><code>0.0.0.0</code> nhận kết nối từ mọi interface, nên máy khác trong mạng truy cập được. <code>127.0.0.1</code> chỉ nhận kết nối từ chính máy đó.</details>
2. Vì sao `ss -tlnp` không hiện tiến trình của dịch vụ `sshd`?
   <details><summary>Đáp án</summary><code>sshd</code> chạy bằng root. Không có <code>sudo</code> bạn không được xem thông tin tiến trình của user khác.</details>
3. Cổng 22 theo `/etc/services` là SSH. Có chắc dịch vụ ở cổng 22 là SSH không?
   <details><summary>Đáp án</summary>Không chắc. <code>/etc/services</code> chỉ là quy ước, phải kiểm tra tiến trình thật hoặc banner của dịch vụ.</details>
4. Thấy cổng 4444 lạ đang mở, bạn làm gì trước khi kill?
   <details><summary>Đáp án</summary>Ghi lại PID, user, lệnh đầy đủ (<code>ps -p PID -o user,args</code>), vị trí và hash file script. Sau khi kill, tìm cơ chế tự khởi động lại.</details>

## 🔗 Tham khảo thêm

- 🎓 Slide Security+ ở trung tâm: Lesson 2 – Lab 1 Finding Open Service Ports; Lesson 10 – Chính sách cổng mạng
- LabEx: *Basic Networking Tools in Kali*
- `man ss`, `man lsof`, `man services`, `man 5 proc`

---

➡️ **Tiếp theo:** làm [KALI-LAB/c5-b2/lab.md](../../KALI-LAB/c5-b2/lab.md) (trên Kali: `cd ~/learn-linux/c5-b2`)
