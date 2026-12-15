# Course 7 · Phòng thủ Linux theo Security+

> Course bổ sung của giáo trình **Linux cho Cybersecurity trên Kali**. ⏱ Tổng ~15 giờ · 6 bài + 1 bài kiểm tra tổng hợp · mỗi bài có lab tự chấm điểm.

Course này biến các khái niệm trong slide **CompTIA Security+ (SY0-701)** ở trung tâm thành bài thực hành trên Kali: baseline, vá lỗi, chính sách mật khẩu, giám sát host, PKI/TLS và ứng phó sự cố. Bảng đối chiếu đầy đủ: [DOI-CHIEU-SECURITY-PLUS.md](../DOI-CHIEU-SECURITY-PLUS.md).

## 🎯 Mục tiêu của course

- Đánh giá độ cứng của một máy Linux bằng Lynis và phát hiện cấu hình lệch khỏi baseline.
- Quản lý bản vá: đọc danh sách gói cần cập nhật, tìm CVE trong changelog, xếp ưu tiên lỗ hổng đúng cách.
- Kiểm tra chính sách mật khẩu và tài khoản theo NIST SP 800-63B.
- Giám sát file quan trọng bằng auditd và kiểm tra toàn vẹn bằng hash.
- Làm việc với chứng chỉ X.509, CSR, chữ ký số và kiểm tra TLS bằng `openssl`.
- Xử lý một sự cố trên máy Linux theo đúng quy trình: thu chứng cứ, phân tích, ngăn chặn, báo cáo.

## 📚 Danh sách bài

| # | Bài | Mã | Thời lượng | Slide Security+ | Lab |
|---|---|---|---|---|---|
| 1 | [Hardening theo baseline với Lynis](bai-01-hardening-baseline-lynis/bai-hoc.md) | `c7-b1` | ~2 giờ | L9, L10 | [lab](../KALI-LAB/c7-b1/lab.md) |
| 2 | [Vá lỗi và quản lý lỗ hổng trên Linux](bai-02-va-loi-quan-ly-lo-hong/bai-hoc.md) | `c7-b2` | ~2 giờ | L8 | [lab](../KALI-LAB/c7-b2/lab.md) |
| 3 | [Chính sách mật khẩu và khoá tài khoản (PAM)](bai-03-chinh-sach-mat-khau-pam/bai-hoc.md) | `c7-b3` | ~2 giờ | L4 | [lab](../KALI-LAB/c7-b3/lab.md) |
| 4 | [Giám sát host: auditd và kiểm tra toàn vẹn file](bai-04-auditd-toan-ven-file/bai-hoc.md) | `c7-b4` | ~2 giờ | L9, L10, L12 | [lab](../KALI-LAB/c7-b4/lab.md) |
| 5 | [Chữ ký số, chứng chỉ và TLS với openssl](bai-05-chu-ky-so-chung-chi-tls/bai-hoc.md) | `c7-b5` | ~2 giờ | L3, L11 | [lab](../KALI-LAB/c7-b5/lab.md) |
| 6 | [Dự án: ứng phó sự cố trên máy Linux](bai-06-du-an-ung-pho-su-co/bai-hoc.md) | `c7-b6` | ~3 giờ | L12, L13 | [lab](../KALI-LAB/c7-b6/lab.md) |

## 🧰 Cần chuẩn bị

- Nên học xong Course 1–6. Tối thiểu phải xong Course 1–3.
- Một số gói có thể cần cài: `sudo apt install -y lynis auditd libpwquality-tools`. `cai-dat.sh` sẽ báo nếu thiếu.
- Bài 1, 3, 4 có bước cần `sudo`. Lab luôn nói rõ lý do, và `bash lab.sh reset` hoàn tác mọi thay đổi.

## ▶️ Cách bắt đầu

1. Đọc `bai-hoc.md`, so với slide Security+ tương ứng ở cột bên trên.
2. Trên Kali (đã cài `KALI-LAB` theo [hướng dẫn](../KALI-LAB/README.md)): `cd ~/learn-linux/c7-b1` (đổi mã bài cho đúng), đọc `lab.md`, chạy `bash lab.sh setup`, làm nhiệm vụ, chấm bằng `bash lab.sh check`.
3. Xong bài nào thì cập nhật `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx`.

📄 **Tra nhanh khi làm lab:** [CHEATSHEET.md](CHEATSHEET.md), bảng lệnh và cách ghép từng câu lệnh, kèm lỗi hay gặp.

## 🧪 Kiểm tra tổng hợp (`c7-kt`, ~2 giờ)

Học xong các bài trên thì làm bài kiểm tra tổng hợp trước khi đánh giá course:

1. Ôn nhanh: [kiem-tra-tong-hop/bai-hoc.md](kiem-tra-tong-hop/bai-hoc.md), bản đồ lệnh của cả course và câu hỏi tự kiểm tra.
2. Làm lab: [KALI-LAB/c7-kt/lab.md](../KALI-LAB/c7-kt/lab.md) (trên Kali: `cd ~/learn-linux/c7-kt && bash lab.sh setup`). Lần đầu đừng mở lại bài học.
3. Đạt từ **80%** là qua course. Mỗi câu ghi mã bài, câu nào ✗ thì ôn lại đúng bài đó rồi làm lại.

## 🎭 Tình huống (`c7-th`, ~1 giờ)

Qua bài kiểm tra rồi thì thử sức với 3 sự cố: [KALI-LAB/c7-th/lab.md](../KALI-LAB/c7-th/lab.md) (trên Kali: `cd ~/learn-linux/c7-th && bash lab.sh setup`). Đề chỉ kể triệu chứng, bạn tự tìm nguyên nhân và tự chọn lệnh. Đạt từ **80%**.

## ✅ Khi xong course

Mở **Claude Code** tại thư mục `D:\learn linux` và gõ:

```text
/danh-gia-course 7
```
