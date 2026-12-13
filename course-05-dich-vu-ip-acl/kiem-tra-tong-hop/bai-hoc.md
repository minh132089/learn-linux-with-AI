# Course 5 · Ôn tập và kiểm tra tổng hợp

> **Course 5: Dịch vụ IP & ACL** · Mã bài: `c5-kt` · ⏱ ~2 giờ

Trang này giúp bạn ôn nhanh cả Course 5 trước khi làm bài kiểm tra. Đọc bản đồ kiến thức, tự trả lời các câu hỏi **trước khi** mở đáp án. Câu nào sai hoặc phải đoán, mở lại đúng bài có mã ghi ở đầu mục đó. Bài kiểm tra dùng VLSM (Course 2): ôn lại cách tính wildcard cho `/25`, `/26`, `/28`.

## 🗺️ Bản đồ kiến thức

### c5-b1 · DHCP

| Lệnh / khái niệm | Dùng để làm gì |
|---|---|
| DORA (UDP 67/68) | Discover, Offer, Request, Ack; Discover và Request là broadcast |
| `ip dhcp excluded-address` | Giữ IP gateway, máy chủ khỏi bị cấp (gõ ở global config) |
| `ip dhcp pool` + `network`, `default-router`, `dns-server` | Pool cấp phát cho một mạng |
| `ip helper-address <máy chủ>` | DHCP relay, đặt trên cổng phía máy khách |
| `show ip dhcp binding`, `ipconfig /renew` | Kiểm tra ai thuê IP nào, xin lại IP |
| `169.254.x.x` | APIPA: máy không nói chuyện được với DHCP |

**Lỗi hay gặp:** helper đặt nhầm cổng; máy chủ thiếu tuyến về mạng chi nhánh.

### c5-b2 · DNS và các dịch vụ trong mạng

| Lệnh / khái niệm | Dùng để làm gì |
|---|---|
| A, AAAA, CNAME, MX, NS, PTR | Tên→IPv4, tên→IPv6, bí danh, thư, máy chủ thẩm quyền, tra ngược |
| Server › Services › DNS | Thêm bản ghi trong Packet Tracer |
| `nslookup`, `dig`, `dig -x` | Tra tên, tra ngược |
| `/etc/hosts` | Phân giải trước DNS (và là chỗ mã độc hay sửa) |
| `copy running-config tftp:` | Sao lưu cấu hình (TFTP: UDP 69, không xác thực) |

**Lỗi hay gặp:** CNAME trỏ tới IP; kết luận "mất mạng" khi chỉ mất DNS (ping IP trước, tên sau).

### c5-b3 · NAT và PAT

| Lệnh / khái niệm | Dùng để làm gì |
|---|---|
| Inside local / inside global | Địa chỉ thật bên trong / địa chỉ đại diện khi ra ngoài |
| `ip nat inside`, `ip nat outside` | Đánh dấu cổng |
| `ip nat inside source static <local> <global>` | Công bố máy chủ |
| `access-list 1 ...` + `ip nat inside source list 1 interface <cổng> overload` | PAT cho nhiều máy |
| `show ip nat translations`, `clear ip nat translation *` | Kiểm tra, xoá dòng động |

**Lỗi hay gặp:** thiếu `ip nat inside` trên một cổng; ACL NAT thiếu mạng; quên `overload`. NAT không phải tường lửa.

### c5-b4 · ACL standard

| Lệnh / khái niệm | Dùng để làm gì |
|---|---|
| Wildcard = 255.255.255.255 − mask | `/25` → `0.0.0.127`, `/26` → `0.0.0.63`, `/28` → `0.0.0.15` |
| Khớp dòng đầu là dừng, cuối có deny ngầm | Thứ tự quyết định kết quả |
| `access-list <1-99> ...` | Chỉ xét IP nguồn, đặt **gần đích** |
| `ip access-group <acl> in\|out` | Áp lên cổng, đúng chiều |
| `access-class <acl> in` (line vty) | Giới hạn ai SSH được vào thiết bị |
| `show access-lists` | Xem dòng và số match |

**Lỗi hay gặp:** quên `permit any`; viết mask thay wildcard; nhầm `access-group` với `access-class`.

### c5-b5 · ACL extended

