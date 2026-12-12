# Bài 2 · systemd và dịch vụ

> **Course 4: Tiến trình, dịch vụ, lịch chạy & nhật ký** · Mã bài: `c4-b2` · ⏱ ~2 giờ · Độ khó: ★★☆☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Hiểu systemd, unit và service là gì.
- Bật/tắt dịch vụ bằng `systemctl start/stop/restart` và kiểm tra bằng `status`, `is-active`.
- Phân biệt **đang chạy** (active) và **tự chạy khi khởi động** (enabled).
- Đọc và viết một unit file `.service` đơn giản.
- Xem log của một dịch vụ bằng `journalctl -u`.

## 🛡️ Vì sao quan trọng với cybersecurity

Mỗi dịch vụ đang chạy là một **cánh cửa** có thể bị tấn công. Vì vậy Kali mặc định **không tự bật các dịch vụ mạng** (ssh, postgresql, apache2...) khi khởi động: bạn bật khi cần, tắt khi xong. Về phía phòng thủ, kẻ tấn công rất thích cài một service giả (ví dụ `systemd-network-helper.service`) để mã độc tự chạy lại sau mỗi lần khởi động. Biết đọc unit file và biết lệnh `systemctl list-unit-files --state=enabled` giúp bạn phát hiện kiểu bám trụ (persistence) này. Pentester thì cần bật nhanh dịch vụ như `postgresql` cho Metasploit hay `ssh` để nhận file.

## 📘 Lý thuyết

### 1. systemd, unit và service

- **systemd** là tiến trình số 1 (PID 1), quản lý việc khởi động và các dịch vụ.
- Mọi thứ systemd quản lý gọi là **unit**. Loại hay gặp nhất là `.service` (dịch vụ), ngoài ra còn `.timer` (lịch chạy), `.socket`, `.target` (nhóm unit).
- Unit file nằm ở:

| Thư mục | Ai đặt vào |
|---|---|
| `/lib/systemd/system/` (hay `/usr/lib/...`) | Gói phần mềm cài đặt. Đừng sửa trực tiếp |
| `/etc/systemd/system/` | Quản trị viên (là bạn). Ưu tiên cao hơn |
| `~/.config/systemd/user/` | Dịch vụ riêng của từng user |

### 2. Điều khiển dịch vụ với `systemctl`

```bash
systemctl status ssh             # trạng thái chi tiết (không cần sudo)
sudo systemctl start ssh         # chạy ngay
sudo systemctl stop ssh          # dừng ngay
sudo systemctl restart ssh       # dừng rồi chạy lại
sudo systemctl reload ssh        # đọc lại cấu hình, không ngắt kết nối (nếu dịch vụ hỗ trợ)
systemctl is-active ssh          # in: active / inactive / failed
```

Output mẫu của `systemctl status ssh`:

```text
● ssh.service - OpenBSD Secure Shell server
     Loaded: loaded (/usr/lib/systemd/system/ssh.service; disabled; preset: disabled)
     Active: active (running) since Fri 2026-12-11 09:12:44 +07; 3min ago
       Docs: man:sshd(8)
   Main PID: 2731 (sshd)
      Tasks: 1 (limit: 4596)
     Memory: 2.1M
     CGroup: /system.slice/ssh.service
             └─2731 "sshd: /usr/sbin/sshd -D [listener] 0 of 10-100 startups"
```

| Dòng | Đọc thế nào |
|---|---|
| `Loaded: ...; disabled` | Unit file nằm ở đâu, và có tự chạy khi khởi động không |
| `Active: active (running)` | Hiện tại đang chạy |
| `Main PID` | PID của tiến trình chính |
| `CGroup` | Mọi tiến trình thuộc dịch vụ |

### 3. Active khác Enabled

Hai khái niệm độc lập với nhau:

| | Đang chạy ngay bây giờ | Tự chạy khi khởi động |
|---|---|---|
| Lệnh bật | `systemctl start` | `systemctl enable` |
| Lệnh tắt | `systemctl stop` | `systemctl disable` |
| Lệnh kiểm tra | `systemctl is-active` | `systemctl is-enabled` |

```bash
sudo systemctl enable ssh        # tạo symlink để tự chạy khi boot
sudo systemctl enable --now ssh  # enable + start cùng lúc
sudo systemctl disable ssh       # gỡ symlink
systemctl is-enabled ssh         # in: enabled / disabled / static / masked
```

`enable` thực chất chỉ tạo một **symlink** trong thư mục `*.target.wants/`:

```text
Created symlink '/etc/systemd/system/multi-user.target.wants/ssh.service' → '/usr/lib/systemd/system/ssh.service'.
```

### 4. Liệt kê dịch vụ

```bash
systemctl list-units --type=service --state=running   # đang chạy
systemctl list-unit-files --type=service --state=enabled  # tự chạy khi boot
systemctl --failed                                     # dịch vụ bị lỗi
```

> 🛡️ Khi điều tra một máy, hãy chạy `systemctl list-unit-files --state=enabled` và soi kỹ những cái tên lạ nằm trong `/etc/systemd/system/`.

