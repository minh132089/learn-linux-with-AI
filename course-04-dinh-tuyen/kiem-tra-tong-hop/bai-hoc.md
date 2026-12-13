# Course 4 · Ôn tập và kiểm tra tổng hợp

> **Course 4: Định tuyến (Routing)** · Mã bài: `c4-kt` · ⏱ ~2 giờ

Trang này giúp bạn ôn nhanh cả Course 4 trước khi làm bài kiểm tra. Đọc bản đồ kiến thức, tự trả lời các câu hỏi **trước khi** mở đáp án. Câu nào sai hoặc phải đoán, mở lại đúng bài có mã ghi ở đầu mục đó.

## 🗺️ Bản đồ kiến thức

### c4-b1 · Router và bảng định tuyến

| Lệnh / khái niệm | Dùng để làm gì |
|---|---|
| `show ip route` | Xem mọi tuyến router biết, kèm `[AD/metric]` |
| Mã `C`, `L`, `S`, `O`, `*` | Nguồn tuyến: nối trực tiếp, địa chỉ của chính router, tĩnh, OSPF, ứng viên default |
| Longest prefix match | Chọn tuyến có prefix dài nhất chứa IP đích, xét **trước** AD |
| AD (0, 1, 110...) | Phân xử khi **cùng prefix** đến từ hai nguồn |
| Gateway of last resort | Default route đang dùng; `not set` thì gói lạ bị bỏ |
| Tuyến đi / tuyến về | `unreachable` từ router = thiếu tuyến đi; `timed out` = thường thiếu tuyến về |

**Lỗi hay gặp:** chọn dòng theo thứ tự in ra; dùng AD để so hai prefix khác độ dài.

### c4-b2 · Static route và default route

| Lệnh / khái niệm | Dùng để làm gì |
|---|---|
| `ip route <mạng> <mask> <next-hop>` | Tuyến tĩnh kiểu next-hop |
| `ip route 0.0.0.0 0.0.0.0 <next-hop>` | Default route |
| Tuyến tổng hợp (`10.0.0.0/8`, `172.16.0.0/16`) | Một dòng thay nhiều mạng liên tiếp |
| `ip route ... <next-hop> 200` | Floating static: dự phòng, chỉ vào bảng khi tuyến chính mất |
| `show running-config \| include ip route` | Thấy cả tuyến đang "nổi" (không có trong bảng) |
| `tracert` | Chứng minh đường đi thật |

**Lỗi hay gặp:** quên tuyến về ở router đầu kia; floating có AD không lớn hơn tuyến chính (hoặc không lớn hơn 110 khi dự phòng cho OSPF).

### c4-b3 · OSPF đơn vùng

| Lệnh / khái niệm | Dùng để làm gì |
|---|---|
| `router ospf <id>` | Bật tiến trình (số chỉ có nghĩa trong router) |
| `network <ip> <wildcard> area 0` | Bật OSPF trên cổng có IP khớp mẫu |
| `ip ospf <id> area 0` | Bật OSPF ngay trên cổng |
| Wildcard = 255.255.255.255 − mask | `/30` → `0.0.0.3`, `/24` → `0.0.0.255` |
| Chọn RID | `router-id` → loopback lớn nhất → cổng vật lý lớn nhất |
| `show ip ospf neighbor` | Hàng xóm phải ở `FULL` |
| `show ip protocols`, `show ip route ospf` | Lệnh network đang có, tuyến `O` |

**Lỗi hay gặp:** sai area hoặc sai wildcard → không lên neighbor; quên xoá static cũ (AD 1 thắng OSPF).

### c4-b4 · OSPF: DR/BDR, cost và passive-interface

| Lệnh / khái niệm | Dùng để làm gì |
|---|---|
| `router-id` + `clear ip ospf process` | Đặt RID và áp dụng |
| `ip ospf priority` (0 = không bao giờ DR) | Điều khiển bầu DR/BDR; bầu cử không giành lại |
| `auto-cost reference-bandwidth 1000` | Phân biệt Gigabit với FastEthernet (mọi router giống nhau) |
| `ip ospf cost` | Ép đường đi (cost tính chiều ra) |
| `passive-interface` | Không gửi hello ra cổng người dùng, vẫn quảng bá mạng |
| `default-information originate` | Đưa default route vào OSPF (`O*E2`) |
| `ip ospf authentication message-digest` + `message-digest-key` | Chỉ tin hàng xóm biết khoá |

