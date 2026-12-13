# Bài 4 · Xử lý sự cố mạng có phương pháp

> **Course 7: Không dây, WAN, tự động hoá & dự án** · Mã bài: `c7-b4` · ⏱ ~2,5 giờ · Độ khó: ★★★★☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Làm theo một **quy trình** xử lý sự cố: xác định vấn đề, thu thập thông tin, đặt giả thuyết, kiểm tra, sửa, kiểm lại, ghi tài liệu.
- Chọn phương pháp phù hợp: **top-down**, **bottom-up**, **chia đôi** (divide and conquer), **đi theo đường gói** (follow the path), **so với cấu hình chuẩn**.
- Đọc dấu hiệu lỗi **tầng 1** trong `show interfaces` (CRC, input errors, late collisions, duplex) và `show interfaces status`.
- Biết lệnh kiểm tra cho từng tầng: VLAN/trunk/STP (tầng 2), IP/gateway/định tuyến (tầng 3), DHCP/DNS/ACL/NAT (dịch vụ).
- Ghi **nhật ký sự cố** đủ để người khác đọc là hiểu và làm lại được.

## 🛡️ Vì sao quan trọng với cybersecurity và CCNA

Khi mạng "chết", ai cũng muốn sửa ngay. Sửa mò (đổi lung tung cho tới khi chạy) thường tạo thêm lỗi mới, có khi là **lỗ hổng**: "tạm gỡ ACL cho chạy đã", "tạm mở cổng cho nhanh" rồi quên bật lại. Với SOC, phân biệt được "hỏng do cấu hình" hay "do bị tấn công" (cổng err-disabled vì port-security, DHCP lạ, ARP bị đầu độc) cũng cần đúng quy trình này. Nhật ký sự cố còn là bằng chứng khi kiểm toán.

- CCNA mục 1.4 (lỗi giao diện và cáp: collisions, errors, duplex và tốc độ không khớp) và toàn bộ phần 3.0 (kết nối IP). Đề thi có nhiều câu "cho output, tìm lỗi".

## 📘 Lý thuyết

### 1. Quy trình bảy bước

```text
1. Xác định vấn đề    "Ai, cái gì, từ khi nào, có thay đổi gì gần đây?"
2. Thu thập thông tin  show, ping, tracert, ipconfig, log
3. Đặt giả thuyết      "Có thể PC-KD nằm sai VLAN"
4. Kiểm tra giả thuyết show vlan brief → đúng hay sai?
5. Sửa                 MỘT thay đổi mỗi lần, ghi lại
6. Kiểm lại            triệu chứng hết chưa? có hỏng chỗ khác không?
7. Ghi tài liệu        nhật ký sự cố, cập nhật sơ đồ / cấu hình chuẩn
```

Câu hỏi quan trọng nhất ở bước 1: **"Gần đây có ai đổi gì không?"** Phần lớn sự cố đến sau một thay đổi.

### 2. Năm phương pháp

| Phương pháp | Cách làm | Dùng khi |
|---|---|---|
| **Bottom-up** | Đi từ tầng 1 lên: dây, cổng → VLAN → IP → dịch vụ | Nghi lỗi vật lý; sự cố mới với thiết bị mới cắm |
| **Top-down** | Đi từ ứng dụng xuống: web mở được không → DNS → IP → dây | Một ứng dụng hỏng, cái khác vẫn chạy |
| **Chia đôi** (divide and conquer) | Thử ở tầng giữa (thường ping, tầng 3), đúng thì đi lên, sai thì đi xuống | Không có manh mối rõ, cần nhanh |
| **Đi theo đường gói** (follow the path) | Lần từng chặng từ nguồn tới đích (tracert, bảng định tuyến từng router) | Mạng nhiều router, gói "mất" ở đâu đó |
| **So với chuẩn** (compare) | So cấu hình/hành vi với thiết bị đang chạy tốt hoặc bản cấu hình chuẩn | Có thiết bị giống hệt đang chạy được |

Thêm cách "thay thế" (swap): đổi dây, đổi cổng, đổi PC để khoanh vùng nhanh.

### 3. Tầng 1: cáp và cổng

```text
SW-HQ# show interfaces fa0/6
FastEthernet0/6 is up, line protocol is up (connected)
  Hardware is Lance, address is 0001.6400.ab06 (bia 0001.6400.ab06)
  Half-duplex, 100Mb/s
  ...
     1532 packets input, 182345 bytes, 0 no buffer
     87 input errors, 85 CRC, 0 frame, 0 overrun, 0 ignored, 0 abort
     ...
     0 output errors, 112 collisions, 1 interface resets
     41 late collision, 0 deferred
```

