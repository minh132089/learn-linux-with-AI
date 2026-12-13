# Bài 3 · Trunk 802.1Q

> **Course 3: Switching & VLAN** · Mã bài: `c3-b3` · ⏱ ~2 giờ · Độ khó: ★★★☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Giải thích vì sao cần **trunk** khi VLAN trải trên nhiều switch, và **tag 802.1Q** nằm ở đâu trong khung Ethernet.
- Cấu hình trunk: chế độ trunk, **native VLAN**, danh sách **VLAN được phép**, tắt **DTP**.
- Đọc `show interfaces trunk` và `show interfaces ... switchport`, nhận ra trunk chưa lên hoặc thiếu VLAN.
- Nhận diện lỗi **native VLAN mismatch** qua thông báo CDP.
- Giải thích hai kiểu tấn công **VLAN hopping** (switch spoofing, double tagging) và cách chặn.

## 🛡️ Vì sao quan trọng với cybersecurity và CCNA

Trunk mang **mọi VLAN** trên một sợi dây. Nếu kẻ xấu biến được cổng của mình thành trunk, họ thấy lưu lượng của **tất cả** phòng ban: đó là tấn công *switch spoofing*, lợi dụng cấu hình mặc định của switch Cisco (DTP). Native VLAN để mặc định VLAN 1 mở đường cho *double tagging*. Cấu hình trunk "cho chạy được" thì dễ, cấu hình trunk an toàn là thứ người kiểm tra bảo mật soi kỹ: chế độ cổng, native VLAN, danh sách VLAN được phép.

- CCNA mục 2.2 (cấu hình và kiểm tra kết nối giữa các switch: trunk, 802.1Q, native VLAN). Mục 5.7 có nhắc tấn công VLAN hopping.

## 📘 Lý thuyết

### 1. Vì sao cần trunk

Tầng 1 và tầng 2 của Sao Mai mỗi tầng một switch, phòng nào cũng có máy ở cả hai tầng. Nối mỗi VLAN một dây giữa hai switch thì 4 VLAN tốn 4 dây, 20 VLAN tốn 20 dây. **Trunk** cho **nhiều VLAN chạy chung một dây**:

```text
  PC-KT1 (V10) ┐                                   ┌ PC-KT2 (V10)
  PC-KD1 (V20) ┼ SW-Tang1 Gi0/1 ══ trunk ══ Gi0/1 SW-Tang2 ┼ PC-KD2 (V20)
  PC-IT1 (V30) ┘          (VLAN 10, 20, 30, 99)          └ PC-IT2 (V30)
```

Cổng **access** (c3-b2) thuộc một VLAN, khung đi ra không đánh dấu. Cổng **trunk** thuộc nhiều VLAN, nên mỗi khung phải mang **nhãn (tag)** cho switch bên kia biết nó thuộc VLAN nào.

### 2. Tag 802.1Q

Chuẩn **IEEE 802.1Q** chèn **4 byte** vào khung Ethernet, ngay sau MAC nguồn:

```text
┌──────────┬──────────┬──────────────────────────┬──────┬──────────┬─────┐
│ MAC đích │ MAC nguồn│ Tag 802.1Q (4 byte)      │ Type │ Dữ liệu  │ FCS │
│          │          │ TPID 0x8100 │ PRI│DEI│VID│      │          │     │
└──────────┴──────────┴─────────────┴────┴───┴───┴──────┴──────────┴─────┘
                        16 bit       3   1   12 bit
```

- **TPID = 0x8100**: báo "khung này có tag".
- **PRI** (3 bit): mức ưu tiên (QoS, ví dụ cho thoại).
- **VID** (12 bit): **số VLAN**, 0 tới 4095, nên VLAN tối đa là 4094.
- Chèn tag thì FCS phải tính lại. Tag chỉ tồn tại **trên trunk**: switch gỡ tag trước khi gửi ra cổng access, PC không bao giờ thấy.

(ISL là chuẩn cũ riêng của Cisco, switch 2960 không hỗ trợ.)

### 3. Native VLAN

Trên trunk, **một** VLAN được gửi **không gắn tag**: đó là **native VLAN**, mặc định VLAN 1. Khung không tag đi vào trunk được coi là của native VLAN.

