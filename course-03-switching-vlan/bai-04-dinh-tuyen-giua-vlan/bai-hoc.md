# Bài 4 · Định tuyến giữa các VLAN

> **Course 3: Switching & VLAN** · Mã bài: `c3-b4` · ⏱ ~2,5 giờ · Độ khó: ★★★★☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Giải thích vì sao hai VLAN cần một thiết bị **lớp 3** mới nói chuyện được, và so sánh ba cách làm.
- Cấu hình **router-on-a-stick**: subinterface, `encapsulation dot1Q`, trunk từ switch lên router.
- Cấu hình **switch lớp 3** `3650-24PS`: `ip routing`, **SVI** làm gateway cho từng VLAN, cổng **routed** (`no switchport`).
- Kiểm tra bằng `show ip interface brief`, `show ip route`, `tracert`, và chẩn đoán SVI `down/down`.
- Nhận ra rằng định tuyến giữa VLAN **mở lại** đường đi giữa các phòng, nên cần lọc ở Course 5.

## 🛡️ Vì sao quan trọng với cybersecurity và CCNA

Gateway của mỗi VLAN là **điểm chốt**: mọi lưu lượng giữa các phòng đi qua nó. Đó là nơi đặt ACL ("Kinh doanh không được vào Kế toán"), nơi ghi log, nơi kẻ tấn công muốn chiếm (giả gateway bằng ARP spoofing). Người phân tích sự cố cần biết gói từ VLAN 10 sang VLAN 20 đi qua thiết bị nào, cổng nào, để biết bắt gói ở đâu. Hiểu sai chỗ này thì viết ACL đặt sai thiết bị, sai chiều.

- CCNA mục 2.1 (VLAN và kết nối liên VLAN) và 3.1 (thành phần bảng định tuyến). Đề thi rất hay có cấu hình router-on-a-stick để tìm lỗi.

## 📘 Lý thuyết

### 1. VLAN cần lớp 3

Mỗi VLAN là một subnet (c3-b2). Máy VLAN 10 gửi cho máy VLAN 20 là gửi **sang mạng khác**, nên nó gửi cho **default gateway** (c1-b5). Cần một thiết bị có địa chỉ trong **mọi** VLAN để làm gateway. Ba cách:

| Cách | Cách nối | Ưu | Nhược |
|---|---|---|---|
| Router, mỗi VLAN một cổng | N dây cho N VLAN | Dễ hiểu | Tốn cổng router, không mở rộng được |
| **Router-on-a-stick** (ROAS) | Một trunk lên router, mỗi VLAN một **subinterface** | Rẻ, một cổng | Một dây là nút cổ chai và điểm hỏng duy nhất |
| **Switch lớp 3** | Mỗi VLAN một **SVI** ngay trên switch | Nhanh (định tuyến bằng phần cứng), phổ biến trong doanh nghiệp | Thiết bị đắt hơn |

### 2. Router-on-a-stick

```text
   VLAN 10, 20, 30, 99
  PCs ── SW-Tang1 Gi0/2 ══ trunk ══ G0/0 [R-SaoMai]
                                    ├─ G0/0.10  10.10.10.1  (dot1Q 10)
                                    ├─ G0/0.20  10.10.20.1  (dot1Q 20)
                                    ├─ G0/0.30  10.10.30.1  (dot1Q 30)
                                    └─ G0/0.99  10.10.99.1  (dot1Q 99)
```

Cổng vật lý G0/0 được chia thành nhiều **subinterface** (cổng con) `G0/0.10`, `G0/0.20`... Mỗi subinterface gắn với một VLAN bằng `encapsulation dot1Q` và có IP gateway của VLAN đó.

```text
R-SaoMai(config)# interface g0/0
R-SaoMai(config-if)# no shutdown
R-SaoMai(config-if)# interface g0/0.10
R-SaoMai(config-subif)# description GW-KeToan
R-SaoMai(config-subif)# encapsulation dot1Q 10
R-SaoMai(config-subif)# ip address 10.10.10.1 255.255.255.0
R-SaoMai(config-subif)# interface g0/0.20
R-SaoMai(config-subif)# description GW-KinhDoanh
R-SaoMai(config-subif)# encapsulation dot1Q 20
R-SaoMai(config-subif)# ip address 10.10.20.1 255.255.255.0
```

