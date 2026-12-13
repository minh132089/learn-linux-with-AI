# Bài 5 · Định tuyến IPv6 và xử lý sự cố

> **Course 4: Định tuyến (Routing)** · Mã bài: `c4-b5` · ⏱ ~2,5 giờ · Độ khó: ★★★★☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Bật định tuyến IPv6 (`ipv6 unicast-routing`) và cấu hình **static IPv6**, default `::/0`.
- Đọc `show ipv6 route`, `show ipv6 interface brief`, hiểu vì sao next-hop link-local cần kèm cổng.
- Dùng `ping` mở rộng (đặt địa chỉ nguồn) và `traceroute` từ router để khoanh vùng lỗi.
- Xử lý sự cố định tuyến theo một **quy trình** cố định: cổng → địa chỉ → tuyến đi → tuyến về → bộ lọc.
- Ghi **nhật ký xử lý sự cố**: triệu chứng, kiểm tra, nguyên nhân, cách sửa.

## 🛡️ Vì sao quan trọng với cybersecurity và CCNA

IPv6 thường **được bật sẵn** trên máy tính và thiết bị, kể cả khi đội mạng nghĩ "công ty mình chưa dùng IPv6". Tường lửa và luật lọc chỉ viết cho IPv4 thì lưu lượng IPv6 đi qua thoải mái: đó là lỗ hổng kinh điển. Người làm bảo mật phải đọc được bảng định tuyến IPv6 như IPv4. Còn xử lý sự cố có phương pháp là kỹ năng dùng hằng ngày trong SOC: khi có cảnh báo "mất kết nối tới máy chủ", bạn phải phân biệt được **sự cố mạng** với **dấu hiệu tấn công** (tuyến bị sửa, ACL bị thêm) trong vài phút.

- CCNA mục 3.3 (static route IPv6: default, network, host, floating) và tư duy xử lý sự cố của cả mục 3.0.

## 📘 Lý thuyết

### 1. Bật định tuyến IPv6

Ôn lại c2-b5: IPv6 dài 128 bit, mạng LAN dùng `/64`, mỗi cổng có địa chỉ **global** (`2001:db8:...`) và **link-local** (`fe80::...`). Router Cisco mặc định **không** chuyển gói IPv6:

```text
R-CN1(config)# ipv6 unicast-routing
R-CN1(config)# interface g0/1
R-CN1(config-if)# ipv6 address 2001:db8:acad:11::1/64
R-CN1(config-if)# ipv6 address fe80::1 link-local
```

Có `ipv6 unicast-routing`, router mới gửi **Router Advertisement** (RA) để PC tự lấy địa chỉ bằng SLAAC, và lấy gateway là link-local `fe80::1`.

### 2. Static IPv6

Cú pháp giống IPv4, nhưng mạng viết kèm prefix:

```text
ipv6 route <prefix>/<độ dài> <next-hop hoặc cổng [next-hop]> [AD]
```

| Kiểu | Ví dụ | Ghi chú |
|---|---|---|
| Next-hop global | `ipv6 route 2001:db8:acad:11::/64 2001:db8:acad:f1::2` | Hay dùng nhất |
| Default | `ipv6 route ::/0 2001:db8:100::1` | `::/0` khớp mọi địa chỉ IPv6 |
| Next-hop link-local | `ipv6 route ::/0 g0/0 fe80::1` | **Bắt buộc** ghi cổng: `fe80::1` có ở mọi đường nối, router không biết là đường nào |
| Tổng hợp | `ipv6 route 2001:db8:acad::/48 2001:db8:100::2` | Một dòng cho mọi `/64` của Sao Mai |
| Floating | `ipv6 route ::/0 2001:db8:acad:f1::1 200` | Như IPv4 (c4-b2) |

Tính prefix IPv6 dễ hơn IPv4: ranh giới `/48`, `/64` rơi đúng dấu `:`. `2001:db8:acad::/48` chứa mọi mạng `2001:db8:acad:XXXX::/64`. Còn `2001:db8:acad::/64` **chỉ** là một mạng `2001:db8:acad:0::/64`.

### 3. Kiểm tra IPv6

