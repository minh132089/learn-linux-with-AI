# Bài 2 · Chia subnet đều (FLSM)

> **Course 2: Địa chỉ IP & chia mạng** · Mã bài: `c2-b2` · ⏱ ~2,5 giờ · Độ khó: ★★★☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Giải thích vì sao phải chia một khối địa chỉ lớn thành nhiều **subnet** nhỏ.
- Tính được cần **mượn bao nhiêu bit** để có đủ số subnet hoặc đủ số host mỗi subnet.
- Liệt kê nhanh mọi subnet bằng **block size**: địa chỉ mạng, host đầu, host cuối, broadcast.
- Trả lời câu hỏi kiểu đề thi: "host này thuộc subnet nào", "subnet thứ N là gì".
- Dựng một router nhiều cổng dùng các subnet vừa chia và chứng minh chúng thông nhau.

## 🛡️ Vì sao quan trọng với cybersecurity và CCNA

Chia subnet là bước đầu của **phân đoạn mạng** (segmentation). Mỗi phòng ban một subnet thì luật tường lửa, ACL viết theo subnet được: "mạng Kinh doanh không được vào mạng Kế toán". Một máy bị nhiễm mã độc chỉ thấy broadcast trong subnet của nó, khó lây lan ngang (lateral movement) hơn. Khi điều tra sự cố, nhìn IP trong log là biết ngay máy ở phòng nào. Người làm pentest cũng phải tính đúng subnet để quét **đúng phạm vi** được cho phép.

- CCNA mục 1.6. Câu hỏi subnetting có mặt trong hầu hết đề thi, thường cần làm trong dưới một phút.

## 📘 Lý thuyết

### 1. Vì sao phải chia

Sao Mai được cấp `10.10.0.0/24` (254 host) cho cả tầng. Để chung một mạng thì:

- **Một miền quảng bá** to: mọi broadcast (ARP, DHCP...) tới mọi máy.
- **Không tách được quyền**: máy kế toán và máy khách chung mạng, khó lọc.
- **Khó quản lý**: nhìn IP không biết máy thuộc phòng nào.

Chia thành nhiều subnet, mỗi subnet nối vào một cổng router (hoặc một VLAN ở Course 3), là giải quyết cả ba.

### 2. Mượn bit

Chia subnet = lấy bớt vài bit **host** đầu tiên làm bit **subnet**. Prefix dài thêm đúng bằng số bit mượn.

```text
10.10.0.0/24   NNNNNNNN.NNNNNNNN.NNNNNNNN.HHHHHHHH
mượn 2 bit  →  NNNNNNNN.NNNNNNNN.NNNNNNNN.SSHHHHHH   = /26
                                          ↑↑        2 bit subnet: 2^2 = 4 subnet
                                            ↑↑↑↑↑↑  6 bit host:   2^6 − 2 = 62 host/subnet
```

Hai công thức cần nhớ (s = số bit mượn, h = số bit host còn lại = 32 − prefix):

- **Số subnet** = 2^s
- **Số host mỗi subnet** = 2^h − 2

Mượn càng nhiều bit thì **càng nhiều subnet, mỗi subnet càng ít host**.

### 3. Bảng chia một mạng /24

| Prefix | Mask | Bit mượn | Số subnet | Block size | Host/subnet |
|---|---|---|---|---|---|
| /25 | 255.255.255.128 | 1 | 2 | 128 | 126 |
| /26 | 255.255.255.192 | 2 | 4 | 64 | 62 |
| /27 | 255.255.255.224 | 3 | 8 | 32 | 30 |
| /28 | 255.255.255.240 | 4 | 16 | 16 | 14 |
| /29 | 255.255.255.248 | 5 | 32 | 8 | 6 |
| /30 | 255.255.255.252 | 6 | 64 | 4 | 2 |

Để ý: **block size × số subnet = 256** và **block size − 2 = số host**. Nhớ được một cột là suy ra cột khác.

### 4. Chọn prefix

**Theo số subnet cần:** tìm s nhỏ nhất để 2^s ≥ số subnet.

