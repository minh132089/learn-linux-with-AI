# Lab c7-b1 · Wi-Fi cho nhân viên, Wi-Fi cho khách

> 📖 Lý thuyết của bài: [bai-hoc.md](bai-hoc.md) · Làm trong **Cisco Packet Tracer** + một lệnh trên **Windows thật** · Nộp bài vào `bai-lam/c7-b1/`

> **Tình huống:** *Sao Mai* chuyển trụ sở sang tầng mới, bỏ dây mạng tới từng bàn: nhân viên dùng Wi-Fi. Phòng chờ thì khách cũng xin Wi-Fi. Sếp dặn hai điều: "Wi-Fi nhân viên phải có mật khẩu mạnh" và "khách vào mạng được nhưng **không được** chạm vào máy chủ nội bộ". Trong lúc thử, anh Nam báo laptop của anh "thấy mạng mà không vào được"...

## Sơ đồ

```text
                         Loopback0 203.0.113.1  ("Internet" giả lập)
                                  [R-HQ]
             G0/0 10.10.60.1/24 ──┘    └── G0/1 10.10.50.1/24
                     │                          │ (Port 0)
          Gi0/1 SW-NhanVien                  AP-Khach  ))) Laptop-Khach
          Fa0/1 │        │ Fa0/2             SSID SaoMai-Guest, kênh 11
     (Port 0) AP-NhanVien  Srv-NoiBo 10.10.60.10
     SSID SaoMai-Staff, kênh 1
        ))) Laptop-NV1, Laptop-NV2
```

| Thiết bị | Mẫu | Cổng | IPv4 | Mask | Gateway |
|---|---|---|---|---|---|
| R-HQ | 2911 | G0/0 | 10.10.60.1 | 255.255.255.0 | |
| R-HQ | | G0/1 | 10.10.50.1 | 255.255.255.0 | |
| R-HQ | | Loopback0 | 203.0.113.1 | 255.255.255.255 | |
| SW-NhanVien | 2960-24TT | Gi0/1 → R-HQ G0/0; Fa0/1 → AP-NhanVien; Fa0/2 → Srv-NoiBo | | | |
| AP-NhanVien | AccessPoint-PT | Port 0 → SW-NhanVien Fa0/1 | | | |
| AP-Khach | AccessPoint-PT | Port 0 → R-HQ G0/1 | | | |
| Srv-NoiBo | Server | FastEthernet0 | 10.10.60.10 | 255.255.255.0 | 10.10.60.1 |
| Laptop-NV1, Laptop-NV2 | Laptop + WPC300N | Wireless0 | DHCP (10.10.60.x) | | |
| Laptop-Khach | Laptop + WPC300N | Wireless0 | DHCP (10.10.50.x) | | |

| Yêu cầu Wi-Fi | AP-NhanVien | AP-Khach |
|---|---|---|
| SSID | `SaoMai-Staff` | `SaoMai-Guest` |
| Bảo mật | WPA2-PSK, AES | WPA2-PSK, AES |
| Mật khẩu (chỉ dùng trong lab) | `SaoMai@Staff2026` | `SaoMai@Guest2026` |
| Kênh 2,4 GHz | 1 | 11 |

DHCP trên R-HQ: pool `NHANVIEN` cho 10.10.60.0/24 (chừa .1–.20), pool `KHACH` cho 10.10.50.0/24 (chừa .1–.10).

## Chuẩn bị

Tạo file mới, lưu `bai-lam/c7-b1/mang.pkt`. Làm cấu hình nền cho R-HQ như c1-b3 (hostname, `enable secret SaoMai@Enable1`, `no ip domain-lookup`): không chấm, nhưng là thói quen tốt.

## Nhiệm vụ

### Nhiệm vụ 1: Phần có dây và DHCP

Dựng phần có dây, cấu hình ba cổng của R-HQ và hai pool DHCP theo bảng. Đặt IP tĩnh cho Srv-NoiBo. Lưu `show ip interface brief` vào `R-HQ-ip.txt`.

<details><summary>💡 Gợi ý</summary>Pool cần <code>network</code>, <code>default-router</code>; phần chừa địa chỉ là <code>ip dhcp excluded-address</code> ở chế độ config (c5-b1).</details>

### Nhiệm vụ 2: Wi-Fi nhân viên

Cấu hình AP-NhanVien theo bảng. Gắn card WPC300N cho Laptop-NV1 và Laptop-NV2, kết nối vào `SaoMai-Staff`, IP để DHCP. Chụp tab Config › Port 1 của AP, lưu `ap-nhanvien.png`.

