# Course 5 · Mạng trên Linux cho pentest

> ⏱ Tổng ~11,5 giờ · 5 bài + 1 bài kiểm tra tổng hợp · Mỗi bài có lab tự chấm điểm chạy trên Kali

## 🎯 Mục tiêu của course

Học xong course này bạn sẽ:

- Tự vẽ được "bản đồ mạng" của máy mình: interface, IP, gateway, DNS.
- Biết máy đang mở cổng nào, tiến trình nào đứng sau, và phát hiện dịch vụ lạ.
- Nói chuyện trực tiếp với dịch vụ web bằng `curl`, với dịch vụ bất kỳ bằng `nc`.
- Quét cổng và nhận diện phiên bản bằng `nmap`, bắt và đọc gói tin bằng `tcpdump`.

Đây là bộ kỹ năng trinh sát mạng mà mọi pentester và người làm blue team dùng hằng ngày.

## 📚 Danh sách bài

| Bài | Mã | Nội dung | Thời lượng | Học | Lab |
|---|---|---|---|---|---|
| 1 | `c5-b1` | Cấu hình mạng và DNS: `ip`, route, `/etc/hosts`, `dig` | ~1,5 giờ | [bai-hoc.md](bai-01-cau-hinh-mang-dns/bai-hoc.md) | [lab.md](../KALI-LAB/c5-b1/lab.md) |
| 2 | `c5-b2` | Cổng và kết nối mạng: `ss -tulpn`, `lsof -i`, cổng lạ | ~1,5 giờ | [bai-hoc.md](bai-02-cong-ket-noi/bai-hoc.md) | [lab.md](../KALI-LAB/c5-b2/lab.md) |
| 3 | `c5-b3` | curl và wget với dịch vụ web: header, cookie, token | ~2 giờ | [bai-hoc.md](bai-03-curl-wget/bai-hoc.md) | [lab.md](../KALI-LAB/c5-b3/lab.md) |
| 4 | `c5-b4` | Netcat: banner, lắng nghe, chuyển file | ~2 giờ | [bai-hoc.md](bai-04-netcat/bai-hoc.md) | [lab.md](../KALI-LAB/c5-b4/lab.md) |
| 5 | `c5-b5` | Nmap và tcpdump trên localhost | ~2,5 giờ | [bai-hoc.md](bai-05-nmap-tcpdump/bai-hoc.md) | [lab.md](../KALI-LAB/c5-b5/lab.md) |

## 🚀 Cách bắt đầu

1. Đọc `bai-hoc.md` của bài, gõ thử các lệnh ví dụ trên Kali.
2. Trên Kali (đã cài `KALI-LAB` theo [hướng dẫn](../KALI-LAB/README.md)), vào thư mục lab của bài, ví dụ `cd ~/learn-linux/c5-b1`, rồi chạy:

   ```bash
   bash lab.sh setup    # tạo môi trường lab
   bash lab.sh check    # chấm điểm (chạy lại bao nhiêu lần cũng được)
   bash lab.sh reset    # dọn sạch khi xong
   ```

3. Làm theo `lab.md`, ghi câu trả lời vào `~/lab/<mã-bài>/answers/`.
4. Xong mỗi bài, cập nhật file `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx`.

**Cần có:** `python3`, `curl`, `wget`, `nc`, `nmap`, `tcpdump`, `dig` (Kali bản đầy đủ có sẵn hết). Một số bước cần `sudo` (sửa `/etc/hosts`, chạy `tcpdump`); lab sẽ báo trước khi cần.

## ⚖️ Lưu ý pháp lý và an toàn

- Mọi dịch vụ của lab **chỉ lắng nghe trên `127.0.0.1`**, tức chỉ trong máy bạn, không lộ ra mạng. `bash lab.sh reset` sẽ tắt hết.
- **Quét hoặc tấn công hệ thống không thuộc quyền của bạn là bất hợp pháp**, dù "chỉ để thử". Chỉ luyện tập trên máy của chính mình, máy ảo trong mạng riêng, hoặc các nền tảng cho phép (HackTheBox, TryHackMe).
- Các banner "phiên bản cũ" trong lab là giả lập để học nhận diện, không phải phần mềm có lỗ hổng thật.

📄 **Tra nhanh khi làm lab:** [CHEATSHEET.md](CHEATSHEET.md), bảng lệnh và cách ghép từng câu lệnh, kèm lỗi hay gặp.

## 🧪 Kiểm tra tổng hợp (`c5-kt`, ~2 giờ)

Học xong các bài trên thì làm bài kiểm tra tổng hợp trước khi đánh giá course:

1. Ôn nhanh: [kiem-tra-tong-hop/bai-hoc.md](kiem-tra-tong-hop/bai-hoc.md), bản đồ lệnh của cả course và câu hỏi tự kiểm tra.
2. Làm lab: [KALI-LAB/c5-kt/lab.md](../KALI-LAB/c5-kt/lab.md) (trên Kali: `cd ~/learn-linux/c5-kt && bash lab.sh setup`). Lần đầu đừng mở lại bài học.
3. Đạt từ **80%** là qua course. Mỗi câu ghi mã bài, câu nào ✗ thì ôn lại đúng bài đó rồi làm lại.

## 🎭 Tình huống (`c5-th`, ~1 giờ)

Qua bài kiểm tra rồi thì thử sức với 3 sự cố: [KALI-LAB/c5-th/lab.md](../KALI-LAB/c5-th/lab.md) (trên Kali: `cd ~/learn-linux/c5-th && bash lab.sh setup`). Đề chỉ kể triệu chứng, bạn tự tìm nguyên nhân và tự chọn lệnh. Đạt từ **80%**.

## ✅ Khi xong course

Mở Claude Code tại `D:\learn linux` và gõ:

```text
/danh-gia-course 5
```

AI sẽ đọc tiến độ, điểm lab và ghi chú của bạn, rồi đề xuất nên ôn lại gì và điều chỉnh gì cho Course 6.