```text
R-HQ# show ipv6 interface brief
GigabitEthernet0/0         [up/up]
    FE80::1
    2001:DB8:ACAD:F1::1
GigabitEthernet0/2         [up/up]
    FE80::2E0:F7FF:FE1A:9B02
    2001:DB8:100::2
Loopback1                  [up/up]
    FE80::2E0:F7FF:FE1A:9B01
    2001:DB8:ACAD:1::1

R-HQ# show ipv6 route
IPv6 Routing Table - 9 entries
Codes: C - Connected, L - Local, S - Static, R - RIP, B - BGP
       ...
S   ::/0 [1/0]
     via 2001:DB8:100::1
C   2001:DB8:ACAD:1::/64 [0/0]
     via Loopback1, directly connected
L   2001:DB8:ACAD:1::1/128 [0/0]
     via Loopback1, receive
S   2001:DB8:ACAD:11::/64 [1/0]
     via 2001:DB8:ACAD:F1::2
...
```

Mã giống IPv4: `C`, `L` (địa chỉ của chính router, `/128`), `S`. Output IPv6 ghi hoa và rút gọn, đọc chậm một chút cho khỏi sót số.

### 4. Ping và traceroute từ router

```text
R-CN1# ping 2001:db8:200::1
R-CN1# traceroute 203.0.113.1
```

Cạm bẫy lớn: gói do **router** gửi lấy IP nguồn là **cổng ra** (ví dụ `10.255.255.2`), không phải IP LAN. Router ping được mà PC không ping được → nghi **tuyến về mạng LAN**. Ping mở rộng cho chọn nguồn:

```text
R-CN1# ping
Protocol [ip]:
Target IP address: 203.0.113.1
Repeat count [5]:
Datagram size [100]:
Timeout in seconds [2]:
Extended commands [n]: y
Source address or interface: 172.16.1.1
...
```

Gõ `ping` không kèm địa chỉ, trả lời từng câu hỏi; `Extended commands` chọn `y` để đặt nguồn. Nếu Packet Tracer không hỏi phần mở rộng, dùng PC trong LAN để ping thay.

### 5. Quy trình xử lý sự cố định tuyến

Đừng sửa lung tung. Đi đúng thứ tự, mỗi bước một câu hỏi có/không:

| Bước | Câu hỏi | Lệnh |
|---|---|---|
| 0. Khoanh vùng | Ai không tới được ai? IPv4, IPv6 hay cả hai? Từ đâu thì được? | `ping`, `tracert` từ vài điểm |
| 1. Cổng | Các cổng trên đường đi có `up/up`? | `show ip interface brief`, `show ipv6 interface brief` |
| 2. Địa chỉ | IP, mask, prefix đúng bảng chưa? Hai đầu dây cùng mạng? | như trên, `show running-config` |
| 3. Tuyến đi | Router trên đường đi có tuyến tới đích? Đúng next-hop? | `show ip route`, `show ipv6 route` |
| 4. Tuyến về | Router phía đích có tuyến về **mạng nguồn** (không chỉ cổng nối)? | như trên, ở router đầu kia |
| 5. Bộ lọc | Có ACL chặn không? (ACL học ở c5-b4) | `show access-lists`, `show ip interface` |

`tracert` cho biết gói **dừng ở chặng nào**: chặng cuối trả lời được là router cuối cùng còn chạy đúng. Gặp hai địa chỉ **lặp đi lặp lại** là vòng lặp định tuyến.

### 6. Nhật ký xử lý sự cố

Mỗi lỗi ghi một dòng. Thói quen này giúp bạn không sửa một chỗ hai lần, và là bằng chứng khi điều tra sau sự cố:

| # | Triệu chứng | Đã kiểm tra (lệnh, thấy gì) | Nguyên nhân | Cách sửa | Kiểm tra lại |
|---|---|---|---|---|---|
| 1 | PC-CN1 ping 203.0.113.1 timeout, R-CN1 ping thì được | `show ip route` trên R-ISP: tuyến 172.16.0.0/16 via sai | Tuyến về sai next-hop | Xoá, gõ lại next-hop đúng | Ping lại: thành công |