<details><summary>💡 Gợi ý</summary>Thay module phải tắt nguồn laptop trước (nút nguồn trong tab Physical). Mục 7 bài học có đường đi từng bước.</details>

### Nhiệm vụ 3: Wi-Fi khách

Cấu hình AP-Khach theo bảng, gắn card cho Laptop-Khach và kết nối vào `SaoMai-Guest`. Chụp Config › Port 1 của AP-Khach, lưu `ap-khach.png`. Khi cả ba laptop đã có đường sóng, chụp toàn bộ sơ đồ, lưu `so-do.png`.

### Nhiệm vụ 4: Kiểm tra IP

Lưu `show ip dhcp binding` của R-HQ vào `R-HQ-dhcp.txt`. Lưu `ipconfig /all` của Laptop-NV1 và Laptop-Khach vào `laptop-ip.txt`.

### Nhiệm vụ 5: Khách có chạm được máy chủ không

1. **Chưa có ACL**: từ Laptop-Khach ping `10.10.60.10` và `203.0.113.1`, lưu `ping-khach-truoc.txt`.
2. Viết ACL extended có tên `KHACH-VAO` trên R-HQ: cho phép DHCP, **chặn** mạng khách đi vào `10.10.60.0/24`, cho mạng khách đi mọi nơi khác. Áp vào đúng cổng, đúng chiều.
3. Lặp lại hai lệnh ping, lưu `ping-khach-sau.txt`. Từ Laptop-NV1 ping `10.10.60.10` và `203.0.113.1`, lưu `ping-nv.txt`.
4. Lưu `show access-lists` và `show ip interface g0/1` vào `R-HQ-acl.txt`.

<details><summary>💡 Gợi ý 1</summary>ACL extended đặt gần nguồn (c5-b5): nguồn là mạng khách, vậy là cổng G0/1, chiều <code>in</code>.</details>
<details><summary>💡 Gợi ý 2</summary>Ba dòng theo thứ tự: <code>permit udp any any eq bootps</code>, <code>deny ip 10.10.50.0 0.0.0.255 10.10.60.0 0.0.0.255</code>, rồi một dòng <code>permit ip</code> cho mạng khách đi mọi nơi.</details>

### Nhiệm vụ 6: "Thấy mạng mà không vào được"

Trên Laptop-NV2, cố ý cấu hình lại Wi-Fi với mật khẩu `SaoMai@staff2026` (chữ `s` thường). Quan sát sơ đồ và `ipconfig` trên Laptop-NV2. Lưu `ipconfig` lúc lỗi vào `loi-ket-noi.txt`, ghi thêm một dòng bạn thấy gì trên sơ đồ. Sửa lại đúng mật khẩu, `ipconfig /renew`, nối output lúc đã đúng vào cuối file.

### Nhiệm vụ 7: Wi-Fi thật của bạn

Trên Windows thật (máy có Wi-Fi), PowerShell: `netsh wlan show interfaces > wifi-that.txt`. Muốn thì sửa file che bớt dòng `BSSID` và `Physical address`. Máy không có Wi-Fi: tạo `wifi-that.txt` ghi `May khong co Wi-Fi` và trả lời câu 4b bên dưới.

### Nhiệm vụ 8: Trả lời câu hỏi

Tạo `bai-lam/c7-b1/cau-hoi.md`:

1. Vì sao hai AP dùng kênh 1 và 11 chứ không phải 1 và 3? Nếu thêm AP thứ ba ở giữa thì chọn kênh nào?
2. Trước khi có ACL, khách ping được Srv-NoiBo: rủi ro cụ thể là gì? Vì sao ACL đặt ở G0/1 chiều `in`?
3. Dòng cho phép DHCP trong ACL để làm gì? Thiếu nó thì khách mới vào gặp triệu chứng gì?
4. a) Từ `wifi-that.txt`: Wi-Fi bạn đang dùng chuẩn gì (Radio type), kênh nào, xác thực gì, mã hoá gì? Đánh giá có an toàn không. b) (Nếu không có Wi-Fi) Bạn sẽ chọn chuẩn bảo mật nào cho Wi-Fi nhà mình, vì sao?
5. Sao Mai có 40 nhân viên, người vào người ra liên tục. Nên giữ WPA2-PSK hay chuyển sang Enterprise? Cần thêm thành phần nào?
6. Kẻ xấu đặt một AP tên `SaoMai-Staff` ở bãi xe, sóng mạnh hơn AP thật. Đó là tấn công gì, nguy hiểm thế nào, chống ra sao?

