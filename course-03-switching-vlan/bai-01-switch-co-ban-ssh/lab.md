# Lab c3-b1 · Quản trị switch không cần cáp console

> 📖 Lý thuyết của bài: [bai-hoc.md](bai-hoc.md) · Làm trong **Cisco Packet Tracer** · Nộp bài vào `bai-lam/c3-b1/`

> **Tình huống:** Sao Mai có switch tầng 1 mới, phòng IT ngồi ở tầng khác. Anh Tuấn (trưởng IT) chán cảnh xách laptop và cáp console đi lại, muốn quản trị switch **qua mạng**. Bạn sẽ bật Telnet trước (cách cũ, để thấy nó nguy hiểm thế nào), rồi chuyển hẳn sang SSH. Chiều hôm đó, anh Tuấn báo: "từ phòng IT không SSH vào switch được nữa, mà ngồi cạnh switch thì vẫn vào"...

## Sơ đồ

```text
  PC-Admin ── Fa0/1 SW-Tang1 Gi0/1 ── G0/0 [R-SaoMai] G0/1 ── Gi0/1 SW-IT Fa0/1 ── PC-IT
              (2960)                       (2911)                (2960)
```

| Thiết bị | Cổng | IPv4 | Mask | Default gateway |
|---|---|---|---|---|
| SW-Tang1 | Vlan1 (SVI) | 10.10.99.2 | 255.255.255.0 | 10.10.99.1 |
| R-SaoMai | G0/0 | 10.10.99.1 | 255.255.255.0 | |
| R-SaoMai | G0/1 | 10.10.30.1 | 255.255.255.0 | |
| PC-Admin | | 10.10.99.10 | 255.255.255.0 | 10.10.99.1 |
| PC-IT | | 10.10.30.10 | 255.255.255.0 | 10.10.30.1 |

SW-IT không cần cấu hình.

## Yêu cầu cấu hình SW-Tang1

| Mục | Giá trị |
|---|---|
| Hostname | `SW-Tang1` |
| `enable secret` / mật khẩu console | `SaoMai@Enable1` / `SaoMai@Con1` |
| Banner (không dấu), mã hoá mật khẩu, không tra DNS khi gõ sai | có (như c1-b3) |
| Tên miền | `saomai.local` |
| Tài khoản cục bộ | `admin`, mật khẩu băm `SaoMai@Admin1` |
| Khoá RSA | 1024 bit |
| SSH | phiên bản 2, time-out 60 giây, thử sai tối đa 3 lần |
| VTY 0–15 | đăng nhập bằng tài khoản cục bộ, chỉ SSH, tự thoát sau 5 phút |

## Chuẩn bị

Tạo file mới, lưu `bai-lam/c3-b1/mang.pkt`. Dùng dây *Copper Straight-Through* để chọn đúng cổng như sơ đồ.

## Nhiệm vụ

### Nhiệm vụ 1: Dựng mạng và cấu hình nền

Dựng sơ đồ, đổi tên thiết bị. Cấu hình hai cổng của R-SaoMai (bài c1-b5). Trên SW-Tang1: cấu hình nền (hostname, `enable secret`, console, banner, mã hoá mật khẩu, `no ip domain-lookup`). Đặt IP cho hai PC.

### Nhiệm vụ 2: Cho switch một địa chỉ

Trên SW-Tang1: cấu hình SVI VLAN 1 và default gateway theo bảng. Từ PC-Admin và từ PC-IT, ping `10.10.99.2`. Copy cả hai vào `ping.txt`.

<details><summary>💡 Gợi ý</summary>Ping không được: <code>show ip interface brief</code> trên switch, dòng <code>Vlan1</code> có <code>up/up</code> chưa?</details>

### Nhiệm vụ 3: Telnet, cách cũ

