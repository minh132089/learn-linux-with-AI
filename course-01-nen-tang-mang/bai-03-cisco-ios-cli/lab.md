# Lab c1-b3 · Khoá cửa switch và router

> 📖 Lý thuyết của bài: [bai-hoc.md](bai-hoc.md) · Làm trong **Cisco Packet Tracer** · Nộp bài vào `bai-lam/c1-b3/`

> **Tình huống:** Công ty *Sao Mai* vừa mua thêm một router để sau này nối mạng ra ngoài. Anh Nam (nhân viên kinh doanh) ngồi gần tủ mạng và tò mò cắm thử cáp console. Trên thiết bị chưa có mật khẩu nào: ai cắm vào cũng đổi được cấu hình. Bạn phải làm **cấu hình nền an toàn** cho cả switch và router, rồi chứng minh nó còn sau khi khởi động lại.

## Sơ đồ

```text
 PC-Lan  PC-Hoa  PC-Nam  May-In  Web-SaoMai
   └───────┴───────┼───────┴───────┘
              SW-SaoMai (2960) Gi0/1
                   │
              G0/0 R-SaoMai (2911)
```

Dây giữa switch và router sẽ **đỏ**: cổng router mặc định bị tắt. Bình thường, bài c1-b5 mới bật.

## Yêu cầu cấu hình

| Mục | SW-SaoMai | R-SaoMai |
|---|---|---|
| Hostname | `SW-SaoMai` | `R-SaoMai` |
| Mật khẩu vào chế độ `#` (băm) | `SaoMai@Enable1` | `SaoMai@Enable1` |
| Mật khẩu console | `SaoMai@Con1` | `SaoMai@Con1` |
| Console: không chen thông báo, tự thoát sau 5 phút | có | có |
| Mã hoá mật khẩu chữ thường | có | có |
| Banner đăng nhập (không dấu) | cảnh báo chỉ người được cấp quyền mới truy cập | như switch |
| Không tra DNS khi gõ sai | có | có |
| Đã lưu vào startup-config | có | có |

> Mật khẩu ở đây chỉ dùng cho lab. Ngoài đời, mỗi thiết bị một mật khẩu riêng, dài, lưu trong trình quản lý mật khẩu.

## Chuẩn bị

Mở `bai-lam/c1-b2/mang.pkt`, **Save As** thành `bai-lam/c1-b3/mang.pkt`. Thêm router **2911**, đổi tên `R-SaoMai`, nối cổng `GigabitEthernet0/0` của router với cổng `GigabitEthernet0/1` của switch (dùng dây *Copper Straight-Through* để chọn đúng cổng).

## Nhiệm vụ

### Nhiệm vụ 1: Cấu hình nền cho switch

Vào CLI của switch, làm đủ các mục trong bảng yêu cầu. Lưu cấu hình. Sau đó chạy `show running-config` và `show startup-config`, copy output vào `SW-run.txt` và `SW-start.txt`.

<details><summary>💡 Gợi ý 1</summary>Thứ tự: <code>enable</code> → <code>configure terminal</code> → <code>hostname</code> → ... Tham khảo mục 4 của bài học, nhưng tự gõ, đừng copy cả khối.</details>
<details><summary>💡 Gợi ý 2</summary>Output dài bị <code>--More--</code>: ở chế độ <code>#</code> gõ <code>terminal length 0</code> trước rồi mới <code>show</code>.</details>

### Nhiệm vụ 2: Cấu hình nền cho router

Vào CLI của router (trả lời `no` câu hỏi initial configuration dialog), làm y như switch. Lưu cấu hình, copy `show running-config` vào `R-run.txt`, `show startup-config` vào `R-start.txt`.

### Nhiệm vụ 3: Kiểm tra cửa đã khoá

Trên switch, gõ `end` rồi `exit` cho tới khi thoát hẳn. Bấm Enter. Bạn phải thấy banner, rồi bị hỏi mật khẩu console; gõ `enable` thì bị hỏi mật khẩu thứ hai. Chụp màn hình CLI thấy đủ ba thứ đó, lưu `dang-nhap.png`.

<details><summary>💡 Gợi ý</summary>Không bị hỏi mật khẩu console: kiểm tra trong <code>line console 0</code> đã có <code>login</code> chưa.</details>

### Nhiệm vụ 4: Hai mật khẩu enable