## 🏆 Thử thách thêm (không chấm điểm)

1. Thay AP-NhanVien bằng **WLC-2504** + **LAP-PT** (cấp nguồn cho LAP bằng bộ nguồn ở tab Physical hoặc switch PoE). Vào WLC qua trình duyệt của một PC, tạo WLAN `SaoMai-Staff` WPA2-PSK.
2. Đổi AP-NhanVien sang **WPA2** (Enterprise) dùng Server-PT làm RADIUS (Services › AAA), tạo tài khoản riêng cho từng laptop.

## 📤 Nộp bài

Trong `bai-lam/c7-b1/`:

| File | Nội dung |
|---|---|
| `mang.pkt`, `so-do.png` | File Packet Tracer và ảnh sơ đồ có đường sóng |
| `ap-nhanvien.png`, `ap-khach.png` | Cấu hình Port 1 của hai AP |
| `R-HQ-ip.txt`, `R-HQ-dhcp.txt`, `R-HQ-acl.txt` | Output của R-HQ |
| `laptop-ip.txt` | `ipconfig /all` của Laptop-NV1 và Laptop-Khach |
| `ping-khach-truoc.txt`, `ping-khach-sau.txt`, `ping-nv.txt` | Kiểm tra trước và sau ACL |
| `loi-ket-noi.txt` | Laptop-NV2 sai mật khẩu, rồi sửa |
| `wifi-that.txt` | Wi-Fi thật trên Windows |
| `cau-hoi.md` | Trả lời 6 câu hỏi |

## ✅ Tiêu chí chấm

| # | Tiêu chí | Bằng chứng | Điểm |
|---|---|---|---|
| 1 | Đủ thiết bị đúng tên; ba laptop có đường sóng tới đúng AP (NV1, NV2 → AP-NhanVien; Khach → AP-Khach) | `so-do.png` | 10 |
| 2 | Hai AP đúng SSID, WPA2-PSK, AES, mật khẩu khác nhau (kênh 1 và 11 nếu bản PT có ô kênh) | `ap-nhanvien.png`, `ap-khach.png` | 15 |
| 3 | G0/0, G0/1, Loopback0 đúng IP, `up / up` | `R-HQ-ip.txt` | 5 |
| 4 | Binding có địa chỉ của cả hai mạng; Laptop-NV1 nhận 10.10.60.x (từ .21), gateway 10.10.60.1; Laptop-Khach nhận 10.10.50.x (từ .11), gateway 10.10.50.1 | `R-HQ-dhcp.txt`, `laptop-ip.txt` | 10 |
| 5 | ACL `KHACH-VAO` có dòng DHCP, dòng `deny` mạng khách → 10.10.60.0 có số match, dòng `permit` còn lại; `show ip interface g0/1` có `Inbound access list is KHACH-VAO` | `R-HQ-acl.txt` | 15 |
| 6 | Trước ACL khách ping được 10.10.60.10; sau ACL không tới 10.10.60.10 nhưng vẫn tới 203.0.113.1; Laptop-NV1 tới được cả hai | `ping-khach-*.txt`, `ping-nv.txt` | 15 |
| 7 | Lúc sai mật khẩu Laptop-NV2 không có IP đúng dải (hoặc 169.254.x.x) và ghi nhận mất đường sóng; sau khi sửa có 10.10.60.x | `loi-ket-noi.txt` | 10 |
| 8 | Có output `netsh` thật (thấy SSID hoặc Radio type, Authentication, Cipher), hoặc ghi rõ máy không có Wi-Fi | `wifi-that.txt` | 5 |
| 9 | Câu 1–6: 1/6/11 không chồng lấn, AP giữa dùng 6; khách quét, tấn công máy chủ nội bộ, ACL gần nguồn; DHCP Discover nguồn 0.0.0.0 bị `deny` ngầm nên khách nhận 169.254.x.x; câu 4 khớp file; Enterprise 802.1X + RADIUS, khoá từng tài khoản; evil twin, đứng giữa lấy mật khẩu, phòng bằng 802.1X kiểm chứng chỉ, WIPS, WPA3 | `cau-hoi.md` | 15 |
| | **Tổng** | | **100** |

## Sau khi xong

Trả lời Antigravity độ khó, mức tự tin, giờ học và chỗ vướng. Nếu bạn mất nhiều thời gian với chuyện thay module Wi-Fi cho laptop, cứ ghi lại: dự án cuối sẽ cần làm lại việc này.
