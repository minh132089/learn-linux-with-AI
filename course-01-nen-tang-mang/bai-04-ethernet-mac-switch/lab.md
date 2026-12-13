# Lab c1-b4 · Switch học địa chỉ MAC

> 📖 Lý thuyết của bài: [bai-hoc.md](bai-hoc.md) · Làm trong **Cisco Packet Tracer** + vài lệnh trên **Kali** · Nộp bài vào `bai-lam/c1-b4/`

> **Tình huống:** *Sao Mai* thuê thêm tầng 2. Tầng 1 và tầng 2 mỗi tầng một switch, nối với nhau bằng một dây. Ở phòng khách tầng 2, ai đó tự mang một **hub** cũ đến cắm cho khách dùng. Bạn cần hiểu switch đang "biết" những máy nào ở đâu, và chỉ ra vì sao cái hub kia là rủi ro bảo mật.

## Sơ đồ

```text
  PC-Lan     PC-Hoa                    PC-Nam     PC-Mai
  Fa0/1      Fa0/2                     Fa0/1      Fa0/2
     └──┬──────┘                          └──┬──────┘
    SW-Tang1 Gi0/1 ───────────────── Gi0/1 SW-Tang2
     (2960)                                (2960) Fa0/3
                                              │
                                         Hub-Khach (Hub-PT)
                                          │         │
                                     PC-Khach1  PC-Khach2
```

| Thiết bị | Mẫu | Cổng trên switch | IPv4 (mask 255.255.255.0) |
|---|---|---|---|
| PC-Lan | PC | SW-Tang1 Fa0/1 | 192.168.10.11 |
| PC-Hoa | PC | SW-Tang1 Fa0/2 | 192.168.10.12 |
| PC-Nam | PC | SW-Tang2 Fa0/1 | 192.168.10.13 |
| PC-Mai | PC | SW-Tang2 Fa0/2 | 192.168.10.14 |
| Hub-Khach | Hub-PT | SW-Tang2 Fa0/3 | |
| PC-Khach1 | PC | qua hub | 192.168.10.21 |
| PC-Khach2 | PC | qua hub | 192.168.10.22 |

## Chuẩn bị

Tạo file mới, lưu thành `bai-lam/c1-b4/mang.pkt`. Dùng dây *Copper Straight-Through* cho PC với switch và PC với hub; *Copper Cross-Over* cho switch với switch và **hub với switch** (cùng loại thiết bị). Chọn đúng cổng như bảng. Dây đỏ mãi thường là chọn sai loại cáp. Hub nằm ở *Network Devices › Hubs*.

## Nhiệm vụ

### Nhiệm vụ 1: Dựng mạng

Dựng đúng sơ đồ, đúng cổng, đặt IP cho 6 PC. Từ PC-Lan ping thử PC-Khach2 cho chắc mọi thứ đã thông. Chụp sơ đồ, lưu `so-do.png`.

### Nhiệm vụ 2: Ghi lại MAC của các PC

Trên PC-Lan, PC-Hoa, PC-Nam, PC-Mai chạy `ipconfig /all`, lấy dòng *Physical Address*. Ghi vào `mac-pc.txt` dạng:

```text
PC-Lan  0001.xxxx.xxxx
PC-Hoa  ...
```

### Nhiệm vụ 3: Quan sát switch học từ đầu

1. Trên **cả hai** switch: `clear mac address-table dynamic`.
2. Chỉ làm **một việc**: từ PC-Lan ping PC-Nam (4 gói).
3. Ngay sau đó, `show mac address-table` trên SW-Tang1 và SW-Tang2. Copy vào `SW1-mac-1.txt` và `SW2-mac-1.txt`.

<details><summary>💡 Gợi ý</summary>Làm chậm thì mục trong bảng có thể đã già (300 giây) hoặc có thêm lưu lượng khác. Nếu thấy lạ, xoá bảng và làm lại bước 1–3 liên tục.</details>

### Nhiệm vụ 4: Thêm lưu lượng

Từ PC-Hoa ping PC-Mai. Xem lại bảng MAC của cả hai switch, copy vào `SW1-mac-2.txt` và `SW2-mac-2.txt`.

### Nhiệm vụ 5: Hub và switch trong Simulation

1. Chuyển **Simulation**, filter chỉ để **ICMP**.
2. Từ PC-Khach1 ping PC-Khach2. Đi từng bước (Capture/Forward) tới lúc gói ở hub được gửi tiếp. Chụp sơ đồ thấy hub gửi phong bì đi **những đâu**, lưu `hub.png`.
3. Bấm **Reset Simulation**. Từ PC-Lan ping PC-Hoa (hai máy này switch đã biết MAC). Đi từng bước tới lúc gói rời SW-Tang1. Chụp, lưu `switch.png`.

