# Bài 2 · VLAN

> **Course 3: Switching & VLAN** · Mã bài: `c3-b2` · ⏱ ~2 giờ · Độ khó: ★★☆☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Giải thích **VLAN** là gì, vì sao mỗi VLAN là một miền quảng bá và một subnet riêng.
- Tạo VLAN, đặt tên, gán cổng **access** cho từng phòng ban, kể cả gán cả dải cổng một lần.
- Đọc `show vlan brief` và `show interfaces ... switchport` để biết cổng nào thuộc VLAN nào.
- Chuyển địa chỉ quản trị của switch sang **VLAN 99** riêng, đưa cổng không dùng vào VLAN **999**.
- Chứng minh hai máy khác VLAN không nói chuyện được, kể cả khi đặt IP cùng mạng.

## 🛡️ Vì sao quan trọng với cybersecurity và CCNA

VLAN là công cụ **phân đoạn** rẻ nhất: cùng một switch nhưng máy kế toán và máy khách nằm ở hai mạng tách biệt. Các tấn công dựa vào broadcast như ARP spoofing (c1-b6) chỉ chạy được **trong một VLAN**, nên VLAN nhỏ thì vùng ảnh hưởng nhỏ. Nhưng VLAN **không phải tường lửa**: khi đã có định tuyến giữa các VLAN (c3-b4), phải lọc bằng ACL (Course 5). Cấu hình mặc định để mọi cổng ở VLAN 1 là một điểm bị đánh dấu đỏ trong mọi bài kiểm tra bảo mật switch.

- CCNA mục 2.1 (cấu hình và kiểm tra VLAN trải trên nhiều switch: cổng access cho data và voice, VLAN mặc định).

## 📘 Lý thuyết

### 1. Vấn đề: một switch, một miền quảng bá

Ở c1-b4 bạn đã thấy: mọi máy cắm vào các switch nối nhau là **một miền quảng bá**. Muốn tách phòng Kế toán khỏi phòng Kinh doanh, cách cũ là mua thêm switch và router. **VLAN** (Virtual LAN) chia **một switch vật lý thành nhiều switch logic**:

```text
                SW-Tang1 (một switch thật)
   ┌────────── VLAN 10 ──────────┐  ┌───────── VLAN 20 ─────────┐
   Fa0/1 PC-KT1   Fa0/2 PC-KT2      Fa0/6 PC-KD1   Fa0/7 PC-KD2
   10.10.10.0/24                    10.10.20.0/24
```

- Khung broadcast từ VLAN 10 **chỉ đi tới các cổng VLAN 10**.
- Switch giữ **bảng MAC riêng** cho từng VLAN (cột `Vlan` trong `show mac address-table`, c1-b4).
- Mỗi VLAN dùng **một subnet IP riêng**. Muốn đi giữa các VLAN phải qua thiết bị lớp 3 (c3-b4).

### 2. Số hiệu VLAN

| Dải | Ghi chú |
|---|---|
| 1 | VLAN mặc định. Mọi cổng ban đầu thuộc VLAN 1. **Không xoá, không đổi tên được** |
| 2 – 1001 | Dải thường, dùng cho phòng ban |
| 1002 – 1005 | Dành cho công nghệ cũ (FDDI, Token Ring), không dùng, không xoá được |
| 1006 – 4094 | Dải mở rộng |

Thông tin VLAN 1–1005 trên 2960 lưu trong file `vlan.dat` ở bộ nhớ flash, **không** hiện trong `show running-config`. Kiểm tra VLAN luôn bằng `show vlan brief`.

### 3. Tạo VLAN và đặt tên

```text
SW-Tang1(config)# vlan 10
SW-Tang1(config-vlan)# name KeToan
SW-Tang1(config-vlan)# vlan 20
SW-Tang1(config-vlan)# name KinhDoanh
SW-Tang1(config-vlan)# vlan 30
SW-Tang1(config-vlan)# name IT
SW-Tang1(config-vlan)# exit
```

Tên VLAN viết **liền, không dấu**. Tên giúp người đọc cấu hình hiểu ngay VLAN dùng cho ai.

