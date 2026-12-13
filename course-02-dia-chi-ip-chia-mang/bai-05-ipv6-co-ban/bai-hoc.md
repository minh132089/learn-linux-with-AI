# Bài 5 · IPv6 cơ bản

> **Course 2: Địa chỉ IP & chia mạng** · Mã bài: `c2-b5` · ⏱ ~2,5 giờ · Độ khó: ★★★☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Giải thích vì sao cần IPv6, và IPv6 khác IPv4 ở những điểm chính nào.
- **Viết gọn** và **mở rộng** địa chỉ IPv6 đúng hai quy tắc, nhận ra địa chỉ viết sai.
- Nhận diện các loại địa chỉ: global unicast, link-local, unique local, multicast, loopback.
- Hiểu prefix `/64`, cách máy tự lấy địa chỉ bằng **SLAAC**, và tự tính một Interface ID kiểu **EUI-64** từ địa chỉ MAC.
- Cấu hình IPv6 trên router Cisco, cho PC tự lấy địa chỉ và ping IPv6 giữa hai mạng; xem IPv6 trên Kali.

## 🛡️ Vì sao quan trọng với cybersecurity và CCNA

Windows, Linux, điện thoại đều **bật IPv6 sẵn**, kể cả khi công ty "chưa dùng IPv6". Nhiều tường lửa, IDS chỉ được cấu hình cho IPv4, nên IPv6 thành đường đi bị bỏ quên: kẻ xấu trong LAN có thể phát Router Advertisement giả, biến máy mình thành gateway IPv6 của cả mạng. Analyst phải đọc được `fe80::...`, `2001:db8::...` trong log và biết đó là địa chỉ loại gì. Kiểm tra bảo mật mà quên IPv6 là bỏ sót một nửa mạng.

- CCNA mục 1.8 (cấu hình và kiểm tra địa chỉ IPv6, prefix) và 1.9 (các loại địa chỉ IPv6, EUI-64). Định tuyến IPv6 học tiếp ở c4-b5.

## 📘 Lý thuyết

### 1. Vì sao có IPv6

IPv4 có khoảng 4,3 tỷ địa chỉ và đã **cạn** (IANA phát khối cuối năm 2011). NAT (Course 5) kéo dài tuổi thọ IPv4 nhưng làm mọi thứ phức tạp. IPv6 dài **128 bit**: khoảng 3,4 × 10^38 địa chỉ.

| | IPv4 | IPv6 |
|---|---|---|
| Độ dài | 32 bit | 128 bit |
| Cách viết | 4 số thập phân | 8 nhóm hex, mỗi nhóm 16 bit |
| Broadcast | có | **không có**, dùng multicast |
| Tìm MAC | ARP | NDP (Neighbor Discovery, dùng ICMPv6) |
| Tự lấy địa chỉ | DHCP | SLAAC và/hoặc DHCPv6 |

### 2. Cách viết

8 nhóm (hextet), mỗi nhóm 4 chữ số hex, cách nhau bằng `:`:

```text
2001:0db8:0000:0000:0000:ff00:0042:8329
```

Hai quy tắc viết gọn:

1. **Bỏ số 0 đứng đầu** trong mỗi nhóm: `0db8` → `db8`, `0042` → `42`, `0000` → `0`.
2. **Một chuỗi nhóm toàn 0 liên tiếp** thay bằng `::`, chỉ **một lần** trong một địa chỉ.

```text
2001:0db8:0000:0000:0000:ff00:0042:8329
→ quy tắc 1:  2001:db8:0:0:0:ff00:42:8329
→ quy tắc 2:  2001:db8::ff00:42:8329
```

Chi tiết theo chuẩn viết RFC 5952 (đề thi và công cụ đều theo):

- Có hai chuỗi 0 thì `::` thay **chuỗi dài hơn**; dài bằng nhau thì thay **chuỗi đầu tiên**: `2001:db8:0:0:1:0:0:1` → `2001:db8::1:0:0:1`.
- Không dùng `::` cho **một** nhóm 0 đứng lẻ: `2001:db8:0:1:1:1:1:1` giữ nguyên `:0:`.
- Viết chữ thường. Cisco IOS hiển thị chữ hoa, đọc như nhau.

**Mở rộng** (ngược lại): đếm số nhóm còn lại, `::` thay cho đủ số nhóm 0 để thành 8 nhóm, rồi thêm 0 đầu cho đủ 4 chữ số.

```text
2001:db8:acad:1::1   có 5 nhóm → :: thay 3 nhóm 0
→ 2001:0db8:acad:0001:0000:0000:0000:0001
```

**Sai**: `2001:db8::1::5` (hai lần `::`, không biết mỗi chỗ bao nhiêu nhóm), `2001:db8:12345::1` (một nhóm quá 4 chữ số).

