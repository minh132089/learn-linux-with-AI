# Lab c3-b2 · Ba phòng, một switch

> 📖 Lý thuyết của bài: [bai-hoc.md](bai-hoc.md) · Làm trong **Cisco Packet Tracer** · Nộp bài vào `bai-lam/c3-b2/`

> **Tình huống:** Tầng 1 của Sao Mai có Kế toán, Kinh doanh và IT ngồi chung, tất cả cắm vào **một** switch. Sau vụ một máy kinh doanh nhiễm mã độc quét khắp mạng, giám đốc yêu cầu tách ba phòng ra ba mạng riêng mà **không mua thêm switch**. Xong việc được một ngày, chị Lan bên Kế toán báo máy của chị "tự nhiên không thấy máy chị Hoa nữa"...

## Sơ đồ

```text
                          SW-Tang1 (2960)
   Fa0/1    Fa0/2         Fa0/6    Fa0/7        Fa0/11        Fa0/24
     │        │             │        │             │             │
  PC-KT1   PC-KT2        PC-KD1   PC-KD2        PC-IT1       PC-Admin
  └── VLAN 10 ──┘        └── VLAN 20 ──┘        VLAN 30       VLAN 99
```

| VLAN | Tên | Cổng | Mạng |
|---|---|---|---|
| 10 | `KeToan` | Fa0/1 – Fa0/5 | 10.10.10.0/24 |
| 20 | `KinhDoanh` | Fa0/6 – Fa0/10 | 10.10.20.0/24 |
| 30 | `IT` | Fa0/11 – Fa0/15 | 10.10.30.0/24 |
| 99 | `QuanTri` | Fa0/24 | 10.10.99.0/24 |
| 999 | `BLACKHOLE` | Fa0/16 – Fa0/23 (tắt) | không dùng |

| Thiết bị | IPv4 | Mask | Gateway |
|---|---|---|---|
| PC-KT1 / PC-KT2 | 10.10.10.11 / .12 | 255.255.255.0 | 10.10.10.1 |
| PC-KD1 / PC-KD2 | 10.10.20.11 / .12 | 255.255.255.0 | 10.10.20.1 |
| PC-IT1 | 10.10.30.11 | 255.255.255.0 | 10.10.30.1 |
| PC-Admin | 10.10.99.10 | 255.255.255.0 | 10.10.99.1 |
| SW-Tang1 (SVI Vlan99) | 10.10.99.2 | 255.255.255.0 | 10.10.99.1 |

Chưa có router: các gateway `.1` chưa tồn tại (bài c3-b4 mới thêm). Gi0/1, Gi0/2 để nguyên, bài sau dùng làm trunk.

## Chuẩn bị

Tạo file mới, lưu `bai-lam/c3-b2/mang.pkt`. Dùng dây *Copper Straight-Through* và chọn **đúng cổng** như sơ đồ.

## Nhiệm vụ

### Nhiệm vụ 1: Dựng mạng và cấu hình nền

Dựng sơ đồ, đổi tên thiết bị, đặt IP cho 6 PC. Trên SW-Tang1: hostname, `enable secret`, mật khẩu console (như c1-b3).

### Nhiệm vụ 2: Tạo VLAN và gán cổng

Tạo 5 VLAN với đúng tên trong bảng. Gán cổng access theo bảng, cổng Fa0/16–23 vào VLAN 999 và **tắt**. Copy `show vlan brief` vào `SW-vlan.txt`.

<details><summary>💡 Gợi ý 1</summary>Đừng cấu hình từng cổng một: có lệnh chọn cả dải cổng.</details>
<details><summary>💡 Gợi ý 2</summary>Mỗi cổng access nên có hai lệnh: một lệnh khoá chế độ access, một lệnh chọn VLAN.</details>

### Nhiệm vụ 3: VLAN quản trị

1. Chuyển địa chỉ quản trị của switch sang `interface vlan 99` theo bảng, thêm default gateway. Gỡ địa chỉ và tắt `interface vlan 1`.
2. Bật SSH như lab c3-b1 (domain `saomai.local`, tài khoản `admin`, khoá 1024, SSH v2, VTY chỉ SSH).
3. Từ PC-Admin: ping `10.10.99.2`, rồi `ssh -l admin 10.10.99.2`, đăng nhập, gõ `show vlan brief`, thoát. Copy cả hai vào `ssh.txt`.

<details><summary>💡 Gợi ý</summary>SVI 99 vẫn <code>down</code>: VLAN 99 đã có chưa, PC-Admin đã cắm đúng Fa0/24 chưa, Fa0/24 đã ở VLAN 99 chưa?</details>

### Nhiệm vụ 4: Cùng VLAN và khác VLAN

1. Ping và copy toàn bộ vào `ping.txt`: PC-KT1 → PC-KT2; PC-KD1 → PC-KD2; PC-KT1 → PC-KD1.
2. Ngay sau đó, trên switch: `show mac address-table`. Copy vào `SW-mac.txt`.

### Nhiệm vụ 5: IP cùng mạng mà khác VLAN

Đổi **tạm** IP của PC-KD1 thành `10.10.10.21/24` (mạng của Kế toán), nhưng vẫn cắm Fa0/6 (VLAN 20). Từ PC-KD1 ping PC-KT1. Copy vào `ping-cung-subnet.txt`. Sau đó trả PC-KD1 về `10.10.20.11`.

### Nhiệm vụ 6: Máy chị Hoa biến mất

