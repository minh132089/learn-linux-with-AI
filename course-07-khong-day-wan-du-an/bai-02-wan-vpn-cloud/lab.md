# Lab c7-b2 · Đường hầm GRE về chi nhánh

> 📖 Lý thuyết của bài: [bai-hoc.md](bai-hoc.md) · Làm trong **Cisco Packet Tracer** · Nộp bài vào `bai-lam/c7-b2/`

> **Tình huống:** Chi nhánh 1 của *Sao Mai* (`172.16.1.0/24`) và trụ sở (`10.10.10.0/24`) đều chỉ có đường Internet của cùng một nhà mạng. Kênh thuê riêng quá đắt. Anh Tuấn (trưởng IT) muốn thử một **đường hầm GRE** qua Internet để hai LAN nói chuyện được với nhau như cùng một mạng nội bộ, rồi mới tính chuyện mã hoá. Bạn dựng bản thử nghiệm, chứng minh nó chạy, và chỉ ra điểm yếu của nó.

## Sơ đồ

```text
  PC-HQ                                                                PC-CN1
10.10.10.10                                                          172.16.1.10
     │                                                                     │
  G0/0 10.10.10.1                                                  172.16.1.1 G0/0
   [R-HQ] G0/1 203.0.113.2 ──── 203.0.113.1 G0/0 [R-ISP] G0/1 198.51.100.1 ──── 198.51.100.2 G0/1 [R-CN1]
      │                          "Internet"                                       │
      └──────────── Tunnel0 10.255.255.1  ═══ GRE ═══  10.255.255.2 Tunnel0 ──────┘
```

| Thiết bị | Mẫu | Cổng | IPv4 | Mask | Gateway |
|---|---|---|---|---|---|
| R-HQ | 2911 | G0/0 | 10.10.10.1 | 255.255.255.0 | |
| R-HQ | | G0/1 | 203.0.113.2 | 255.255.255.252 | |
| R-HQ | | Tunnel0 | 10.255.255.1 | 255.255.255.252 | |
| R-ISP | 2911 | G0/0 | 203.0.113.1 | 255.255.255.252 | |
| R-ISP | | G0/1 | 198.51.100.1 | 255.255.255.252 | |
| R-CN1 | 2911 | G0/1 | 198.51.100.2 | 255.255.255.252 | |
| R-CN1 | | G0/0 | 172.16.1.1 | 255.255.255.0 | |
| R-CN1 | | Tunnel0 | 10.255.255.2 | 255.255.255.252 | |
| PC-HQ | PC | Fa0 | 10.10.10.10 | 255.255.255.0 | 10.10.10.1 |
| PC-CN1 | PC | Fa0 | 172.16.1.10 | 255.255.255.0 | 172.16.1.1 |

Định tuyến: R-HQ và R-CN1 có **default route** ra R-ISP. R-ISP **không có** tuyến tĩnh nào: như Internet thật, nó không biết gì về mạng private của Sao Mai.

## Chuẩn bị

Tạo file mới, lưu `bai-lam/c7-b2/mang.pkt`. PC nối thẳng vào cổng G0/0 của router (hoặc qua một switch 2960 nếu bạn thích).

## Nhiệm vụ

### Nhiệm vụ 1: Dựng "Internet"

Dựng sơ đồ, đặt IP theo bảng, thêm default route trên R-HQ và R-CN1. Chụp sơ đồ (sau nhiệm vụ 3), lưu `so-do.png`. Lưu `show ip route` của R-ISP vào `R-ISP-route.txt`.

### Nhiệm vụ 2: Trước khi có đường hầm

Lưu vào `ping-truoc.txt`:

1. Từ **R-HQ**: `ping 198.51.100.2` (Internet giữa hai router công cộng có thông không).
2. Từ **PC-HQ**: `ping 172.16.1.10`.

<details><summary>💡 Gợi ý</summary>Ping thứ hai thất bại là đúng ý đồ. Nghĩ xem R-ISP có biết đường tới 172.16.1.0/24 không, và nó có biết đường quay về 10.10.10.10 không.</details>

### Nhiệm vụ 3: Dựng đường hầm GRE

