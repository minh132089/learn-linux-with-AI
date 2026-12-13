# Course 6 · Mạng cho cybersecurity trên Kali

> Course thứ sáu của giáo trình **Mạng máy tính cho Cybersecurity & CCNA**. Tổng thời lượng: **~15,5 giờ** (6 bài, mỗi bài có một lab làm **trên Kali**, và 1 bài kiểm tra tổng hợp).

Năm course trước, bạn dựng và cấu hình mạng trong Packet Tracer. Course này đổi góc nhìn: bạn là **thực tập sinh SOC** (trung tâm giám sát an ninh) của *Sao Mai*, dùng Kali để **quan sát, kiểm tra và bảo vệ** mạng: xem máy đang mở cổng nào, bắt gói, đọc gói, quét cổng, nhận diện tấn công lớp 2 và dựng tường lửa.

## 🎯 Mục tiêu của course

Học xong course này, bạn có thể:

- So sánh TCP và UDP, đọc trạng thái kết nối bằng `ss`, lần từ một cổng lạ ra tiến trình đứng sau nó.
- Bắt gói bằng `tcpdump` với capture filter BPF, lưu và đọc lại file pcap, đếm gói theo bộ lọc.
- Phân tích pcap bằng Wireshark và `tshark`: display filter, Follow TCP Stream, thống kê; thấy tận mắt vì sao giao thức chữ rõ (cleartext) nguy hiểm.
- Quét cổng bằng `nmap` đúng luật: chọn kiểu quét, đọc `open`/`closed`/`filtered`, lưu kết quả.
- Nhận diện ARP spoofing, MAC flooding, DHCP giả mạo trong file pcap và ghép với cấu hình phòng thủ Cisco đã học ở Course 3.
- Viết tường lửa `nftables` có trạng thái (stateful), so sánh với ACL Cisco và security group, network ACL trên cloud.

## ⚖️ Luật chơi của course này

Mọi lệnh quét, bắt gói, giả lập tấn công trong course chỉ được chạy trên:

- **Kali của bạn** và địa chỉ `127.0.0.1` (dịch vụ trong lab luôn chỉ nghe trên `127.0.0.1`);
- **mạng ảo NAT** của máy ảo Kali (mạng riêng của bạn);
- `scanme.nmap.org`: máy chủ Nmap cho phép quét **nhẹ** để học.

Không quét, không bắt gói, không giả mạo trên mạng nhà, mạng công ty hay quán cà phê, kể cả "chỉ thử thôi". Tấn công lớp 2 trong bài c6-b5 được **mô phỏng bằng file pcap** tạo bằng `scapy` (ghi ra file, không gửi gói nào lên mạng). Lệnh cần `sudo` luôn có bước hoàn tác.

## 📚 Danh sách bài học

| # | Bài | Mã | Thời lượng | Kỹ năng chính | Học | Lab |
|---|---|---|---|---|---|---|
| 1 | TCP, UDP, cổng và lệnh mạng trên Kali | `c6-b1` | ~2 giờ | bắt tay ba bước, cổng phổ biến, `ss`, `ip`, `dig`, `curl` | [bai-hoc](bai-01-tcp-udp-lenh-mang-kali/bai-hoc.md) | [lab](bai-01-tcp-udp-lenh-mang-kali/lab.md) |
| 2 | Bắt gói bằng tcpdump | `c6-b2` | ~2 giờ | `tcpdump`, capture filter BPF, lưu và đọc pcap | [bai-hoc](bai-02-tcpdump/bai-hoc.md) | [lab](bai-02-tcpdump/lab.md) |
| 3 | Phân tích gói với Wireshark | `c6-b3` | ~2,5 giờ | display filter, Follow TCP Stream, Statistics, `tshark` | [bai-hoc](bai-03-wireshark/bai-hoc.md) | [lab](bai-03-wireshark/lab.md) |
| 4 | Nmap: khám phá host và quét cổng | `c6-b4` | ~2,5 giờ | `-sn`, `-sS`, `-sT`, `-sU`, `-sV`, lưu kết quả | [bai-hoc](bai-04-nmap/bai-hoc.md) | [lab](bai-04-nmap/lab.md) |
| 5 | Tấn công lớp 2 và cách phòng thủ | `c6-b5` | ~2,5 giờ | ARP spoofing, MAC flooding, DHCP giả mạo trong pcap; phòng thủ c3-b6 | [bai-hoc](bai-05-tan-cong-lop-2/bai-hoc.md) | [lab](bai-05-tan-cong-lop-2/lab.md) |
| 6 | Tường lửa trên Kali và so sánh với ACL | `c6-b6` | ~2 giờ | `nftables`, stateful/stateless, ACL, security group | [bai-hoc](bai-06-tuong-lua-nftables/bai-hoc.md) | [lab](bai-06-tuong-lua-nftables/lab.md) |