**Lỗi hay gặp:** passive nhầm cổng nối router; khoá MD5 lệch một ký tự hoặc khác số khoá.

### c4-b5 · Định tuyến IPv6 và xử lý sự cố

| Lệnh / khái niệm | Dùng để làm gì |
|---|---|
| `ipv6 unicast-routing` | Cho router chuyển gói IPv6, gửi RA cho SLAAC |
| `ipv6 route <prefix> <next-hop>`, `::/0` | Static và default IPv6 |
| Next-hop link-local phải kèm cổng | `ipv6 route ::/0 g0/0 fe80::1` |
| `show ipv6 route`, `show ipv6 interface brief` | Kiểm tra bảng và địa chỉ IPv6 |
| Quy trình 5 bước | Cổng → địa chỉ → tuyến đi → tuyến về → bộ lọc |
| Nhật ký xử lý sự cố | Triệu chứng → kiểm tra → nguyên nhân → sửa → kiểm tra lại |

**Lỗi hay gặp:** ping từ router rồi kết luận mạng ổn (nguồn là cổng nối); sửa nhiều thứ một lúc.

## ✅ Tự hỏi mình trước khi làm

1. Bảng có `S 10.20.0.0/16` và `O 10.20.20.0/24`. Gói tới `10.20.20.77` theo dòng nào?
2. Wildcard của `/30` và `/28`?
3. R-A có tuyến tĩnh tới LAN của R-B. PC sau R-A ping PC sau R-B bị `Request timed out`. Kiểm tra gì trước?
4. Muốn một tuyến tĩnh làm **dự phòng cho tuyến OSPF**, chọn AD bao nhiêu? Vì sao không dùng 100?
5. Router có cổng loopback `10.20.1.1` và các cổng vật lý `10.255.255.17`, `198.51.100.42`. Không gõ `router-id`. RID là gì?
6. Hai router nối nhau: một bên `network ... area 0`, bên kia `area 1`. Hiện tượng?
7. Bạn gõ `passive-interface g0/0` mà G0/0 là cổng nối router khác. Chuyện gì xảy ra?
8. Trụ sở có default static ra ISP. Làm sao để chi nhánh chạy OSPF tự biết đường ra Internet? Tuyến hiện trên chi nhánh có mã gì?
9. `network 10.20.20.0 0.0.0.0 area 0` có bật OSPF trên cổng `10.20.20.1/24` không?
10. Viết default IPv6 trỏ tới `2001:db8:20:f0::1`.
11. Router ping được Internet, PC trong LAN của nó thì không (chưa có NAT, ISP tự biết đường về). Nghi gì?

<details><summary>Đáp án</summary>

1. `O 10.20.20.0/24`: prefix dài hơn, xét trước AD.
2. `0.0.0.3` và `0.0.0.15`.
3. Tuyến **về** trên R-B tới LAN của R-A.
4. Lớn hơn 110, ví dụ 130 hoặc 200. AD 100 nhỏ hơn 110 nên tuyến tĩnh sẽ thắng OSPF ngay, không còn là dự phòng.
5. `10.20.1.1`: loopback được ưu tiên hơn cổng vật lý, dù nhỏ hơn.
6. Không lên neighbor (area không khớp).
7. Router ngừng gửi hello ra G0/0, neighbor qua cổng đó rớt.
8. `default-information originate` dưới `router ospf` của trụ sở; chi nhánh thấy `O*E2 0.0.0.0/0`.
9. Không: wildcard `0.0.0.0` chỉ khớp đúng IP `10.20.20.0`, không phải `.1`.
10. `ipv6 route ::/0 2001:db8:20:f0::1`
11. ISP (hoặc router phía đích) thiếu tuyến về **mạng LAN** đó; router ping bằng IP cổng ra nên có đường về.

</details>

## 🧪 Bài lab kiểm tra

Làm [lab.md](lab.md): dựng mạng mới của Sao Mai với OSPF, default route, floating static, một mạng IPv6 tĩnh, và sửa cấu hình OSPF sai của đồng nghiệp. Đạt từ **80%** là qua Course 4. Lần đầu đừng mở lại bài học, chỉ dùng `?` trong CLI.