- **`no shutdown` ở cổng cha** G0/0. Subinterface theo trạng thái cổng cha.
- `encapsulation dot1Q` phải gõ **trước** `ip address`, nếu không IOS báo phải cấu hình encapsulation trước.
- Số subinterface (`.10`) chỉ là tên, đặt trùng số VLAN cho dễ đọc. Số **thật sự** quyết định VLAN là số sau `dot1Q`.
- Phía switch, cổng nối router là **trunk** (c3-b3): `switchport mode trunk`, native 999, allowed 10,20,30,99. Router không nói DTP nên switch phải đặt `trunk` cố định.

Gói từ PC-KT1 (VLAN 10) tới PC-KD1 (VLAN 20): đi lên trunk mang tag 10 → router nhận ở G0/0.10 → tra bảng định tuyến → gửi ra G0/0.20 với tag 20 → xuống trunk → switch gửi tới PC-KD1. Gói đi **lên và xuống cùng một dây**.

### 3. Kiểm tra router-on-a-stick

```text
R-SaoMai# show ip interface brief
Interface              IP-Address      OK? Method Status                Protocol
GigabitEthernet0/0     unassigned      YES unset  up                    up
GigabitEthernet0/0.10  10.10.10.1      YES manual up                    up
GigabitEthernet0/0.20  10.10.20.1      YES manual up                    up
GigabitEthernet0/0.30  10.10.30.1      YES manual up                    up
GigabitEthernet0/0.99  10.10.99.1      YES manual up                    up
```

```text
R-SaoMai# show ip route
...
C        10.10.10.0/24 is directly connected, GigabitEthernet0/0.10
L        10.10.10.1/32 is directly connected, GigabitEthernet0/0.10
C        10.10.20.0/24 is directly connected, GigabitEthernet0/0.20
...
```

Một bẫy hay gặp trong đề thi: subinterface `up/up` nhưng máy vẫn không tới gateway. Kiểm tra số sau `encapsulation dot1Q` có đúng VLAN không, và VLAN đó có nằm trong allowed của trunk phía switch không. `show running-config` (phần các `interface GigabitEthernet0/0.x`) là nơi nhìn nhanh nhất.

### 4. Switch lớp 3: 3650-24PS

Trong Packet Tracer, switch `3650-24PS` **mới kéo ra không có nguồn**: bấm vào switch → tab **Physical** → kéo module **`AC-POWER-SUPPLY`** vào ô nguồn trống. Đèn bật thì mới vào CLI được. Cổng tên `GigabitEthernet1/0/1` → `1/0/24`.

```text
DSW1(config)# ip routing
DSW1(config)# vlan 10
DSW1(config-vlan)# name KeToan
DSW1(config-vlan)# exit
DSW1(config)# interface vlan 10
DSW1(config-if)# description GW-KeToan
DSW1(config-if)# ip address 10.10.10.1 255.255.255.0
DSW1(config-if)# no shutdown
```

- **`ip routing`**: bật định tuyến. Thiếu nó, 3650 chỉ là switch lớp 2 có vài địa chỉ IP, không chuyển gói giữa VLAN.
- **SVI** `interface vlan 10` là gateway của VLAN 10 (ở c3-b1 SVI chỉ dùng để quản trị, giờ nó làm gateway).
- VLAN phải được **tạo trên chính switch lớp 3**, và trunk từ switch truy cập lên phải cho VLAN đó đi qua.

SVI chỉ `up/up` khi đủ ba điều: VLAN tồn tại trong `show vlan brief`; có ít nhất một cổng **đang chạy** trong VLAN đó (cổng access hoặc trunk cho phép VLAN); SVI không bị `shutdown`.

### 5. Cổng routed: `no switchport`

Cổng của switch lớp 3 có thể biến thành **cổng router** thật, không thuộc VLAN nào, dùng để nối lên router biên hoặc switch lõi khác:

```text
DSW1(config)# interface g1/0/24
DSW1(config-if)# no switchport
DSW1(config-if)# ip address 10.255.255.1 255.255.255.252
DSW1(config-if)# no shutdown
```

Đường nối dùng `/30` trong `10.255.255.0/24` như kế hoạch địa chỉ ở c2-b3.