Học **theo thứ tự**: bài sau dùng lại dịch vụ thử, file pcap và lệnh của bài trước.

## 🧰 Chuẩn bị Kali

1. Kali chạy trong máy ảo (VirtualBox hoặc VMware), card mạng để chế độ **NAT**. Nên chụp **snapshot** trước mỗi lab: hỏng thì quay lại.
2. Kiểm tra đủ công cụ:

   ```bash
   for c in ss tcpdump tshark wireshark nmap nft python3; do command -v $c >/dev/null && echo "OK    $c" || echo "THIEU $c"; done
   python3 -c "import scapy; print('OK    scapy', scapy.__version__)"
   ```

   Thiếu thứ gì thì cài: `sudo apt update && sudo apt install -y tcpdump tshark wireshark nmap nftables python3-scapy`.
3. Mỗi lab làm trong `~/lab-mang/<mã bài>` trên Kali, rồi chép bằng chứng sang `bai-lam/<mã bài>/` trên Windows (thư mục chia sẻ của máy ảo, USB, hoặc copy chữ dán vào Notepad). File `.pcap` là nhị phân: không chép được thì vẫn nộp đủ file `.txt`, tiêu chí chấm dựa vào file chữ.

## 🚀 Cách bắt đầu

Với mỗi bài:

1. Đọc `bai-hoc.md`, gõ thử các lệnh ví dụ trên Kali (đừng chỉ đọc).
2. Làm `lab.md` cạnh bài học. Kẹt thì mở **💡 Gợi ý** từng nấc, hoặc hỏi AI kèm output lệnh.
3. Lưu bằng chứng vào `bai-lam/<mã bài>/` theo mục **📤 Nộp bài** cuối lab. Mẹo lấy bằng chứng: [bai-lam/README.md](../bai-lam/README.md).
4. Mở Antigravity tại thư mục giáo trình, dán **Lời nhắc 1** trong [PROMPT-ANTIGRAVITY.md](../PROMPT-ANTIGRAVITY.md). AI chấm theo bảng **✅ Tiêu chí chấm**, ghi điểm vào Excel. Lab thường cần **100%**: chưa đạt thì sửa và nộp lại.
5. Trả lời AI: độ khó (1–5), mức tự tin (1–5), giờ học và chỗ vướng.

> 💡 Mỗi lab kết thúc bằng bước **dọn dẹp** (tắt dịch vụ thử, xoá luật tường lửa). Đừng bỏ qua: dịch vụ quên tắt sẽ làm sai kết quả bài sau.

## 🧪 Kiểm tra tổng hợp (`c6-kt`, ~2 giờ)

Học xong 6 bài thì làm bài kiểm tra tổng hợp trước khi đánh giá course:

1. Ôn nhanh: [kiem-tra-tong-hop/bai-hoc.md](kiem-tra-tong-hop/bai-hoc.md), bản đồ kiến thức và câu hỏi tự kiểm tra.
2. Làm lab: [kiem-tra-tong-hop/lab.md](kiem-tra-tong-hop/lab.md), "một ngày trực SOC". Lần đầu đừng mở lại bài học, chỉ dùng `man` và `--help`.
3. Đạt từ **80%** là qua course. Mỗi tiêu chí ghi mã bài, tiêu chí nào chưa đạt thì ôn lại đúng bài đó.

## ✅ Khi xong course

1. Kiểm tra 7 dòng `c6-b1` → `c6-kt` trong Excel đã là **✅ Xong**, có điểm lab và ghi chú chỗ vướng.
2. Mở **Claude Code** tại thư mục giáo trình và gõ:

   ```text
   /danh-gia-course 6
   ```

3. AI đọc tiến độ, kết quả chấm và ghi chú của bạn, rồi chỉ ra điểm mạnh, chỗ cần ôn và cách học Course 7 hiệu quả hơn.

➡️ **Course tiếp theo:** [Course 7 · Không dây, WAN, tự động hoá & dự án](../course-07-khong-day-wan-du-an/README.md)
