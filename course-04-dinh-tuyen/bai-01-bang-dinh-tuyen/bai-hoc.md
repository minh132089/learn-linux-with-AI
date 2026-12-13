# Bài 1 · Router và bảng định tuyến

> **Course 4: Định tuyến (Routing)** · Mã bài: `c4-b1` · ⏱ ~2 giờ · Độ khó: ★★★☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Đọc từng dòng của `show ip route`: mã nguồn (C, L, S, O, `*`), prefix, `[AD/metric]`, next-hop, cổng ra.
- Giải thích router chọn tuyến theo thứ tự: **longest prefix match** trước, rồi **AD**, rồi **metric**.
- Biết **gateway of last resort** là gì và khi nào gói bị bỏ vì "không có đường".
- Nhận ra lỗi **thiếu tuyến đi** và **thiếu tuyến về** chỉ bằng kết quả `ping`.

## 🛡️ Vì sao quan trọng với cybersecurity và CCNA

Bảng định tuyến quyết định **gói đi qua đâu**, tức là đi qua tường lửa nào, bị ghi log ở đâu, có lọt sang mạng không được phép không. Kẻ tấn công vào được một router chỉ cần thêm một dòng tuyến là kéo được lưu lượng đi vòng qua máy của họ (route hijacking). Khi pentest, xem bảng định tuyến của máy vừa chiếm được (`ip route` trên Linux, `route print` trên Windows) cho biết **mạng nào còn đi tới được** để mở rộng phạm vi (pivoting).

- CCNA mục 3.1 (thành phần bảng định tuyến) và 3.2 (router ra quyết định chuyển gói thế nào).

## 📘 Lý thuyết

### 1. Router làm gì với một gói tin

Bài c1-b6 đã thấy: router bóc khung Ethernet, đọc **IP đích**, tra bảng, rồi bọc khung mới gửi ra cổng khác. Bước "tra bảng" là trọng tâm của cả Course 4:

```text
Gói tới, IP đích 172.16.2.55
  1. Tìm mọi dòng trong bảng có prefix chứa 172.16.2.55
  2. Chọn dòng có prefix DÀI NHẤT (longest prefix match)
  3. Gửi ra cổng / next-hop của dòng đó
  4. Không dòng nào khớp, không có default route → bỏ gói, báo ICMP "unreachable"
```

### 2. Đọc `show ip route`

```text
R-CN1# show ip route
Codes: L - local, C - connected, S - static, R - RIP, M - mobile, B - BGP
       D - EIGRP, EX - EIGRP external, O - OSPF, IA - OSPF inter area
       N1 - OSPF NSSA external type 1, N2 - OSPF NSSA external type 2
       E1 - OSPF external type 1, E2 - OSPF external type 2, E - EGP
       i - IS-IS, L1 - IS-IS level-1, L2 - IS-IS level-2, ia - IS-IS inter area
       * - candidate default, U - per-user static route, o - ODR
       P - periodic downloaded static route

Gateway of last resort is 10.255.255.1 to network 0.0.0.0

     10.0.0.0/8 is variably subnetted, 5 subnets, 3 masks
S       10.10.1.0/24 [1/0] via 10.255.255.1
C       10.255.255.0/30 is directly connected, GigabitEthernet0/0
L       10.255.255.2/32 is directly connected, GigabitEthernet0/0
C       10.255.255.8/30 is directly connected, GigabitEthernet0/2
L       10.255.255.9/32 is directly connected, GigabitEthernet0/2
     172.16.0.0/16 is variably subnetted, 3 subnets, 2 masks
C       172.16.1.0/24 is directly connected, GigabitEthernet0/1
L       172.16.1.1/32 is directly connected, GigabitEthernet0/1
O       172.16.2.0/24 [110/2] via 10.255.255.10, 00:03:12, GigabitEthernet0/2
S*   0.0.0.0/0 [1/0] via 10.255.255.1
```

