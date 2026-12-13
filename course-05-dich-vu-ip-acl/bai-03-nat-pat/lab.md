# Lab c5-b3 · Ra Internet bằng một địa chỉ

> 📖 Lý thuyết của bài: [bai-hoc.md](bai-hoc.md) · Làm trong **Cisco Packet Tracer** · Nộp bài vào `bai-lam/c5-b3/`

> **Tình huống:** *Sao Mai* ký hợp đồng Internet thật. Nhà mạng cấp khối `198.51.100.0/29` và nói rõ: "Chúng tôi **không** định tuyến địa chỉ private của các anh". Bạn phải cho cả trụ sở lẫn chi nhánh lên mạng bằng **PAT**, và công bố trang web của công ty ra ngoài bằng **static NAT** ở địa chỉ `198.51.100.5`. Xong việc, bạn tò mò thử từ phía Internet xem ngoài cổng web, máy chủ còn lộ gì...

## Sơ đồ

Mạng của lab c5-b2, thêm phía Internet:

```text
                                Web-Internet 203.0.113.10
                                        │
                                   G0/1 .1 (203.0.113.0/24)
                                     R-ISP
                                   G0/0 .1
                                        │ 198.51.100.0/29
                                   G0/2 .2
 PC-CN1 ── R-CN1 ── G0/0 ──────── G0/0 R-HQ G0/1 ══ trunk ══ SW-HQ ── VLAN 10, 20, 30, 50
          172.16.1.0/24                                          Web-SaoMai 10.10.50.10
```

| Thiết bị | Cổng | IPv4 | Mask | Gateway |
|---|---|---|---|---|
| R-ISP (2911) | G0/0 | 198.51.100.1 | 255.255.255.248 | |
| R-ISP | G0/1 | 203.0.113.1 | 255.255.255.0 | |
| Web-Internet (Server) | | 203.0.113.10 | 255.255.255.0 | 203.0.113.1 |
| R-HQ | G0/2 | 198.51.100.2 | 255.255.255.248 | |

R-ISP **không có** tuyến tĩnh nào. R-HQ thêm default route ra `198.51.100.1`.

## Yêu cầu NAT trên R-HQ

| Mục | Yêu cầu |
|---|---|
| Phía trong (`inside`) | G0/0 và cả 4 subinterface G0/1.10, .20, .30, .50 |
| Phía ngoài (`outside`) | G0/2 |
| PAT | Mọi mạng `10.10.x.0/24` của trụ sở và `172.16.1.0/24` của chi nhánh, dùng IP của G0/2, chọn bằng `access-list 1` |
| Static NAT | Web-SaoMai `10.10.50.10` ↔ `198.51.100.5` |

## Chuẩn bị

Mở `bai-lam/c5-b2/mang.pkt`, **Save As** thành `bai-lam/c5-b3/mang.pkt`. Thêm R-ISP và Web-Internet (nối router với server bằng dây *Automatic* hoặc *Copper Cross-Over*). Trên Web-Internet, sửa `index.html` để trang hiện `Internet - may chu ngoai`.

## Nhiệm vụ

### Nhiệm vụ 1: Thử trước khi có NAT

Cấu hình IP cho R-ISP, Web-Internet, G0/2 của R-HQ và default route của R-HQ. Gom vào `truoc-nat.txt`:

- PC-KD1 ping `203.0.113.10`
- R-HQ ping `203.0.113.10`
- `show ip route` của R-ISP

### Nhiệm vụ 2: PAT cho nhân viên

Cấu hình PAT theo bảng yêu cầu. Rồi:

1. PC-KD1 ping `203.0.113.10` và mở `http://203.0.113.10` trên trình duyệt. Chụp trình duyệt, lưu `web-internet.png`.
2. PC-CN1 ping `203.0.113.10`.
3. **Ngay sau đó** chạy `show ip nat translations` trên R-HQ.

Copy hai lần ping và bảng NAT vào `pat.txt`.

<details><summary>💡 Gợi ý 1</summary>Ba phần: đánh dấu cổng (inside/outside), một ACL standard chọn nguồn, một lệnh <code>ip nat inside source list ...</code> có chữ <code>overload</code>.</details>
<details><summary>💡 Gợi ý 2</summary>Trụ sở ra được mà chi nhánh không: gói của chi nhánh vào R-HQ qua cổng nào? Cổng đó đã là <code>inside</code> chưa, và ACL đã có mạng chi nhánh chưa?</details>

### Nhiệm vụ 3: Công bố trang web

Cấu hình static NAT cho Web-SaoMai. Từ **Web-Internet**:

1. Mở trình duyệt `http://198.51.100.5`. Chụp, lưu `web-tu-ngoai.png` (phải thấy `Web-SaoMai noi bo`).
2. Command Prompt: `ping 198.51.100.5`.

Trên R-HQ chạy `show ip nat translations`. Copy ping và bảng NAT vào `static.txt`.

### Nhiệm vụ 4: Một phòng không ra được mạng

1. Trên R-HQ, gỡ `ip nat inside` khỏi G0/1.20, rồi `clear ip nat translation *`.
2. PC-KD1 ping `203.0.113.10`; PC-KT1 ping `203.0.113.10`.
3. Gắn lại `ip nat inside` cho G0/1.20. PC-KD1 ping lại.

Copy cả ba bước vào `loi-nat.txt`.

### Nhiệm vụ 5: NAT có phải tường lửa?

