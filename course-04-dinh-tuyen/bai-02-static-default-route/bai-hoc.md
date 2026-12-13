# Bài 2 · Static route và default route

> **Course 4: Định tuyến (Routing)** · Mã bài: `c4-b2` · ⏱ ~2,5 giờ · Độ khó: ★★★☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Viết **static route** kiểu next-hop, kiểu exit interface và kiểu đầy đủ, biết khi nào dùng kiểu nào.
- Viết **default route** `0.0.0.0/0` cho router ở rìa mạng.
- Dùng **tuyến tổng hợp** (summary) để giảm số dòng cần gõ.
- Làm **floating static**: đường dự phòng tự bật khi đường chính hỏng, nhờ AD.
- Luôn kiểm tra **tuyến về** và chứng minh đường đi bằng `tracert`.

## 🛡️ Vì sao quan trọng với cybersecurity và CCNA

Static route là thứ **bạn kiểm soát hoàn toàn**: không có gói quảng bá nào để kẻ xấu giả mạo, không ai "dạy" router đường lạ. Vì vậy mạng nhỏ, đường ra Internet và các vùng nhạy cảm (DMZ, mạng quản trị) hay dùng static. Mặt trái: sai một dòng là lưu lượng đi lạc, và không tự sửa khi đường hỏng. Người kiểm tra bảo mật đọc static route để biết **mạng nào đi tới được mạng nào**, có "lối tắt" nào vượt qua tường lửa không.

- CCNA mục 3.3 (cấu hình và kiểm tra static IPv4: default, network, host, floating static).

## 📘 Lý thuyết

### 1. Cú pháp `ip route`

```text
ip route <mạng đích> <mask> <next-hop hoặc cổng ra> [AD]
```

Ba kiểu viết, cùng đưa R-CN1 tới LAN trụ sở `10.10.1.0/24`:

```text
R-CN1(config)# ip route 10.10.1.0 255.255.255.0 10.255.255.1                       ← next-hop
R-CN1(config)# ip route 10.10.1.0 255.255.255.0 GigabitEthernet0/0                 ← exit interface
R-CN1(config)# ip route 10.10.1.0 255.255.255.0 GigabitEthernet0/0 10.255.255.1    ← đầy đủ
```

| Kiểu | Trong bảng | Ghi chú |
|---|---|---|
| Next-hop | `S 10.10.1.0/24 [1/0] via 10.255.255.1` | Router tra tiếp xem `10.255.255.1` ra cổng nào (tra **đệ quy**). Hay dùng nhất |
| Exit interface | `S 10.10.1.0/24 is directly connected, GigabitEthernet0/0` | Hợp với đường serial điểm–điểm. Trên Ethernet, router phải hỏi ARP cho **từng IP đích**, tốn tài nguyên |
| Đầy đủ | `S 10.10.1.0/24 [1/0] via 10.255.255.1, GigabitEthernet0/0` | Chắc chắn nhất trên Ethernet |

Next-hop phải nằm trong một mạng **nối trực tiếp**. Next-hop không tới được (cổng down, gõ nhầm IP ở mạng khác) thì tuyến **không vào bảng**, dù vẫn nằm trong running-config.

### 2. Default route

```text
R-HQ(config)# ip route 0.0.0.0 0.0.0.0 198.51.100.1
```

`0.0.0.0/0` khớp **mọi** địa chỉ nhưng là prefix ngắn nhất, nên chỉ dùng khi không có dòng nào cụ thể hơn (longest match, đã học ở c4-b1). Bảng hiện `S* 0.0.0.0/0` và `Gateway of last resort is 198.51.100.1`.

Khi nào dùng: router **chi nhánh** chỉ có một lối ra (mọi thứ không phải LAN của mình thì gửi về trụ sở), router **biên** gửi mọi thứ lạ ra ISP. Một dòng default thay được hàng trăm dòng cụ thể.

### 3. Host route và tuyến tổng hợp

- **Host route** `/32`: tuyến cho đúng một máy, ví dụ `ip route 10.10.1.50 255.255.255.255 10.255.255.1`.
- **Summary**: gộp nhiều mạng liên tiếp thành một dòng (đã tính ở c2-b3). ISP không cần biết từng chi nhánh của Sao Mai:

```text
R-ISP(config)# ip route 172.16.0.0 255.255.0.0 198.51.100.2     ← gộp 172.16.1.0/24, 172.16.2.0/24...
R-ISP(config)# ip route 10.0.0.0 255.0.0.0 198.51.100.2         ← gộp mọi mạng 10.x của Sao Mai
```

> Ngoài đời ISP **không** định tuyến địa chỉ private (RFC 1918, c2-b4) trên Internet. Trong Course 4 ta tạm cho R-ISP biết đường về để học định tuyến; Course 5 sẽ dùng NAT đúng cách.

### 4. Tuyến về: luôn nghĩ hai chiều

Mỗi tuyến đi cần một tuyến về ở router đầu kia. Lập bảng trước khi gõ:

| Router | Cần tới | Đã có? |
|---|---|---|
| R-CN1 | LAN trụ sở, LAN CN2, Internet | Một default về R-HQ + một tuyến tới CN2 |
| R-HQ | LAN CN1, LAN CN2, Internet | Hai tuyến tới CN1, CN2 + default ra ISP |
| R-ISP | Mọi mạng của Sao Mai | Tuyến tổng hợp về R-HQ |

### 5. Floating static: đường dự phòng

Static mặc định có AD 1. Thêm số AD ở cuối lệnh để tạo tuyến **nổi** (floating): nó nằm chờ trong config, chỉ vào bảng khi tuyến AD nhỏ hơn **cùng prefix** biến mất.