Tạo `Tunnel0` trên R-HQ và R-CN1 theo bảng: IP trong đường hầm, nguồn là cổng ra Internet của chính router, đích là IP công cộng của router bên kia. Lưu `show interfaces tunnel 0` của R-HQ vào `tunnel-HQ.txt`, của R-CN1 vào `tunnel-CN1.txt`. Thêm `show ip interface brief` vào cuối mỗi file.

<details><summary>💡 Gợi ý 1</summary>Bốn lệnh trong <code>interface tunnel 0</code>: <code>description</code>, <code>ip address</code>, <code>tunnel source</code>, <code>tunnel destination</code> (mục 5 bài học).</details>
<details><summary>💡 Gợi ý 2</summary>Nguồn của R-CN1 là <code>g0/1</code>, đích là <code>203.0.113.2</code>. Tunnel0 vẫn <code>down</code>: kiểm tra default route đã có chưa.</details>

### Nhiệm vụ 4: Đưa LAN vào đường hầm

Trên mỗi router, thêm **một** tuyến tĩnh để LAN bên kia đi qua đường hầm. Lưu `show ip route` của R-HQ vào `route-HQ.txt`, của R-CN1 vào `route-CN1.txt`.

### Nhiệm vụ 5: Chứng minh

Từ PC-HQ: `ping 172.16.1.10` rồi `tracert 172.16.1.10`. Lưu cả hai vào `tracert.txt`.

### Nhiệm vụ 6: Nhìn gói trong đường hầm

Chuyển **Simulation**, filter chỉ để **ICMP**. Từ PC-HQ ping PC-CN1. Đi từng bước tới khi gói ở **R-ISP**, mở PDU (tab OSI Model hoặc Inbound PDU Details). Chụp phần thấy địa chỉ IP mà R-ISP đọc, lưu `gre-pdu.png`.

### Nhiệm vụ 7: Đường hầm "lên" mà không thông

Trên R-CN1, đổi `tunnel destination` thành `203.0.113.9` (gõ nhầm một số). Chờ vài giây. Lưu vào `loi-tunnel.txt`: `show ip interface brief` của R-CN1 và ping từ PC-HQ tới PC-CN1. Sửa lại đúng, ping lại, nối kết quả vào cuối file.

### Nhiệm vụ 8: Trả lời câu hỏi

Tạo `bai-lam/c7-b2/cau-hoi.md`:

1. Theo `R-ISP-route.txt`, R-ISP biết những mạng nào? Vì sao Internet thật không định tuyến `10.10.10.0/24` hay `172.16.1.0/24`?
2. `tracert.txt` có mấy chặng, là những IP nào? Vì sao không thấy `203.0.113.1` của R-ISP?
3. Trong `gre-pdu.png`, R-ISP đọc IP nguồn, đích nào? Một nhân viên nhà mạng bắt gói trên R-ISP có đọc được nội dung ping (hay mật khẩu, nếu là HTTP) không? Cần thêm gì để chặn?
4. Ở nhiệm vụ 7, Tunnel0 của R-CN1 có `up` không? Vì sao "up/up" chưa chắc đã thông, và bạn kiểm tra thông thật bằng cách nào?
5. Một gói IP 1500 byte đi vào đường hầm thì dài bao nhiêu? Vì sao người ta đặt `ip mtu 1476` trên tunnel?
6. Điền bảng: mỗi thành phần AWS VPC tương đương thứ gì bạn đã dựng ở Sao Mai (ghi mã bài).

   | AWS | Sao Mai (mã bài) |
   |---|---|
   | VPC `10.20.0.0/16` | |
   | Subnet | |
   | Route table | |
   | NAT Gateway | |
   | Security group | |
   | Network ACL | |
   | Site-to-site VPN | |

7. Chị Lan làm việc ở nhà cần mở web nội bộ của trụ sở. Dùng VPN kiểu nào, chạy trên giao thức gì? Vì sao không dùng đường hầm GRE như bài này?

## 🏆 Thử thách thêm (không chấm điểm)

1. Thay hai tuyến tĩnh ở nhiệm vụ 4 bằng **OSPF** chạy trên mạng tunnel và hai LAN (c4-b3). Đừng đưa mạng `203.0.113.0/30`, `198.51.100.0/30` vào OSPF: thử đưa vào để thấy lỗi đệ quy `%TUN-5-RECURDOWN`.
2. Bọc đường hầm bằng IPsec: trên router 2911 trong PT phải bật gói `securityk9` (`license boot module c2900 technology-package securityk9`, lưu cấu hình, `reload`), rồi cấu hình `crypto isakmp policy`, `crypto ipsec transform-set`, `crypto map`. Kiểm tra bằng `show crypto ipsec sa`.

