# Lab c1-b1 · Mạng văn phòng đầu tiên

> 📖 Lý thuyết của bài: [bai-hoc.md](bai-hoc.md) · Làm trong **Cisco Packet Tracer** (Windows) · Nộp bài vào `bai-lam/c1-b1/`

> **Tình huống:** Công ty nhỏ *Sao Mai* vừa thuê một phòng làm việc cho 3 nhân viên và một máy in mạng. Bạn được giao dựng thử mạng LAN trên Packet Tracer trước khi mua thiết bị thật, rồi chứng minh mọi máy nói chuyện được với nhau.

## Sơ đồ

```text
   PC-Lan          PC-Hoa          PC-Nam        May-In
 192.168.10.11   192.168.10.12   192.168.10.13   192.168.10.50
      │               │               │               │
      └───────┬───────┴───────┬───────┘               │
              │      SW-SaoMai (2960-24TT)            │
              └───────────────┴───────────────────────┘
```

| Thiết bị | Mẫu trong Packet Tracer | Địa chỉ IPv4 | Subnet mask |
|---|---|---|---|
| PC-Lan | PC | 192.168.10.11 | 255.255.255.0 |
| PC-Hoa | PC | 192.168.10.12 | 255.255.255.0 |
| PC-Nam | PC | 192.168.10.13 | 255.255.255.0 |
| May-In | Printer (trong End Devices) | 192.168.10.50 | 255.255.255.0 |
| SW-SaoMai | Switch 2960-24TT | (chưa cần) | |

## Chuẩn bị

1. Cài Packet Tracer theo mục 5 trong [bai-hoc.md](bai-hoc.md) nếu chưa cài.
2. Tạo thư mục `bai-lam/c1-b1/` trong thư mục giáo trình. Mọi file nộp để ở đó (mẹo chụp màn hình, copy output: [bai-lam/README.md](../../bai-lam/README.md)).

> ⚠️ Tự làm trước, kẹt mới mở gợi ý. Mở gợi ý không bị trừ điểm, nhưng hãy ghi thật lòng vào ô "chỗ vướng" trong Excel.

## Nhiệm vụ

### Nhiệm vụ 1: Dựng sơ đồ

Kéo đủ 5 thiết bị theo bảng, **đổi tên hiển thị** đúng như bảng (PC-Lan, PC-Hoa...), nối tất cả vào switch. Chờ mọi đèn xanh. Lưu file thành `bai-lam/c1-b1/mang.pkt`.

<details><summary>💡 Gợi ý 1</summary>Máy in nằm ở ô chọn loại <b>End Devices</b>, cùng chỗ với PC, Laptop, Server.</details>
<details><summary>💡 Gợi ý 2</summary>Đổi tên: bấm đúng vào dòng chữ tên (ví dụ "PC0") dưới biểu tượng, gõ tên mới, Enter. Hoặc mở thiết bị → tab <b>Config</b> → ô <b>Display Name</b>.</details>

### Nhiệm vụ 2: Đặt địa chỉ IP

Đặt IPv4 và subnet mask tĩnh cho 3 PC và máy in theo bảng. Bỏ trống Default Gateway (bài c1-b5 mới cần).

<details><summary>💡 Gợi ý</summary>PC: Desktop → IP Configuration → chọn Static. Máy in không có tab Desktop: mở tab <b>Config</b> → <b>FastEthernet0</b> → chọn Static ở mục IP Configuration.</details>

### Nhiệm vụ 3: Kiểm tra kết nối

Từ **PC-Lan**, `ping` lần lượt PC-Hoa, PC-Nam và máy in. Cả ba phải có `Reply from`. Copy toàn bộ output vào `bai-lam/c1-b1/ping.txt`.

<details><summary>💡 Gợi ý</summary>Lần ping đầu có thể mất 1 gói (<code>Request timed out</code>) vì máy đang hỏi địa chỉ MAC (bài c1-b6 giải thích). Ping lại lần nữa là đủ 4/4.</details>

### Nhiệm vụ 4: Thử làm hỏng

Xoá dây nối giữa **PC-Nam** và switch (chọn công cụ xoá, phím `Delete`, rồi bấm vào dây). Từ PC-Lan ping PC-Nam lần nữa và quan sát. Copy output **lần ping hỏng** này vào cuối `ping.txt`, ghi một dòng `--- sau khi rút dây PC-Nam ---` phía trên. Sau đó nối dây lại.

