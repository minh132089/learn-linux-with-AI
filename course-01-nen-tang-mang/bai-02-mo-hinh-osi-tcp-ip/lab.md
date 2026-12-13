# Lab c1-b2 · Soi gói tin đi qua từng tầng

> 📖 Lý thuyết của bài: [bai-hoc.md](bai-hoc.md) · Làm trong **Cisco Packet Tracer** · Nộp bài vào `bai-lam/c1-b2/`

> **Tình huống:** Công ty *Sao Mai* đặt thêm một máy chủ web nội bộ để nhân viên xem lịch làm việc. Chị Hoa báo "mở trang nội bộ hơi lâu". Trước khi đổ lỗi cho máy chủ, bạn muốn **nhìn tận mắt** một yêu cầu web đi từ máy chị Hoa tới máy chủ: nó gồm những gói nào, mỗi gói mang header gì, switch đọc tới tầng nào.

## Sơ đồ

Dùng lại mạng của lab c1-b1, thêm một máy chủ:

```text
 PC-Lan    PC-Hoa    PC-Nam    May-In        Web-SaoMai
   │         │         │         │          192.168.10.100
   └─────────┴────┬────┴─────────┘               │
                  └──────── SW-SaoMai ───────────┘
```

| Thiết bị | Mẫu | IPv4 | Subnet mask |
|---|---|---|---|
| Web-SaoMai | Server | 192.168.10.100 | 255.255.255.0 |
| (các máy cũ) | | như lab c1-b1 | |

## Chuẩn bị

Mở `bai-lam/c1-b1/mang.pkt`, chọn **File › Save As** thành `bai-lam/c1-b2/mang.pkt` để giữ nguyên bài cũ. Chưa có bài c1-b1 thì dựng lại theo sơ đồ lab đó.

## Nhiệm vụ

### Nhiệm vụ 1: Thêm máy chủ web

Thêm **Server**, đổi tên thành `Web-SaoMai`, nối vào switch, đặt IP theo bảng. Từ **PC-Hoa** ping máy chủ cho tới khi có `Reply from`.

### Nhiệm vụ 2: Mở trang web ở chế độ Realtime

Trên PC-Hoa: **Desktop → Web Browser**, mở `http://192.168.10.100`. Chụp màn hình trình duyệt hiện trang mẫu của Packet Tracer, lưu `web.png`.

<details><summary>💡 Gợi ý</summary>Trang không hiện: kiểm tra tab <b>Services → HTTP</b> của server đang <b>On</b>, và PC-Hoa ping được server.</details>

### Nhiệm vụ 3: Bắt gói ở chế độ Simulation

1. Chuyển sang **Simulation**. Trong **Edit Filters**, chỉ để **ARP, TCP, HTTP**.
2. Trên trình duyệt PC-Hoa bấm **Go** lại (hoặc mở `http://192.168.10.100/` lần nữa).
3. Bấm **Play** hoặc **Capture/Forward** cho tới khi trang web hiện ra.

Chụp **Event List** thấy được các dòng TCP và HTTP, lưu `event-list.png`.

<details><summary>💡 Gợi ý 1</summary>Không thấy sự kiện nào: lưu lượng phải được tạo <b>sau khi</b> đã sang Simulation. Bấm <b>Reset Simulation</b> rồi bấm Go lại trên trình duyệt.</details>
<details><summary>💡 Gợi ý 2</summary>Không thấy ARP là bình thường nếu PC-Hoa vừa ping server (đã nhớ MAC). Bài c1-b6 sẽ giải thích.</details>

### Nhiệm vụ 4: Mở các lớp header

Trong Event List, tìm sự kiện **HTTP đầu tiên tại PC-Hoa** (cột *Last Device* hoặc *At Device* là PC-Hoa). Bấm ô màu của nó → tab **Outbound PDU Details**. Chụp màn hình thấy đủ các lớp header, lưu `pdu-http.png`.

<details><summary>💡 Gợi ý</summary>Cửa sổ PDU Information dài, kéo rộng ra hoặc chụp hai ảnh <code>pdu-http-1.png</code>, <code>pdu-http-2.png</code>.</details>

