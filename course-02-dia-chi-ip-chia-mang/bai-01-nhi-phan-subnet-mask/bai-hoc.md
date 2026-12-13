# Bài 1 · Nhị phân, subnet mask và CIDR

> **Course 2: Địa chỉ IP & chia mạng** · Mã bài: `c2-b1` · ⏱ ~2 giờ · Độ khó: ★★★☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Đổi một octet từ thập phân sang nhị phân và ngược lại bằng bảng `128 64 32 16 8 4 2 1`.
- Đổi subnet mask sang prefix (`255.255.255.224` = `/27`) và ngược lại, nhận ra mask **không hợp lệ**.
- Dùng phép **AND** để tìm địa chỉ mạng, rồi suy ra broadcast, dải host và số host của bất kỳ địa chỉ nào.
- Cấu hình cổng router với mask lẻ (`/25`, `/26`, `/27`) và giải thích vì sao một máy đặt "gần đúng" vẫn không nói chuyện được.
- Tự kiểm lại phép tính bằng `python3` trên Kali.

## 🛡️ Vì sao quan trọng với cybersecurity và CCNA

Ở bài c1-b5 bạn chỉ gặp mask `/8`, `/16`, `/24`, chia đúng ở ranh giới octet. Mạng thật thì đầy `/26`, `/27`, `/29`. Luật tường lửa ghi `10.10.1.64/26`, cảnh báo IDS ghi `src 10.10.1.77`, phạm vi quét của pentest ghi `10.10.1.192/27`: bạn phải biết ngay địa chỉ đó **có nằm trong phạm vi không**. Tính sai một bit là luật tường lửa mở rộng gấp đôi, hoặc quét nhầm sang mạng của khách hàng khác (vi phạm hợp đồng, vi phạm pháp luật).

- CCNA mục 1.6 (cấu hình và kiểm tra địa chỉ IPv4, subnetting). Đề thi có nhiều câu tính nhanh, không được dùng máy tính.

## 📘 Lý thuyết

### 1. Một octet là 8 bit

Mỗi octet của IPv4 có 8 bit. Mỗi bit có một **giá trị vị trí**:

| Bit | 7 | 6 | 5 | 4 | 3 | 2 | 1 | 0 |
|---|---|---|---|---|---|---|---|---|
| Giá trị | 128 | 64 | 32 | 16 | 8 | 4 | 2 | 1 |

Thuộc lòng hàng giá trị này. Mọi phép tính trong Course 2 đều dựa vào nó.

**Nhị phân → thập phân:** cộng giá trị của các bit bằng 1.

```text
1 0 1 1 0 1 1 0
128 + 32 + 16 + 4 + 2 = 182
```

**Thập phân → nhị phân:** đi từ trái sang, trừ dần.

```text
172:  172 ≥ 128 → 1, còn 44
       44 <  64 → 0
       44 ≥  32 → 1, còn 12
       12 <  16 → 0
       12 ≥   8 → 1, còn 4
        4 ≥   4 → 1, còn 0
        0 <   2 → 0
        0 <   1 → 0          → 172 = 10101100
```

### 2. Subnet mask là một dãy số 1 liền nhau

Mask cũng dài 32 bit: **các bit 1 đứng liền nhau ở bên trái** (phần mạng), **các bit 0 ở bên phải** (phần host). Vì vậy một octet của mask chỉ có thể là một trong 9 giá trị:

| Nhị phân | Thập phân | Số bit 1 |
|---|---|---|
| `00000000` | 0 | 0 |
| `10000000` | 128 | 1 |
| `11000000` | 192 | 2 |
| `11100000` | 224 | 3 |
| `11110000` | 240 | 4 |
| `11111000` | 248 | 5 |
| `11111100` | 252 | 6 |
| `11111110` | 254 | 7 |
| `11111111` | 255 | 8 |

**CIDR** (Classless Inter-Domain Routing) viết mask gọn bằng **prefix**: `/` + tổng số bit 1.

```text
255.255.255.192 = 11111111.11111111.11111111.11000000 → 8+8+8+2 = /26
/20 = 11111111.11111111.11110000.00000000 = 255.255.240.0
```

Mẹo: prefix chia cho 8. Phần nguyên là số octet `255`, phần dư tra bảng trên. `/20`: 20 = 2×8 + 4 → `255.255.` + `240` + `.0`.