1. Trên SW-Tang1: tạo tài khoản `admin`, cho `line vty 0 15` đăng nhập bằng tài khoản cục bộ và **chỉ Telnet** (`transport input telnet`).
2. Từ PC-Admin: `telnet 10.10.99.2`, đăng nhập, gõ `show version | include uptime` hoặc một lệnh `show` bất kỳ, rồi `exit`. Copy cả phiên vào `telnet.txt`.
3. Chuyển **Simulation**, filter chỉ **TELNET**. Mở lại phiên Telnet từ PC-Admin, gõ tên đăng nhập. Mở một PDU Telnet đi từ PC-Admin, tab *Outbound PDU Details* (hoặc *Inbound* tại switch). Chụp, lưu `telnet-pdu.png`. Quay về Realtime.

<details><summary>💡 Gợi ý</summary>Không thấy sự kiện TELNET: lưu lượng phải tạo <b>sau khi</b> đã sang Simulation. Bấm Reset Simulation rồi gõ lại.</details>

### Nhiệm vụ 4: Chuyển sang SSH

Trên SW-Tang1: làm đủ các mục SSH trong bảng yêu cầu, cho VTY **chỉ nhận SSH** và tự thoát sau 5 phút. Lưu cấu hình. Copy `show ip ssh` vào `SW-ssh.txt`.

<details><summary>💡 Gợi ý 1</summary>Thứ tự quan trọng: tên miền và hostname có trước, rồi mới tạo khoá, rồi mới chọn phiên bản 2.</details>
<details><summary>💡 Gợi ý 2</summary>Khi tạo khoá, IOS hỏi số bit. Mặc định 512 là quá yếu cho SSH v2.</details>

### Nhiệm vụ 5: Kiểm tra SSH và Telnet bị chặn

1. Từ PC-Admin: `ssh -l admin 10.10.99.2`, đăng nhập, vào `enable`, gõ `show ip ssh`, rồi `exit`. Copy cả phiên vào `ssh-admin.txt`.
2. Simulation, filter chỉ **SSH**: mở phiên SSH lần nữa, chụp PDU SSH, lưu `ssh-pdu.png`. Quay về Realtime.
3. Từ PC-Admin: `telnet 10.10.99.2`. Copy kết quả vào `telnet-tu-choi.txt`.

### Nhiệm vụ 6: Sự cố của anh Tuấn

1. Từ PC-IT: `ssh -l admin 10.10.99.2`, đăng nhập thành công rồi thoát. Copy vào `ssh-pc-it.txt`.
2. Giả lập lỗi đồng nghiệp gõ nhầm: trên SW-Tang1 đổi default gateway thành `10.10.99.254`.
3. Từ PC-IT SSH lại, rồi từ PC-Admin SSH lại. Thêm cả hai kết quả vào `ssh-pc-it.txt`, kèm dòng `--- sau khi gõ nhầm gateway ---`.
4. Sửa lại đúng, SSH từ PC-IT thành công. Thêm vào cuối file, kèm dòng `--- sau khi sửa ---`.

<details><summary>💡 Gợi ý</summary>Gói SSH từ PC-IT tới được switch. Còn gói trả lời của switch gửi về <code>10.10.30.10</code> thì đi qua đâu?</details>

### Nhiệm vụ 7: Lưu và nộp cấu hình

Lưu cấu hình SW-Tang1. Copy `show running-config` vào `SW-run.txt`.

### Nhiệm vụ 8: Trả lời câu hỏi

Tạo `bai-lam/c3-b1/cau-hoi.md`:

1. So `telnet-pdu.png` với `ssh-pdu.png`: trong gói Telnet bạn đọc được gì? Kẻ xấu bắt gói trong cùng mạng (bạn sẽ làm ở c6-b3) lấy được gì từ Telnet, và từ SSH?
2. Nhiệm vụ 6: vì sao PC-Admin vẫn SSH được còn PC-IT thì không? Gói hỏng ở chiều đi hay chiều về, vì sao?
3. Khi tạo khoá RSA, IOS đặt tên khoá là gì? Vì sao phải có `hostname` và `ip domain-name` trước?
4. Trong `SW-run.txt`, dòng `username admin ...` trông thế nào? Vì sao dùng `secret` chứ không dùng `password`?
5. Đề xuất hai biện pháp nữa để giới hạn **ai** được SSH vào switch (chỉ cần nêu, không cần cấu hình).

