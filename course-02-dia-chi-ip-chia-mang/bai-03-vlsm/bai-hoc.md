# Bài 3 · VLSM và tổng hợp tuyến

> **Course 2: Địa chỉ IP & chia mạng** · Mã bài: `c2-b3` · ⏱ ~2,5 giờ · Độ khó: ★★★★☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Giải thích vì sao chia đều (FLSM, bài c2-b2) lãng phí, và **VLSM** (Variable Length Subnet Mask) khắc phục thế nào.
- Lập kế hoạch VLSM đúng thứ tự: xếp nhu cầu từ lớn tới nhỏ, mỗi subnet bắt đầu đúng **ranh giới** của nó.
- Dùng `/30` cho đường nối giữa hai router, biết `/31` là gì.
- **Tổng hợp tuyến** (route summarization): gộp nhiều mạng liên tiếp thành một prefix ngắn hơn, nhận ra khi nào gộp sai.
- Phát hiện subnet **chồng lấn** (overlap) trên giấy, bằng `python3` và bằng thông báo của IOS.

## 🛡️ Vì sao quan trọng với cybersecurity và CCNA

Kế hoạch địa chỉ là bản đồ của mạng. Kế hoạch có hai subnet chồng nhau thì gói tin đi lạc, và lỗi kiểu này rất khó tìm. Tổng hợp tuyến làm bảng định tuyến và danh sách luật (ACL, tường lửa, security group trên cloud) ngắn lại, nhưng **gộp quá tay** là mở cửa cho cả những dải địa chỉ bạn không sở hữu: một luật `permit 172.16.0.0/21` có thể cho phép nhiều hơn bạn tưởng. Người kiểm tra bảo mật đọc luật phải tính được prefix đó trải từ đâu tới đâu.

- CCNA mục 1.6 (subnetting, VLSM). Tổng hợp tuyến xuất hiện lại khi học static route ở Course 4.

## 📘 Lý thuyết

### 1. Chia đều thì lãng phí

Chi nhánh Sao Mai được `172.16.1.0/24` và cần: Kinh doanh 60 host, Kế toán 28, IT 12, một đường nối router (2 host).

Chia đều, mạng lớn nhất cần `/26` (62 host), nên mọi mạng đều `/26`:

```text
Kinh doanh  /26  dùng 60/62
Kế toán     /26  dùng 28/62   ← bỏ phí 34
IT          /26  dùng 12/62   ← bỏ phí 50
Đường nối   /26  dùng  2/62   ← bỏ phí 60
→ hết sạch 4 subnet /26, không còn chỗ cho mạng thứ năm
```

**VLSM**: mỗi mạng một prefix vừa khít nhu cầu.

### 2. Quy trình VLSM

1. **Xếp nhu cầu từ lớn tới nhỏ.**
2. Với mạng lớn nhất, chọn prefix nhỏ nhất đủ host (2^h − 2 ≥ nhu cầu).
3. Cấp subnet đó ở **địa chỉ trống đầu tiên**.
4. Mạng kế tiếp bắt đầu ngay sau broadcast của mạng trước. Lặp lại bước 2–4.
5. Ghi lại phần còn trống.

Áp dụng cho chi nhánh:

| Thứ tự | Mạng | Nhu cầu | Prefix (host) | Địa chỉ mạng | Host đầu – cuối | Broadcast |
|---|---|---|---|---|---|---|
| 1 | Kinh doanh | 60 | /26 (62) | 172.16.1.0 | .1 – .62 | .63 |
| 2 | Kế toán | 28 | /27 (30) | 172.16.1.64 | .65 – .94 | .95 |
| 3 | IT | 12 | /28 (14) | 172.16.1.96 | .97 – .110 | .111 |
| 4 | Đường nối | 2 | /30 (2) | 172.16.1.112 | .113 – .114 | .115 |

Còn trống: `172.16.1.116` → `172.16.1.255`, đủ cho nhiều mạng nữa.

```text
172.16.1.0                                                               .255
|──────── /26 Kinh doanh ────────|── /27 KT ──|─/28 IT─|/30|....... còn trống ......|
0                               64           96      112 116                      256
```