Hai đầu trunk **phải cùng native VLAN**. Lệch nhau thì khung không tag của VLAN này rơi sang VLAN kia. CDP (giao thức Cisco tự giới thiệu với hàng xóm, học kỹ ở c5-b6) phát hiện và báo liên tục:

```text
%CDP-4-NATIVE_VLAN_MISMATCH: Native VLAN mismatch discovered on GigabitEthernet0/1 (999), with SW-Tang2 GigabitEthernet0/1 (1).
```

Thực hành an toàn: đặt native VLAN là một VLAN **không dùng**, không có máy nào (ở Sao Mai là **999**).

### 4. Cấu hình trunk

```text
SW-Tang1(config)# interface gi0/1
SW-Tang1(config-if)# switchport mode trunk
SW-Tang1(config-if)# switchport trunk native vlan 999
SW-Tang1(config-if)# switchport trunk allowed vlan 10,20,30,99
SW-Tang1(config-if)# switchport nonegotiate
```

| Lệnh | Tác dụng |
|---|---|
| `switchport mode trunk` | Cổng luôn là trunk |
| `switchport trunk native vlan 999` | Native VLAN là 999. Làm **cả hai đầu** |
| `switchport trunk allowed vlan 10,20,30,99` | Chỉ cho các VLAN này đi qua. Mặc định là **tất cả** |
| `switchport trunk allowed vlan add 40` / `remove 20` | Thêm / bớt một VLAN mà không gõ lại cả danh sách |
| `switchport nonegotiate` | Tắt DTP, cổng không gửi gói thương lượng |

Cẩn thận: `switchport trunk allowed vlan 40` (không có `add`) **thay** cả danh sách bằng đúng VLAN 40, các VLAN khác mất ngay.

Trên switch lớp 3 (ví dụ `3650` ở bài sau), nếu IOS báo `Command rejected: An interface whose trunk encapsulation is "Auto" can not be configured to "trunk" mode`, gõ `switchport trunk encapsulation dot1q` trước rồi mới `switchport mode trunk`. Switch 2960 không có lệnh này.

### 5. Kiểm tra trunk

```text
SW-Tang1# show interfaces trunk
Port        Mode         Encapsulation  Status        Native vlan
Gig0/1      on           802.1q         trunking      999

Port        Vlans allowed on trunk
Gig0/1      10,20,30,99

Port        Vlans allowed and active in management domain
Gig0/1      10,20,30,99

Port        Vlans in spanning tree forwarding state and not pruned
Gig0/1      10,20,30,99
```

- `Mode on`: trunk cố định. `Status trunking`: đang chạy.
- Một VLAN có trong dòng *allowed* nhưng không có trong *allowed and active*: VLAN đó **chưa được tạo** trên switch này.
- Cổng không xuất hiện trong `show interfaces trunk` nghĩa là nó **không phải trunk**.

### 6. DTP và cấu hình mặc định nguy hiểm

**DTP** (Dynamic Trunking Protocol) là giao thức riêng của Cisco để hai cổng tự thương lượng thành trunk.

| Chế độ | Hành vi |
|---|---|
| `access` | Luôn access |
| `trunk` | Luôn trunk (vẫn gửi DTP nếu chưa `nonegotiate`) |
| `dynamic auto` | Chờ đầu kia rủ. **Mặc định trên 2960** |
| `dynamic desirable` | Chủ động rủ đầu kia làm trunk |

| Đầu A \ Đầu B | auto | desirable | trunk | access |
|---|---|---|---|---|
| **auto** | access | trunk | trunk | access |
| **desirable** | trunk | trunk | trunk | access |

Hai switch 2960 mới nối nhau: auto + auto = **access** (VLAN 1). Đó là lý do VLAN 10 chưa sang được tầng bên kia dù đã có dây.

```text
SW-Tang1# show interfaces gi0/1 switchport
Name: Gig0/1
Switchport: Enabled
Administrative Mode: dynamic auto
Operational Mode: static access
Administrative Trunking Encapsulation: dot1q
Negotiation of Trunking: On
Access Mode VLAN: 1 (default)
Trunking Native Mode VLAN: 1 (default)
```

