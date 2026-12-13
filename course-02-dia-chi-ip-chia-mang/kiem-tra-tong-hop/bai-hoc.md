# Course 2 · Ôn tập và kiểm tra tổng hợp

> **Course 2: Địa chỉ IP & chia mạng** · Mã bài: `c2-kt` · ⏱ ~2 giờ

Trang này giúp bạn ôn lại cả Course 2 trong 20–30 phút trước khi làm bài kiểm tra. Bài kiểm tra là một tình huống trọn vẹn: lập bảng địa chỉ IPv4 và IPv6 cho chi nhánh mới của Sao Mai, dựng router của chi nhánh, rồi soát lỗi bảng địa chỉ của một đồng nghiệp. Mọi phép tính đều làm tay, đúng như đề CCNA.

## 🗺️ Bản đồ kiến thức

### c2-b1 · Nhị phân, subnet mask và CIDR

| Lệnh/khái niệm | Dùng để làm gì |
|---|---|
| `128 64 32 16 8 4 2 1` | Đổi một octet giữa nhị phân và thập phân |
| 9 giá trị mask: 0, 128, 192, 224, 240, 248, 252, 254, 255 | Nhận ra mask hợp lệ, đổi mask ↔ prefix |
| Phép AND IP với mask | Tìm địa chỉ mạng |
| Block size = 256 − mask | Tìm nhanh mạng, broadcast ở octet "thú vị" |
| Số host = 2^h − 2 | h = 32 − prefix |
| `show ip route` (`variably subnetted`) | Thấy router giữ nhiều độ dài mask |

**Lỗi hay gặp:** tính block size ở sai octet (`/20` nằm ở octet thứ ba); đoán cùng mạng bằng mắt.

### c2-b2 · Chia subnet đều (FLSM)

| Lệnh/khái niệm | Dùng để làm gì |
|---|---|
| Mượn s bit → 2^s subnet | Chọn prefix theo số subnet cần |
| 2^h − 2 ≥ số host | Chọn prefix theo số host cần |
| Subnet k = k × block | Tìm "subnet thứ N" (đếm từ 0) |
| Host thuộc subnet nào | Bội số block lớn nhất ≤ octet của IP |
| `subnets(new_prefix=N)` trong `python3` | Liệt kê để kiểm lại |

**Lỗi hay gặp:** đếm subnet từ 1; chọn theo số subnet mà quên kiểm số host.

### c2-b3 · VLSM và tổng hợp tuyến

| Lệnh/khái niệm | Dùng để làm gì |
|---|---|
| Xếp nhu cầu lớn → nhỏ | Cấp liên tiếp mà luôn đúng ranh giới |
| Subnet bắt đầu ở bội số block của chính nó | Kiểm một subnet có hợp lệ không |
| `/30` (2 host), `/31` | Đường nối router |
| Đếm bit chung → summary | Gộp nhiều mạng liên tiếp thành một tuyến |
| `% ... overlaps with GigabitEthernet0/x` | IOS báo chồng lấn trên cùng router |
| `overlaps()`, `collapse_addresses()` | Kiểm chồng lấn và summary bằng `python3` |

**Lỗi hay gặp:** cấp mạng nhỏ trước; summary bao cả mạng không thuộc mình.

### c2-b4 · Các loại địa chỉ IPv4

| Lệnh/khái niệm | Dùng để làm gì |
|---|---|
| `10/8`, `172.16/12`, `192.168/16` | Private RFC 1918 |
| `127/8`, `169.254/16`, `0.0.0.0` | Loopback, APIPA, "chưa có địa chỉ" |
| `100.64/10`, `224/4` | CGNAT, multicast |
| `192.0.2/24`, `198.51.100/24`, `203.0.113/24` | Dải tài liệu, dùng giả lập Internet |
| Broadcast giới hạn / có hướng | `255.255.255.255` / broadcast của một mạng cụ thể |
| Bogon | Gói từ Internet mang nguồn private/loopback: giả mạo |

**Lỗi hay gặp:** nhớ dải private chỉ là `172.16.x.x`; coi `100.64/10` là public.

### c2-b5 · IPv6 cơ bản

| Lệnh/khái niệm | Dùng để làm gì |
|---|---|
| Bỏ 0 đầu nhóm, `::` một lần (chuỗi dài nhất, bằng nhau thì chuỗi đầu) | Viết gọn IPv6 |
| `/48` → `/64`, đổi nhóm thứ tư | Chia mạng IPv6 |
| `2000::/3`, `fe80::/10`, `fc00::/7`, `ff00::/8`, `::1` | Global, link-local, ULA, multicast, loopback |
| SLAAC (RS/RA), EUI-64 (chèn FFFE, đảo bit thứ 7) | Máy tự lấy địa chỉ |
| `ipv6 unicast-routing` | Router chuyển gói IPv6 và gửi RA |
| `ipv6 address ... link-local`, `show ipv6 interface brief` | Cấu hình và kiểm tra |

**Lỗi hay gặp:** dùng `::` hai lần; quên `ipv6 unicast-routing` nên PC không có địa chỉ global.

## ✅ Tự hỏi mình trước khi làm

1. `/23` là mask nào? Một `/23` có bao nhiêu host?
2. `172.16.9.200/28`: địa chỉ mạng và broadcast?
3. Chia `10.255.255.0/24` thành `/30`: được bao nhiêu subnet? Subnet thứ ba (subnet 2) là gì?
4. Nhu cầu 250, 100, 25, 6 host: mỗi mạng cần prefix nào?
5. Gộp `172.16.40.0/24` và `172.16.41.0/24`.
6. `192.168.5.96/27` và `192.168.5.64/26` có chồng nhau không?
7. `172.33.0.1` là private hay public? `100.70.1.1`?
8. Thấy một PC có `169.254.77.3/16`. Nghĩa là gì?
9. Viết gọn `2001:0db8:acad:00a0:0000:0000:0000:0001`.
10. Gateway IPv6 của PC dùng SLAAC thường là địa chỉ loại gì, học từ đâu?

<details><summary>Đáp án</summary>

1. `255.255.254.0`; 2^9 − 2 = 510 host.
2. Block 16: 200 nằm trong 192–207. Mạng `172.16.9.192`, broadcast `172.16.9.207`.
3. 64 subnet. Subnet 2 là `10.255.255.8/30` (host `.9`, `.10`, broadcast `.11`).
4. 250 → `/24`; 100 → `/25`; 25 → `/27`; 6 → `/29`.
5. `172.16.40.0/23`.
6. Có: `.64/26` trải từ `.64` tới `.127`, bao trọn `.96/27`.
7. `172.33.0.1` public (private chỉ tới `172.31`); `100.70.1.1` là CGNAT.
8. PC để DHCP nhưng không nhận được trả lời, tự gán APIPA: kiểm máy chủ DHCP, dây, cấu hình mạng.
9. `2001:db8:acad:a0::1`.
10. Link-local của router (`fe80::...`), học từ Router Advertisement.

</details>

## 🧪 Bài lab kiểm tra

Làm bài: [lab.md](lab.md). Đạt từ **80%** là qua Course 2. Dưới 80%, xem các tiêu chí chưa đạt, mỗi tiêu chí ghi mã bài cần ôn, ôn đúng bài đó rồi làm lại.