## 📤 Nộp bài

Trong `bai-lam/c7-b2/`:

| File | Nội dung |
|---|---|
| `mang.pkt`, `so-do.png` | File Packet Tracer và ảnh sơ đồ |
| `R-ISP-route.txt` | Bảng định tuyến của R-ISP |
| `ping-truoc.txt` | Ping trước khi có đường hầm |
| `tunnel-HQ.txt`, `tunnel-CN1.txt` | `show interfaces tunnel 0` và `show ip interface brief` |
| `route-HQ.txt`, `route-CN1.txt` | Bảng định tuyến sau khi thêm tuyến qua tunnel |
| `tracert.txt` | Ping và tracert PC-HQ → PC-CN1 |
| `gre-pdu.png` | Gói tại R-ISP trong Simulation |
| `loi-tunnel.txt` | Sai `tunnel destination` rồi sửa |
| `cau-hoi.md` | Trả lời 7 câu hỏi |

## ✅ Tiêu chí chấm

| # | Tiêu chí | Bằng chứng | Điểm |
|---|---|---|---|
| 1 | Sơ đồ đúng, dây xanh; R-ISP chỉ có `C`/`L` của `203.0.113.0/30` và `198.51.100.0/30`, không có tuyến tới mạng private | `so-do.png`, `R-ISP-route.txt` | 10 |
| 2 | R-HQ ping `198.51.100.2` thành công; PC-HQ ping `172.16.1.10` thất bại | `ping-truoc.txt` | 10 |
| 3 | Tunnel0 hai đầu `up / up`, đúng IP; source là IP G0/1 của chính router, destination là IP công cộng của router kia; `GRE/IP` | `tunnel-HQ.txt`, `tunnel-CN1.txt` | 15 |
| 4 | R-HQ có `S 172.16.1.0/24 [1/0] via 10.255.255.2`, R-CN1 có `S 10.10.10.0/24 [1/0] via 10.255.255.1`; cả hai có `C 10.255.255.0/30 ... Tunnel0` và default route | `route-HQ.txt`, `route-CN1.txt` | 10 |
| 5 | Ping thành công; tracert đúng 3 chặng `10.10.10.1`, `10.255.255.2`, `172.16.1.10` | `tracert.txt` | 15 |
| 6 | Tại R-ISP thấy IP ngoài là hai IP công cộng (`203.0.113.2` ↔ `198.51.100.2`), không phải `10.10.10.10` ↔ `172.16.1.10` | `gre-pdu.png` | 10 |
| 7 | Có lần ping thất bại khi đích sai (kèm trạng thái Tunnel0 lúc đó) và ping thành công sau khi sửa | `loi-tunnel.txt` | 10 |
| 8 | Bảng VPC đúng: VPC ↔ khối `10.10.0.0/16` (c2-b3); subnet ↔ VLAN/mạng /24 (c3-b2); route table ↔ `show ip route` (c4-b1); NAT Gateway ↔ PAT (c5-b3); security group ↔ nftables có trạng thái (c6-b6); NACL ↔ ACL (c5-b4/c5-b5); VPN ↔ đường hầm bài này + IPsec | `cau-hoi.md` | 10 |
| 9 | Câu 1–5, 7: Internet không định tuyến IP private (RFC 1918, c2-b4); R-ISP nằm trong đường hầm nên không hiện; nội dung đọc được vì GRE không mã hoá, cần IPsec; up/up chỉ cần có tuyến tới destination, kiểm bằng ping/tracert hai đầu hoặc keepalive; 1524 byte, 24 byte GRE + IP ngoài nên giảm MTU tránh phân mảnh; remote access VPN qua IPsec hoặc TLS | `cau-hoi.md` | 10 |
| | **Tổng** | | **100** |

## Sau khi xong

Trả lời Antigravity độ khó, mức tự tin, giờ học và chỗ vướng. Bài kiểm tra cuối course sẽ cho bạn một cấu hình đường hầm có lỗi để sửa: ghi lại lỗi nào bạn đã gặp ở bài này.
