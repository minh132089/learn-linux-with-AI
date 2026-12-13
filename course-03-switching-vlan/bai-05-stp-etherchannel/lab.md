# Lab c3-b5 · Tam giác dự phòng

> 📖 Lý thuyết của bài: [bai-hoc.md](bai-hoc.md) · Làm trong **Cisco Packet Tracer** · Nộp bài vào `bai-lam/c3-b5/`

> **Tình huống:** Tuần trước một dây giữa hai tầng bị chuột cắn, cả tầng 3 của Sao Mai mất mạng nửa ngày. Sếp duyệt mua dây dự phòng: ba switch nối thành **tam giác**, và giữa SW1–SW2 kéo **hai dây**. Bạn phải bảo đảm: root nằm ở SW1 (switch trung tâm), dây dự phòng thật sự cứu được mạng, hai dây SW1–SW2 cùng chạy chứ không bị chặn một sợi, và không ai cắm được switch lạ vào cổng của nhân viên.

## Sơ đồ

```text
                    SW1 (switch trung tâm)
              Fa0/23 ║ Fa0/24       Fa0/21
                     ║                 \
              Fa0/23 ║ Fa0/24           \ Fa0/21
                    SW2 Fa0/22 ─────── Fa0/22 SW3
                     │ Fa0/1                 │ Fa0/1     Fa0/5 (nhiệm vụ 6)
                  PC-KT-A                 PC-KT-B       └─ SW-La (switch lạ)
```

| Thiết bị | Mẫu | Ghi chú |
|---|---|---|
| SW1, SW2, SW3 | 2960-24TT | VLAN 10, 20, 30, 99, 999 với tên như lab c3-b2 |
| PC-KT-A | PC | SW2 Fa0/1, VLAN 10, `10.10.10.21/24` |
| PC-KT-B | PC | SW3 Fa0/1, VLAN 10, `10.10.10.22/24` |
| SW-La | 2960-24TT | Chỉ dùng ở nhiệm vụ 6, không cấu hình gì |

| Yêu cầu | Giá trị |
|---|---|
| Mọi dây giữa các switch | trunk theo chuẩn c3-b3: native 999, allowed `10,20,30,99`, tắt DTP |
| Cổng truy cập SW2, SW3 | Fa0/1–10 VLAN 10, Fa0/11–20 VLAN 20, chế độ access |
| Root | SW1 primary, SW2 secondary cho VLAN 10, 20, 30, 99 |
| Chế độ STP | Rapid PVST+ trên cả ba |

## Chuẩn bị

Tạo file mới, lưu `bai-lam/c3-b5/mang.pkt`. Nối bằng dây *Copper Cross-Over*, chọn **đúng cổng** như sơ đồ. Chờ đèn hết cam (STP đang tính) rồi mới làm.

## Nhiệm vụ

### Nhiệm vụ 1: Dựng tam giác

Trên cả ba switch: hostname, 5 VLAN có tên, trunk trên mọi cổng nối switch (Fa0/21–24 tuỳ switch). Trên SW2, SW3: cổng truy cập theo bảng. Đặt IP hai PC. Từ PC-KT-A ping PC-KT-B, copy vào `ping.txt`.

### Nhiệm vụ 2: STP tự chọn ai?

**Chưa** chỉnh gì về STP. Trên **cả ba** switch: `show spanning-tree vlan 10`. Copy cả ba vào `stp-mac-dinh.txt`, ghi tên switch phía trên mỗi đoạn.

<details><summary>💡 Gợi ý</summary>Switch nào có dòng <code>This bridge is the root</code>? So địa chỉ MAC trong <i>Bridge ID</i> của ba switch.</details>

### Nhiệm vụ 3: Đặt root đúng chỗ

Trên cả ba: chuyển sang Rapid PVST+. SW1 làm root primary, SW2 root secondary cho VLAN 10, 20, 30, 99. Lưu cấu hình. Chờ vài giây, chạy lại `show spanning-tree vlan 10` trên cả ba, copy vào `stp-sau.txt`.

