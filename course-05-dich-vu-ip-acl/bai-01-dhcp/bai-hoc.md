# Bài 1 · DHCP

> **Course 5: Dịch vụ IP & ACL** · Mã bài: `c5-b1` · ⏱ ~2 giờ · Độ khó: ★★★☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Giải thích bốn bước **DORA** của DHCP và vì sao chúng dùng broadcast.
- Cấu hình router Cisco làm **DHCP server**: `ip dhcp excluded-address`, `ip dhcp pool`, `network`, `default-router`, `dns-server`.
- Dùng **DHCP relay** (`ip helper-address`) khi máy chủ DHCP nằm ở mạng khác.
- Kiểm tra bằng `show ip dhcp binding`, `ipconfig /all`, `ipconfig /renew`; nhận ra **APIPA** là dấu hiệu DHCP hỏng.
- Nêu hai kiểu tấn công DHCP (starvation, rogue DHCP) và cách chặn.

## 🛡️ Vì sao quan trọng với cybersecurity và CCNA

Máy nào cắm vào mạng cũng **tin ngay** máy chủ DHCP đầu tiên trả lời: nhận IP, gateway và **DNS** từ nó. Kẻ dựng một **DHCP giả** (rogue DHCP) chỉ cần đưa gateway hoặc DNS là máy của hắn, thế là mọi lưu lượng của nạn nhân đi qua hắn (man-in-the-middle). Kiểu **DHCP starvation** thì xin hết sạch địa chỉ bằng MAC giả để không ai còn IP. Bảng `show ip dhcp binding` cũng là nguồn điều tra quý: IP này, lúc này, là của MAC nào. Cách chặn ở lớp 2 là DHCP snooping (đã học ở c3-b6).

- CCNA mục 4.3 (vai trò của DHCP trong mạng) và 4.6 (cấu hình, kiểm tra DHCP client và relay).

## 📘 Lý thuyết

### 1. DHCP làm gì

**DHCP** (Dynamic Host Configuration Protocol) cấp cho máy khách, theo **hợp đồng thuê** (lease) có thời hạn:

- địa chỉ IP và subnet mask,
- default gateway,
- máy chủ DNS (và vài tham số khác: tên miền, máy chủ TFTP...).

Không có DHCP, mỗi PC phải gõ tay như Course 1: chậm, dễ trùng IP, đổi DNS phải đi từng máy.

### 2. DORA

```text
Máy khách (chưa có IP)                               Máy chủ DHCP
  1. DISCOVER  0.0.0.0:68 → 255.255.255.255:67   "Có ai cấp IP không?"        (broadcast)
  2. OFFER     máy chủ → máy khách:68              "Lấy 10.10.10.11 nhé"
  3. REQUEST   0.0.0.0:68 → 255.255.255.255:67   "Tôi nhận 10.10.10.11"       (broadcast)
  4. ACK       máy chủ → máy khách:68              "Đồng ý, thuê 1 ngày"
```

- UDP, cổng **67** (máy chủ) và **68** (máy khách).
- DISCOVER và REQUEST là **broadcast** vì máy khách chưa có IP và chưa biết máy chủ ở đâu. REQUEST broadcast còn để báo các máy chủ khác "tôi đã chọn người khác".
- Hết nửa thời hạn thuê, máy khách xin gia hạn bằng unicast.

### 3. Router làm DHCP server

```text
R-HQ(config)# ip dhcp excluded-address 10.10.10.1 10.10.10.10
R-HQ(config)# ip dhcp pool KE-TOAN
R-HQ(dhcp-config)# network 10.10.10.0 255.255.255.0
R-HQ(dhcp-config)# default-router 10.10.10.1
R-HQ(dhcp-config)# dns-server 10.10.50.11
R-HQ(dhcp-config)# exit
```

| Lệnh | Ý nghĩa |
|---|---|
| `ip dhcp excluded-address <đầu> [<cuối>]` | Các IP **không** cấp: gateway, máy chủ, máy in đặt tĩnh. Gõ ở **global config**, không phải trong pool |
| `ip dhcp pool <tên>` | Tạo một dải cấp phát (mỗi mạng một pool) |
| `network <mạng> <mask>` | Mạng mà pool phục vụ |
| `default-router <ip>` | Gateway gửi cho máy khách |
| `dns-server <ip>` | Máy chủ DNS gửi cho máy khách |

Router chọn pool theo **cổng nhận** DISCOVER: gói tới từ cổng (hoặc subinterface) có IP `10.10.10.1/24` thì dùng pool có `network 10.10.10.0`. Không có pool khớp thì im lặng.

Thêm, ít dùng trong lab: `lease 7` (thuê 7 ngày), `domain-name saomai.local`. Packet Tracer có thể không nhận hết các lệnh này: không sao.

### 4. DHCP relay

Broadcast **không qua router** (c1-b4). Máy chủ DHCP nằm ở mạng khác thì DISCOVER của máy khách không bao giờ tới. Giải pháp: router của mạng máy khách làm **relay agent**:

```text
R-CN1(config)# interface g0/1
R-CN1(config-if)# ip helper-address 10.10.50.11
```

```text
PC-CN1 ──DISCOVER (broadcast)──► R-CN1 G0/1
                                   │ đổi thành unicast tới 10.10.50.11,
                                   │ ghi "giaddr = 172.16.1.1" (cổng nhận)
                                   ▼
                          DNS-SaoMai (DHCP server) chọn pool có mạng 172.16.1.0/24
```

- `ip helper-address` đặt trên cổng **phía máy khách**, trỏ tới IP **máy chủ**.
- Máy chủ phải có pool cho mạng của máy khách, và phải có **tuyến về** `172.16.1.0/24` (c4-b2).
- Một trung tâm DHCP phục vụ mọi chi nhánh: quản lý một chỗ, log một chỗ.

