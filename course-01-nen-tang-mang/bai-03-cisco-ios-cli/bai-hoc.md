# Bài 3 · Cisco IOS CLI cơ bản

> **Course 1: Nền tảng mạng & Packet Tracer** · Mã bài: `c1-b3` · ⏱ ~2,5 giờ · Độ khó: ★★☆☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Vào được CLI của switch, router và đi lại giữa các **chế độ**: user EXEC, privileged EXEC, global config, interface/line config.
- Dùng `?`, phím Tab, lệnh viết tắt và `no` để gõ nhanh, ít sai.
- Làm **cấu hình nền** an toàn: hostname, `enable secret`, mật khẩu console, mã hoá mật khẩu, banner cảnh báo.
- Phân biệt **running-config** và **startup-config**, lưu cấu hình đúng cách.

## 🛡️ Vì sao quan trọng với cybersecurity và CCNA

Switch, router mới mua **không có mật khẩu**: ai cắm được cáp console hay vào được mạng quản trị là đổi được mọi thứ. Cấu hình nền (hardening cơ bản) là việc đầu tiên mọi kỹ sư mạng làm. Khi kiểm tra bảo mật (audit), người ta đọc `show running-config` để tìm: thiếu `enable secret`, mật khẩu kiểu `password 7` dễ giải mã, thiếu banner pháp lý.

- CCNA mục 5.3 (kiểm soát truy cập thiết bị bằng mật khẩu) và 5.4 (chính sách mật khẩu).
- Mọi bài Packet Tracer sau đều dùng CLI này.

## 📘 Lý thuyết

### 1. Vào CLI

Trong Packet Tracer, bấm vào switch hoặc router → tab **CLI**. Ngoài đời, bạn cắm **cáp console** từ laptop vào cổng Console của thiết bị rồi dùng PuTTY.

Router mới bật sẽ hỏi:

```text
Would you like to enter the initial configuration dialog? [yes/no]: no
```

Gõ `no` rồi Enter. Thấy `Router>` là vào được.

### 2. Các chế độ

| Dấu nhắc | Chế độ | Vào bằng | Làm được gì |
|---|---|---|---|
| `Switch>` | User EXEC | (mặc định) | Xem rất ít, `ping` |
| `Switch#` | Privileged EXEC | `enable` | Mọi lệnh `show`, lưu cấu hình, khởi động lại |
| `Switch(config)#` | Global config | `configure terminal` | Đổi cấu hình cả thiết bị |
| `Switch(config-if)#` | Interface config | `interface fa0/1` | Cấu hình một cổng |
| `Switch(config-line)#` | Line config | `line console 0` | Cấu hình đường console, telnet/SSH |

Đi ra: `exit` lùi một chế độ, `end` (hoặc `Ctrl+Z`) về thẳng `#`. Đang ở chế độ config muốn chạy lệnh `show`: thêm `do` phía trước, ví dụ `do show run`.

### 3. Gõ nhanh và ít sai

- `?`: liệt kê lệnh có thể gõ. `sh?` liệt kê lệnh bắt đầu bằng `sh`. `show ?` liệt kê thứ đứng sau `show`.
- **Tab**: gõ `conf` rồi Tab thành `configure`.
- **Viết tắt**: `conf t` = `configure terminal`, `sh run` = `show running-config`, `int g0/0` = `interface GigabitEthernet0/0`. Chỉ cần đủ ký tự để không trùng lệnh khác.
- `no <lệnh>`: xoá hoặc đảo ngược một lệnh, ví dụ `no shutdown`, `no ip domain-lookup`.
- Thông báo `% Invalid input detected at '^' marker.`: dấu `^` chỉ đúng chỗ gõ sai.
- Gõ sai tên lệnh ở chế độ `#`, IOS tưởng là tên máy và đi tìm DNS, treo vài giây (`Translating "shwo"...`). Tắt bằng `no ip domain-lookup`.

### 4. Cấu hình nền từng bước

```text
Switch> enable
Switch# configure terminal
Switch(config)# hostname SW1
SW1(config)# no ip domain-lookup
SW1(config)# enable secret Cisco@123
SW1(config)# line console 0
SW1(config-line)# password Console@123
SW1(config-line)# login
SW1(config-line)# logging synchronous
SW1(config-line)# exec-timeout 5 0
SW1(config-line)# exit
SW1(config)# service password-encryption
SW1(config)# banner motd #Chi nguoi duoc cap quyen moi duoc truy cap. Moi hanh vi deu bi ghi lai.#
SW1(config)# end
SW1# copy running-config startup-config
Destination filename [startup-config]?
Building configuration...
[OK]
```

| Lệnh | Ý nghĩa |
|---|---|
| `hostname SW1` | Đặt tên, dấu nhắc đổi theo ngay. Tên giúp không cấu hình nhầm máy |
| `enable secret ...` | Mật khẩu vào chế độ `#`, lưu dạng **băm** (hash) |
| `line console 0` + `password` + `login` | Bắt nhập mật khẩu khi cắm cáp console. **Thiếu `login` thì mật khẩu không có tác dụng** |
| `logging synchronous` | Thông báo hệ thống không chen ngang dòng bạn đang gõ |
| `exec-timeout 5 0` | Bỏ đi 5 phút không gõ thì tự thoát, tránh để phiên mở |
| `service password-encryption` | Mã hoá các mật khẩu dạng chữ thường trong cấu hình (kiểu 7) |
| `banner motd #...#` | Lời cảnh báo hiện khi đăng nhập. `#` là ký tự mở và đóng banner |

