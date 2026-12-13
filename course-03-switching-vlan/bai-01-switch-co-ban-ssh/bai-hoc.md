# Bài 1 · Cấu hình switch cơ bản và SSH

> **Course 3: Switching & VLAN** · Mã bài: `c3-b1` · ⏱ ~2 giờ · Độ khó: ★★★☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Đặt địa chỉ quản trị cho switch lớp 2 bằng **SVI** (`interface vlan`) và `ip default-gateway`.
- Giải thích vì sao **Telnet** nguy hiểm và **SSH** an toàn hơn.
- Bật SSH phiên bản 2 trên switch: hostname, domain, khoá RSA, tài khoản cục bộ, `line vty`.
- Chặn Telnet, giới hạn thời gian phiên, kiểm tra bằng `show ip ssh`.
- SSH từ PC trong Packet Tracer vào switch, kể cả từ một mạng khác.

## 🛡️ Vì sao quan trọng với cybersecurity và CCNA

Ở c1-b3 bạn khoá cổng console. Nhưng ngoài đời, quản trị viên hiếm khi cầm cáp đi tới tủ mạng: họ đăng nhập **qua mạng**. Telnet gửi mọi thứ, kể cả tên đăng nhập và mật khẩu, dưới dạng **chữ thường** (cleartext): ai bắt được gói là đọc được (bạn sẽ tự làm điều đó bằng Wireshark ở c6-b3). Kiểm tra bảo mật thiết bị mạng luôn có các mục: còn mở Telnet không, SSH có phải phiên bản 2 không, VTY có dùng tài khoản riêng không, phiên bỏ quên có tự đóng không.

- CCNA mục 4.8 (cấu hình SSH cho thiết bị mạng) và 5.3 (kiểm soát truy cập thiết bị bằng mật khẩu).

## 📘 Lý thuyết

### 1. Switch lớp 2 cũng cần một địa chỉ IP

Switch `2960` chuyển khung theo MAC, không cần IP để làm việc đó. Nhưng muốn **quản trị từ xa** (SSH, ping kiểm tra, gửi log), switch cần một địa chỉ IP. Địa chỉ đó gắn vào một cổng ảo gọi là **SVI** (Switch Virtual Interface): `interface vlan <số>`.

```text
SW-Tang1(config)# interface vlan 1
SW-Tang1(config-if)# ip address 10.10.99.2 255.255.255.0
SW-Tang1(config-if)# no shutdown
%LINK-5-CHANGED: Interface Vlan1, changed state to up
%LINEPROTO-5-UPDOWN: Line protocol on Interface Vlan1, changed state to up
SW-Tang1(config-if)# exit
SW-Tang1(config)# ip default-gateway 10.10.99.1
```

- Mọi cổng switch mặc định thuộc **VLAN 1**, nên SVI `vlan 1` chạy ngay. Bài c3-b2 sẽ chuyển việc quản trị sang **VLAN 99** riêng (an toàn hơn).
- SVI mặc định bị `shutdown` như cổng router: nhớ `no shutdown`.
- `ip default-gateway`: switch lớp 2 **không định tuyến**, nên phải chỉ cho nó gateway để **trả lời** máy quản trị ở mạng khác. Thiếu dòng này, chỉ máy cùng mạng `10.10.99.0/24` mới quản trị được switch.

### 2. Telnet và SSH

| | Telnet | SSH |
|---|---|---|
| Cổng TCP | 23 | 22 |
| Mã hoá | **Không**: mật khẩu, lệnh, output đi dạng chữ | Có: mọi thứ được mã hoá |
| Xác thực máy chủ | Không | Có (khoá RSA của thiết bị) |
| Dùng khi nào | Không nên dùng nữa | Luôn dùng |

SSH phiên bản 1 có lỗ hổng, chỉ bật **phiên bản 2**.

### 3. Bật SSH từng bước

```text
SW-Tang1(config)# hostname SW-Tang1                  ← phải khác "Switch"
SW-Tang1(config)# ip domain-name saomai.local
SW-Tang1(config)# username admin secret SaoMai@Admin1
SW-Tang1(config)# crypto key generate rsa
The name for the keys will be: SW-Tang1.saomai.local
Choose the size of the key modulus in the range of 360 to 4096 for your
  General Purpose Keys. Choosing a key modulus greater than 512 may take
  a few minutes.

How many bits in the modulus [512]: 1024
% Generating 1024 bit RSA keys, keys will be non-exportable...[OK]
SW-Tang1(config)# ip ssh version 2
SW-Tang1(config)# ip ssh time-out 60
SW-Tang1(config)# ip ssh authentication-retries 3
SW-Tang1(config)# line vty 0 15
SW-Tang1(config-line)# login local
SW-Tang1(config-line)# transport input ssh
SW-Tang1(config-line)# exec-timeout 5 0
SW-Tang1(config-line)# end
```

| Lệnh | Vì sao cần |
|---|---|
| `hostname`, `ip domain-name` | Tên khoá RSA ghép từ hai thứ này. Thiếu một trong hai, `crypto key` báo lỗi |
| `crypto key generate rsa` → `1024` | Tạo cặp khoá để mã hoá. SSH v2 cần khoá ít nhất 768 bit, giáo trình dùng 1024 |
| `ip ssh version 2` | Chỉ cho SSH v2. Gõ trước khi có khoá RSA sẽ bị báo lỗi |
| `username admin secret ...` | Tài khoản cục bộ, mật khẩu lưu dạng băm |
| `login local` | VTY hỏi **username + password** từ danh sách `username`, không dùng `password` chung |
| `transport input ssh` | VTY chỉ nhận SSH, Telnet bị từ chối |
| `exec-timeout 5 0` | Phiên bỏ quên 5 phút thì tự đóng |
| `line vty 0 15` | 16 phiên từ xa cùng lúc của 2960. Phải cấu hình **cả 16**, sót đường nào là đường đó còn mở |