Trên router, thêm `enable password Yeu123` (mật khẩu yếu, kiểu cũ). Thoát về `>`, thử `enable` bằng `Yeu123`, rồi bằng `SaoMai@Enable1`. Ghi lại cái nào vào được. Sau đó **xoá** dòng `enable password` (dùng `no`), lưu lại.

### Nhiệm vụ 5: Chưa lưu thì sao

Trên router: đổi `hostname R-Test` nhưng **không lưu**. Gõ `reload`, xác nhận (nếu hỏi lưu cấu hình thì trả lời `no`). Chờ router khởi động lại và quan sát dấu nhắc. Ghi lại tên bạn thấy sau khi khởi động.

### Nhiệm vụ 6: Trả lời câu hỏi

Tạo `bai-lam/c1-b3/cau-hoi.md`:

1. Dòng `enable secret` trong `SW-run.txt` trông thế nào (chép lại)? Con số sau chữ `secret` cho biết gì?
2. Dòng `password` dưới `line con 0` trông thế nào? Vì sao kiểu này vẫn bị coi là yếu?
3. Nhiệm vụ 4: mật khẩu nào vào được chế độ `#`? Vì sao không nên để dòng `enable password` trong cấu hình?
4. Nhiệm vụ 5: sau `reload`, router tên gì? Giải thích bằng hai khái niệm running-config và startup-config.
5. Vì sao banner không nên viết "Welcome" hay "Chao mung"?

## 🏆 Thử thách thêm (không chấm điểm)

1. Chép chuỗi sau `password 7` vào một trang "Cisco type 7 decoder" trên mạng (chỉ với mật khẩu lab). Mất bao lâu để thấy mật khẩu gốc?
2. Thêm `security passwords min-length 10` trên router rồi thử đặt `enable secret abc`. Chuyện gì xảy ra?
3. Tìm hiểu `login block-for 120 attempts 3 within 60`: nó chống kiểu tấn công nào?

## 📤 Nộp bài

Trong `bai-lam/c1-b3/`:

| File | Nội dung |
|---|---|
| `mang.pkt` | File Packet Tracer |
| `SW-run.txt`, `SW-start.txt` | `show running-config`, `show startup-config` của switch |
| `R-run.txt`, `R-start.txt` | Như trên cho router, chụp **sau** nhiệm vụ 4 và 5 |
| `dang-nhap.png` | Banner + hỏi mật khẩu console + hỏi mật khẩu enable |
| `cau-hoi.md` | Trả lời 5 câu hỏi |

## ✅ Tiêu chí chấm

| # | Tiêu chí | Bằng chứng | Điểm |
|---|---|---|---|
| 1 | Hostname đúng trên cả hai thiết bị | `SW-run.txt`, `R-run.txt` | 5 |
| 2 | Cả hai có `enable secret` (dạng băm), router **không còn** dòng `enable password` | `*-run.txt` | 15 |
| 3 | `line con 0` có `password`, `login`, `logging synchronous`, `exec-timeout 5 0` trên cả hai | `*-run.txt` | 15 |
| 4 | Có `service password-encryption`, mật khẩu console hiện dạng `password 7 ...` | `*-run.txt` | 10 |
| 5 | Có `banner motd` mang ý cảnh báo, và `no ip domain-lookup` trên cả hai | `*-run.txt` | 10 |
| 6 | startup-config có và khớp các mục trên (đã lưu) trên cả hai thiết bị | `*-start.txt` | 15 |
| 7 | Ảnh thấy banner, lời hỏi mật khẩu console và mật khẩu enable | `dang-nhap.png` | 10 |
| 8 | Câu 1–2: chép đúng dòng, nêu đúng nghĩa con số (5 = băm MD5; 8, 9 = băm mạnh hơn), kiểu 7 giải ngược được | `cau-hoi.md` | 10 |
| 9 | Câu 3–5: `enable secret` thắng; router quay về `R-SaoMai` vì cấu hình chưa lưu chỉ nằm trong RAM; banner "Welcome" có thể bị coi là lời mời, khó xử lý pháp lý | `cau-hoi.md` | 10 |
| | **Tổng** | | **100** |

## Sau khi xong

Trả lời Antigravity độ khó, mức tự tin, giờ học và chỗ vướng. Nếu bạn hay gõ nhầm chế độ (`Invalid input`), ghi lại: đó là chỗ cần luyện thêm.
