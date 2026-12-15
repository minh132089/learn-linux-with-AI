# Course 1 · Nền tảng Kali & Terminal

> Course đầu tiên của giáo trình **Linux cho Cybersecurity trên Kali**. Tổng thời lượng: **~12 giờ** (6 bài, mỗi bài có lab tự chấm điểm, và 1 bài kiểm tra tổng hợp).

## 🎯 Mục tiêu của course

Học xong course này, bạn có thể:

- Tự tin làm việc trong terminal Kali: đọc prompt, tra cứu lệnh bằng `man`, gõ nhanh nhờ `Tab` và lịch sử lệnh.
- Đi lại trong cây thư mục Linux, biết cấu hình, log, dữ liệu user và công cụ nằm ở đâu.
- Tạo, sao chép, di chuyển, xoá file **an toàn**, dựng cấu trúc thư mục cho một dự án pentest.
- Đọc, so sánh và xác minh file: nhận ra file đội lốt, moi chuỗi bí mật từ file nhị phân, phát hiện cấu hình bị sửa trộm, kiểm tra hash.
- Dùng `find` và `grep` để lần ra file đáng ngờ trên một máy chủ bị xâm nhập.
- Sửa file cấu hình ngay trong terminal bằng `nano` và `vim`, và không bao giờ bị kẹt trong vim nữa.

## 📚 Danh sách bài học

| # | Bài | Mã | Thời lượng | Kỹ năng chính | Học | Lab |
|---|---|---|---|---|---|---|
| 1 | Làm quen Kali và terminal | `c1-b1` | ~1,5 giờ | shell, prompt, man, history, Tab | [bai-hoc](bai-01-lam-quen-terminal/bai-hoc.md) | [lab](../KALI-LAB/c1-b1/lab.md) |
| 2 | Điều hướng hệ thống tệp | `c1-b2` | ~1,5 giờ | FHS, cd, ls -la, file ẩn | [bai-hoc](bai-02-dieu-huong-he-thong-tep/bai-hoc.md) | [lab](../KALI-LAB/c1-b2/lab.md) |
| 3 | Thao tác file và thư mục | `c1-b3` | ~1,5 giờ | mkdir, cp, mv, rm, ln, wildcard | [bai-hoc](bai-03-thao-tac-file-thu-muc/bai-hoc.md) | [lab](../KALI-LAB/c1-b3/lab.md) |
| 4 | Đọc và so sánh nội dung file | `c1-b4` | ~2 giờ | cat, less, head/tail, diff, file, strings, sha256sum | [bai-hoc](bai-04-doc-so-sanh-noi-dung/bai-hoc.md) | [lab](../KALI-LAB/c1-b4/lab.md) |
| 5 | Tìm kiếm file và nội dung | `c1-b5` | ~2 giờ | find, locate, which, grep -r | [bai-hoc](bai-05-tim-kiem-file-noi-dung/bai-hoc.md) | [lab](../KALI-LAB/c1-b5/lab.md) |
| 6 | Trình soạn thảo nano và vim | `c1-b6` | ~1,5 giờ | nano, vim, tìm/thay, EDITOR | [bai-hoc](bai-06-trinh-soan-thao-nano-vim/bai-hoc.md) | [lab](../KALI-LAB/c1-b6/lab.md) |

Học **theo thứ tự**: bài sau dùng lại lệnh của bài trước.

## 🚀 Cách bắt đầu

Với mỗi bài:

1. Đọc `bai-hoc.md`, gõ thử từng lệnh ví dụ trên Kali (đừng chỉ đọc).
2. Trên Kali (đã cài `KALI-LAB` theo [hướng dẫn](../KALI-LAB/README.md)), vào thư mục lab của bài và tạo môi trường lab:

   ```bash
   cd ~/learn-linux/c1-b1      # đổi mã bài cho đúng
   bash lab.sh setup
   ```

3. Làm theo `lab.md`. Câu trả lời ghi vào `~/lab/<mã-bài>/answers/`. Kẹt thì mở gợi ý từng bước.
4. Chấm điểm (bao nhiêu lần cũng được):

   ```bash
   bash lab.sh check
   ```

5. Xong thì dọn dẹp bằng `bash lab.sh reset` và cập nhật file `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx` (trạng thái, điểm, độ khó, mức tự tin, chỗ vướng).

> 💡 Chạy `lab.sh` bằng **user thường**, không dùng `sudo`. Lab sẽ tự hỏi mật khẩu ở bước nào thật sự cần (Course 1 không cần sudo).

📄 **Tra nhanh khi làm lab:** [CHEATSHEET.md](CHEATSHEET.md), bảng lệnh và cách ghép từng câu lệnh, kèm lỗi hay gặp.

## 🧪 Kiểm tra tổng hợp (`c1-kt`, ~2 giờ)

Học xong các bài trên thì làm bài kiểm tra tổng hợp trước khi đánh giá course:

1. Ôn nhanh: [kiem-tra-tong-hop/bai-hoc.md](kiem-tra-tong-hop/bai-hoc.md), bản đồ lệnh của cả course và câu hỏi tự kiểm tra.
2. Làm lab: [KALI-LAB/c1-kt/lab.md](../KALI-LAB/c1-kt/lab.md) (trên Kali: `cd ~/learn-linux/c1-kt && bash lab.sh setup`). Lần đầu đừng mở lại bài học.
3. Đạt từ **80%** là qua course. Mỗi câu ghi mã bài, câu nào ✗ thì ôn lại đúng bài đó rồi làm lại.

## 🎭 Tình huống (`c1-th`, ~1 giờ)

Qua bài kiểm tra rồi thì thử sức với 3 sự cố: [KALI-LAB/c1-th/lab.md](../KALI-LAB/c1-th/lab.md) (trên Kali: `cd ~/learn-linux/c1-th && bash lab.sh setup`). Đề chỉ kể triệu chứng, bạn tự tìm nguyên nhân và tự chọn lệnh. Đạt từ **80%**.

## ✅ Khi xong course

1. Kiểm tra cả 6 dòng `c1-b1` → `c1-b6` trong file Excel đã là **✅ Xong**, có điểm lab và ghi chú chỗ vướng.
2. Mở **Claude Code** tại thư mục `D:\learn linux` và gõ:

   ```text
   /danh-gia-course 1
   ```

3. AI sẽ đọc tiến độ, điểm lab và ghi chú của bạn, rồi chỉ ra điểm mạnh, chỗ cần ôn lại và cách học Course 2 hiệu quả hơn.

➡️ **Course tiếp theo:** Course 2 · Người dùng, quyền & kiểm soát truy cập
