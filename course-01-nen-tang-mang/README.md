# Course 1 · Nền tảng mạng & Packet Tracer

> Course đầu tiên của giáo trình **Mạng máy tính cho Cybersecurity & CCNA**. Tổng thời lượng: **~15 giờ** (6 bài, mỗi bài có một lab trong Packet Tracer, và 1 bài kiểm tra tổng hợp).

## 🎯 Mục tiêu của course

Học xong course này, bạn có thể:

- Giải thích mạng máy tính là gì, phân biệt LAN, WAN, các loại thiết bị và kiểu kết nối.
- Dùng thành thạo Cisco Packet Tracer: dựng sơ đồ, cấu hình PC, xem gói tin đi qua từng tầng ở chế độ Simulation.
- Đi lại trong Cisco IOS CLI, đặt tên và mật khẩu an toàn cho thiết bị, lưu cấu hình.
- Đọc bảng MAC của switch, hiểu vì sao switch biết gửi khung đi cổng nào.
- Đặt địa chỉ IPv4, subnet mask, default gateway; nối hai mạng LAN bằng router.
- Dùng `ping`, `tracert`/`traceroute`, `arp` để kiểm tra kết nối và đoán đúng chỗ hỏng.

## 📚 Danh sách bài học

| # | Bài | Mã | Thời lượng | Kỹ năng chính | Học | Lab |
|---|---|---|---|---|---|---|
| 1 | Mạng máy tính là gì và Packet Tracer | `c1-b1` | ~2 giờ | LAN/WAN, thiết bị, cài Packet Tracer, ping đầu tiên | [bai-hoc](bai-01-mang-va-packet-tracer/bai-hoc.md) | [lab](bai-01-mang-va-packet-tracer/lab.md) |
| 2 | Mô hình OSI và TCP/IP | `c1-b2` | ~2 giờ | 7 tầng, đóng gói, PDU, Simulation mode | [bai-hoc](bai-02-mo-hinh-osi-tcp-ip/bai-hoc.md) | [lab](bai-02-mo-hinh-osi-tcp-ip/lab.md) |
| 3 | Cisco IOS CLI cơ bản | `c1-b3` | ~2,5 giờ | chế độ CLI, hostname, mật khẩu, banner, lưu cấu hình | [bai-hoc](bai-03-cisco-ios-cli/bai-hoc.md) | [lab](bai-03-cisco-ios-cli/lab.md) |
| 4 | Ethernet, địa chỉ MAC và switch | `c1-b4` | ~2 giờ | khung Ethernet, bảng MAC, miền đụng độ/quảng bá | [bai-hoc](bai-04-ethernet-mac-switch/bai-hoc.md) | [lab](bai-04-ethernet-mac-switch/lab.md) |
| 5 | Địa chỉ IPv4 và default gateway | `c1-b5` | ~2,5 giờ | IPv4, mask, gateway, router nối 2 LAN | [bai-hoc](bai-05-ipv4-va-gateway/bai-hoc.md) | [lab](bai-05-ipv4-va-gateway/lab.md) |
| 6 | ARP, ICMP, ping và traceroute | `c1-b6` | ~2 giờ | ARP, ping, tracert, đọc lỗi kết nối | [bai-hoc](bai-06-arp-icmp-ping-traceroute/bai-hoc.md) | [lab](bai-06-arp-icmp-ping-traceroute/lab.md) |

Học **theo thứ tự**: bài sau dùng lại sơ đồ và lệnh của bài trước.

## 🚀 Cách bắt đầu

Với mỗi bài:

1. Đọc `bai-hoc.md`, mở Packet Tracer làm theo ví dụ (đừng chỉ đọc).
2. Làm `lab.md` cạnh bài học. Kẹt thì mở **💡 Gợi ý** từng nấc, hoặc hỏi AI kèm ảnh chụp/output.
3. Lưu bằng chứng vào `bai-lam/<mã bài>/` theo mục **📤 Nộp bài** cuối lab. Mẹo copy output và chụp màn hình: [bai-lam/README.md](../bai-lam/README.md).
4. Mở Antigravity tại thư mục giáo trình, dán **Lời nhắc 1** trong [PROMPT-ANTIGRAVITY.md](../PROMPT-ANTIGRAVITY.md). AI chấm theo bảng **✅ Tiêu chí chấm**, ghi điểm vào Excel. Lab thường cần **100%**: chưa đạt thì sửa và nộp lại.
5. Trả lời AI: độ khó (1–5), mức tự tin (1–5), giờ học và chỗ vướng.

> 💡 Lưu file `.pkt` của mỗi bài vào `bai-lam/<mã bài>/`. Bài sau thường bắt đầu từ sơ đồ của bài trước, mở lại đỡ phải dựng từ đầu.

## 🧪 Kiểm tra tổng hợp (`c1-kt`, ~2 giờ)

Học xong 6 bài thì làm bài kiểm tra tổng hợp trước khi đánh giá course:

1. Ôn nhanh: [kiem-tra-tong-hop/bai-hoc.md](kiem-tra-tong-hop/bai-hoc.md), bản đồ kiến thức và câu hỏi tự kiểm tra.
2. Làm lab: [kiem-tra-tong-hop/lab.md](kiem-tra-tong-hop/lab.md). Lần đầu đừng mở lại bài học, chỉ dùng `?` trong CLI.
3. Đạt từ **80%** là qua course. Mỗi tiêu chí ghi mã bài, tiêu chí nào chưa đạt thì ôn lại đúng bài đó.

## ✅ Khi xong course

1. Kiểm tra 7 dòng `c1-b1` → `c1-kt` trong Excel đã là **✅ Xong**, có điểm lab và ghi chú chỗ vướng.
2. Mở **Claude Code** tại thư mục giáo trình và gõ:

   ```text
   /danh-gia-course 1
   ```

3. AI đọc tiến độ, kết quả chấm và ghi chú của bạn, rồi chỉ ra điểm mạnh, chỗ cần ôn và cách học Course 2 hiệu quả hơn.

➡️ **Course tiếp theo:** [Course 2 · Địa chỉ IP & chia mạng](../course-02-dia-chi-ip-chia-mang/README.md)