> Banner viết **không dấu** cho chắc: thiết bị Cisco và nhiều phần mềm terminal không hiển thị đúng tiếng Việt có dấu.

### 5. `enable password`, `enable secret` và kiểu mã hoá

```text
enable secret 5 $1$mERr$hx5rVt7rPNoS4wqbXKX7m0     ← băm MD5 (kiểu 5), không giải ngược được
 password 7 0822455D0A16                           ← kiểu 7: chỉ là "che", giải ngược trong 1 giây
```

- `enable password` (cũ) lưu chữ thường. Có cả hai thì `enable secret` thắng. **Luôn dùng `enable secret`**.
- `service password-encryption` chỉ chống người **nhìn trộm màn hình**. Ai có file cấu hình đều giải được kiểu 7 bằng công cụ có sẵn trên mạng. Vì vậy file cấu hình (backup, gửi cho hãng hỗ trợ) vẫn phải giữ kín.
- Thiết bị đời mới hỗ trợ băm mạnh hơn: `enable algorithm-type scrypt secret ...` (kiểu 9). Packet Tracer có thể chưa hỗ trợ đủ.

### 6. running-config và startup-config

| | running-config | startup-config |
|---|---|---|
| Nằm ở | RAM | NVRAM (bộ nhớ không mất khi tắt điện) |
| Khi nào đổi | Ngay khi bạn gõ lệnh | Chỉ khi bạn **lưu** |
| Mất điện | **Mất** | Còn |
| Xem | `show running-config` | `show startup-config` |

Lưu: `copy running-config startup-config` (hoặc `write memory`, viết tắt `wr`). Chưa lưu lần nào thì `show startup-config` báo `startup-config is not present`.

### 7. Vài lệnh `show` hay dùng

```text
SW1# show running-config        ← toàn bộ cấu hình đang chạy
SW1# show version                ← phiên bản IOS, thời gian chạy, model
SW1# show ip interface brief     ← các cổng, IP, trạng thái (bài c1-b5)
SW1# show history                ← các lệnh vừa gõ
SW1# terminal length 0           ← in hết, không dừng ở --More--
```

Gặp `--More--`: Space xem tiếp một trang, Enter một dòng, `q` để thôi.

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Chế độ | Tác dụng |
|---|---|---|
| `enable` / `disable` | `>` / `#` | Lên / xuống chế độ đặc quyền |
| `configure terminal` | `#` | Vào global config |
| `hostname <tên>` | config | Đặt tên thiết bị |
| `enable secret <mk>` | config | Mật khẩu chế độ `#` (băm) |
| `line console 0` → `password`, `login` | config | Mật khẩu console |
| `service password-encryption` | config | Che mật khẩu kiểu 7 |
| `banner motd #...#` | config | Lời cảnh báo đăng nhập |
| `no ip domain-lookup` | config | Không đi tìm DNS khi gõ sai |
| `copy run start` / `wr` | `#` | Lưu cấu hình |
| `show running-config` / `show startup-config` | `#` | Xem cấu hình đang chạy / đã lưu |

## ⚠️ Lỗi hay gặp

- **Gõ lệnh config ở chế độ `#`**: báo `Invalid input`. Nhìn dấu nhắc trước khi gõ.
- **Quên `login`** dưới `line console 0`: có mật khẩu nhưng không ai bị hỏi.
- **Quên lưu**: đóng Packet Tracer thì running-config vẫn được lưu trong file `.pkt`, nhưng **khởi động lại thiết bị** (`reload`, tắt bật nguồn) thì mất. Ngoài đời là mất hết.
- **Banner dùng ký tự đóng trùng nội dung**: banner có dấu `#` bên trong thì đổi ký tự mở/đóng, ví dụ `banner motd $...$`.
- **Quên mật khẩu enable trong lab**: Packet Tracer không có cách khôi phục dễ. Ghi mật khẩu lab vào `cau-hoi.md` (chỉ trong lab, ngoài đời dùng trình quản lý mật khẩu).

## ✅ Tự kiểm tra nhanh

1. Dấu nhắc `R1(config-if)#` cho biết bạn đang ở chế độ nào?
2. Có cả `enable password abc` và `enable secret xyz`. Mật khẩu nào dùng được để vào `#`?
3. Vì sao `service password-encryption` chưa đủ an toàn?
4. Bạn sửa cấu hình xong, sếp rút điện thiết bị. Cấu hình còn không?

<details><summary>Đáp án</summary>

1. Interface config: đang cấu hình một cổng của router R1.
2. `xyz`: `enable secret` luôn được ưu tiên.
3. Kiểu 7 giải ngược được ngay; nó chỉ chống nhìn trộm, không chống người có file cấu hình.
4. Chỉ còn nếu đã `copy running-config startup-config`. Chưa lưu thì thiết bị khởi động với cấu hình cũ trong NVRAM.

</details>

## 🔗 Tham khảo thêm

- LabEx không có khoá Cisco. Tự luyện thêm bằng cách xoá cấu hình (`erase startup-config` rồi `reload`) và gõ lại từ đầu.
- CCNA 200-301: mục 5.3, 5.4.

---

➡️ **Tiếp theo:** làm [lab.md](lab.md)