Sửa **từng lỗi một**, mỗi lần sửa thì kiểm tra lại **toàn bộ** các phép thử: một lỗi có thể che lỗi khác.

### 7. Thay đổi bất thường là dấu hiệu bảo mật

Một tuyến tĩnh lạ, một next-hop trỏ vào địa chỉ không ai biết, một cổng tự nhiên `shutdown`: có thể là gõ nhầm, có thể là kẻ xấu. Vì vậy mạng thật luôn: so cấu hình với bản chuẩn đã lưu, ghi log mọi lần cấu hình (`%SYS-5-CONFIG_I` gửi về Syslog, học ở c5-b6), và mỗi thay đổi phải có **phiếu thay đổi** (change ticket) ghi ai, sửa gì, vì sao.

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Chế độ | Tác dụng |
|---|---|---|
| `ipv6 unicast-routing` | config | Cho router chuyển gói IPv6 |
| `ipv6 address <địa chỉ>/<prefix>` | interface | Gán IPv6 global |
| `ipv6 address fe80::1 link-local` | interface | Đặt link-local dễ nhớ |
| `ipv6 route <prefix> <next-hop>` | config | Static IPv6 |
| `ipv6 route ::/0 <next-hop>` | config | Default IPv6 |
| `show ipv6 interface brief` | `#` | Cổng và địa chỉ IPv6 |
| `show ipv6 route` | `#` | Bảng định tuyến IPv6 |
| `ping` (không đối số) | `#` | Ping mở rộng, chọn nguồn |
| `traceroute <ip>` | `#` | Các chặng từ router |

## ⚠️ Lỗi hay gặp

- **Quên `ipv6 unicast-routing`**: router có địa chỉ IPv6, ping được chính nó, nhưng không chuyển gói và PC không lấy được gateway qua SLAAC.
- **Next-hop link-local không kèm cổng**: IOS từ chối hoặc tuyến không chạy.
- **Nhầm `/48` với `/64`** trong tuyến tổng hợp: chỉ một mạng con được bao, các mạng khác mất tuyến về.
- **Ping từ router rồi kết luận "mạng ổn"**: nguồn là cổng nối, không phải LAN. Thử từ PC hoặc ping mở rộng.
- **Sửa nhiều thứ cùng lúc**: không biết cái nào đã chữa được bệnh, và dễ tạo lỗi mới.
- **Chỉ xem IPv4**: `show ip route` không có tuyến IPv6. Luôn kiểm tra cả `show ipv6 route` khi mạng chạy hai ngăn xếp (dual-stack).

## ✅ Tự kiểm tra nhanh

1. Viết default route IPv6 trên R-CN1 trỏ tới link-local `fe80::1` của R-HQ qua cổng G0/0.
2. `2001:db8:acad:11::10` có nằm trong `2001:db8:acad::/48` không? Trong `2001:db8:acad::/64` không?
3. Tracert từ PC dừng ở chặng 2 (router R-HQ), sau đó toàn `* * *`. Bạn kiểm tra router nào trước?
4. R-HQ ping được `203.0.113.1`, PC trong LAN của R-HQ thì không. Nghi gì đầu tiên?

<details><summary>Đáp án</summary>

1. `ipv6 route ::/0 g0/0 fe80::1`
2. Có trong `/48` (48 bit đầu là `2001:db8:acad`). Không trong `/64` (64 bit đầu phải là `2001:db8:acad:0`).
3. Router chặng kế tiếp sau R-HQ (R-ISP): nó không trả lời, hoặc không có tuyến về mạng của PC.
4. Thiếu tuyến về mạng LAN của PC ở phía đích (hoặc thiếu NAT ở Course 5): router ping bằng IP cổng ra, PC thì bằng IP LAN.

</details>

## 🔗 Tham khảo thêm

- LabEx: *Network+ › Configure a 6to4 Tunnel* (đưa IPv6 qua mạng IPv4 trên Linux; đọc để thấy IPv6 "lọt" qua hạ tầng IPv4 thế nào).
- CCNA 200-301: mục 3.3.

---

➡️ **Tiếp theo:** làm [lab.md](lab.md)