### 3. Mask không hợp lệ

Các bit 1 phải liền nhau. Gặp những mask sau là **sai**:

```text
255.255.255.160  → 160 = 10100000   (có số 0 chen giữa các số 1)
255.0.255.0      → octet 255 đứng sau octet 0
255.255.255.100  → 100 không có trong bảng 9 giá trị
```

IOS từ chối mask kiểu này khi bạn gõ `ip address`, thường kèm thông báo `Bad mask ...`. Packet Tracer có thể hiện câu chữ hơi khác, nhưng không nhận.

### 4. Phép AND tìm địa chỉ mạng

Máy tính tìm phần mạng bằng phép **AND** từng bit giữa IP và mask: `1 AND 1 = 1`, mọi trường hợp khác ra `0`.

Ví dụ `10.10.1.77/26` (mask `255.255.255.192`). Ba octet đầu mask là `255` nên giữ nguyên `10.10.1`. Chỉ cần tính octet thứ tư:

```text
IP   77  = 0 1 | 0 0 1 1 0 1
Mask 192 = 1 1 | 0 0 0 0 0 0
AND      = 0 1 | 0 0 0 0 0 0  = 64   → địa chỉ mạng 10.10.1.64
            ↑ mạng   ↑ host
```

Từ đó suy ra:

| | Cách làm | Kết quả |
|---|---|---|
| Địa chỉ mạng | bit host = toàn 0 | `10.10.1.64` |
| Broadcast | bit host = toàn 1: `01111111` | `10.10.1.127` |
| Host đầu | mạng + 1 | `10.10.1.65` |
| Host cuối | broadcast − 1 | `10.10.1.126` |
| Số host | 2^(số bit host) − 2 = 2^6 − 2 | 62 |

Trừ 2 vì địa chỉ mạng và broadcast không gán cho máy nào (đã học ở c1-b5).

### 5. Đường tắt: block size

Làm AND mãi cũng mỏi. Cách nhanh hơn, dùng ở octet "thú vị" (octet mà mask không phải 0 hay 255):

1. **Block size** = 256 − giá trị mask ở octet đó. Mask `192` → block 64.
2. Các mạng bắt đầu ở **bội số** của block: 0, 64, 128, 192.
3. Tìm bội số lớn nhất ≤ octet của IP: 77 nằm giữa 64 và 128 → mạng `.64`, broadcast `.127` (bội số kế tiếp trừ 1).

Octet thú vị có thể là octet thứ ba. Ví dụ `10.10.37.200/20`: mask `255.255.240.0`, block 256 − 240 = 16 ở octet thứ ba. 37 nằm giữa 32 và 48 → mạng `10.10.32.0`, broadcast `10.10.47.255`, host `10.10.32.1` → `10.10.47.254`, số host 2^12 − 2 = 4094.

### 6. Ví dụ trên router

Router có thể dùng mỗi cổng một mask khác nhau:

```text
R1(config)# interface g0/0
R1(config-if)# ip address 10.10.1.1 255.255.255.128
R1(config-if)# no shutdown
R1(config-if)# interface g0/1
R1(config-if)# ip address 10.10.1.129 255.255.255.192
R1(config-if)# no shutdown
```

```text
R1# show ip route
...
      10.0.0.0/8 is variably subnetted, 4 subnets, 3 masks
C        10.10.1.0/25 is directly connected, GigabitEthernet0/0
L        10.10.1.1/32 is directly connected, GigabitEthernet0/0
C        10.10.1.128/26 is directly connected, GigabitEthernet0/1
L        10.10.1.129/32 is directly connected, GigabitEthernet0/1
```

`variably subnetted, 4 subnets, 3 masks`: router đang giữ 4 mạng con của `10.0.0.0/8` với 3 độ dài mask khác nhau (`/25`, `/26`, `/32`). Router tự tính địa chỉ mạng từ IP và mask bạn gõ.

### 7. Vì sao "gần đúng" là sai