<details><summary>💡 Gợi ý</summary>Sau khi làm đúng, bạn sẽ thấy đúng <b>hai</b> cổng <code>Altn BLK</code> trong cả tam giác. Thử đoán trước chúng nằm ở đâu rồi mới chạy lệnh.</details>

### Nhiệm vụ 4: Chuột cắn dây

1. Xoá dây SW1 Fa0/21 ↔ SW3 Fa0/21.
2. Từ PC-KT-A ping PC-KT-B. Trên SW3: `show spanning-tree vlan 10`. Copy cả hai vào `stp-dut-day.txt`.
3. Nối lại dây như cũ, chờ hội tụ, chạy lại `show spanning-tree vlan 10` trên SW3, thêm vào cuối file kèm dòng `--- sau khi nối lại ---`.

### Nhiệm vụ 5: Gộp hai dây SW1–SW2

Gộp Fa0/23 và Fa0/24 giữa SW1 và SW2 thành **Port-channel 1** bằng **LACP** (cả hai đầu chủ động). Trunk của bó theo chuẩn. Lưu cấu hình. Copy vào `etherchannel.txt`:

- `show etherchannel summary` trên SW1 và SW2
- `show spanning-tree vlan 10` trên SW2

<details><summary>💡 Gợi ý 1</summary>Chọn cả hai cổng cùng lúc, đưa vào nhóm 1, chế độ LACP chủ động. Rồi cấu hình trunk trên <code>interface port-channel 1</code>.</details>
<details><summary>💡 Gợi ý 2</summary>Thấy <code>(I)</code> hoặc <code>(s)</code>: so cấu hình trunk của Fa0/23, Fa0/24 và Po1 trên cả hai switch, chúng phải giống hệt nhau.</details>

### Nhiệm vụ 6: Switch lạ ở phòng Kế toán

1. Trên SW3: bật PortFast và BPDU Guard cho Fa0/1–20. Lưu cấu hình.
2. Thêm **SW-La** (2960 mới, không cấu hình), nối cổng Fa0/1 của SW-La vào **Fa0/5** của SW3 (dây cross-over).
3. Chờ vài giây. Copy các thông báo trên CLI của SW3 và output `show interfaces status` của SW3 vào `bpduguard.txt`.
4. Xoá SW-La. Khôi phục Fa0/5. Chạy lại `show interfaces status`, thêm vào cuối file kèm dòng `--- sau khi khôi phục ---`.

<details><summary>💡 Gợi ý</summary>Cổng err-disabled không tự lên lại. Lệnh khôi phục gồm hai bước, đều gõ trong <code>interface fa0/5</code>.</details>

### Nhiệm vụ 7: Nộp cấu hình

Copy `show running-config` của SW1 vào `SW1-run.txt`, của SW3 vào `SW3-run.txt`.

### Nhiệm vụ 8: Trả lời câu hỏi

Tạo `bai-lam/c3-b5/cau-hoi.md`:

1. Từ `stp-mac-dinh.txt`: switch nào là root mặc định của VLAN 10, vì sao nó thắng? Có phải switch bạn muốn không?
2. Từ `stp-sau.txt`: hai cổng `Altn BLK` nằm ở đâu? Giải thích từng cổng bằng cost, BID hoặc port ID.
3. Priority hiển thị của SW1 và SW2 cho VLAN 10 là bao nhiêu? Tách ra priority cấu hình và sys-id-ext.
4. `stp-dut-day.txt`: khi dây SW1–SW3 đứt, cổng nào của SW3 đổi vai trò, thành gì? Ping có còn chạy không?
5. `etherchannel.txt`: trước và sau khi gộp, SW2 có bao nhiêu cổng bị chặn về phía SW1? Vì sao EtherChannel tốt hơn hai dây rời?
6. `bpduguard.txt`: vì sao Fa0/5 bị tắt? Nếu không có BPDU Guard, kẻ xấu cắm một switch có priority 0 vào đây thì chuyện gì xảy ra?

## 🏆 Thử thách thêm (không chấm điểm)