```text
DSW1# show ip route
...
C        10.10.10.0/24 is directly connected, Vlan10
C        10.10.20.0/24 is directly connected, Vlan20
C        10.255.255.0/30 is directly connected, GigabitEthernet1/0/24
```

### 6. Kiểm tra từ PC

```text
C:\>tracert 10.10.20.11
Tracing route to 10.10.20.11 over a maximum of 30 hops:
  1   0 ms   0 ms   0 ms   10.10.10.1
  2   0 ms   0 ms   0 ms   10.10.20.11
Trace complete.
```

Chặng 1 là gateway của VLAN nguồn. Đổi từ router-on-a-stick sang switch lớp 3 mà giữ nguyên IP gateway thì **PC không phải sửa gì**: tracert vẫn y hệt, chỉ thiết bị giữ địa chỉ `.1` là khác.

### 7. Bảo mật: VLAN đã thông nhau

Trước bài này, VLAN 20 không thể chạm vào VLAN 10. Giờ thì được, kể cả tới VLAN 99 quản trị. Chính sách "Kinh doanh không vào Kế toán", "chỉ IT vào VLAN quản trị" phải viết bằng **ACL** trên gateway (c5-b4, c5-b5). Ghi nhớ: **VLAN tách, định tuyến nối, ACL lọc**.

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Ở đâu | Tác dụng |
|---|---|---|
| `interface g0/0.10` | router config | Tạo subinterface |
| `encapsulation dot1Q 10` | subinterface | Gắn subinterface với VLAN 10 |
| `ip address ...` | subinterface / SVI | Gateway của VLAN |
| `switchport mode trunk` | cổng switch nối router | Trunk lên router |
| `ip routing` | switch lớp 3 config | Bật định tuyến |
| `interface vlan 10` | switch lớp 3 | SVI làm gateway |
| `no switchport` | cổng switch lớp 3 | Biến thành cổng routed |
| `show ip interface brief`, `show ip route` | `#` | Kiểm tra subinterface, SVI, mạng `C` |
| `tracert <ip>` | PC | Thấy gói qua gateway |

## ⚠️ Lỗi hay gặp

- **Quên `no shutdown` ở cổng cha G0/0**: mọi subinterface `down`.
- **Sai số `encapsulation dot1Q`**: subinterface vẫn `up/up` nhưng VLAN đó không tới được gateway.
- **Cổng switch nối router để access**: chỉ một VLAN tới router.
- **Quên `ip routing` trên 3650**: ping tới gateway được, sang VLAN khác thì không.
- **3650 không bật**: chưa gắn `AC-POWER-SUPPLY`.
- **SVI `down/down`**: chưa tạo VLAN trên switch lớp 3 hoặc không có cổng nào chạy trong VLAN đó.

## ✅ Tự kiểm tra nhanh

1. Router-on-a-stick: cổng switch nối router phải ở chế độ nào?
2. `interface g0/0.30` có `encapsulation dot1Q 3`. Máy VLAN 30 có tới gateway không?
3. Ba điều kiện để `interface vlan 20` trên 3650 lên `up/up`?
4. `no switchport` làm gì?
5. Đổi từ router-on-a-stick sang 3650 giữ nguyên IP gateway. PC có phải đổi cấu hình không?

<details><summary>Đáp án</summary>

1. Trunk (cố định `switchport mode trunk`), cho phép đủ các VLAN cần định tuyến.
2. Không: khung VLAN 30 mang tag 30, router không có subinterface nào nhận tag 30.
3. VLAN 20 tồn tại; có cổng đang chạy trong VLAN 20; SVI không `shutdown`.
4. Biến cổng switch thành cổng lớp 3 (như cổng router), đặt IP trực tiếp được.
5. Không: gateway vẫn là `.1`, chỉ thiết bị giữ địa chỉ đó thay đổi.

</details>

## 🔗 Tham khảo thêm

- LabEx: chưa có lab tương ứng (LabEx không có khoá Cisco). Tự luyện: xoá cấu hình router và gõ lại ROAS cho 5 VLAN không nhìn tài liệu.
- CCNA 200-301: mục 2.1, 3.1.

---

➡️ **Tiếp theo:** làm [lab.md](lab.md)
