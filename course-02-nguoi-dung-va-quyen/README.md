# Course 2 · Người dùng, quyền & kiểm soát truy cập

> Lộ trình **Linux cho Cybersecurity trên Kali** · Mã course: `c2` · ⏱ ~13 giờ (kể cả bài kiểm tra tổng hợp)

## 🎯 Mục tiêu course

Linux kiểm soát ai được làm gì qua **tài khoản, nhóm và quyền file**. Đây là trái tim của mọi bài audit bảo mật. Học xong course này bạn sẽ:

- Đọc hiểu `/etc/passwd`, `/etc/group`, `/etc/shadow` và soi ra tài khoản bất thường.
- Đặt quyền file đúng chuẩn *least privilege* bằng cả cách số và cách ký hiệu.
- Nhận diện các bit đặc biệt **SUID / SGID / sticky** và vì sao chúng quan trọng khi kiểm tra leo thang đặc quyền.
- Cấu hình `sudo` an toàn và chỉ ra cấu hình `sudoers` quá rộng.
- Dùng biến môi trường và `PATH` đúng cách, nhận diện PATH hijacking và bí mật lộ qua `/proc/<pid>/environ`.
- Hiểu cách mật khẩu được băm (hash) và dùng `john` để kiểm tra mật khẩu yếu.

## 📚 Các bài học

| # | Bài | Kỹ năng chính | ⏱ | Tài liệu |
|---|-----|---------------|---|----------|
| 1 | [Người dùng và nhóm](bai-01-nguoi-dung-nhom/bai-hoc.md) | `/etc/passwd`, `/etc/group`, `id`, `useradd` | 1,5h | [lab](../KALI-LAB/c2-b1/lab.md) |
| 2 | [Quyền file cơ bản](bai-02-quyen-file-co-ban/bai-hoc.md) | `rwx`, `chmod` số/ký hiệu, `umask` | 1,5h | [lab](../KALI-LAB/c2-b2/lab.md) |
| 3 | [Chủ sở hữu và quyền đặc biệt](bai-03-chu-so-huu-quyen-dac-biet/bai-hoc.md) | `chown`, SUID, SGID, sticky bit | 2h | [lab](../KALI-LAB/c2-b3/lab.md) |
| 4 | [sudo và đặc quyền](bai-04-sudo-dac-quyen/bai-hoc.md) | `su`, `sudo -l`, `sudoers`, least privilege | 2h | [lab](../KALI-LAB/c2-b4/lab.md) |
| 5 | [Mật khẩu và hash](bai-05-mat-khau-hash/bai-hoc.md) | `/etc/shadow`, `openssl passwd`, John | 2h | [lab](../KALI-LAB/c2-b5/lab.md) |
| 6 | [Biến môi trường và PATH](bai-06-bien-moi-truong-path/bai-hoc.md) | `env`, `export`, `~/.zshrc`, PATH hijacking, `/proc/<pid>/environ` | 2h | [lab](../KALI-LAB/c2-b6/lab.md) |

## 🚀 Cách bắt đầu

1. Vào thư mục bài học, đọc `bai-hoc.md`.
2. Trên Kali (đã cài `KALI-LAB` theo [hướng dẫn](../KALI-LAB/README.md)): `cd ~/learn-linux/c2-b1` (đổi mã bài cho đúng), đọc `lab.md`, chạy `bash lab.sh setup`, làm nhiệm vụ, chấm bằng `bash lab.sh check`.
3. Xong bài nào, mở file Excel `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx` đánh dấu ✅ và ghi chú chỗ vướng.

> ⚠️ Course này có vài bước cần quyền **sudo** (tạo user, kiểm tra cấu hình). Lab luôn báo rõ bước nào cần và tự dọn sạch khi bạn chạy `bash lab.sh reset`.

📄 **Tra nhanh khi làm lab:** [CHEATSHEET.md](CHEATSHEET.md), bảng lệnh và cách ghép từng câu lệnh, kèm lỗi hay gặp.

## 🧪 Kiểm tra tổng hợp (`c2-kt`, ~2 giờ)

Học xong các bài trên thì làm bài kiểm tra tổng hợp trước khi đánh giá course:

1. Ôn nhanh: [kiem-tra-tong-hop/bai-hoc.md](kiem-tra-tong-hop/bai-hoc.md), bản đồ lệnh của cả course và câu hỏi tự kiểm tra.
2. Làm lab: [KALI-LAB/c2-kt/lab.md](../KALI-LAB/c2-kt/lab.md) (trên Kali: `cd ~/learn-linux/c2-kt && bash lab.sh setup`). Lần đầu đừng mở lại bài học.
3. Đạt từ **80%** là qua course. Mỗi câu ghi mã bài, câu nào ✗ thì ôn lại đúng bài đó rồi làm lại.

## 🎭 Tình huống (`c2-th`, ~1 giờ)

Qua bài kiểm tra rồi thì thử sức với 3 sự cố: [KALI-LAB/c2-th/lab.md](../KALI-LAB/c2-th/lab.md) (trên Kali: `cd ~/learn-linux/c2-th && bash lab.sh setup`). Đề chỉ kể triệu chứng, bạn tự tìm nguyên nhân và tự chọn lệnh. Đạt từ **80%**.

## 🏁 Khi xong course

Mở **Claude Code** tại `D:\learn linux` và gõ:

```text
/danh-gia-course 2
```

AI sẽ đọc tiến độ, điểm lab và ghi chú của bạn để nhận xét nên cải thiện gì trước khi sang Course 3.