| Phần | Ví dụ | Nghĩa |
|---|---|---|
| Mã nguồn | `C`, `L`, `S`, `O` | Router biết tuyến này từ đâu: nối trực tiếp, địa chỉ của chính nó, nhập tay, OSPF |
| `*` | `S*` | Ứng viên làm **default route** |
| Prefix | `172.16.2.0/24` | Mạng đích |
| `[110/2]` | `[AD/metric]` | Độ tin cậy của nguồn / "khoảng cách" theo giao thức đó |
| `via 10.255.255.10` | next-hop | Gửi gói cho router hàng xóm có IP này |
| `00:03:12` | tuổi | Học được bao lâu rồi (chỉ có ở tuyến động) |
| `GigabitEthernet0/2` | cổng ra | Gửi ra cổng nào |

Dòng `10.0.0.0/8 is variably subnetted, 5 subnets, 3 masks` chỉ là **tiêu đề nhóm**, không phải tuyến. Nó nói các tuyến bên dưới thuộc khối lớp A `10.0.0.0`, có 5 mạng con với 3 độ dài mask khác nhau (`/24`, `/30`, `/32`).

### 3. Tuyến C và L

- **C (connected)**: mạng của cổng đang `up/up`. Router tự thêm khi bạn `ip address` + `no shutdown` (đã học ở c1-b5).
- **L (local)**: địa chỉ **của chính cổng** đó, luôn `/32`. Gói tới địa chỉ này là gửi cho router, router tự xử lý (trả lời ping, SSH...).
- Cổng `down` thì cả hai dòng biến mất. Đây là nguyên nhân hay gặp của "mất tuyến".

### 4. Longest prefix match

Router không chọn dòng "đầu tiên khớp", mà chọn dòng **cụ thể nhất**. Ví dụ bảng có:

```text
S    10.10.0.0/16  via 10.255.255.1
S    10.10.4.0/22  via 10.255.255.10
O    10.10.5.0/24  via 10.255.255.10
S*   0.0.0.0/0     via 10.255.255.1
```

| IP đích | Các dòng khớp | Chọn | Vì sao |
|---|---|---|---|
| `10.10.5.7` | /16, /22, /24, /0 | `10.10.5.0/24` | /24 dài nhất |
| `10.10.6.1` | /16, /22, /0 | `10.10.4.0/22` | /22 = 10.10.4.0 → 10.10.7.255 |
| `10.10.9.9` | /16, /0 | `10.10.0.0/16` | /22 không chứa 10.10.9.x |
| `8.8.8.8` | chỉ /0 | default | không có gì cụ thể hơn |

Cách kiểm nhanh một dòng có chứa IP không: dùng phép AND với mask (đã học ở c2-b1), hoặc tính dải theo block size.

### 5. AD: khi hai nguồn cùng báo một prefix

**Administrative Distance (AD)** là độ tin cậy của nguồn tuyến, **càng nhỏ càng được tin**. Chỉ dùng khi **cùng prefix, cùng độ dài** đến từ hai nguồn khác nhau.

| Nguồn | AD |
|---|---|
| Connected | 0 |
| Static | 1 |
| eBGP | 20 |
| EIGRP (nội bộ) | 90 |
| OSPF | 110 |
| RIP | 120 |
| EIGRP external | 170 |
| iBGP | 200 |
| Không tin (không bao giờ dùng) | 255 |

Có cả `S 172.16.2.0/24` và `O 172.16.2.0/24` thì static (AD 1) được vào bảng, OSPF chỉ nằm chờ. Nhưng `O 172.16.2.0/25` thì **vẫn thắng** `S 172.16.2.0/24` với gói tới 172.16.2.10: longest match luôn được xét **trước** AD. Bài c4-b2 dùng AD để làm đường dự phòng (floating static).

### 6. Metric: cùng một giao thức, nhiều đường

**Metric** chỉ so sánh **trong cùng một giao thức**: OSPF dùng *cost*, RIP dùng *số hop*. Hai đường OSPF tới cùng prefix, cost bằng nhau thì router dùng **cả hai** (cân bằng tải, ECMP), bảng hiện hai dòng `via` dưới cùng một prefix.

### 7. Gateway of last resort và "không có đường"

- `Gateway of last resort is 10.255.255.1 to network 0.0.0.0`: có default route, gói không khớp gì sẽ đi về đó.
- `Gateway of last resort is not set`: không có default. Gói không khớp bị **bỏ**, router gửi ICMP *Destination unreachable* về máy gửi.

### 8. Tuyến đi và tuyến về