```text
R-CN1(config)# ip route 0.0.0.0 0.0.0.0 10.255.255.1            ← chính, AD 1, qua R-HQ
R-CN1(config)# ip route 0.0.0.0 0.0.0.0 10.255.255.10 200       ← dự phòng, AD 200, vòng qua R-CN2
```

Bình thường:

```text
S*   0.0.0.0/0 [1/0] via 10.255.255.1
```

Dây R-CN1 ↔ R-HQ đứt → cổng G0/0 down → mất tuyến C `10.255.255.0/30` → next-hop `10.255.255.1` không tới được → tuyến chính rời bảng → tuyến dự phòng vào:

```text
S*   0.0.0.0/0 [200/0] via 10.255.255.10
```

Hai điều kiện để floating chạy đúng:

1. AD của tuyến dự phòng **lớn hơn** tuyến chính (và lớn hơn AD của giao thức động nếu tuyến chính học từ OSPF: dùng số > 110).
2. Router **ở đầu kia** cũng phải có đường về theo hướng dự phòng, nếu không gói đi được mà không về được.

> Giới hạn: floating chỉ chuyển khi **cổng down**. Nếu dây vẫn sáng nhưng router bên kia treo, tuyến chính vẫn ở trong bảng và gói rơi xuống hố. Giao thức động (OSPF, bài c4-b3) phát hiện được vì nó gửi hello liên tục.

### 6. Kiểm tra

```text
R-CN1# show ip route static
S*   0.0.0.0/0 [1/0] via 10.255.255.1
     172.16.0.0/16 is variably subnetted, 3 subnets, 2 masks
S       172.16.2.0/24 [1/0] via 10.255.255.10

R-CN1# show running-config | include ip route
ip route 0.0.0.0 0.0.0.0 10.255.255.1
ip route 0.0.0.0 0.0.0.0 10.255.255.10 200
ip route 172.16.2.0 255.255.255.0 10.255.255.10
```

So sánh hai lệnh: running-config có **ba** dòng, bảng chỉ có **hai**. Tuyến AD 200 đang "nổi", chờ.

Từ PC, `tracert` cho thấy đường thật sự:

```text
C:\>tracert 203.0.113.1
  1   0 ms   0 ms   0 ms   172.16.1.1
  2   0 ms   0 ms   0 ms   10.255.255.1
  3   0 ms   0 ms   0 ms   203.0.113.1
Trace complete.
```

Xoá một tuyến: gõ lại y hệt với `no` phía trước, ví dụ `no ip route 0.0.0.0 0.0.0.0 10.255.255.10 200`.

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Chế độ | Tác dụng |
|---|---|---|
| `ip route <mạng> <mask> <next-hop>` | config | Static kiểu next-hop |
| `ip route <mạng> <mask> <cổng> <next-hop>` | config | Static kiểu đầy đủ |
| `ip route 0.0.0.0 0.0.0.0 <next-hop>` | config | Default route |
| `ip route <mạng> <mask> <next-hop> 200` | config | Floating static (AD 200) |
| `no ip route ...` | config | Xoá tuyến (gõ lại y hệt) |
| `show ip route static` | `#` | Chỉ xem tuyến tĩnh đang dùng |
| `show running-config \| include ip route` | `#` | Mọi tuyến đã gõ, kể cả tuyến đang nổi |
| `tracert <ip>` / `traceroute <ip>` | PC / router | Xem từng chặng |

## ⚠️ Lỗi hay gặp

- **Quên tuyến về**: ping `Request timed out` dù router mình có tuyến. Kiểm tra router đầu kia.
- **Gõ nhầm mask** (`255.255.255.0` thành `255.255.0.0`): tuyến vẫn vào bảng nhưng sai phạm vi, có thể nuốt lưu lượng của mạng khác.
- **Next-hop là IP của chính mình** hoặc IP không thuộc mạng nối trực tiếp: tuyến không vào bảng.
- **Floating có AD bằng hoặc nhỏ hơn tuyến chính**: hai tuyến cùng AD thì router cân bằng tải qua cả hai, không còn là dự phòng.
- **Tưởng floating đã hỏng vì không thấy trong `show ip route`**: bình thường nó không có ở đó. Xem trong running-config.
- **Tạo vòng lặp**: hai router trỏ default vào nhau. `tracert` thấy hai địa chỉ lặp lại cho tới hết TTL.

## ✅ Tự kiểm tra nhanh

1. Viết default route cho R-CN2 trỏ về R-HQ (`10.255.255.5`).
2. Vì sao static kiểu exit interface trên cổng Ethernet không được khuyên dùng?
3. R-HQ có tuyến chính `S 172.16.1.0/24 [1/0]` và floating AD 200. Muốn floating làm dự phòng cho tuyến OSPF thay vì tuyến static, chọn AD thế nào?
4. Dây chính vẫn sáng nhưng R-HQ bị treo. Floating static có chuyển không?

<details><summary>Đáp án</summary>

1. `ip route 0.0.0.0 0.0.0.0 10.255.255.5`
2. Router coi mọi đích là nối trực tiếp, phải ARP cho từng IP đích; nếu đầu kia không bật proxy ARP thì không chạy.
3. Lớn hơn 110 (AD của OSPF), ví dụ 130 hoặc 200.
4. Không: cổng vẫn up nên tuyến chính vẫn trong bảng. Cần giao thức động hoặc cơ chế theo dõi (IP SLA, ngoài phạm vi bài).

</details>

## 🔗 Tham khảo thêm

- LabEx: *Network+ › Test IP Subnet Connectivity* (kiểm tra kết nối giữa các mạng con bằng `ping`, `ip route` trên Linux).
- CCNA 200-301: mục 3.3.

---

➡️ **Tiếp theo:** làm [lab.md](lab.md)
