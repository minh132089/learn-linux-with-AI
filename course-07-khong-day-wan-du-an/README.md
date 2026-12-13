# Course 7 · Không dây, WAN, tự động hoá & dự án

> Course cuối của giáo trình **Mạng máy tính cho Cybersecurity & CCNA**. Tổng thời lượng: **~14,5 giờ** (5 bài, mỗi bài có một lab, bài 5 là dự án cuối, và 1 bài kiểm tra tổng hợp).

*Sao Mai* đã có trụ sở, chi nhánh, máy chủ và một đội SOC nhỏ. Course này lấp những mảnh còn thiếu để thành một mạng doanh nghiệp đúng nghĩa: **Wi-Fi** an toàn cho nhân viên và khách, **WAN và VPN** nối các văn phòng, **tự động hoá** để quản trị nhiều thiết bị, và **quy trình xử lý sự cố** có phương pháp. Cuối course, bạn tự thiết kế, dựng, bảo mật và kiểm thử cả mạng Sao Mai trong dự án cuối.

## 🎯 Mục tiêu của course

Học xong course này, bạn có thể:

- Giải thích nguyên lý Wi-Fi (băng tần, kênh, SSID, AP và WLC), so sánh WPA2 và WPA3, cấu hình mạng không dây WPA2-PSK cho nhân viên và mạng khách tách biệt trong Packet Tracer.
- Mô tả các kiểu kết nối WAN, VPN site-to-site và remote access, IPsec, ảo hoá và cloud; dựng **đường hầm GRE** giữa hai văn phòng qua "Internet".
- Giải thích SDN, REST API, đọc JSON và YAML, đọc hiểu playbook Ansible, viết script Python nhỏ xử lý output của thiết bị.
- Xử lý sự cố theo phương pháp (top-down, bottom-up, chia đôi, đi theo đường gói), ghi nhật ký sự cố rõ ràng.
- Thiết kế, dựng, bảo mật và kiểm thử một mạng hoàn chỉnh cho công ty nhỏ, viết báo cáo kỹ thuật.

## 📚 Danh sách bài học

| # | Bài | Mã | Thời lượng | Kỹ năng chính | Học | Lab |
|---|---|---|---|---|---|---|
| 1 | Mạng không dây (WLAN) | `c7-b1` | ~2 giờ | SSID, kênh, AP/WLC, WPA2/WPA3, Wi-Fi nhân viên và khách trong PT | [bai-hoc](bai-01-mang-khong-day/bai-hoc.md) | [lab](bai-01-mang-khong-day/lab.md) |
| 2 | WAN, VPN và mạng đám mây | `c7-b2` | ~2 giờ | kiến trúc WAN, IPsec VPN, GRE, ảo hoá, VPC | [bai-hoc](bai-02-wan-vpn-cloud/bai-hoc.md) | [lab](bai-02-wan-vpn-cloud/lab.md) |
| 3 | Tự động hoá mạng | `c7-b3` | ~2 giờ | SDN, REST API, JSON, YAML, Ansible, Python | [bai-hoc](bai-03-tu-dong-hoa-mang/bai-hoc.md) | [lab](bai-03-tu-dong-hoa-mang/lab.md) |
| 4 | Xử lý sự cố mạng có phương pháp | `c7-b4` | ~2,5 giờ | từ tầng 1 lên tầng 7, chia đôi, nhật ký sự cố | [bai-hoc](bai-04-xu-ly-su-co/bai-hoc.md) | [lab](bai-04-xu-ly-su-co/lab.md) |
| 5 | Dự án cuối: mạng an toàn cho công ty nhỏ | `c7-b5` | ~4 giờ | thiết kế, dựng, bảo mật, kiểm thử, báo cáo | [bai-hoc](bai-05-du-an-cuoi/bai-hoc.md) | [lab](bai-05-du-an-cuoi/lab.md) |

Học **theo thứ tự**. Dự án cuối dùng lại gần như mọi thứ từ Course 1 tới Course 7: nên làm khi các bài trước đã xong.