Từ Web-Internet (Command Prompt): `ftp 198.51.100.5`. **Không cần đăng nhập**: thấy máy chủ chào và hỏi `Username` là đủ. Copy những gì hiện ra vào `ftp-tu-ngoai.txt` (thoát bằng `quit` hoặc đóng cửa sổ).

### Nhiệm vụ 6: Lưu cấu hình

Lưu cấu hình R-HQ, R-ISP. Copy `show running-config` vào `HQ-run.txt` và `ISP-run.txt`.

### Nhiệm vụ 7: Trả lời câu hỏi

Tạo `bai-lam/c5-b3/cau-hoi.md`:

1. `truoc-nat.txt`: vì sao R-HQ ping được `203.0.113.10` mà PC-KD1 thì không?
2. Chọn một dòng `tcp` trong `pat.txt`: inside local, inside global, outside global là gì?
3. PC-KD1 và PC-CN1 cùng ra ngoài bằng `198.51.100.2`. Router phân biệt gói trả lời của ai nhờ đâu?
4. Web-Internet thấy kết nối đến từ địa chỉ nào? Nếu một ngày trang ngoài báo "máy ở 198.51.100.2 tấn công chúng tôi", Sao Mai cần gì để biết là máy nội bộ nào?
5. `ftp-tu-ngoai.txt` nói gì về câu "có NAT là an toàn"? Muốn người ngoài **chỉ** vào được cổng 80 của Web-SaoMai thì cần thêm gì?
6. ISP cấp `198.51.100.0/29`. Sau khi dùng `.1`, `.2`, `.5`, còn những địa chỉ nào dùng được cho static NAT khác?

## 🏆 Thử thách thêm (không chấm điểm)

1. `show ip nat statistics`: đếm số dòng, xem dòng Inside/Outside interfaces.
2. `debug ip nat`, ping một lần từ PC-IT1, đọc dòng `NAT: s=... ->...`. Nhớ `undebug all`.
3. Đổi PAT sang dùng pool `198.51.100.3`–`198.51.100.4` có `overload`. Inside global trong bảng đổi thế nào?

## 📤 Nộp bài

Trong `bai-lam/c5-b3/`:

| File | Nội dung |
|---|---|
| `mang.pkt` | File Packet Tracer (NAT hoạt động đầy đủ) |
| `truoc-nat.txt` | Thử trước khi có NAT |
| `pat.txt`, `web-internet.png` | PAT cho nhân viên |
| `static.txt`, `web-tu-ngoai.png` | Static NAT cho Web-SaoMai |
| `loi-nat.txt` | Gỡ và gắn lại `ip nat inside` |
| `ftp-tu-ngoai.txt` | FTP từ Internet vào 198.51.100.5 |
| `HQ-run.txt`, `ISP-run.txt` | Cấu hình |
| `cau-hoi.md` | Trả lời 6 câu hỏi |

## ✅ Tiêu chí chấm

| # | Tiêu chí | Bằng chứng | Điểm |
|---|---|---|---|
| 1 | Trước NAT: PC-KD1 `Request timed out`, R-HQ ping thành công; bảng R-ISP không có tuyến 10.x hay 172.16.x | `truoc-nat.txt` | 10 |
| 2 | R-HQ: `ip nat inside` trên G0/0 và 4 subinterface, `ip nat outside` trên G0/2; `access-list 1` bao 10.10.0.0/16 (hoặc từng /24) và 172.16.1.0/24; lệnh PAT dùng `interface GigabitEthernet0/2 overload`; dòng static 10.10.50.10 ↔ 198.51.100.5; default route tới 198.51.100.1 | `HQ-run.txt` | 20 |
| 3 | PC-KD1 và PC-CN1 ping thành công; bảng NAT có inside global `198.51.100.2` với inside local 10.10.20.x và 172.16.1.x | `pat.txt` | 15 |
| 4 | Trình duyệt PC-KD1 hiện `Internet - may chu ngoai` | `web-internet.png` | 5 |
| 5 | Web-Internet mở `198.51.100.5` thấy `Web-SaoMai noi bo`, ping thành công; bảng NAT có dòng static `198.51.100.5  10.10.50.10` | `web-tu-ngoai.png`, `static.txt` | 15 |
| 6 | Khi gỡ inside: PC-KD1 lỗi, PC-KT1 vẫn thành công; gắn lại thì PC-KD1 thành công | `loi-nat.txt` | 10 |
| 7 | FTP từ Internet tới 198.51.100.5 được máy chủ trả lời (lời chào hoặc hỏi Username) | `ftp-tu-ngoai.txt` | 5 |
| 8 | Câu 1–3: router gửi bằng IP công cộng của G0/2 còn gói của PC mang IP private, ISP không có đường về; xác định đúng ba địa chỉ trong dòng đã chọn; PAT phân biệt bằng số cổng nguồn | `cau-hoi.md` | 10 |
| 9 | Câu 4–6: thấy 198.51.100.2, cần log/bảng NAT có thời gian để lần ra máy nội bộ; static NAT mở mọi cổng, cần ACL (hoặc tường lửa) chỉ cho cổng 80; còn .3, .4, .6 | `cau-hoi.md` | 10 |
| | **Tổng** | | **100** |

## Sau khi xong

Trả lời Antigravity độ khó, mức tự tin, giờ học và chỗ vướng. Câu 5 là cầu nối sang hai bài ACL: giữ câu trả lời của bạn để so lại ở c5-b5.
