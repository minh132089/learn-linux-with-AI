# Lab c3-b3 · Nối hai tầng bằng trunk

> 📖 Lý thuyết của bài: [bai-hoc.md](bai-hoc.md) · Làm trong **Cisco Packet Tracer** · Nộp bài vào `bai-lam/c3-b3/`

> **Tình huống:** Sao Mai mở thêm tầng 2 với switch SW-Tang2. Phòng nào cũng có người ngồi ở cả hai tầng, và họ phải "chung mạng" với đồng nghiệp tầng dưới. Chỉ có **một** dây nối hai switch. Bạn dựng trunk cho an toàn. Tuần sau, một đồng nghiệp "thêm VLAN cho trunk" và cả phòng Kế toán tầng 2 mất mạng...

## Sơ đồ

```text
  PC-KT1  (Fa0/1, V10) ┐                                 ┌ PC-KT3 (Fa0/1, V10)
  PC-KD1  (Fa0/6, V20) ┤                                 ├ PC-KD3 (Fa0/6, V20)
  PC-IT1  (Fa0/11,V30) ┼ SW-Tang1 Gi0/1 ═══ Gi0/1 SW-Tang2 ┤
  PC-Admin(Fa0/24,V99) ┘                                 └ PC-IT2 (Fa0/11, V30)
  (PC-KT2, PC-KD2 của lab c3-b2 giữ nguyên)
```

| Thiết bị | IPv4 | Mask | Gateway |
|---|---|---|---|
| SW-Tang1 (SVI Vlan99) | 10.10.99.2 | 255.255.255.0 | 10.10.99.1 |
| SW-Tang2 (SVI Vlan99) | 10.10.99.3 | 255.255.255.0 | 10.10.99.1 |
| PC-KT3 | 10.10.10.13 | 255.255.255.0 | 10.10.10.1 |
| PC-KD3 | 10.10.20.13 | 255.255.255.0 | 10.10.20.1 |
| PC-IT2 | 10.10.30.12 | 255.255.255.0 | 10.10.30.1 |
| (PC ở SW-Tang1) | như lab c3-b2 | | |

| Yêu cầu trunk (Gi0/1 cả hai switch) | Giá trị |
|---|---|
| Chế độ | luôn trunk, tắt DTP |
| Native VLAN | 999 |
| VLAN được phép | 10, 20, 30, 99 |

SW-Tang2 dùng **cùng kế hoạch VLAN và cổng** như SW-Tang1 ở lab c3-b2 (VLAN 10: Fa0/1–5, 20: Fa0/6–10, 30: Fa0/11–15, 99: Fa0/24, 999: Fa0/16–23 tắt).

## Chuẩn bị

Mở `bai-lam/c3-b2/mang.pkt`, **Save As** thành `bai-lam/c3-b3/mang.pkt`. Thêm SW-Tang2 (2960) và 3 PC. Nối Gi0/1 ↔ Gi0/1 bằng dây *Copper Cross-Over*.

## Nhiệm vụ

### Nhiệm vụ 1: Chuẩn bị SW-Tang2

Trên SW-Tang2: hostname, `enable secret`, 5 VLAN cùng tên, gán cổng như kế hoạch, SVI 99 và default gateway theo bảng. Đặt IP cho 3 PC mới. Copy `show vlan brief` của SW-Tang2 vào `SW2-vlan.txt`.

### Nhiệm vụ 2: Có dây mà chưa thông

**Chưa** cấu hình gì trên Gi0/1 của hai switch.

1. Từ PC-KT1 ping PC-KT3. Copy vào `truoc-trunk.txt`.
2. Trên SW-Tang1: `show interfaces gi0/1 switchport`. Thêm vào `truoc-trunk.txt`.

<details><summary>💡 Gợi ý</summary>Đọc hai dòng <code>Administrative Mode</code> và <code>Operational Mode</code>. Cổng đang là gì, thuộc VLAN nào?</details>

### Nhiệm vụ 3: Dựng trunk