### Nhiệm vụ 5: Switch đọc tới tầng nào

Tìm một sự kiện HTTP hoặc TCP **tại SW-SaoMai**. Mở tab **OSI Model**. Chụp màn hình, lưu `osi-switch.png`.

### Nhiệm vụ 6: Trả lời câu hỏi

Tạo `bai-lam/c1-b2/cau-hoi.md`, trả lời dựa trên ảnh bạn vừa chụp:

1. Liệt kê các lớp header trong gói HTTP ở nhiệm vụ 4, **từ ngoài vào trong**. Mỗi lớp thuộc tầng OSI nào?
2. Trong gói đó: IP nguồn, IP đích, **cổng nguồn**, **cổng đích** là bao nhiêu? Vì sao cổng đích là số đó?
3. Ở SW-SaoMai, tab OSI Model cho thấy switch xử lý tới tầng mấy? Vì sao switch không cần đọc tầng 3?
4. Trước gói HTTP đầu tiên có những sự kiện TCP nào? Quá trình đó tên là gì, để làm gì?
5. Chị Hoa đổi sang `https://192.168.10.100`. Cổng đích đổi thành bao nhiêu? Trên mạng thật, kẻ bắt trộm gói tin còn đọc được nội dung trang web không, vì sao?

## 🏆 Thử thách thêm (không chấm điểm)

1. Bật thêm **ICMP** trong filter, ping từ PC-Lan tới server. So sánh lớp header của gói ICMP với gói HTTP: gói ICMP thiếu tầng nào?
2. Trên Kali, chạy `curl -v http://example.com` và đọc các dòng bắt đầu bằng `>`: đó là header HTTP mà bạn vừa thấy trong Packet Tracer.

## 📤 Nộp bài

Trong `bai-lam/c1-b2/`:

| File | Nội dung |
|---|---|
| `mang.pkt` | File Packet Tracer có máy chủ web |
| `web.png` | Trình duyệt PC-Hoa mở được trang |
| `event-list.png` | Event List có sự kiện TCP và HTTP |
| `pdu-http.png` (có thể kèm `-1`, `-2`) | Outbound PDU Details của gói HTTP tại PC-Hoa |
| `osi-switch.png` | Tab OSI Model tại SW-SaoMai |
| `cau-hoi.md` | Trả lời 5 câu hỏi |

## ✅ Tiêu chí chấm

| # | Tiêu chí | Bằng chứng | Điểm |
|---|---|---|---|
| 1 | Trình duyệt PC-Hoa hiện trang của `192.168.10.100` | `web.png` | 10 |
| 2 | Event List ở chế độ Simulation có sự kiện TCP và HTTP giữa PC-Hoa và Web-SaoMai | `event-list.png` | 15 |
| 3 | Ảnh PDU Details thấy các lớp Ethernet, IP, TCP, HTTP của gói đi từ PC-Hoa | `pdu-http*.png` | 15 |
| 4 | Ảnh OSI Model tại switch chỉ có tầng 1 và tầng 2 được xử lý | `osi-switch.png` | 10 |
| 5 | Câu 1: thứ tự Ethernet → IP → TCP → HTTP, gán đúng tầng 2, 3, 4, 7 | `cau-hoi.md` | 10 |
| 6 | Câu 2: IP và cổng khớp với ảnh PDU; cổng đích 80 vì là HTTP; cổng nguồn là số lớn do client chọn | `cau-hoi.md` | 15 |
| 7 | Câu 3: tầng 2; switch chuyển frame theo địa chỉ MAC, không cần IP | `cau-hoi.md` | 10 |
| 8 | Câu 4: SYN, SYN-ACK, ACK = bắt tay ba bước để mở kết nối TCP tin cậy; câu 5: cổng 443, nội dung bị TLS mã hoá nên kẻ bắt gói không đọc được | `cau-hoi.md` | 15 |
| | **Tổng** | | **100** |

## Sau khi xong

Trả lời Antigravity độ khó, mức tự tin, giờ học và chỗ vướng. Ghi rõ nếu bạn còn lẫn thứ tự các tầng: bài sau sẽ dùng lại liên tục.