### 3. Luật ranh giới

Một subnet `/n` chỉ được bắt đầu ở **bội số của block size của chính nó**:

| Prefix | Block | Được bắt đầu ở (octet cuối) |
|---|---|---|
| /25 | 128 | 0, 128 |
| /26 | 64 | 0, 64, 128, 192 |
| /27 | 32 | 0, 32, 64, ... |
| /28 | 16 | 0, 16, 32, ... |
| /30 | 4 | 0, 4, 8, ... |

`172.16.1.32/26` là **sai**: 32 không chia hết cho 64. Thực ra IP `.32` với mask `/26` thuộc mạng `172.16.1.0/26`. Xếp từ lớn tới nhỏ thì địa chỉ trống kế tiếp **luôn** đúng ranh giới, đó là lý do của bước 1.

### 4. Đường nối router: /30 và /31

Đường nối điểm–điểm (point-to-point) giữa hai router chỉ có **2 thiết bị**. `/30` cho đúng 2 host:

```text
10.255.255.0/30:  mạng .0   R1 .1   R2 .2   broadcast .3
10.255.255.4/30:  mạng .4   R1 .5   R3 .6   broadcast .7
```

Trong giáo trình, đường nối giữa các router của Sao Mai lấy từ `10.255.255.0/24`, mỗi đường một `/30` (64 đường).

`/31` (RFC 3021) dùng cả 2 địa chỉ cho 2 router, không có mạng hay broadcast, tiết kiệm gấp đôi. IOS thật hỗ trợ trên đường điểm–điểm, đề CCNA có thể hỏi. Lab trong giáo trình vẫn dùng `/30` cho chắc chạy trên Packet Tracer.

### 5. IOS chặn subnet chồng lấn

Router không cho hai cổng nằm trong hai subnet chồng nhau:

```text
R1(config)# interface g0/1
R1(config-if)# ip address 172.16.1.65 255.255.255.224
R1(config-if)# interface g0/2
R1(config-if)# ip address 172.16.1.70 255.255.255.240
% 172.16.1.64 overlaps with GigabitEthernet0/1
```

`172.16.1.70/28` thuộc mạng `172.16.1.64/28`, nằm trong `172.16.1.64/27` của G0/1. Đây là cách nhanh để phát hiện kế hoạch sai, nhưng chỉ khi hai mạng ở **cùng một router**. Hai router khác nhau thì không ai báo, nên phải kiểm trên giấy.

### 6. Tổng hợp tuyến (summarization)

Trụ sở muốn chỉ đường tới 4 mạng của chi nhánh: `172.16.0.0/24`, `172.16.1.0/24`, `172.16.2.0/24`, `172.16.3.0/24`. Thay vì 4 dòng, gộp thành 1:

```text
172.16.0.0 = 172.16.000000|00.0
172.16.1.0 = 172.16.000000|01.0
172.16.2.0 = 172.16.000000|10.0
172.16.3.0 = 172.16.000000|11.0
             16 bit + 6 bit chung = 22 bit  →  172.16.0.0/22
```

Cách làm:

1. Viết octet **khác nhau** ra nhị phân.
2. Đếm số bit **giống nhau từ trái sang**, cộng với các octet giống hẳn phía trước.
3. Giữ phần chung, phần sau đặt 0. Số bit chung là prefix.

Mẹo nhanh: một `/22` gồm 4 mạng `/24` liên tiếp, bắt đầu ở bội số của 4 (0, 4, 8, ...). Một `/23` gồm 2 mạng `/24` bắt đầu ở số chẵn.

Lợi ích: bảng định tuyến ngắn hơn, một mạng con bị chập chờn không làm cả mạng lớn phải tính lại, ACL và luật tường lửa gọn hơn.

### 7. Gộp quá tay

Bốn mạng `172.16.2.0/24` → `172.16.5.0/24` có gộp thành một `/22` được không?

```text
2 = 000000|10    3 = 000000|11    4 = 000001|00    5 = 000001|01
chỉ 5 bit đầu giống nhau → phải lùi tới /21 = 172.16.0.0/21 (từ .0.0 tới .7.255)
```