### Nhiệm vụ 5: Mạng thật của bạn

Trên máy Windows thật, mở PowerShell, chạy `ipconfig`. Chụp màn hình phần card mạng đang dùng, lưu thành `bai-lam/c1-b1/ipconfig-that.png`. **Che bớt** nếu bạn không muốn lộ (IP trong LAN nhà bạn không nhạy cảm lắm, nhưng tập thói quen tốt).

### Nhiệm vụ 6: Trả lời câu hỏi

Tạo file `bai-lam/c1-b1/cau-hoi.md`, trả lời ngắn (1–3 câu mỗi ý):

1. Ở nhiệm vụ 4, PC-Lan nhận thông báo gì? Vì sao PC-Lan vẫn ping được máy in?
2. Mạng bạn vừa dựng là LAN hay WAN? Muốn văn phòng này vào được Internet, phải **thêm thiết bị nào**, nối vào đâu?
3. Từ ảnh `ipconfig` thật: IPv4 Address và Default Gateway của máy bạn là gì? Thiết bị nào trong nhà bạn đang giữ địa chỉ gateway đó?
4. Nếu switch SW-SaoMai hỏng, những máy nào mất mạng? Topology này gọi là gì?

## 🏆 Thử thách thêm (không chấm điểm)

1. Thêm một **Laptop** và một **Access Point** (Network Devices › Wireless Devices). Gắn card Wi-Fi cho laptop (tắt máy, kéo module `WPC300N` vào, bật lại) và ping được PC-Lan.
2. Thử thay switch bằng **Hub**. Ping vẫn chạy chứ? Bài c1-b4 sẽ cho bạn thấy hub khác switch ở đâu.

## 📤 Nộp bài

Trong `bai-lam/c1-b1/`:

| File | Nội dung |
|---|---|
| `mang.pkt` | File Packet Tracer (sau khi đã nối lại dây PC-Nam) |
| `so-do.png` | Ảnh chụp toàn bộ sơ đồ, thấy rõ tên thiết bị và đèn xanh |
| `ping.txt` | Output ping của nhiệm vụ 3 và 4 |
| `ipconfig-that.png` | Ảnh `ipconfig` trên Windows thật |
| `cau-hoi.md` | Trả lời 4 câu hỏi |

Rồi nhờ Antigravity chấm theo [PROMPT-ANTIGRAVITY.md](../../PROMPT-ANTIGRAVITY.md).

## ✅ Tiêu chí chấm

| # | Tiêu chí | Bằng chứng | Điểm |
|---|---|---|---|
| 1 | Đủ 5 thiết bị, tên hiển thị đúng như bảng, mọi máy nối vào một switch | `so-do.png` | 15 |
| 2 | Mọi dây trên sơ đồ đều đèn xanh | `so-do.png` | 10 |
| 3 | Ping từ PC-Lan tới PC-Hoa, PC-Nam, máy in đều có `Reply from` đúng IP theo bảng | `ping.txt` | 25 |
| 4 | Có output ping hỏng tới PC-Nam sau khi rút dây (không có Reply) | `ping.txt` | 10 |
| 5 | Ảnh `ipconfig` thật thấy được IPv4 Address và Default Gateway | `ipconfig-that.png` | 10 |
| 6 | Câu 1: nêu đúng thông báo lỗi và giải thích chỉ đường tới PC-Nam bị mất, máy in vẫn còn đường qua switch | `cau-hoi.md` | 10 |
| 7 | Câu 2: LAN; cần router (thường kèm firewall) nối switch với đường Internet | `cau-hoi.md` | 10 |
| 8 | Câu 3 khớp với ảnh; câu 4: mọi máy mất kết nối với nhau, topology hình sao | `cau-hoi.md` | 10 |
| | **Tổng** | | **100** |

## Sau khi xong

Antigravity đã ghi điểm vào dòng `c1-b1` trong Excel. Trả lời nó độ khó, mức tự tin, giờ học và **chỗ vướng thật**, kể cả "mất 20 phút tìm chỗ đổi tên máy". Đó là dữ liệu để `/danh-gia-course 1` giúp bạn đúng chỗ.