## 🏆 Thử thách thêm (không chấm điểm)

1. Thêm `login block-for 120 attempts 3 within 60`. SSH từ PC-IT và cố tình gõ sai mật khẩu 3 lần. Chuyện gì xảy ra?
2. Bật SSH trên R-SaoMai theo cùng cách và SSH từ PC-Admin vào router.

## 📤 Nộp bài

Trong `bai-lam/c3-b1/`:

| File | Nội dung |
|---|---|
| `mang.pkt` | File Packet Tracer |
| `ping.txt` | Ping từ hai PC tới `10.10.99.2` |
| `telnet.txt`, `telnet-pdu.png` | Phiên Telnet và PDU Telnet trong Simulation |
| `SW-ssh.txt` | `show ip ssh` |
| `ssh-admin.txt`, `ssh-pdu.png` | Phiên SSH từ PC-Admin và PDU SSH |
| `telnet-tu-choi.txt` | Telnet sau khi chỉ cho SSH |
| `ssh-pc-it.txt` | SSH từ PC-IT: bình thường, gateway sai, sau khi sửa |
| `SW-run.txt` | `show running-config` của SW-Tang1 |
| `cau-hoi.md` | Trả lời 5 câu |

## ✅ Tiêu chí chấm

| # | Tiêu chí | Bằng chứng | Điểm |
|---|---|---|---|
| 1 | Hostname `SW-Tang1`, `enable secret` dạng băm, có banner; `interface Vlan1` có `10.10.99.2 255.255.255.0`; `ip default-gateway 10.10.99.1` | `SW-run.txt` | 10 |
| 2 | Có `ip domain-name saomai.local`, `username admin secret ...`; cả `vty 0 4` và `vty 5 15` có `login local`, `transport input ssh`, `exec-timeout 5 0` | `SW-run.txt` | 15 |
| 3 | `SSH Enabled - version 2.0`, time-out 60, retries 3 | `SW-ssh.txt` | 10 |
| 4 | PC-Admin và PC-IT ping được `10.10.99.2` | `ping.txt` | 5 |
| 5 | Phiên Telnet thành công trước khi chuyển SSH; ảnh PDU có lớp TELNET | `telnet.txt`, `telnet-pdu.png` | 10 |
| 6 | Phiên SSH từ PC-Admin đăng nhập được tới dấu nhắc `SW-Tang1#`; ảnh PDU có lớp SSH | `ssh-admin.txt`, `ssh-pdu.png` | 15 |
| 7 | Telnet sau khi chỉ cho SSH không có lời hỏi đăng nhập (bị đóng/từ chối) | `telnet-tu-choi.txt` | 10 |
| 8 | SSH từ PC-IT: thành công → thất bại khi gateway `.254` (PC-Admin vẫn vào được) → thành công sau khi sửa | `ssh-pc-it.txt` | 10 |
| 9 | Câu 1: Telnet lộ chữ gõ (tên, mật khẩu, lệnh), SSH chỉ thấy dữ liệu mã hoá; câu 2: gói tới được switch, nhưng trả lời cho mạng khác phải qua gateway sai nên hỏng chiều về, PC-Admin cùng mạng không cần gateway; câu 3: tên `SW-Tang1.saomai.local` ghép từ hostname và domain | `cau-hoi.md` | 10 |
| 10 | Câu 4: `secret` lưu băm, `password` chỉ kiểu 7 hoặc chữ thường; câu 5: hai biện pháp hợp lý (ACL trên VTY, VLAN quản trị riêng, `login block-for`, AAA/RADIUS...) | `cau-hoi.md` | 5 |
| | **Tổng** | | **100** |

## Sau khi xong

Trả lời Antigravity độ khó, mức tự tin, giờ học và chỗ vướng. Từ bài sau, mọi switch trong lab đều nên bật SSH như bài này: hãy tập gõ lại không nhìn tài liệu.
