# Course 3 · Switching & VLAN

> Course thứ ba của giáo trình **Mạng máy tính cho Cybersecurity & CCNA**. Tổng thời lượng: **~15,5 giờ** (6 bài, mỗi bài có một lab trong Packet Tracer, và 1 bài kiểm tra tổng hợp).

## 🎯 Mục tiêu của course

Học xong course này, bạn có thể:

- Quản trị switch từ xa an toàn bằng **SSH**, tắt Telnet, đặt địa chỉ quản trị và default gateway cho switch.
- Chia một switch thành nhiều mạng logic bằng **VLAN**, gán cổng đúng phòng ban, tách VLAN quản trị.
- Nối nhiều switch bằng **trunk 802.1Q**, chọn native VLAN và danh sách VLAN được phép, chặn DTP.
- Cho các VLAN nói chuyện với nhau bằng **router-on-a-stick** và bằng **switch lớp 3** (`3650-24PS`).
- Đọc **Spanning Tree**: biết switch nào là root, cổng nào bị chặn, chỉnh root đúng chỗ; gộp hai dây thành một **EtherChannel**.
- Khoá cổng switch trước tấn công lớp 2: **port-security**, **BPDU Guard**, **DHCP snooping**, cổng không dùng cho vào VLAN "hố đen".

## 📚 Danh sách bài học

| # | Bài | Mã | Thời lượng | Kỹ năng chính | Học | Lab |
|---|---|---|---|---|---|---|
| 1 | Cấu hình switch cơ bản và SSH | `c3-b1` | ~2 giờ | SVI quản trị, default-gateway, SSH, tắt Telnet | [bai-hoc](bai-01-switch-co-ban-ssh/bai-hoc.md) | [lab](bai-01-switch-co-ban-ssh/lab.md) |
| 2 | VLAN | `c3-b2` | ~2 giờ | tạo VLAN, gán cổng access, VLAN quản trị | [bai-hoc](bai-02-vlan/bai-hoc.md) | [lab](bai-02-vlan/lab.md) |
| 3 | Trunk 802.1Q | `c3-b3` | ~2 giờ | trunk, native VLAN, allowed VLAN, DTP, VLAN hopping | [bai-hoc](bai-03-trunk-8021q/bai-hoc.md) | [lab](bai-03-trunk-8021q/lab.md) |
| 4 | Định tuyến giữa các VLAN | `c3-b4` | ~2,5 giờ | router-on-a-stick, subinterface, SVI trên switch lớp 3 | [bai-hoc](bai-04-dinh-tuyen-giua-vlan/bai-hoc.md) | [lab](bai-04-dinh-tuyen-giua-vlan/lab.md) |
| 5 | STP và EtherChannel | `c3-b5` | ~2,5 giờ | root bridge, Rapid PVST+, PortFast, BPDU Guard, LACP | [bai-hoc](bai-05-stp-etherchannel/bai-hoc.md) | [lab](bai-05-stp-etherchannel/lab.md) |
| 6 | Bảo mật lớp 2 | `c3-b6` | ~2,5 giờ | port-security, DHCP snooping, DAI, cổng không dùng | [bai-hoc](bai-06-bao-mat-lop-2/bai-hoc.md) | [lab](bai-06-bao-mat-lop-2/lab.md) |

Học **theo thứ tự**: VLAN cần cho trunk, trunk cần cho định tuyến giữa VLAN, và cả ba cần cho STP và bảo mật lớp 2.

## 🗺️ VLAN của Sao Mai dùng xuyên suốt course

| VLAN | Tên (trong cấu hình, không dấu) | Mạng | Gateway |
|---|---|---|---|
| 10 | `KeToan` | 10.10.10.0/24 | 10.10.10.1 |
| 20 | `KinhDoanh` | 10.10.20.0/24 | 10.10.20.1 |
| 30 | `IT` | 10.10.30.0/24 | 10.10.30.1 |
| 99 | `QuanTri` | 10.10.99.0/24 | 10.10.99.1 |
| 999 | `BLACKHOLE` | (không dùng, native VLAN) | |

Mật khẩu lab dùng chung: `enable secret` là `SaoMai@Enable1`, console `SaoMai@Con1`, tài khoản SSH `admin` / `SaoMai@Admin1`. Chỉ dùng trong lab.

## 🚀 Cách bắt đầu

Với mỗi bài:

1. Đọc `bai-hoc.md`, mở Packet Tracer gõ lại các ví dụ (đừng chỉ đọc).
2. Làm `lab.md` cạnh bài học. Kẹt thì mở **💡 Gợi ý** từng nấc, hoặc hỏi AI kèm output `show ...`.
3. Lưu bằng chứng vào `bai-lam/<mã bài>/` theo mục **📤 Nộp bài** cuối lab. Output dài thì gõ `terminal length 0` trước. Mẹo: [bai-lam/README.md](../bai-lam/README.md).
4. Mở Antigravity tại thư mục giáo trình, dán **Lời nhắc 1** trong [PROMPT-ANTIGRAVITY.md](../PROMPT-ANTIGRAVITY.md). Lab thường cần **100%**: chưa đạt thì sửa và nộp lại.
5. Trả lời AI: độ khó (1–5), mức tự tin (1–5), giờ học và chỗ vướng.

> 💡 Switch lớp 3 `3650-24PS` trong Packet Tracer **mới kéo ra không có nguồn**: mở tab *Physical*, kéo module `AC-POWER-SUPPLY` vào ô nguồn trống rồi mới cấu hình.

## 🧪 Kiểm tra tổng hợp (`c3-kt`, ~2 giờ)

Học xong 6 bài thì làm bài kiểm tra tổng hợp trước khi đánh giá course:

1. Ôn nhanh: [kiem-tra-tong-hop/bai-hoc.md](kiem-tra-tong-hop/bai-hoc.md), bản đồ kiến thức và câu hỏi tự kiểm tra.
2. Làm lab: [kiem-tra-tong-hop/lab.md](kiem-tra-tong-hop/lab.md). Dựng tầng mới của Sao Mai từ đầu. Lần đầu đừng mở lại bài học, chỉ dùng `?` trong CLI.
3. Đạt từ **80%** là qua course. Mỗi tiêu chí ghi mã bài, tiêu chí nào chưa đạt thì ôn lại đúng bài đó.

## ✅ Khi xong course

1. Kiểm tra 7 dòng `c3-b1` → `c3-kt` trong Excel đã là **✅ Xong**, có điểm lab và ghi chú chỗ vướng.
2. Mở **Claude Code** tại thư mục giáo trình và gõ:

   ```text
   /danh-gia-course 3
   ```

3. AI đọc tiến độ, kết quả chấm và ghi chú của bạn, rồi chỉ ra điểm mạnh, chỗ cần ôn và cách học Course 4 hiệu quả hơn.

➡️ **Course tiếp theo:** [Course 4 · Định tuyến (Routing)](../course-04-dinh-tuyen/README.md)