PC ở mạng `10.10.1.192/27` (host `.193` → `.222`) mà đặt `10.10.1.180/27`: nhìn thì "gần" `.193`, nhưng AND ra mạng `10.10.1.160`. PC tưởng mình ở mạng khác, router thì thấy `.180` thuộc mạng của một cổng khác. Gói đi được một chiều rồi lạc đường về. Muốn biết hai địa chỉ có cùng mạng không: **luôn AND (hoặc dùng block size), đừng nhìn bằng mắt**.

### 8. Tự kiểm lại bằng Python trên Kali

Tính tay trước, kiểm sau. Kali có sẵn `python3` với thư viện `ipaddress`:

```bash
python3 -c "import ipaddress; print(ipaddress.ip_network('10.10.1.77/26', strict=False))"
# 10.10.1.64/26

python3 -c "import ipaddress; n=ipaddress.ip_interface('10.10.1.77/26').network; print(n.netmask, n.broadcast_address, n.num_addresses-2)"
# 255.255.255.192 10.10.1.127 62

python3 -c "print(format(172,'08b'), int('10110110',2))"
# 10101100 182
```

`strict=False` cho phép đưa vào một địa chỉ host, Python tự AND ra địa chỉ mạng. Công cụ `ipcalc` có thể chưa cài trên Kali, `python3` thì luôn có.

## 🧾 Bảng lệnh tóm tắt

| Lệnh / công thức | Ở đâu | Tác dụng |
|---|---|---|
| `128 64 32 16 8 4 2 1` | giấy | Đổi nhị phân ↔ thập phân |
| Block size = 256 − mask | giấy | Tìm nhanh địa chỉ mạng, broadcast |
| Số host = 2^h − 2 | giấy | h = 32 − prefix |
| `ip address <ip> <mask>` | router, interface | Gán IP với mask bất kỳ hợp lệ |
| `show ip route` | router `#` | Thấy mạng `C` với prefix router tự tính |
| `ipconfig` | PC (PT) | Kiểm tra IP, mask, gateway |
| `python3 -c "import ipaddress; ..."` | Kali | Kiểm lại phép tính |

## ⚠️ Lỗi hay gặp

- **Quên trừ 2** khi tính số host: `/26` có 64 địa chỉ nhưng chỉ 62 host.
- **Tính block size ở sai octet**: `/20` thì octet thú vị là octet **thứ ba**, octet thứ tư của mạng luôn là 0.
- **Nhầm `/25` là `255.255.255.25`**: prefix là số bit, không phải giá trị octet. `/25` = `255.255.255.128`.
- **Đoán "cùng mạng" bằng mắt**: `.180` và `.200` trông gần nhau nhưng với `/27` là hai mạng khác nhau.
- **Gán địa chỉ mạng cho cổng router**: `ip address 10.10.1.128 255.255.255.192` bị IOS từ chối (`Bad mask /26 for address 10.10.1.128`) vì `.128` là địa chỉ mạng.

## ✅ Tự kiểm tra nhanh

1. Đổi `11100110` sang thập phân, đổi `99` sang nhị phân.
2. `255.255.255.248` là prefix bao nhiêu? `/19` là mask nào?
3. `255.255.255.200` có phải mask hợp lệ không?
4. `192.168.5.100/28`: địa chỉ mạng, broadcast, dải host, số host?
5. `10.10.1.70/26` và `10.10.1.130/26` có cùng mạng không?

<details><summary>Đáp án</summary>

1. 128+64+32+4+2 = 230. 99 = 64+32+2+1 = `01100011`.
2. 248 có 5 bit 1 → 24+5 = `/29`. `/19` = 2×8 + 3 → `255.255.224.0`.
3. Không: 200 = `11001000`, số 1 không liền nhau.
4. Block 16: 100 nằm giữa 96 và 112. Mạng `192.168.5.96`, broadcast `.111`, host `.97` → `.110`, 14 host.
5. Không: block 64, `.70` thuộc mạng `.64`, `.130` thuộc mạng `.128`.

</details>

## 🔗 Tham khảo thêm

- LabEx: *Network+ › Calculate IPv4 Subnets*.
- CCNA 200-301: mục 1.6.
- Luyện tốc độ: tự viết 10 địa chỉ ngẫu nhiên mỗi ngày, tính tay, rồi kiểm bằng `python3`. Mục tiêu dưới 30 giây một câu.

---

➡️ **Tiếp theo:** làm [lab.md](lab.md)