`/21` bao luôn `172.16.0`, `.1`, `.6`, `.7`: những mạng **không** thuộc chi nhánh. Tuyến này sẽ hút nhầm lưu lượng của mạng khác về chi nhánh (rồi bị bỏ, gọi là *black hole*), luật tường lửa viết theo nó thì mở rộng hơn ý định. Cách đúng: hai tuyến `172.16.2.0/23` và `172.16.4.0/23`.

### 8. Kiểm lại bằng Python

```bash
python3 -c "import ipaddress as i; print(i.ip_network('10.10.8.160/27').overlaps(i.ip_network('10.10.8.128/26')))"
# True  → chồng lấn

python3 -c "import ipaddress as i; print(list(i.collapse_addresses([i.ip_network(f'172.16.{k}.0/24') for k in range(2,6)])))"
# [IPv4Network('172.16.2.0/23'), IPv4Network('172.16.4.0/23')]

python3 -c "import ipaddress as i; i.ip_network('10.10.8.200/28')"
# ValueError: 10.10.8.200/28 has host bits set   → sai ranh giới
```

## 🧾 Bảng lệnh tóm tắt

| Lệnh / quy tắc | Ở đâu | Tác dụng |
|---|---|---|
| Xếp lớn → nhỏ, cấp liên tiếp | giấy | Quy trình VLSM |
| Bắt đầu ở bội số của block | giấy | Kiểm ranh giới subnet |
| `/30` = 2 host | giấy | Đường nối router |
| Đếm bit chung | giấy | Tính summary |
| `ip address ...` | router | IOS báo `overlaps with` nếu chồng lấn |
| `show ip route` | router `#` | Thấy `variably subnetted, x subnets, y masks` |
| `overlaps()`, `collapse_addresses()` | Kali `python3` | Kiểm chồng lấn, tính summary |

## ⚠️ Lỗi hay gặp

- **Cấp mạng nhỏ trước**: `/28` ở `.0` xong, `/26` không bắt đầu được ở `.16`, phải nhảy tới `.64`, phí một khoảng lớn.
- **Bắt đầu subnet sai ranh giới**: `10.10.8.200/28` không phải địa chỉ mạng (200 không chia hết cho 16).
- **Quên đường nối router** khi đếm nhu cầu: mỗi đường nối cũng là một subnet.
- **Summary bao cả mạng không phải của mình**: kiểm lại bằng cách liệt kê dải từ đầu tới cuối của summary.
- **Tưởng IOS bắt được mọi chồng lấn**: IOS chỉ so các cổng trên **cùng** router.

## ✅ Tự kiểm tra nhanh

1. Cần 3 mạng: 120, 30, 6 host từ `192.168.50.0/24`. Lập bảng VLSM.
2. `10.10.8.96/26` có phải một subnet hợp lệ không?
3. Gộp `10.1.4.0/24`, `10.1.5.0/24`, `10.1.6.0/24`, `10.1.7.0/24`.
4. Gộp `192.168.10.0/24` và `192.168.11.0/24`.
5. Một đường nối `/30` bắt đầu ở `10.255.255.12`. Hai router lấy IP nào?

<details><summary>Đáp án</summary>

1. 120 → `/25` `192.168.50.0` (.1–.126, bc .127); 30 → `/27` `.128` (.129–.158, bc .159); 6 → `/29` `.160` (.161–.166, bc .167).
2. Không: 96 không chia hết cho 64. Mạng chứa `.96` với `/26` là `10.10.8.64/26`.
3. `10.1.4.0/22` (4, 5, 6, 7 = `000001xx`).
4. `192.168.10.0/23` (10 và 11 khác nhau ở bit cuối).
5. `10.255.255.13` và `10.255.255.14` (broadcast `.15`).

</details>

## 🔗 Tham khảo thêm

- LabEx: *Network+ › Calculate IPv4 Subnets*.
- CCNA 200-301: mục 1.6. RFC 3021 (`/31` trên đường điểm–điểm).

---

➡️ **Tiếp theo:** làm [lab.md](lab.md)