1. Cho VLAN 20 root ở SW2, VLAN 10 root ở SW1 (chia tải giữa hai switch). Cổng bị chặn của VLAN 20 nằm ở đâu?
2. Tìm hiểu `spanning-tree guard root` khác BPDU Guard ở đâu, đặt ở loại cổng nào.

## 📤 Nộp bài

Trong `bai-lam/c3-b5/`:

| File | Nội dung |
|---|---|
| `mang.pkt` | File Packet Tracer (cấu hình cuối) |
| `ping.txt` | Ping PC-KT-A → PC-KT-B |
| `stp-mac-dinh.txt`, `stp-sau.txt` | STP VLAN 10 trên ba switch trước và sau khi chỉnh root |
| `stp-dut-day.txt` | Khi đứt dây SW1–SW3 và sau khi nối lại |
| `etherchannel.txt` | EtherChannel hai đầu và STP của SW2 |
| `bpduguard.txt` | Thông báo BPDU Guard, trạng thái cổng trước/sau khôi phục |
| `SW1-run.txt`, `SW3-run.txt` | Cấu hình SW1 và SW3 |
| `cau-hoi.md` | Trả lời 6 câu |

## ✅ Tiêu chí chấm

| # | Tiêu chí | Bằng chứng | Điểm |
|---|---|---|---|
| 1 | Ping PC-KT-A → PC-KT-B thành công qua tam giác | `ping.txt` | 5 |
| 2 | Có STP mặc định của cả ba switch (protocol `ieee`, priority 32778) | `stp-mac-dinh.txt` | 5 |
| 3 | Sau khi chỉnh: protocol `rstp`; SW1 `This bridge is the root` priority 24586; SW2 priority 28682 | `stp-sau.txt` | 15 |
| 4 | Đúng hai cổng `Altn BLK`: SW2 Fa0/24 và SW3 Fa0/22; các cổng của SW1 đều `Desg FWD` | `stp-sau.txt` | 10 |
| 5 | Khi đứt dây: SW3 Fa0/22 thành `Root FWD`, ping vẫn thành công; sau khi nối lại Fa0/21 là root port | `stp-dut-day.txt` | 10 |
| 6 | `Po1(SU)` LACP với Fa0/23(P), Fa0/24(P) trên cả hai switch; STP của SW2 có Po1 là `Root FWD`, không còn Fa0/23, Fa0/24 riêng | `etherchannel.txt` | 15 |
| 7 | Có thông báo BPDU Guard, Fa0/5 `err-disabled`; sau khôi phục không còn `err-disabled` | `bpduguard.txt` | 10 |
| 8 | SW1 có `spanning-tree mode rapid-pvst`, dòng root cho VLAN 10,20,30,99 (`priority 24576` do IOS ghi lại từ `root primary`, hoặc chính dòng `root primary`), `channel-group 1 mode active`; SW3 Fa0/1–20 có `spanning-tree portfast` và `spanning-tree bpduguard enable` | `SW1-run.txt`, `SW3-run.txt` | 10 |
| 9 | Câu 1–3: root mặc định thắng nhờ MAC nhỏ nhất; SW2 Fa0/24 chặn vì hoà cost với Fa0/23 và thua port ID, SW3 Fa0/22 chặn vì SW2 có BID nhỏ hơn trên đoạn SW2–SW3; 24586 = 24576 + 10, 28682 = 28672 + 10 | `cau-hoi.md` | 10 |
| 10 | Câu 4–6: Fa0/22 của SW3 từ Altn thành Root, ping vẫn chạy; trước gộp 1 cổng bị chặn, sau gộp 0, dùng cả hai dây và chịu được đứt một dây; switch lạ gửi BPDU nên cổng PortFast bị tắt, không có BPDU Guard thì nó giành root, lưu lượng đổi đường qua thiết bị lạ | `cau-hoi.md` | 10 |
| | **Tổng** | | **100** |

## Sau khi xong

Trả lời Antigravity độ khó, mức tự tin, giờ học và chỗ vướng. Nếu bạn đoán sai vị trí cổng bị chặn ở nhiệm vụ 3, ghi lại: đây là dạng câu hỏi STP hay gặp nhất trong đề CCNA.