### 4. Gán cổng access

Cổng **access** thuộc đúng **một** VLAN dữ liệu, máy cắm vào không biết gì về VLAN.

```text
SW-Tang1(config)# interface fa0/1
SW-Tang1(config-if)# switchport mode access
SW-Tang1(config-if)# switchport access vlan 10
SW-Tang1(config-if)# exit
SW-Tang1(config)# interface range fa0/6 - 10
SW-Tang1(config-if-range)# switchport mode access
SW-Tang1(config-if-range)# switchport access vlan 20
```

- `switchport mode access`: khoá cổng ở chế độ access, **không** cho thương lượng thành trunk (vì sao quan trọng: c3-b3).
- `interface range fa0/6 - 10`: cấu hình 5 cổng một lần. Có dấu cách quanh dấu `-`.
- Gán cổng vào VLAN chưa tạo, switch tự tạo VLAN đó (`% Access VLAN does not exist. Creating vlan 40`), nhưng không có tên. Nên tạo VLAN trước.

### 5. Đọc `show vlan brief`

```text
SW-Tang1# show vlan brief

VLAN Name                             Status    Ports
---- -------------------------------- --------- -------------------------------
1    default                          active    Gig0/1, Gig0/2
10   KeToan                           active    Fa0/1, Fa0/2, Fa0/3, Fa0/4, Fa0/5
20   KinhDoanh                        active    Fa0/6, Fa0/7, Fa0/8, Fa0/9, Fa0/10
30   IT                               active    Fa0/11, Fa0/12, Fa0/13, Fa0/14, Fa0/15
99   QuanTri                          active    Fa0/24
999  BLACKHOLE                        active    Fa0/16, Fa0/17, Fa0/18, Fa0/19
                                                Fa0/20, Fa0/21, Fa0/22, Fa0/23
1002 fddi-default                     act/unsup 
1003 token-ring-default               act/unsup 
1004 fddinet-default                  act/unsup 
1005 trnet-default                    act/unsup 
```

Xem chi tiết một cổng:

```text
SW-Tang1# show interfaces fa0/1 switchport
Name: Fa0/1
Switchport: Enabled
Administrative Mode: static access
Operational Mode: static access
...
Access Mode VLAN: 10 (KeToan)
```

### 6. Các loại VLAN

| Loại | Dùng cho | Ở Sao Mai |
|---|---|---|
| VLAN dữ liệu | Máy người dùng | 10, 20, 30 |
| VLAN quản trị | Địa chỉ SVI để SSH vào switch | 99 |
| VLAN thoại (voice) | Điện thoại IP, ưu tiên chất lượng: `switchport voice vlan 150` trên cổng access | (chưa dùng) |
| Native VLAN | Lưu lượng không gắn tag trên trunk (c3-b3) | 999 |
| VLAN "hố đen" | Nơi nhốt cổng không dùng, không có gì sống trong đó | 999 |

### 7. VLAN quản trị riêng

Bài c3-b1 đặt IP quản trị trên `interface vlan 1`. Nhưng VLAN 1 là nơi mọi cổng chưa cấu hình rơi vào: ai cắm vào một cổng trống cũng chung mạng với địa chỉ quản trị. Chuyển sang VLAN 99:

```text
SW-Tang1(config)# vlan 99
SW-Tang1(config-vlan)# name QuanTri
SW-Tang1(config-vlan)# interface vlan 99
SW-Tang1(config-if)# ip address 10.10.99.2 255.255.255.0
SW-Tang1(config-if)# no shutdown
SW-Tang1(config-if)# interface vlan 1
SW-Tang1(config-if)# no ip address
SW-Tang1(config-if)# shutdown
SW-Tang1(config-if)# exit
SW-Tang1(config)# interface fa0/24
SW-Tang1(config-if)# switchport mode access
SW-Tang1(config-if)# switchport access vlan 99
```

`interface vlan 99` chỉ lên `up/up` khi VLAN 99 tồn tại **và** có ít nhất một cổng đang chạy trong VLAN 99 (ở đây là Fa0/24 nối PC-Admin).