<details><summary>💡 Gợi ý</summary>Lần ping đầu tiên còn có ARP (gửi broadcast), filter ICMP sẽ giấu nó đi. Nếu PC chưa biết MAC của nhau, ping một lần ở Realtime trước rồi mới sang Simulation.</details>

### Nhiệm vụ 6: MAC trên Kali

Trên Kali: `ip -br link > kali-link.txt`, chép file sang `bai-lam/c1-b4/`.

### Nhiệm vụ 7: Trả lời câu hỏi

Tạo `bai-lam/c1-b4/cau-hoi.md`:

1. Trong `SW1-mac-1.txt`, MAC của PC-Nam nằm ở cổng nào? Vì sao không phải cổng Fa0/x nào?
2. Trong `SW1-mac-1.txt` có MAC của PC-Hoa không? Vì sao?
3. Sau nhiệm vụ 4, cổng nào trên SW-Tang1 có nhiều MAC nhất? Điều đó nói gì về thứ nằm sau cổng đó?
4. Đếm số **miền đụng độ** và **miền quảng bá** trong sơ đồ. Giải thích cách đếm.
5. Dựa vào `hub.png` và `switch.png`: hub và switch gửi gói đi đâu? Vì sao hub ở phòng khách là rủi ro bảo mật?
6. MAC trên Kali của bạn là gì, 3 byte đầu là OUI của hãng nào (máy ảo gì, hay card thật)? Tra trên trang tra cứu OUI nếu cần.
7. Kẻ xấu cắm máy vào hub và gửi hàng chục nghìn khung với MAC nguồn giả, khác nhau. Bảng MAC của SW-Tang2 sẽ ra sao, và điều đó giúp gì cho kẻ xấu?

## 🏆 Thử thách thêm (không chấm điểm)

1. Chạy `show interfaces status` trên SW-Tang2. Cổng Fa0/3 (nối hub) chạy song công gì, khác các cổng PC ở đâu?
2. Trên Kali, `sudo ethtool eth0` (hoặc tên card của bạn): tìm dòng Speed và Duplex.

## 📤 Nộp bài

Trong `bai-lam/c1-b4/`:

| File | Nội dung |
|---|---|
| `mang.pkt`, `so-do.png` | File Packet Tracer và ảnh sơ đồ |
| `mac-pc.txt` | MAC của 4 PC |
| `SW1-mac-1.txt`, `SW2-mac-1.txt` | Bảng MAC sau nhiệm vụ 3 |
| `SW1-mac-2.txt`, `SW2-mac-2.txt` | Bảng MAC sau nhiệm vụ 4 |
| `hub.png`, `switch.png` | Ảnh Simulation |
| `kali-link.txt` | Output `ip -br link` trên Kali |
| `cau-hoi.md` | Trả lời 7 câu hỏi |

## ✅ Tiêu chí chấm

| # | Tiêu chí | Bằng chứng | Điểm |
|---|---|---|---|
| 1 | Sơ đồ đúng: 2 switch nối Gi0/1, hub ở Fa0/3 của SW-Tang2, đủ 6 PC đúng tên, đèn xanh | `so-do.png` | 10 |
| 2 | `SW1-mac-1.txt`: MAC PC-Lan ở Fa0/1, MAC PC-Nam ở Gi0/1 (khớp `mac-pc.txt`) | `SW1-mac-1.txt`, `mac-pc.txt` | 15 |
| 3 | `SW2-mac-1.txt`: MAC PC-Lan ở Gi0/1, MAC PC-Nam ở Fa0/1 | `SW2-mac-1.txt` | 10 |
| 4 | Bảng sau nhiệm vụ 4 có thêm PC-Hoa, PC-Mai ở đúng cổng | `SW*-mac-2.txt` | 10 |
| 5 | Ảnh hub thấy gói được gửi ra mọi cổng khác của hub; ảnh switch thấy gói chỉ đi tới PC-Hoa | `hub.png`, `switch.png` | 10 |
| 6 | Có output `ip -br link` thật từ Kali, thấy MAC | `kali-link.txt` | 5 |
| 7 | Câu 1–3: PC-Nam học được qua cổng nối switch kia; PC-Hoa chưa gửi khung nên switch chưa học; Gi0/1 có nhiều MAC vì sau nó là cả một switch | `cau-hoi.md` | 15 |
| 8 | Câu 4: 6 miền đụng độ (5 dây có switch + 1 miền chung của hub), 1 miền quảng bá; giải thích đúng | `cau-hoi.md` | 10 |
| 9 | Câu 5–7: hub phát mọi cổng nên ai cắm vào hub cũng nghe lén được; OUI khớp output Kali; MAC flooding làm đầy bảng, switch phát tràn như hub, kẻ xấu nghe được khung của người khác | `cau-hoi.md` | 15 |
| | **Tổng** | | **100** |

## Sau khi xong

Trả lời Antigravity độ khó, mức tự tin, giờ học và chỗ vướng. Câu đếm miền đụng độ hay làm sai: nếu bạn sai, ghi lại để ôn.