| Dấu hiệu | Thường do |
|---|---|
| `is down, line protocol is down` | Không có dây, dây hỏng, đầu kia tắt |
| `administratively down` | Có người gõ `shutdown` |
| `err-disabled` (trong `show interfaces status`) | Bị tính năng bảo vệ tắt: port-security, BPDU Guard (c3-b5, c3-b6) |
| **CRC**, input errors tăng | Cáp kém, nhiễu, đầu nối lỏng |
| **Late collisions**, Half-duplex ở một đầu | **Duplex không khớp** (một đầu full, một đầu half) |
| `up / down` (router) | Tầng 2 lệch: ví dụ đóng gói khác nhau, keepalive không khớp |

`show interfaces status` (switch) cho bảng nhanh: cổng, trạng thái (`connected`, `notconnect`, `disabled`, `err-disabled`), VLAN, duplex, tốc độ.

### 4. Tầng 2: VLAN, trunk, STP

| Lệnh | Tìm gì |
|---|---|
| `show vlan brief` | Cổng có nằm đúng VLAN không, VLAN có tồn tại không (c3-b2) |
| `show interfaces trunk` | Cổng có đang trunk, native VLAN, **VLAN allowed** và **VLAN active** (c3-b3) |
| `show spanning-tree vlan 10` | Cổng bị `BLK`, root bridge ở đâu (c3-b5) |
| `show mac address-table` | Switch có học được MAC của máy không, ở cổng nào (c1-b4) |
| `show port-security interface fa0/x` | Vi phạm port-security (c3-b6) |

Dấu hiệu tầng 2 hay gặp: máy nhận IP **sai dải** (cắm vào VLAN khác), máy nhận `169.254.x.x` (DHCP không tới được: VLAN không qua trunk), ping cùng VLAN được mà khác switch không được (trunk thiếu VLAN).

### 5. Tầng 3: IP, gateway, định tuyến

| Kiểm tra | Lệnh |
|---|---|
| IP, mask, gateway của máy | `ipconfig /all` (PC), `ip -br a`, `ip route` (Kali) |
| Cổng router có IP đúng, up/up | `show ip interface brief` |
| Có tuyến tới mạng đích, và **tuyến về** | `show ip route`, `show ip route 10.10.30.0` |
| Láng giềng OSPF | `show ip ospf neighbor`, `show ip protocols` (c4-b3) |
| Gói dừng ở chặng nào | `tracert` (PC), `traceroute` (router) |
| Ping có chọn nguồn | `ping 10.10.30.10 source g0/0.10` (router) |

Đọc lỗi ping (c1-b6): `Request timed out` thường là "tới rồi mà không ai trả lời / đường về hỏng"; `Destination host unreachable` kèm IP router là "router đó không có đường".

### 6. Dịch vụ: DHCP, DNS, ACL, NAT

| Triệu chứng | Kiểm tra |
|---|---|
| Máy nhận `169.254.x.x` | `show ip dhcp pool`, `show ip dhcp binding`, `ip helper-address` khi server ở mạng khác (c5-b1) |
| Có IP nhưng sai gateway hoặc DNS | `default-router`, `dns-server` trong pool |
| Ping IP được, gõ tên không được | `nslookup <tên>` trên PC, bản ghi trên DNS server (c5-b2) |
| Một dịch vụ bị chặn, cái khác vẫn chạy | `show access-lists` (số match tăng ở dòng nào), `show ip interface` xem ACL nào áp chiều nào (c5-b4, c5-b5) |
| Ra Internet không được | `show ip nat translations`, `ip nat inside/outside` đặt đúng cổng chưa (c5-b3) |

### 7. Ví dụ đi theo phương pháp

Triệu chứng: "PC-KT không mở được `web.saomai.local`".

```text
Chia đôi: PC-KT ping 10.10.30.10 (IP của web)
  ├─ được  → lỗi ở trên tầng 3: nslookup web.saomai.local → trả sai IP → sửa bản ghi DNS
  └─ không → ipconfig: gateway là 10.10.10.254?  → sai gateway trong pool DHCP → sửa
              gateway đúng → tracert: dừng sau 10.10.10.1 → show ip route trên R-HQ ...
```

Mỗi nhánh dẫn tới **một** lệnh kiểm tra rõ ràng, không đoán mò.

### 8. Nhật ký sự cố