### 3. Prefix và /64

IPv6 cũng dùng prefix như CIDR. Mạng LAN gần như luôn là **/64**:

```text
2001:db8:acad:0001 : 0000:0000:0000:0001
└─── prefix /64 ───┘ └─ Interface ID 64 bit ─┘
   (mạng)                  (máy)
```

Nhà mạng thường cấp cho công ty một `/48`. 16 bit từ bit 49 tới 64 là **Subnet ID**, chia được 65 536 mạng `/64`:

```text
Sao Mai được 2001:db8:acad::/48
→ 2001:db8:acad:1::/64   2001:db8:acad:2::/64   ...   2001:db8:acad:ffff::/64
```

Chia IPv6 đơn giản hơn IPv4 nhiều: chỉ cần đổi nhóm thứ tư. `2001:db8::/32` là **dải tài liệu**, giống `203.0.113.0/24` của IPv4.

### 4. Các loại địa chỉ

| Loại | Prefix | Nhận ra bằng | Dùng để |
|---|---|---|---|
| Global unicast (GUA) | `2000::/3` | bắt đầu bằng `2` hoặc `3` | Địa chỉ public, đi khắp Internet |
| Link-local | `fe80::/10` | bắt đầu `fe80` | Chỉ trong một đoạn mạng, **mọi cổng IPv6 tự có**. Router không chuyển đi |
| Unique local (ULA) | `fc00::/7` | bắt đầu `fd` (thực tế) | Giống private của IPv4 |
| Multicast | `ff00::/8` | bắt đầu `ff` | `ff02::1` mọi máy, `ff02::2` mọi router |
| Loopback | `::1/128` | | Chính máy mình, như `127.0.0.1` |
| Chưa xác định | `::/128` | | Máy chưa có địa chỉ |

Một cổng IPv6 thường có **nhiều địa chỉ cùng lúc**: ít nhất một link-local, thêm một hoặc vài global. Default gateway của PC thường là địa chỉ **link-local** của router.

### 5. SLAAC: máy tự lấy địa chỉ

**SLAAC** (Stateless Address Autoconfiguration):

1. PC bật lên, tự tạo địa chỉ link-local `fe80::...`.
2. PC gửi **Router Solicitation** (RS) tới `ff02::2`: "có router nào không?"
3. Router trả lời **Router Advertisement** (RA): "mạng này là `2001:db8:acad:1::/64`, gateway là tôi (`fe80::1`)".
4. PC ghép prefix với một Interface ID tự tạo, thành địa chỉ global.

Không cần máy chủ DHCP. Router Cisco chỉ gửi RA khi đã bật `ipv6 unicast-routing`. Đó cũng là điểm yếu: **RA không có xác thực**, máy nào phát RA cũng được tin (phòng thủ bằng RA Guard trên switch).

### 6. EUI-64: Interface ID từ địa chỉ MAC

Một cách tạo Interface ID 64 bit từ MAC 48 bit:

```text
MAC:              00-01-42-68-3A-01
1. Tách đôi:      0001.42 | 68.3A01
2. Chèn FFFE:     00 01 42 FF FE 68 3A 01
3. Đảo bit thứ 7 của byte đầu:
                  00 = 0000 0000  →  0000 0010 = 02
4. Kết quả:       0201:42ff:fe68:3a01
→ link-local:     fe80::201:42ff:fe68:3a01
```

Bit thứ 7 (giá trị 2 trong byte đầu) là bit U/L. Đảo nghĩa là: đang 0 thì thành 1 (cộng 2), đang 1 thì thành 0 (trừ 2). Ví dụ byte đầu `0C` = `00001100` → `00001110` = `0E`.

Lưu ý bảo mật: EUI-64 **lộ địa chỉ MAC** trong địa chỉ IPv6, ai cũng theo dõi được thiết bị đi tới mạng nào. Windows và điện thoại hiện dùng Interface ID **ngẫu nhiên** (privacy address). PC trong Packet Tracer và router Cisco vẫn dùng EUI-64.

### 7. Cấu hình trên router Cisco

```text
R1(config)# ipv6 unicast-routing
R1(config)# interface g0/0
R1(config-if)# ipv6 address 2001:db8:acad:1::1/64
R1(config-if)# ipv6 address fe80::1 link-local
R1(config-if)# no shutdown
```

- `ipv6 unicast-routing`: cho router **chuyển gói IPv6** và **gửi RA**. Thiếu lệnh này, PC không SLAAC được.
- `ipv6 address ... link-local`: đặt link-local dễ nhớ (`fe80::1`) thay cho EUI-64 dài. Mỗi cổng có thể dùng cùng `fe80::1` vì link-local chỉ có nghĩa trong một đoạn mạng.
- Hoặc `ipv6 address 2001:db8:acad:1::/64 eui-64`: router tự ghép Interface ID từ MAC.