| Lệnh / khái niệm | Dùng để làm gì |
|---|---|
| `permit tcp <nguồn> <đích> eq 80` | Lọc theo giao thức, nguồn, đích, cổng |
| `ip access-list extended <tên>` | Named ACL, sửa theo số dòng (`25 permit ...`, `no 30`) |
| Đặt **gần nguồn**, đứng trong router xác định `in`/`out` | Chặn sớm, không chặn nhầm |
| UDP 67 (DHCP), UDP 53 (DNS), TCP 80/443 (web), TCP 22 (SSH) | Cổng hay dùng |
| ACL stateless | Phải tự cho gói trả lời (`established`, `echo-reply`...) |

**Lỗi hay gặp:** cổng đặt nhầm phía nguồn; DNS lọc bằng TCP; quên DHCP trong ACL `in` của mạng dùng DHCP.

### c5-b6 · NTP, Syslog, SNMP, CDP/LLDP

| Lệnh / khái niệm | Dùng để làm gì |
|---|---|
| `ntp server <ip>`, `show ntp status` | Giờ chuẩn cho log |
| `service timestamps log datetime msec` | Log có ngày giờ |
| `logging host <ip>`, `logging trap <mức>` | Gửi log mức 0 → mức đã chọn về máy chủ |
| Mức 0–7 | emergencies … warnings (4), notifications (5), informational (6), debugging (7) |
| `snmp-server community <chuỗi> ro` | SNMP v2c chỉ đọc (community đi dạng chữ thường) |
| `show cdp neighbors detail`, `no cdp enable` | Xem hàng xóm, tắt CDP trên cổng không tin cậy |

**Lỗi hay gặp:** quên timestamps; `logging trap` quá thấp; dùng community `public`.

## ✅ Tự hỏi mình trước khi làm

1. Máy chủ DHCP ở mạng khác. Lệnh nào, đặt ở cổng nào của router?
2. PC có `169.254.12.5`. Ba thứ bạn kiểm tra đầu tiên?
3. Bản ghi nào cho bí danh `cn3.saomai.local` trỏ tới `portal.saomai.local`?
4. Với PAT, nhiều máy dùng chung một IP công cộng; router phân biệt trả lời nhờ gì?
5. Wildcard cho `172.16.3.0/25`, `172.16.3.144/28`, `172.16.3.192/26`?
6. `access-list 5 permit 172.16.3.144 0.0.0.255` khớp những địa chỉ nào?
7. ACL extended có dòng `permit tcp ... any eq 80` đứng trước `deny ip ... 172.16.0.0 0.15.255.255`. Khách có vào được web nội bộ không?
8. ACL cho mạng khách nên áp `in` hay `out`, trên cổng nào?
9. ACL áp nhầm `out` trên cổng của mạng khách (các dòng đều có nguồn là mạng khách). Chuyện gì xảy ra?
10. `logging trap warnings`: sự kiện `%LINK-3-UPDOWN` có được gửi không? `%SYS-5-CONFIG_I` thì sao?
11. Vì sao tắt CDP trên cổng ra ISP?

<details><summary>Đáp án</summary>

1. `ip helper-address <IP máy chủ>` trên cổng (hoặc subinterface) phía máy khách.
2. Máy đúng VLAN/cổng chưa; máy chủ DHCP và pool đúng mạng chưa; relay (`ip helper-address`) và tuyến về có chưa (và ACL có chặn UDP 67 không).
3. CNAME.
4. Số cổng nguồn (router đổi cổng khi trùng).
5. `0.0.0.127`, `0.0.0.15`, `0.0.0.63`.
6. Cả `172.16.3.0` → `172.16.3.255`: wildcard `0.0.0.255` bỏ qua cả octet cuối, con số `.144` không còn ý nghĩa.
7. Có: gói web khớp dòng permit đầu tiên và dừng, dòng deny không được xét.
8. `in`, trên cổng (subinterface) của mạng khách: gần nguồn.
9. ACL chỉ xét gói **đi tới** máy khách (nguồn là Internet, máy chủ), không dòng nào khớp → deny ngầm: khách mất gần như mọi thứ.
10. Có (mức 3 ≤ 4). Không (mức 5 > 4).
11. CDP lộ tên, model, phiên bản IOS, IP của thiết bị cho bên ngoài.

</details>

## 🧪 Bài lab kiểm tra

Làm [lab.md](lab.md): dựng chi nhánh mới của Sao Mai với DHCP relay, DNS, PAT, ACL cho VTY và cho khách, NTP và Syslog, rồi sửa một bộ ACL sai của đồng nghiệp. Đạt từ **80%** là qua Course 5. Lần đầu đừng mở lại bài học, chỉ dùng `?` trong CLI.