| Cột | Ví dụ |
|---|---|
| Thời gian | 13/12 09:40 |
| Triệu chứng (ai, cái gì) | PC-KD (Kinh doanh) nhận IP 10.10.10.23, không vào được mạng Kinh doanh |
| Kiểm tra (lệnh + kết quả chính) | `show vlan brief` trên SW-HQ: Fa0/6 nằm trong VLAN 10 |
| Nguyên nhân (tầng) | Tầng 2: cổng gán sai VLAN |
| Sửa | `interface fa0/6`, `switchport access vlan 20` |
| Kiểm lại | `ipconfig /renew`: 10.10.20.21; ping gateway 10.10.20.1 OK |

Nhật ký tốt giúp lần sau gặp lại sửa trong 2 phút, và cho thấy **lỗi lặp lại** cần sửa tận gốc (ví dụ quy trình cấp cổng mới).

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Ở đâu | Tầng / dùng cho |
|---|---|---|
| `show interfaces <cổng>` | switch, router `#` | 1: errors, CRC, duplex, collisions |
| `show interfaces status` | switch `#` | 1–2: connected, err-disabled, VLAN, duplex |
| `show vlan brief`, `show interfaces trunk` | switch `#` | 2: VLAN, trunk, allowed VLAN |
| `show ip interface brief` | `#` | 1–3: up/down, IP |
| `show ip route`, `show ip ospf neighbor` | router `#` | 3: tuyến, láng giềng |
| `show ip dhcp binding`, `show running-config` | router `#` | Dịch vụ: DHCP, xem cấu hình |
| `show access-lists`, `show ip nat translations` | router `#` | Dịch vụ: ACL, NAT |
| `ipconfig /all`, `ipconfig /renew`, `ping`, `tracert`, `nslookup` | PC | Mọi tầng, phía người dùng |

## ⚠️ Lỗi hay gặp

- **Sửa nhiều thứ cùng lúc**: chạy rồi cũng không biết thay đổi nào là đúng, thay đổi nào thừa (có khi thừa mà nguy hiểm).
- **Không kiểm lại sau khi sửa**: lỗi thứ hai bị lỗi thứ nhất "che", sửa xong lỗi đầu mới lộ ra lỗi sau.
- **Quên tuyến về**: ping đi tới đích nhưng gói trả lời không có đường quay lại.
- **Quên `ipconfig /renew`**: sửa pool DHCP xong, máy vẫn giữ cấu hình cũ cho tới khi xin lại.
- **Kết luận theo một lần ping**: gói đầu mất vì ARP (c1-b6). Ping lại trước khi kết luận.
- **"Tạm" gỡ bảo mật để test rồi quên**: nếu phải gỡ ACL, port-security để thử, ghi vào nhật ký và bật lại ngay.

## ✅ Tự kiểm tra nhanh

1. Web không mở được bằng tên nhưng mở được bằng IP. Lỗi nằm ở đâu, phương pháp nào nhanh nhất?
2. `show interfaces` báo rất nhiều late collision, một đầu half-duplex. Lỗi gì?
3. PC nhận IP `169.254.12.7`. Kể hai nguyên nhân tầng 2 và một nguyên nhân dịch vụ.
4. PC-A ping được gateway của mình, tracert tới máy chủ dừng sau gateway với "Destination host unreachable". Kiểm tra gì tiếp?
5. Vì sao mỗi lần chỉ nên sửa một thứ?

<details><summary>Đáp án</summary>

1. DNS (dịch vụ, tầng 7). Top-down hoặc chia đôi: ping IP được rồi thì `nslookup` ngay.
2. Duplex không khớp (tầng 1). Đặt hai đầu cùng auto, hoặc cùng full.
3. Tầng 2: cổng nằm sai VLAN / VLAN không có trên trunk, trunk hỏng. Dịch vụ: pool DHCP hết địa chỉ, thiếu `ip helper-address`, ACL chặn DHCP.
4. `show ip route` trên gateway (router đó thiếu tuyến tới mạng máy chủ), rồi các router tiếp theo, kể cả tuyến về.
5. Để biết chính xác thay đổi nào sửa được lỗi, không để lại thay đổi thừa, và dễ hoàn tác nếu làm hỏng thêm.

</details>

## 🔗 Tham khảo thêm

- CCNA 200-301: mục 1.4 và phần 3.0.
- Cisco NetAcad: khoá *Enterprise Networking, Security, and Automation*, chương Network Troubleshooting.
- Ôn lại các bài có mã ghi trong bảng ở mục 4–6 khi gặp đúng loại lỗi đó.

---

➡️ **Tiếp theo:** làm [lab.md](lab.md)
