# Course 1 · Ôn tập và kiểm tra tổng hợp

> **Course 1: Nền tảng mạng & Packet Tracer** · Mã bài: `c1-kt` · ⏱ ~2 giờ

Lab của từng bài bạn làm khi kiến thức còn nóng, lại có gợi ý bên cạnh. Bài kiểm tra này trộn cả 6 bài vào một tình huống mới để lộ ra chỗ bạn **đã quên** hoặc **chỉ làm theo mà chưa hiểu**. Ôn nhanh trang này trước, rồi làm lab.

## 🗺️ Bản đồ kiến thức

### c1-b1 · Mạng máy tính là gì và Packet Tracer

| Khái niệm / thao tác | Dùng để làm gì |
|---|---|
| LAN, WAN, Internet | Phân biệt mạng trong một khu vực và mạng nối các nơi xa |
| Switch / router | Switch nối máy trong một LAN; router nối các mạng khác nhau |
| Topology hình sao | Mọi máy về một switch: hỏng switch là hỏng cả mạng |
| Tia sét vàng | Nối dây tự chọn cáp trong Packet Tracer |
| Desktop → IP Configuration / Command Prompt | Đặt IP, gõ `ping`, `ipconfig` trên PC |

**Lỗi hay gặp:** ping khi đèn còn cam, mất vài gói đầu rồi tưởng hỏng.

### c1-b2 · Mô hình OSI và TCP/IP

| Khái niệm / thao tác | Dùng để làm gì |
|---|---|
| 7 tầng OSI, 4 tầng TCP/IP | Nói chuyện về mạng theo tầng, xử lý sự cố theo tầng |
| Data → Segment → Packet → Frame → Bit | Tên PDU ở tầng 7, 4, 3, 2, 1 |
| Đóng gói / mở gói | Mỗi tầng thêm / bỏ header của mình |
| Simulation, Edit Filters, PDU Details | Xem gói đi từng bước và các lớp header |
| Cổng 80, 443, 22, 53 | HTTP, HTTPS, SSH, DNS |

**Lỗi hay gặp:** nghĩ switch đọc địa chỉ IP.

### c1-b3 · Cisco IOS CLI cơ bản

| Lệnh | Dùng để làm gì |
|---|---|
| `enable`, `configure terminal`, `end` | Đi giữa các chế độ `>`, `#`, `(config)#` |
| `hostname`, `no ip domain-lookup` | Đặt tên, không treo khi gõ sai |
| `enable secret` | Mật khẩu chế độ `#`, lưu dạng băm |
| `line console 0` → `password`, `login` | Bắt hỏi mật khẩu console |
| `service password-encryption`, `banner motd` | Che mật khẩu kiểu 7, lời cảnh báo |
| `copy running-config startup-config` | Lưu để còn sau khi khởi động lại |

**Lỗi hay gặp:** quên `login`, mật khẩu console có mà không ai bị hỏi.

### c1-b4 · Ethernet, địa chỉ MAC và switch

| Lệnh / khái niệm | Dùng để làm gì |
|---|---|
| MAC 48 bit, OUI 3 byte đầu | Định danh card mạng, đoán hãng |
| Học / chuyển / phát tràn | Cách switch xử lý một khung |
| `show mac address-table` | Máy nào cắm ở cổng nào |
| `clear mac address-table dynamic` | Cho switch học lại từ đầu |
| Miền đụng độ / miền quảng bá | Switch chia miền đụng độ, router chia miền quảng bá |
| `ip -br link` (Kali) | Xem MAC trên Linux |

**Lỗi hay gặp:** đếm miền quảng bá theo số switch.

### c1-b5 · Địa chỉ IPv4 và default gateway

| Lệnh / khái niệm | Dùng để làm gì |
|---|---|
| Mask `/8`, `/16`, `/24` | Tách phần mạng và phần host |
| Địa chỉ mạng, broadcast | Phần host toàn 0 / toàn 255, không gán cho máy |
| Default gateway | Cổng router cùng mạng, dùng khi gửi ra mạng khác |
| `ip address`, `no shutdown`, `description` | Cấu hình cổng router |
| `show ip interface brief`, `show ip route` | Kiểm tra cổng và mạng router biết |
| `ip -br a`, `ip route` (Kali) | Xem IP và gateway trên Linux |

**Lỗi hay gặp:** quên `no shutdown` trên cổng router.

### c1-b6 · ARP, ICMP, ping và traceroute

| Lệnh / khái niệm | Dùng để làm gì |
|---|---|
| ARP Request (broadcast) / Reply (unicast) | Tìm MAC từ IP |
| `arp -a`, `show arp`, `ip neigh` | Xem bảng ARP |
| TTL | Mỗi router trừ 1; đoán số chặng |
| `tracert`, `traceroute -n` | Các router trên đường đi |
| `Request timed out` vs `Destination host unreachable` | Đoán chỗ hỏng |

**Lỗi hay gặp:** tưởng máy hỏi MAC của máy đích ở mạng khác (thật ra hỏi MAC của gateway).

## ✅ Tự hỏi mình trước khi làm

1. Một văn phòng có 2 switch nối nhau, 8 PC, không có router. Bao nhiêu miền quảng bá?
2. Thiết bị nào đọc địa chỉ IP để chuyển gói: switch 2960 hay router 2911?
3. Ở tầng 4, PDU tên gì? Nó mang thông tin gì để tới đúng dịch vụ?
4. Bạn gõ `hostname R1` ở dấu nhắc `Router#` và bị báo lỗi. Vì sao?
5. Vì sao nên dùng `enable secret` thay vì `enable password`?
6. Switch nhận khung có MAC đích là `FFFF.FFFF.FFFF`. Nó làm gì?
7. `172.20.14.9/16`: địa chỉ mạng và broadcast là gì?
8. PC có IP `192.168.50.20/24`, gateway `192.168.60.1`. Ping ra mạng khác có được không?
9. PC-A ping PC-B ở mạng khác. Bảng ARP của PC-A có MAC của PC-B không?
10. Ping từ PC trong Packet Tracer tới một PC khác, nhận `TTL=126`. Gói đã qua mấy router?

<details><summary>Đáp án</summary>

1. Một: switch không chặn broadcast.
2. Router.
3. Segment (TCP) hoặc datagram (UDP); số cổng.
4. `hostname` là lệnh cấu hình, phải vào `configure terminal` trước.
5. `enable secret` lưu dạng băm; `enable password` lưu chữ thường (hoặc kiểu 7 giải ngược được).
6. Phát tràn ra mọi cổng trừ cổng nhận vào.
7. Mạng `172.20.0.0`, broadcast `172.20.255.255`.
8. Không: gateway khác mạng với PC.
9. Không, chỉ có MAC của gateway.
10. Hai router (128 − 126).

</details>

## 🧪 Bài lab kiểm tra

Làm [lab.md](lab.md). Lần đầu đừng mở lại bài học, chỉ dùng `?` trong CLI. Đạt từ **80%** là qua course; tiêu chí nào chưa đạt có ghi mã bài để bạn biết ôn bài nào.