Có thể gõ gọn `crypto key generate rsa general-keys modulus 1024`.

### 4. Kiểm tra

```text
SW-Tang1# show ip ssh
SSH Enabled - version 2.0
Authentication timeout: 60 secs; Authentication retries: 3
```

```text
SW-Tang1# show running-config
...
username admin secret 5 $1$mERr$...
...
line vty 0 4
 exec-timeout 5 0
 login local
 transport input ssh
line vty 5 15
 exec-timeout 5 0
 login local
 transport input ssh
```

IOS tách hiển thị thành `vty 0 4` và `vty 5 15`, nhưng cấu hình như nhau là đúng.

`show users` liệt kê ai đang đăng nhập (dòng `vty` kèm IP máy quản trị). Nếu Packet Tracer báo `Invalid input` với lệnh này, bỏ qua.

### 5. SSH từ PC trong Packet Tracer

PC → Desktop → **Command Prompt**:

```text
C:\>ssh -l admin 10.10.99.2

Password:
Chi nguoi duoc cap quyen moi duoc truy cap.

SW-Tang1>enable
Password:
SW-Tang1#
```

`-l admin` là tên đăng nhập. Gõ `exit` để thoát. Telnet thử: `telnet 10.10.99.2`. Khi VTY chỉ cho SSH, kết nối bị đóng ngay, không có lời hỏi đăng nhập.

### 6. Nhìn tận mắt: Telnet so với SSH trong Simulation

Trong chế độ Simulation, filter chỉ **TELNET** (hoặc **SSH**), mở một phiên từ PC rồi gõ vài ký tự. Mở PDU của gói, tab *Outbound PDU Details*:

- Gói **Telnet**: lớp ứng dụng là TELNET, dữ liệu là đúng ký tự bạn vừa gõ.
- Gói **SSH**: lớp ứng dụng là SSH, nội dung đã mã hoá, không đọc được.

Packet Tracer hiển thị đơn giản hơn Wireshark, nhưng ý chính giống hệt mạng thật.

### 7. Thêm vài lớp khoá

Ngoài SSH, thói quen tốt cho mọi switch (đã học ở c1-b3, nhắc lại vì giờ switch đã lên mạng):

- `enable secret`, `service password-encryption`, `banner motd`.
- `no ip domain-lookup`: gõ sai lệnh không bị treo.
- `login block-for 120 attempts 3 within 60`: sai 3 lần trong 60 giây thì khoá đăng nhập 120 giây, chống dò mật khẩu.
- Chỉ cho vài máy quản trị SSH vào bằng ACL trên VTY (`access-class`, học ở c5-b4).

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Chế độ | Tác dụng |
|---|---|---|
| `interface vlan 1` → `ip address`, `no shutdown` | config | Địa chỉ quản trị của switch |
| `ip default-gateway <ip>` | config | Gateway cho switch lớp 2 |
| `ip domain-name saomai.local` | config | Tên miền, cần cho khoá RSA |
| `username admin secret <mk>` | config | Tài khoản cục bộ |
| `crypto key generate rsa` | config | Tạo khoá RSA (chọn 1024) |
| `ip ssh version 2` | config | Chỉ cho SSH phiên bản 2 |
| `line vty 0 15` → `login local`, `transport input ssh`, `exec-timeout 5 0` | config | Đăng nhập từ xa chỉ bằng SSH |
| `show ip ssh` | `#` | Trạng thái và phiên bản SSH |
| `ssh -l admin <ip>` | PC (PT) | Đăng nhập SSH |

## ⚠️ Lỗi hay gặp

- **`crypto key generate rsa` báo lỗi**: chưa đặt `hostname` khác mặc định hoặc chưa có `ip domain-name`.
- **SSH báo sai mật khẩu dù gõ đúng**: VTY đang `login` (dùng `password` chung) chứ không phải `login local`.
- **Chỉ cấu hình `line vty 0 4`**: các đường `5 15` vẫn nhận Telnet.
- **PC ở mạng khác không SSH được, cùng mạng thì được**: thiếu hoặc gõ sai `ip default-gateway` trên switch.
- **Quên `no shutdown` trên `interface vlan 1`**: switch không ping được, không SSH được.

## ✅ Tự kiểm tra nhanh

1. Vì sao switch lớp 2 cần `ip default-gateway` mà không cần `ip route`?
2. Thiếu `ip domain-name` thì bước nào hỏng?
3. `transport input ssh` khác `transport input all` ở đâu?
4. `login` và `login local` dưới `line vty` khác nhau thế nào?
5. Kẻ xấu bắt được gói Telnet của quản trị viên. Họ thấy gì? Với SSH thì sao?

<details><summary>Đáp án</summary>

1. Switch lớp 2 không định tuyến; nó chỉ cần biết gửi gói trả lời cho máy ở mạng khác qua đâu.
2. `crypto key generate rsa` không tạo được khoá (tên khoá cần hostname + domain), nên SSH không bật.
3. `ssh` chỉ nhận SSH; `all` nhận cả Telnet.
4. `login` dùng mật khẩu chung đặt bằng `password` dưới line; `login local` hỏi username/password trong danh sách `username`.
5. Telnet: thấy tên đăng nhập, mật khẩu, mọi lệnh và output. SSH: chỉ thấy gói đã mã hoá, biết hai IP đang nói chuyện qua cổng 22.

</details>

## 🔗 Tham khảo thêm

- LabEx: *Network+ › Secure Remote Access with SSH* (SSH trên Linux, cùng nguyên lý).
- CCNA 200-301: mục 4.8, 5.3.

---

➡️ **Tiếp theo:** làm [lab.md](lab.md)