Cấu hình Gi0/1 trên **cả hai** switch theo bảng yêu cầu trunk. Lưu cấu hình.

- `show interfaces trunk` của SW-Tang1 → `SW1-trunk.txt`, của SW-Tang2 → `SW2-trunk.txt`.
- `show interfaces gi0/1 switchport` của SW-Tang1 → `sau-trunk.txt`.

<details><summary>💡 Gợi ý</summary>Bốn yêu cầu, bốn lệnh trong <code>interface gi0/1</code>. Bảng ở mục 4 của bài học có đủ.</details>

### Nhiệm vụ 4: Kiểm tra qua trunk

Ping và copy **tất cả** vào `ping.txt`:

- PC-KT1 → PC-KT3, PC-KD1 → PC-KD3, PC-IT1 → PC-IT2 (cùng VLAN, khác switch)
- PC-KT1 → PC-KD3 (khác VLAN)
- PC-Admin → `10.10.99.3` (quản trị SW-Tang2 qua trunk)

### Nhiệm vụ 5: Nhìn thấy tag

Chuyển **Simulation**, filter chỉ **ICMP**. Từ PC-KT1 ping PC-KT3. Đi từng bước tới khi gói nằm trên dây trunk (vừa rời SW-Tang1). Mở PDU tại SW-Tang1, tab *Outbound PDU Details*, tìm phần header 802.1Q. Chụp, lưu `dot1q.png`. Quay về Realtime.

### Nhiệm vụ 6: Native VLAN lệch

1. Trên SW-Tang2, Gi0/1: bỏ cấu hình native VLAN (`no switchport trunk native vlan 999`).
2. Chờ tối đa 60 giây, xem cửa sổ CLI của **SW-Tang1** (và SW-Tang2). Copy thông báo `%CDP-4-NATIVE_VLAN_MISMATCH` vào `native-mismatch.txt`.
3. Sửa lại. Copy `show interfaces trunk` của SW-Tang2 sau khi sửa vào cuối file, kèm dòng `--- sau khi sửa ---`.

<details><summary>💡 Gợi ý</summary>CDP gửi tin mỗi 60 giây. Không thấy thông báo: đợi thêm, hoặc gõ <code>show cdp neighbors</code> để chắc hai switch đã thấy nhau.</details>

### Nhiệm vụ 7: "Thêm VLAN" kiểu đồng nghiệp

1. Giả lập: đồng nghiệp muốn trunk của SW-Tang2 "có thêm VLAN 20", gõ `switchport trunk allowed vlan 20` trên Gi0/1 của SW-Tang2.
2. Ping PC-KT1 → PC-KT3 và PC-KD1 → PC-KD3. Copy vào `loi-allowed.txt`.
3. Tìm lỗi bằng `show interfaces trunk` trên **cả hai** switch, thêm output vào file.
4. Sửa lại đúng danh sách. Ping PC-KT1 → PC-KT3 thành công, thêm vào cuối file, kèm dòng `--- sau khi sửa ---`.

### Nhiệm vụ 8: Trả lời câu hỏi

Tạo `bai-lam/c3-b3/cau-hoi.md`:

1. Nhiệm vụ 2: vì sao Gi0/1 không tự thành trunk? Hai đầu đang ở chế độ gì, theo bảng DTP thì ra gì?
2. Theo `dot1q.png`: tag nằm ở đâu, mang VLAN số mấy? Vì sao PC-KT3 không bao giờ thấy tag?
3. Nhiệm vụ 6: thông báo nói gì? Khi lệch native VLAN, loại lưu lượng nào bị rơi nhầm VLAN? Vì sao Sao Mai chọn native là 999?
4. Nhiệm vụ 7: đồng nghiệp sai ở đâu? Dòng nào trong `show interfaces trunk` lộ ra lỗi? Lệnh đúng để **thêm** VLAN 40 sau này là gì?
5. Dòng nào trong cấu hình trunk của bạn chống **switch spoofing**, dòng nào chống **double tagging**? Cổng của PC cần thêm lệnh gì để không bị biến thành trunk?