```text
Cần 6 subnet từ 192.168.10.0/24:  2^2 = 4 (thiếu), 2^3 = 8 (đủ)  → mượn 3 bit → /27, mỗi subnet 30 host
```

**Theo số host cần:** tìm h nhỏ nhất để 2^h − 2 ≥ số host.

```text
Mỗi phòng cần 25 host:  2^4 − 2 = 14 (thiếu), 2^5 − 2 = 30 (đủ)  → h = 5 → /27
```

Cần cả hai điều kiện thì kiểm cả hai. Khi đếm host, nhớ tính **cổng router (gateway), máy in, camera, và chỗ cho tăng trưởng**.

### 5. Liệt kê subnet bằng block size

Quy trình 4 bước, ví dụ chia `172.16.5.0/24` thành 8 subnet `/27`:

1. Mask mới: `/27` = `255.255.255.224`.
2. Block size = 256 − 224 = **32**.
3. Địa chỉ mạng là các bội số của 32: 0, 32, 64, 96, 128, 160, 192, 224.
4. Mỗi subnet: host đầu = mạng + 1, broadcast = mạng kế tiếp − 1, host cuối = broadcast − 1.

| Subnet | Địa chỉ mạng | Host đầu – host cuối | Broadcast |
|---|---|---|---|
| 0 | 172.16.5.0 | .1 – .30 | 172.16.5.31 |
| 1 | 172.16.5.32 | .33 – .62 | 172.16.5.63 |
| 2 | 172.16.5.64 | .65 – .94 | 172.16.5.95 |
| 3 | 172.16.5.96 | .97 – .126 | 172.16.5.127 |
| 4 | 172.16.5.128 | .129 – .158 | 172.16.5.159 |
| 5 | 172.16.5.160 | .161 – .190 | 172.16.5.191 |
| 6 | 172.16.5.192 | .193 – .222 | 172.16.5.223 |
| 7 | 172.16.5.224 | .225 – .254 | 172.16.5.255 |

Đánh số subnet **từ 0**. Trong giáo trình, "subnet thứ nhất" là subnet 0, "subnet thứ năm" là subnet 4. Đọc đề kỹ chỗ này.

### 6. Chia ở octet thứ ba

Cách làm y hệt, chỉ là block size nằm ở octet thứ ba. Ví dụ: chia `10.20.0.0/16` cho 12 chi nhánh, mỗi chi nhánh trên 1000 host.

```text
12 subnet → mượn 4 bit (2^4 = 16) → /20 = 255.255.240.0
Host: h = 32 − 20 = 12 → 2^12 − 2 = 4094 (đủ 1000)
Block size ở octet 3: 256 − 240 = 16
Subnet 0: 10.20.0.0/20     Subnet 1: 10.20.16.0/20    Subnet 2: 10.20.32.0/20  ...
Subnet 6: 10.20.96.0/20  → host 10.20.96.1 – 10.20.111.254, broadcast 10.20.111.255
```

### 7. Host này thuộc subnet nào

Câu hỏi hay gặp nhất, cả trong đề CCNA lẫn khi đọc log. Ví dụ: log báo `172.16.5.170`, mạng chia `/27`.

```text
Block 32 → các mốc 128, 160, 192
170 nằm giữa 160 và 192 → subnet 172.16.5.160/27 (subnet 5), broadcast .191
```

Một câu dạng khác: "`172.16.5.191/27` có gán cho PC được không?" Không: đó là broadcast của subnet 5.

### 8. Subnet zero và subnet cuối

Sách cũ dạy bỏ subnet đầu (toàn bit 0) và subnet cuối (toàn bit 1). Từ IOS 12.0, lệnh `ip subnet-zero` bật sẵn, nên **mọi subnet đều dùng được**. Đề CCNA hiện nay cũng tính như vậy, trừ khi đề nói rõ khác.

### 9. Từ kế hoạch tới router

Mỗi subnet nối vào một cổng router. Quy ước trong giáo trình: **gateway là host đầu tiên** của subnet.