### 7. VLAN hopping: hai kiểu tấn công

**Switch spoofing**: cổng người dùng để mặc định `dynamic auto`. Kẻ xấu cho máy mình nói DTP "desirable" → cổng thành trunk → máy kẻ xấu nhận được khung của **mọi VLAN**.
Chặn: mọi cổng người dùng `switchport mode access`; cổng trunk `switchport mode trunk` + `switchport nonegotiate`.

**Double tagging**: kẻ xấu ở **native VLAN** gửi khung có **hai tag**: tag ngoài là native VLAN, tag trong là VLAN nạn nhân. Switch đầu tiên thấy tag native, gỡ ra rồi gửi lên trunk **không tag**... nhưng khung vẫn còn tag trong. Switch thứ hai đọc tag trong và đưa khung vào VLAN nạn nhân. Tấn công chỉ đi **một chiều** nhưng đủ để gửi gói độc.
Chặn: native VLAN là VLAN **không dùng** (999), không cổng access nào ở native VLAN.

### 8. Thứ tự làm việc an toàn

1. Tạo VLAN giống nhau trên mọi switch (c3-b2).
2. Cấu hình trunk **cả hai đầu**: mode trunk, native 999, allowed, nonegotiate.
3. Kiểm tra `show interfaces trunk` hai đầu, `show vlan brief`.
4. Ping giữa hai máy cùng VLAN ở hai switch.

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Chế độ | Tác dụng |
|---|---|---|
| `switchport mode trunk` | interface | Cổng luôn là trunk |
| `switchport trunk native vlan <số>` | interface | Đổi native VLAN |
| `switchport trunk allowed vlan <danh sách>` | interface | Giới hạn VLAN đi qua trunk |
| `switchport trunk allowed vlan add/remove <số>` | interface | Thêm, bớt VLAN |
| `switchport nonegotiate` | interface | Tắt DTP |
| `show interfaces trunk` | `#` | Trunk nào đang chạy, native, VLAN được phép |
| `show interfaces gi0/1 switchport` | `#` | Chế độ cấu hình và chế độ thực tế của cổng |
| `show cdp neighbors` | `#` | Switch hàng xóm, cổng nối |

## ⚠️ Lỗi hay gặp

- **Chỉ cấu hình trunk một đầu**, đầu kia để mặc định: vẫn có thể lên trunk nhờ DTP, nhưng native VLAN lệch, CDP báo mismatch.
- **Quên `add`** khi thêm VLAN vào allowed: danh sách cũ bị thay hết.
- **Chưa tạo VLAN trên switch bên kia**: trunk cho qua nhưng switch kia vứt khung vì không có VLAN đó.
- **Cổng người dùng để mặc định `dynamic auto`**: lỗ hổng switch spoofing.
- **Để native VLAN 1 và cho máy dùng VLAN 1**: mở đường cho double tagging.

## ✅ Tự kiểm tra nhanh

1. Tag 802.1Q dài bao nhiêu byte, chứa số VLAN trong bao nhiêu bit?
2. Hai switch 2960 mới tinh nối nhau. Cổng nối thành trunk hay access? Vì sao?
3. `show interfaces trunk` không có dòng nào cho Gi0/1. Nghĩa là gì?
4. Một trunk có allowed `10,20,30,99`. Gõ `switchport trunk allowed vlan 40`. Danh sách mới là gì?
5. Vì sao native VLAN nên là một VLAN không có máy?

<details><summary>Đáp án</summary>

1. 4 byte; VLAN ID 12 bit.
2. Access: cả hai `dynamic auto`, không bên nào chủ động rủ.
3. Gi0/1 không phải trunk (đang là access, hoặc cổng down).
4. Chỉ còn `40`. Phải dùng `allowed vlan add 40`.
5. Chống double tagging: kẻ xấu phải ở trong native VLAN mới gửi được khung hai tag; native VLAN không có cổng access thì không ai ở đó.

</details>

## 🔗 Tham khảo thêm

- LabEx: *Network+ › Create VLAN Interfaces* (tạo cổng VLAN có tag 802.1Q trên Linux).
- CCNA 200-301: mục 2.2, 5.7.

---

➡️ **Tiếp theo:** làm [lab.md](lab.md)