### 5. DHCP server trên Server-PT

Packet Tracer: **Server › Services › DHCP**. Bật **On**, điền *Pool Name*, *Default Gateway*, *DNS Server*, *Start IP Address*, *Subnet Mask*, *Maximum Number of Users*, bấm **Add**. Pool có sẵn tên `serverPool` dùng cho mạng của chính máy chủ; muốn tránh cấp nhầm thì sửa nó cho đúng mạng hoặc để nguyên nếu không máy nào trong mạng máy chủ dùng DHCP.

### 6. Kiểm tra

```text
R-HQ# show ip dhcp binding
IP address       Client-ID/              Lease expiration        Type
                 Hardware address
10.10.10.11      0001.6345.8A01           --                     Automatic
10.10.20.11      0060.3E21.7C02           --                     Automatic
```

Trên PC (Packet Tracer và Windows thật):

```text
C:\>ipconfig /all
   ...
   Physical Address................: 0001.6345.8A01
   IP Address......................: 10.10.10.11
   Subnet Mask.....................: 255.255.255.0
   Default Gateway.................: 10.10.10.1
   DNS Servers.....................: 10.10.50.11
C:\>ipconfig /release
C:\>ipconfig /renew
```

Trên Kali (NetworkManager):

```bash
nmcli -f DHCP4 device show eth0     # IP, gateway (routers), DNS, máy chủ DHCP, thời hạn thuê
```

### 7. APIPA: DHCP không trả lời

Máy Windows (và PC trong Packet Tracer) không nhận được OFFER sẽ tự đặt địa chỉ **169.254.x.x/16** (APIPA, đã gặp ở c2-b4). Thấy `169.254` là biết ngay: máy **không nói chuyện được với DHCP**. Kiểm tra theo thứ tự: dây và VLAN của máy, máy chủ DHCP có bật, pool có đúng mạng, relay có `ip helper-address`, máy chủ có tuyến về.

### 8. Tấn công và phòng thủ

| Tấn công | Cách làm | Phòng thủ |
|---|---|---|
| DHCP starvation | Gửi hàng nghìn DISCOVER với MAC giả, xin hết pool | Port-security giới hạn MAC mỗi cổng; DHCP snooping giới hạn tốc độ (c3-b6) |
| Rogue DHCP | Dựng máy chủ DHCP giả, trả lời nhanh hơn, cấp gateway/DNS của kẻ xấu | DHCP snooping: chỉ cổng **trusted** (nối máy chủ thật, router relay) được gửi OFFER/ACK |

`excluded-address` cũng là bảo mật: máy chủ, gateway giữ IP cố định, không bao giờ bị cấp trùng cho máy lạ.

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Ở đâu / chế độ | Tác dụng |
|---|---|---|
| `ip dhcp excluded-address <đầu> <cuối>` | router config | Không cấp các IP này |
| `ip dhcp pool <tên>` | router config | Tạo pool |
| `network`, `default-router`, `dns-server` | dhcp-config | Mạng, gateway, DNS của pool |
| `ip helper-address <ip máy chủ>` | interface (phía máy khách) | Bật DHCP relay |
| `show ip dhcp binding` | router `#` | Ai đang thuê IP nào |
| `ipconfig /all`, `/release`, `/renew` | PC, Windows | Xem, trả, xin lại IP |
| `nmcli -f DHCP4 device show eth0` | Kali | Thông tin DHCP thật của Kali |

## ⚠️ Lỗi hay gặp

- **Gõ `excluded-address` bên trong pool**: báo `Invalid input`. Lệnh này ở global config.
- **Quên loại trừ IP gateway hoặc máy chủ**: router cấp trùng, hai máy tranh một IP.
- **`default-router` sai**: máy có IP nhưng không ra khỏi mạng của mình.
- **`ip helper-address` đặt nhầm cổng** (phía máy chủ thay vì phía máy khách): DISCOVER không được chuyển.
- **Máy chủ DHCP thiếu tuyến về** mạng chi nhánh: máy chủ nhận DISCOVER (qua relay) nhưng OFFER không về được, máy khách vẫn APIPA.
- **Đổi cấu hình mà PC vẫn giữ IP cũ**: chạy `ipconfig /renew` (hoặc chuyển Static rồi lại DHCP trong Packet Tracer).

## ✅ Tự kiểm tra nhanh

1. Bốn gói DORA theo thứ tự? Gói nào là broadcast?
2. Vì sao cần `ip helper-address` khi máy chủ DHCP ở mạng khác?
3. PC nhận `169.254.33.7`. Kết luận gì đầu tiên?
4. Router có pool `network 10.10.20.0 255.255.255.0`, nhận DISCOVER trên subinterface `10.10.10.1/24`. Có cấp từ pool đó không?
5. DHCP snooping chống được kiểu tấn công nào?

<details><summary>Đáp án</summary>

1. Discover, Offer, Request, Ack. Discover và Request là broadcast (Offer, Ack tuỳ máy khách, thường gửi tới máy khách theo MAC).
2. Broadcast không đi qua router; relay đổi DISCOVER thành unicast tới máy chủ.
3. Máy không nhận được trả lời từ DHCP (APIPA).
4. Không: pool phải khớp mạng của cổng nhận (10.10.10.0/24).
5. Rogue DHCP (OFFER từ cổng untrusted bị chặn), và hạn chế starvation nhờ giới hạn tốc độ.

</details>

## 🔗 Tham khảo thêm

- LabEx: *Network+ › Configure Static and Dynamic IP Addresses* (đổi giữa IP tĩnh và DHCP trên Linux).
- CCNA 200-301: mục 4.3, 4.6.

---

➡️ **Tiếp theo:** làm [lab.md](lab.md)