### 5. Viết một unit file

```ini
[Unit]
Description=Web server noi bo
After=network.target

[Service]
Type=simple
User=kali
WorkingDirectory=/home/kali/www
ExecStart=/usr/bin/python3 -m http.server 8000 --bind 127.0.0.1
Restart=on-failure

[Install]
WantedBy=multi-user.target
```

| Mục | Ý nghĩa |
|---|---|
| `[Unit]` | Mô tả, thứ tự khởi động (`After=`) |
| `[Service]` | Chạy lệnh gì (`ExecStart=`, phải là **đường dẫn tuyệt đối**), dưới quyền ai (`User=`), có tự khởi động lại không (`Restart=`) |
| `[Install]` | Gắn vào target nào khi `enable` |

Sau khi thêm hoặc sửa unit file, **bắt buộc** chạy:

```bash
sudo systemctl daemon-reload
```

> 💡 `User=` rất quan trọng về bảo mật: đừng để dịch vụ chạy bằng root nếu không cần (nguyên tắc *least privilege*).

### 6. Log của dịch vụ

```bash
journalctl -u ssh              # toàn bộ log của dịch vụ ssh
journalctl -u ssh -n 20        # 20 dòng cuối
journalctl -u ssh -f           # theo dõi trực tiếp
```

Bài 3 sẽ học kỹ `journalctl`.

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Tác dụng | Ví dụ |
|---|---|---|
| `systemctl status` | Trạng thái chi tiết | `systemctl status ssh` |
| `systemctl start/stop/restart` | Chạy/dừng/khởi động lại | `sudo systemctl restart ssh` |
| `systemctl enable/disable` | Bật/tắt tự chạy khi boot | `sudo systemctl disable ssh` |
| `systemctl is-active/is-enabled` | Kiểm tra nhanh (hợp cho script) | `systemctl is-enabled ssh` |
| `systemctl list-unit-files` | Liệt kê unit file | `... --state=enabled` |
| `systemctl daemon-reload` | Đọc lại unit file đã sửa | `sudo systemctl daemon-reload` |
| `systemctl cat` | Xem nội dung unit file | `systemctl cat ssh` |
| `journalctl -u` | Log của dịch vụ | `journalctl -u ssh -n 20` |

## ⚠️ Lỗi hay gặp

- **`Unit xyz.service not found`**: gõ sai tên, hoặc quên `daemon-reload` sau khi copy unit file.
- **`Warning: The unit file ... changed on disk`**: bạn đã sửa file mà chưa `daemon-reload`.
- **Dịch vụ `failed` ngay khi start**: xem lý do bằng `systemctl status <tên>` và `journalctl -u <tên> -n 30`. Hay gặp nhất: `ExecStart` không dùng đường dẫn tuyệt đối, sai đường dẫn, hoặc cổng đã bị chiếm.
- **Tưởng `enable` là đã chạy**: `enable` chỉ hẹn cho lần khởi động sau. Muốn chạy ngay phải `start` (hoặc `enable --now`).
- **Gõ `systemctl start` không có `sudo`**: systemd sẽ hỏi mật khẩu qua cửa sổ, hoặc báo `Access denied`.

## ✅ Tự kiểm tra nhanh

1. Khác nhau giữa `start` và `enable`?
   <details><summary>Đáp án</summary><code>start</code> chạy dịch vụ ngay bây giờ. <code>enable</code> hẹn dịch vụ tự chạy ở những lần khởi động sau (bằng cách tạo symlink).</details>
2. Vì sao Kali không bật sẵn ssh khi khởi động?
   <details><summary>Đáp án</summary>Giảm bề mặt tấn công: dịch vụ mạng nào không dùng thì không nên mở. Bật khi cần, tắt khi xong.</details>
3. Sửa unit file xong phải chạy lệnh gì?
   <details><summary>Đáp án</summary><code>sudo systemctl daemon-reload</code>, rồi <code>restart</code> dịch vụ nếu nó đang chạy.</details>
4. Bạn nghi máy có service lạ tự chạy khi boot. Lệnh nào liệt kê chúng?
   <details><summary>Đáp án</summary><code>systemctl list-unit-files --type=service --state=enabled</code>, rồi soi các file trong <code>/etc/systemd/system/</code>.</details>

## 🔗 Tham khảo thêm

- 🎓 Slide Security+ ở trung tâm: Lesson 10 – Interfaces, Services & Ports (8 câu hỏi cho mỗi dịch vụ); Lesson 9 – Hardening Server
- LabEx: *Managing the Kali Environment*
- `man systemctl`, `man systemd.service`, `man systemd.unit`
- Chính sách dịch vụ mạng của Kali: <https://www.kali.org/docs/policy/kali-linux-network-service-policies/>

---

➡️ **Tiếp theo:** làm [KALI-LAB/c4-b2/lab.md](../../KALI-LAB/c4-b2/lab.md) (trên Kali: `cd ~/learn-linux/c4-b2`)