```text
R1# show ipv6 interface brief
GigabitEthernet0/0         [up/up]
    FE80::1
    2001:DB8:ACAD:1::1
GigabitEthernet0/1         [up/up]
    FE80::1
    2001:DB8:ACAD:2::1
GigabitEthernet0/2         [administratively down/down]
    unassigned
```

```text
R1# show ipv6 route
...
C   2001:DB8:ACAD:1::/64 [0/0]
     via GigabitEthernet0/0, directly connected
L   2001:DB8:ACAD:1::1/128 [0/0]
     via GigabitEthernet0/0, receive
...
L   FF00::/8 [0/0]
     via Null0, receive
```

### 8. Trên PC và Kali

**PC trong Packet Tracer**: Desktop → IP Configuration → mục IPv6 chọn **Automatic** (bản cũ ghi *Auto Config*). PC nhận địa chỉ `2001:DB8:ACAD:1:...` và gateway `FE80::1`. Kiểm bằng `ipconfig`, ping bằng `ping 2001:db8:acad:2::100`.

**Kali**:

```bash
ip -6 a            # inet6 ::1/128 scope host  và  inet6 fe80::.../64 scope link
ip -6 route        # fe80::/64 dev eth0 ...
ping -c 2 ::1      # loopback IPv6
python3 -c "import ipaddress; a=ipaddress.ip_address('2001:0db8:0000:0000:0000:ff00:0042:8329'); print(a.compressed, a.exploded)"
# 2001:db8::ff00:42:8329 2001:0db8:0000:0000:0000:ff00:0042:8329
```

Kali trong máy ảo NAT thường chỉ có `fe80::` (link-local) vì mạng ảo không phát RA. Đó là bình thường.

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Ở đâu | Tác dụng |
|---|---|---|
| `ipv6 unicast-routing` | router config | Bật chuyển gói IPv6 và gửi RA |
| `ipv6 address <địa chỉ>/<prefix>` | interface | Gán địa chỉ global |
| `ipv6 address fe80::1 link-local` | interface | Đặt link-local dễ nhớ |
| `ipv6 address <prefix>/64 eui-64` | interface | Interface ID tự tạo từ MAC |
| `show ipv6 interface brief` | `#` | Cổng, trạng thái, địa chỉ IPv6 |
| `show ipv6 route` | `#` | Bảng định tuyến IPv6 |
| `ipconfig`, `ping <ipv6>` | PC (PT) | Kiểm địa chỉ, ping IPv6 |
| `ip -6 a`, `ip -6 route`, `ping -c 2 ::1` | Kali | Địa chỉ, tuyến IPv6, loopback |

## ⚠️ Lỗi hay gặp

- **Dùng `::` hai lần** trong một địa chỉ: sai, không biết mỗi chỗ thay bao nhiêu nhóm.
- **Bỏ số 0 ở cuối nhóm**: `0db8` → `db8` đúng, nhưng `ff00` không được viết `ff`.
- **Quên `ipv6 unicast-routing`**: cổng router có IPv6, nhưng PC để Automatic không nhận được prefix và không ra khỏi mạng.
- **Đặt gateway IPv6 của PC tĩnh là địa chỉ global sai mạng**: dùng link-local của router (`fe80::1`) cho chắc.
- **Quên đảo bit thứ 7 khi tính EUI-64**: `0001.4268.3a01` cho `0201:42ff:fe68:3a01`, không phải `0001:42ff:...`.

## ✅ Tự kiểm tra nhanh

1. Viết gọn: `fe80:0000:0000:0000:0a00:27ff:fe4e:66a1`.
2. Mở rộng: `2001:db8::abc:1`.
3. `fd12:3456:789a:1::10` là loại địa chỉ gì?
4. EUI-64 của MAC `0C1A.2B3C.4D5E` là gì?
5. PC để Automatic nhưng chỉ có địa chỉ `fe80::`, không có `2001:...`. Nghi router thiếu lệnh nào?

<details><summary>Đáp án</summary>

1. `fe80::a00:27ff:fe4e:66a1`.
2. `2001:0db8:0000:0000:0000:0000:0abc:0001`.
3. Unique local (ULA, `fc00::/7`), giống private của IPv4.
4. `0E1A:2BFF:FE3C:4D5E` (byte đầu `0C` → `0E`).
5. `ipv6 unicast-routing` (router không gửi RA).

</details>

## 🔗 Tham khảo thêm

- LabEx: *Network+ › Configure and Verify IPv6 Addresses*; *Query IPv6 DNS Records*.
- CCNA 200-301: mục 1.8, 1.9. RFC 5952 (cách viết gọn IPv6), RFC 4291 (kiến trúc địa chỉ IPv6).

---

➡️ **Tiếp theo:** làm [lab.md](lab.md)