## 🏆 Thử thách thêm (không chấm điểm)

1. Bật SSH trên SW-Tang2 (như c3-b1) và SSH từ PC-Admin tới `10.10.99.3`.
2. Đổi Gi0/1 của SW-Tang2 thành `switchport mode dynamic desirable`, Gi0/1 của SW-Tang1 thành `dynamic auto` (bỏ `nonegotiate`). Cổng có lên trunk không? Trả lại cấu hình an toàn sau khi thử.

## 📤 Nộp bài

Trong `bai-lam/c3-b3/`:

| File | Nội dung |
|---|---|
| `mang.pkt` | File Packet Tracer (cấu hình cuối, đã sửa) |
| `SW2-vlan.txt` | `show vlan brief` của SW-Tang2 |
| `truoc-trunk.txt` | Ping thất bại và trạng thái Gi0/1 trước khi cấu hình |
| `SW1-trunk.txt`, `SW2-trunk.txt` | `show interfaces trunk` hai switch |
| `sau-trunk.txt` | `show interfaces gi0/1 switchport` của SW-Tang1 sau khi cấu hình |
| `ping.txt` | 5 lần ping ở nhiệm vụ 4 |
| `dot1q.png` | PDU có header 802.1Q |
| `native-mismatch.txt` | Thông báo CDP và trunk sau khi sửa |
| `loi-allowed.txt` | Lỗi danh sách VLAN và sau khi sửa |
| `cau-hoi.md` | Trả lời 5 câu |

## ✅ Tiêu chí chấm

| # | Tiêu chí | Bằng chứng | Điểm |
|---|---|---|---|
| 1 | SW-Tang2 có đủ 5 VLAN đúng tên, cổng đúng kế hoạch | `SW2-vlan.txt` | 10 |
| 2 | Ping PC-KT1 → PC-KT3 thất bại; Gi0/1 `Administrative Mode: dynamic auto`, `Operational Mode: static access` | `truoc-trunk.txt` | 10 |
| 3 | Cả hai switch: Gig0/1 `on`, `802.1q`, `trunking`, native `999`, allowed `10,20,30,99` | `SW1-trunk.txt`, `SW2-trunk.txt` | 15 |
| 4 | `Administrative Mode: trunk`, `Negotiation of Trunking: Off` | `sau-trunk.txt` | 5 |
| 5 | Ba ping cùng VLAN khác switch thành công, ping khác VLAN thất bại, PC-Admin ping được `10.10.99.3` | `ping.txt` | 15 |
| 6 | Ảnh PDU thấy header 802.1Q mang VLAN 10 | `dot1q.png` | 5 |
| 7 | Có thông báo `NATIVE_VLAN_MISMATCH`; sau khi sửa native của SW-Tang2 là 999 | `native-mismatch.txt` | 10 |
| 8 | Khi lỗi: SW-Tang2 chỉ cho VLAN 20, ping Kế toán thất bại, Kinh doanh vẫn được; sau khi sửa allowed lại `10,20,30,99`, ping Kế toán thành công | `loi-allowed.txt` | 15 |
| 9 | Câu 1: hai đầu `dynamic auto` nên ra access; câu 2: tag chèn sau MAC nguồn, VLAN 10, switch gỡ tag trước khi gửi ra cổng access; câu 3: khung không tag rơi sang VLAN của đầu kia, 999 không có máy nên chống double tagging | `cau-hoi.md` | 10 |
| 10 | Câu 4: thiếu `add` nên thay cả danh sách, dòng *Vlans allowed on trunk* chỉ còn 20, lệnh đúng `switchport trunk allowed vlan add 40`; câu 5: `nonegotiate` + `mode trunk` chống switch spoofing, native 999 chống double tagging, cổng PC cần `switchport mode access` | `cau-hoi.md` | 5 |
| | **Tổng** | | **100** |

## Sau khi xong

Trả lời Antigravity độ khó, mức tự tin, giờ học và chỗ vướng. Giữ file `mang.pkt`: lab c3-b4 sẽ thêm router vào chính mạng này.