### 8. Cổng không dùng: nhốt vào VLAN 999

```text
SW-Tang1(config)# vlan 999
SW-Tang1(config-vlan)# name BLACKHOLE
SW-Tang1(config-vlan)# interface range fa0/16 - 23
SW-Tang1(config-if-range)# switchport mode access
SW-Tang1(config-if-range)# switchport access vlan 999
SW-Tang1(config-if-range)# shutdown
```

Ai lén cắm máy vào cổng trống: cổng đã tắt; có bật lên thì cũng rơi vào VLAN 999, không có gateway, không có ai để nói chuyện. Bài c3-b6 sẽ thêm port-security.

### 9. Xoá VLAN: cẩn thận

`no vlan 20` xoá VLAN, nhưng các cổng đang gán VLAN 20 **không tự về VLAN 1**: chúng thành **không hoạt động** (biến mất khỏi `show vlan brief`) cho tới khi bạn gán lại hoặc tạo lại VLAN 20. Xoá trước, chuyển cổng sau là cả phòng mất mạng.

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Chế độ | Tác dụng |
|---|---|---|
| `vlan <số>` → `name <tên>` | config | Tạo VLAN, đặt tên |
| `interface range fa0/1 - 5` | config | Cấu hình nhiều cổng một lần |
| `switchport mode access` | interface | Khoá cổng ở chế độ access |
| `switchport access vlan <số>` | interface | Gán cổng vào VLAN |
| `interface vlan 99` → `ip address` | config | SVI quản trị ở VLAN 99 |
| `show vlan brief` | `#` | VLAN và cổng của từng VLAN |
| `show interfaces fa0/1 switchport` | `#` | Chế độ và VLAN của một cổng |
| `show mac address-table` | `#` | MAC học được, theo từng VLAN |

## ⚠️ Lỗi hay gặp

- **Gán nhầm cổng**: PC cắm Fa0/2 nhưng bạn cấu hình Fa0/12. Luôn đối chiếu `show vlan brief` với sơ đồ.
- **Đặt IP sai subnet cho VLAN**: PC trong VLAN 20 mà đặt `10.10.10.x` thì không nói chuyện được với ai.
- **SVI `vlan 99` cứ `down/down`**: chưa tạo VLAN 99, hoặc chưa có cổng nào đang chạy trong VLAN 99.
- **Tìm VLAN trong `show running-config`**: không thấy là bình thường, dùng `show vlan brief`.
- **Xoá VLAN khi còn cổng**: các cổng thành không hoạt động.

## ✅ Tự kiểm tra nhanh

1. Switch có 3 VLAN có máy. Có bao nhiêu miền quảng bá?
2. PC-A ở VLAN 10, PC-B ở VLAN 20, cả hai đặt IP `10.10.10.x/24`. Ping được không?
3. Lệnh nào cho thấy Fa0/7 thuộc VLAN nào?
4. Vì sao không nên để địa chỉ quản trị ở VLAN 1?
5. Gõ `no vlan 30` khi Fa0/11–15 đang ở VLAN 30. Chuyện gì xảy ra với máy phòng IT?

<details><summary>Đáp án</summary>

1. 3 (mỗi VLAN một miền quảng bá).
2. Không: hai VLAN tách nhau ở lớp 2, khung không đi qua được, dù IP trông cùng mạng.
3. `show vlan brief` hoặc `show interfaces fa0/7 switchport`.
4. Mọi cổng chưa cấu hình đều ở VLAN 1: ai cắm vào cổng trống cũng vào chung mạng với địa chỉ quản trị.
5. Các cổng thành không hoạt động, máy phòng IT mất mạng cho tới khi tạo lại VLAN 30 hoặc gán cổng sang VLAN khác.

</details>

## 🔗 Tham khảo thêm

- LabEx: *Network+ › Create VLAN Interfaces* (VLAN trên Linux, cùng nguyên lý tag 802.1Q ở bài sau).
- CCNA 200-301: mục 2.1.

---

➡️ **Tiếp theo:** làm [lab.md](lab.md)