1. Giả lập lỗi của một kỹ thuật viên: gán cổng **Fa0/2** vào VLAN 20.
2. Từ PC-KT1 ping PC-KT2. Copy vào `loi-vlan.txt`.
3. Tìm lỗi bằng lệnh `show` (không nhìn lại bước 1). Copy output giúp bạn tìm ra lỗi vào `loi-vlan.txt`.
4. Sửa lại, ping PC-KT1 → PC-KT2 thành công. Thêm vào cuối file, kèm dòng `--- sau khi sửa ---`.

### Nhiệm vụ 7: Lưu và nộp cấu hình

Lưu cấu hình. Copy `show running-config` vào `SW-run.txt`.

### Nhiệm vụ 8: Trả lời câu hỏi

Tạo `bai-lam/c3-b2/cau-hoi.md`:

1. Nhiệm vụ 5: PC-KD1 và PC-KT1 có IP cùng mạng, vì sao vẫn không ping được? Gói ARP của PC-KD1 đi tới đâu?
2. Trong `SW-mac.txt`, cột `Vlan` cho biết gì? Vì sao switch phải tách bảng MAC theo VLAN?
3. Nhiệm vụ 6: bạn tìm ra lỗi bằng lệnh nào, dòng nào? Ngoài đời làm gì để tránh lỗi gán nhầm cổng?
4. Vì sao chuyển quản trị sang VLAN 99 và tắt `interface vlan 1`? Vì sao cổng không dùng vừa cho vào VLAN 999 vừa `shutdown`?
5. Giám đốc hỏi: "Tách VLAN rồi thì máy kinh doanh nhiễm mã độc có còn tấn công được máy kế toán không?" Trả lời ngắn, nói rõ khi nào VLAN không còn đủ.

## 🏆 Thử thách thêm (không chấm điểm)

1. Gõ `no vlan 30` rồi `show vlan brief`. Fa0/11 đi đâu? Tạo lại VLAN 30 và xem Fa0/11 có tự quay về không.
2. Cấu hình Fa0/5 làm cổng cho điện thoại IP: data VLAN 10, `switchport voice vlan 150`. Xem `show interfaces fa0/5 switchport`.

## 📤 Nộp bài

Trong `bai-lam/c3-b2/`:

| File | Nội dung |
|---|---|
| `mang.pkt` | File Packet Tracer (đã sửa Fa0/2) |
| `SW-vlan.txt` | `show vlan brief` sau nhiệm vụ 2 |
| `ssh.txt` | Ping và SSH từ PC-Admin vào VLAN 99 |
| `ping.txt`, `SW-mac.txt` | Ping cùng/khác VLAN và bảng MAC |
| `ping-cung-subnet.txt` | Ping khi IP cùng mạng nhưng khác VLAN |
| `loi-vlan.txt` | Ping lỗi, output tìm lỗi, ping sau khi sửa |
| `SW-run.txt` | `show running-config` cuối cùng |
| `cau-hoi.md` | Trả lời 5 câu |

## ✅ Tiêu chí chấm

| # | Tiêu chí | Bằng chứng | Điểm |
|---|---|---|---|
| 1 | Đủ VLAN 10 `KeToan`, 20 `KinhDoanh`, 30 `IT`, 99 `QuanTri`, 999 `BLACKHOLE`; cổng đúng dải: Fa0/1–5, 6–10, 11–15, Fa0/24, Fa0/16–23 | `SW-vlan.txt` | 20 |
| 2 | Cổng dùng có `switchport mode access`; Fa0/16–23 có `shutdown`; `interface Vlan99` có `10.10.99.2`; `interface Vlan1` không IP và `shutdown`; có `ip default-gateway 10.10.99.1` | `SW-run.txt` | 15 |
| 3 | PC-Admin ping được `10.10.99.2` và SSH vào được tới dấu nhắc của SW-Tang1 | `ssh.txt` | 10 |
| 4 | Ping cùng VLAN thành công (KT1→KT2, KD1→KD2), khác VLAN thất bại (KT1→KD1) | `ping.txt` | 10 |
| 5 | Bảng MAC có mục ở cả VLAN 10 và VLAN 20, đúng cổng | `SW-mac.txt` | 5 |
| 6 | Ping PC-KD1 (`10.10.10.21`, VLAN 20) → PC-KT1 thất bại | `ping-cung-subnet.txt` | 10 |
| 7 | Có ping lỗi; có output `show vlan brief` hoặc `show interfaces fa0/2 switchport` thấy Fa0/2 ở VLAN 20; ping thành công sau khi sửa | `loi-vlan.txt` | 15 |
| 8 | Câu 1: khác VLAN là tách ở lớp 2, ARP broadcast của PC-KD1 chỉ đi trong VLAN 20; câu 2: mỗi VLAN một bảng MAC, một miền quảng bá; câu 3: nêu đúng lệnh và dòng, đề xuất hợp lý (tài liệu cổng, kiểm tra sau khi sửa) | `cau-hoi.md` | 10 |
| 9 | Câu 4: VLAN 1 là nơi mọi cổng mặc định rơi vào; cổng trống tắt và nhốt riêng để máy lạ không vào mạng nào; câu 5: không trực tiếp ở lớp 2, nhưng khi có định tuyến giữa VLAN (c3-b4) thì cần ACL/tường lửa | `cau-hoi.md` | 5 |
| | **Tổng** | | **100** |

## Sau khi xong

Trả lời Antigravity độ khó, mức tự tin, giờ học và chỗ vướng. Giữ file `mang.pkt`: lab c3-b3 bắt đầu từ chính switch này.