## 🚀 Cách bắt đầu

Với mỗi bài:

1. Đọc `bai-hoc.md`, mở Packet Tracer (bài 3 thì mở Kali hoặc Python trên Windows) làm theo ví dụ.
2. Làm `lab.md` cạnh bài học. Kẹt thì mở **💡 Gợi ý** từng nấc, hoặc hỏi AI kèm ảnh chụp/output.
3. Lưu bằng chứng vào `bai-lam/<mã bài>/` theo mục **📤 Nộp bài** cuối lab. Mẹo copy output và chụp màn hình: [bai-lam/README.md](../bai-lam/README.md).
4. Mở Antigravity tại thư mục giáo trình, dán **Lời nhắc 1** trong [PROMPT-ANTIGRAVITY.md](../PROMPT-ANTIGRAVITY.md). AI chấm theo bảng **✅ Tiêu chí chấm**, ghi điểm vào Excel. Lab thường cần **100%**: chưa đạt thì sửa và nộp lại.
5. Trả lời AI: độ khó (1–5), mức tự tin (1–5), giờ học và chỗ vướng.

> 💡 Dự án cuối (`c7-b5`) dài khoảng 4 giờ: chia làm 2–3 buổi, lưu file `.pkt` sau mỗi phần. Đọc kỹ cả lab trước khi kéo thiết bị đầu tiên.

## 🧪 Kiểm tra tổng hợp (`c7-kt`, ~2 giờ)

Học xong 5 bài thì làm bài kiểm tra tổng hợp trước khi đánh giá course:

1. Ôn nhanh: [kiem-tra-tong-hop/bai-hoc.md](kiem-tra-tong-hop/bai-hoc.md), bản đồ kiến thức và câu hỏi tự kiểm tra.
2. Làm lab: [kiem-tra-tong-hop/lab.md](kiem-tra-tong-hop/lab.md). Lần đầu đừng mở lại bài học, chỉ dùng `?` trong CLI và `--help`.
3. Đạt từ **80%** là qua course. Mỗi tiêu chí ghi mã bài, tiêu chí nào chưa đạt thì ôn lại đúng bài đó.

## ✅ Khi xong course

1. Kiểm tra 6 dòng `c7-b1` → `c7-kt` trong Excel đã là **✅ Xong**, có điểm lab và ghi chú chỗ vướng.
2. Mở **Claude Code** tại thư mục giáo trình và gõ:

   ```text
   /danh-gia-course 7
   ```

3. AI đọc tiến độ, kết quả chấm và ghi chú của bạn, rồi chỉ ra điểm mạnh, chỗ cần ôn và hướng học tiếp.

## 🎓 Chúc mừng bạn đã đi hết giáo trình

Từ "mạng máy tính là gì" ở c1-b1, bạn đã tự dựng, bảo mật, kiểm thử và viết báo cáo cho cả mạng của một công ty. Đó là nền rất chắc cho cả hai hướng: **kỹ sư mạng** và **người làm bảo mật**.

Gợi ý bước tiếp theo:

- **Thi CCNA 200-301**: giáo trình phủ phần lớn đề thi nhưng chưa đủ để đi thi. Học thêm khoá *CCNA: Introduction to Networks*, *Switching, Routing, and Wireless Essentials*, *Enterprise Networking, Security, and Automation* trên Cisco NetAcad, làm nhiều đề luyện và ôn lại các bài bạn có điểm "tự tin" thấp trong Excel.
- **Hướng bảo mật**: luyện tiếp trên LabEx, TryHackMe, Hack The Box (chỉ nền tảng hợp pháp); tìm hiểu chứng chỉ CompTIA Security+ hoặc Cisco CyberOps Associate.
- **Hướng tự động hoá**: học Python sâu hơn, thử Cisco DevNet Sandbox (thiết bị thật miễn phí để gọi API), Ansible với thiết bị ảo.
- Giữ thói quen tốt nhất của giáo trình: **làm thật, ghi bằng chứng, giải thích vì sao**.