Ping thành công cần **hai chiều**. Router A có đường tới mạng của B chưa đủ: router B cũng phải có đường **về** mạng của A.

```text
PC-CN1 (172.16.1.10) ping 10.255.255.1 (cổng của R-HQ)
  Đi:  PC → R-CN1 → R-HQ        (R-CN1 có tuyến C tới 10.255.255.0/30: ổn)
  Về:  R-HQ → 172.16.1.10 ???   (R-HQ không có tuyến tới 172.16.1.0/24: bỏ)
  Kết quả trên PC: Request timed out.
```

Hai kiểu lỗi trông khác nhau (nối lại bảng đọc lỗi ping ở c1-b6):

| Thấy trên PC | Thường nghĩa là |
|---|---|
| `Reply from <gateway>: Destination host unreachable.` | Router trên **đường đi** không có tuyến tới đích |
| `Request timed out.` | Gói tới nơi nhưng **đường về** hỏng (hoặc máy đích không trả lời) |

### 9. Bảng định tuyến trên Linux (Kali)

```bash
ip route                 # default via 10.0.2.2 dev eth0 ... ; 10.0.2.0/24 dev eth0 proto kernel ...
ip route get 8.8.8.8     # hỏi kernel: gói tới 8.8.8.8 sẽ đi đâu? (longest match giống router)
```

`proto kernel` giống mã `C` của Cisco: mạng nối trực tiếp. `ip route get` là cách nhanh nhất để thử longest match trên máy thật.

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Ở đâu / chế độ | Tác dụng |
|---|---|---|
| `show ip route` | router `#` | Toàn bộ bảng định tuyến |
| `show ip route connected` / `static` / `ospf` | router `#` | Chỉ các tuyến của một nguồn |
| `show ip interface brief` | router `#` | Cổng nào `up/up` (sinh ra tuyến C, L) |
| `ping`, `traceroute` | router `#` | Thử đường đi từ chính router |
| `ip route`, `ip route get <ip>` | Kali | Bảng định tuyến Linux, tra một đích |
| `route print` | Windows | Bảng định tuyến Windows |

## ⚠️ Lỗi hay gặp

- **Chọn dòng theo thứ tự in ra**: router chọn prefix **dài nhất**, không phải dòng nằm trên.
- **Dùng AD để so hai prefix khác độ dài**: AD chỉ phân xử khi prefix **giống hệt**.
- **Coi dòng "is variably subnetted" là một tuyến**: đó chỉ là tiêu đề nhóm.
- **Chỉ thêm tuyến đi**: ping báo `Request timed out`. Luôn kiểm tra router ở đầu kia có tuyến về.
- **Quên rằng cổng down làm mất tuyến C**: tuyến "biến mất" thì xem `show ip interface brief` trước khi nghi gì khác.

## ✅ Tự kiểm tra nhanh

1. Trong `[110/2]`, số nào là AD, số nào là metric?
2. Bảng có `S 10.0.0.0/8` và `O 10.10.1.0/24`. Gói tới `10.10.1.5` đi theo dòng nào?
3. Bảng có `S 172.16.2.0/24` và `O 172.16.2.0/24`. Dòng nào được vào bảng, vì sao?
4. `Gateway of last resort is not set`, gói tới `8.8.8.8`. Router làm gì?
5. PC ping một máy ở xa, nhận `Request timed out`, còn router của PC thì ping được máy đó. Nghi lỗi gì?

<details><summary>Đáp án</summary>

1. 110 là AD (OSPF), 2 là metric (cost).
2. `O 10.10.1.0/24`: prefix dài hơn, xét trước AD.
3. Static (AD 1 < 110). OSPF chỉ thay khi static biến mất.
4. Bỏ gói, gửi ICMP *Destination unreachable* về nguồn.
5. Đường về tới **mạng LAN của PC** bị thiếu: router ping bằng địa chỉ cổng nối (có đường về), còn địa chỉ PC thì không.

</details>

## 🔗 Tham khảo thêm

- LabEx không có khoá Cisco cho phần này. Trên Kali, tự luyện `ip route get` với vài địa chỉ khác nhau.
- CCNA 200-301: mục 3.1, 3.2.

---

➡️ **Tiếp theo:** làm [lab.md](lab.md)