```text
R1(config)# interface g0/0
R1(config-if)# description LAN-Subnet0
R1(config-if)# ip address 172.16.5.1 255.255.255.224
R1(config-if)# no shutdown
```

```text
R1# show ip route
...
      172.16.0.0/16 is variably subnetted, 4 subnets, 2 masks
C        172.16.5.0/27 is directly connected, GigabitEthernet0/0
L        172.16.5.1/32 is directly connected, GigabitEthernet0/0
C        172.16.5.32/27 is directly connected, GigabitEthernet0/1
L        172.16.5.33/32 is directly connected, GigabitEthernet0/1
```

Ghi kế hoạch thành **bảng địa chỉ** (subnet, phòng, mạng, gateway, dải host, broadcast). Bảng này là tài liệu bảo mật quan trọng: IP lạ ngoài bảng xuất hiện trong log là dấu hiệu cần điều tra.

### 10. Kiểm lại bằng Python

```bash
python3 -c "import ipaddress; [print(s, s.broadcast_address) for s in ipaddress.ip_network('172.16.5.0/24').subnets(new_prefix=27)]"
# 172.16.5.0/27 172.16.5.31
# 172.16.5.32/27 172.16.5.63
# ...
```

## 🧾 Bảng lệnh tóm tắt

| Lệnh / công thức | Ở đâu | Tác dụng |
|---|---|---|
| Số subnet = 2^s | giấy | s = số bit mượn |
| Số host = 2^h − 2 | giấy | h = 32 − prefix |
| Block size = 256 − mask | giấy | Bước nhảy giữa các subnet |
| `ip address <gateway> <mask>` | router, interface | Gán host đầu của subnet cho cổng |
| `show ip route` | router `#` | Kiểm các mạng `C` đúng prefix |
| `...subnets(new_prefix=N)` | Kali `python3` | Liệt kê subnet để kiểm lại |

## ⚠️ Lỗi hay gặp

- **Đếm subnet từ 1**: "subnet thứ 3" của `/27` là `.64`, không phải `.96`.
- **Chọn prefix theo số subnet mà quên kiểm số host**: 8 subnet `/27` chỉ có 30 host mỗi subnet.
- **Dùng broadcast làm IP máy**: `.63` của subnet `.32/27` là broadcast. IOS báo `Bad mask` nếu gán cho cổng router.
- **Block size ở sai octet**: chia `/16` thành `/20` thì bước nhảy 16 nằm ở octet thứ ba, octet thứ tư của địa chỉ mạng luôn là 0.
- **Copy cấu hình cổng này sang cổng kia mà quên đổi IP**: IOS báo `overlaps with GigabitEthernet0/0`.

## ✅ Tự kiểm tra nhanh

1. Chia `192.168.1.0/24` thành `/28`: bao nhiêu subnet, mỗi subnet bao nhiêu host?
2. Cần 10 subnet từ một `/24`. Prefix bao nhiêu?
3. Mỗi subnet cần 60 host. Prefix bao nhiêu? Một `/24` chia được mấy subnet như vậy?
4. `172.16.5.170/27` thuộc subnet nào? Host cuối của subnet đó?
5. Subnet thứ ba (subnet 2) khi chia `10.20.0.0/16` thành `/20` là gì?

<details><summary>Đáp án</summary>

1. 16 subnet, 14 host mỗi subnet.
2. 2^4 = 16 ≥ 10 → mượn 4 bit → `/28`.
3. 2^6 − 2 = 62 ≥ 60 → `/26`; một `/24` chia được 4 subnet `/26`.
4. `172.16.5.160/27`, host cuối `172.16.5.190`.
5. `10.20.32.0/20` (block 16: 0, 16, 32).

</details>

## 🔗 Tham khảo thêm

- LabEx: *Network+ › Calculate IPv4 Subnets*; *Test IP Subnet Connectivity*.
- CCNA 200-301: mục 1.6.

---

➡️ **Tiếp theo:** làm [lab.md](lab.md)
