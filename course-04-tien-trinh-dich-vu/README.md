# Course 4 · Tiến trình, dịch vụ, lịch chạy & nhật ký

> Học xong course này, bạn biết máy Kali **đang chạy gì**, **chạy từ đâu**, **ai cho nó chạy lại** và **nó đã để lại dấu vết gì**. Đây là những câu hỏi đầu tiên khi điều tra một máy nghi bị xâm nhập.

## 🎯 Mục tiêu của course

- Tìm, soi và dừng tiến trình bằng `ps`, `pgrep`, `/proc` và tín hiệu (`kill`).
- Quản lý dịch vụ bằng `systemctl`: start/stop, enable/disable, viết unit file đơn giản.
- Đọc nhật ký hệ thống bằng `journalctl`, lọc theo dịch vụ, tag, mức độ, thời gian.
- Tìm và gỡ cron job đáng ngờ, một kiểu **persistence** (bám trụ) rất phổ biến.
- Quản lý gói phần mềm và công cụ Kali bằng `apt` và `dpkg`.
- Nén, sao lưu, khôi phục bằng `tar`/`zip`, theo dõi dung lượng đĩa bằng `df`/`du`, và dọn file backup bị lộ.

## 📚 Danh sách bài

| Bài | Mã | Nội dung | Thời lượng |
|---|---|---|---|
| 1 | `c4-b1` | [Tiến trình và tín hiệu](bai-01-tien-trinh-tin-hieu/bai-hoc.md) | ~2 giờ |
| 2 | `c4-b2` | [systemd và dịch vụ](bai-02-systemd-dich-vu/bai-hoc.md) | ~2 giờ |
| 3 | `c4-b3` | [Nhật ký hệ thống](bai-03-nhat-ky-he-thong/bai-hoc.md) | ~1,5 giờ |
| 4 | `c4-b4` | [Cron và dấu hiệu persistence](bai-04-cron-persistence/bai-hoc.md) | ~2 giờ |
| 5 | `c4-b5` | [Quản lý gói và công cụ Kali](bai-05-quan-ly-goi-cong-cu/bai-hoc.md) | ~1,5 giờ |
| 6 | `c4-b6` | [Nén, sao lưu và dung lượng đĩa](bai-06-nen-sao-luu-dung-luong/bai-hoc.md) | ~2 giờ |

Tổng: khoảng **13 giờ** (kể cả bài kiểm tra tổng hợp). Nên học 1 bài mỗi buổi, đừng dồn.

## 🧰 Cần chuẩn bị

- Đã học xong Course 1–3 (đặc biệt là pipe, `grep`, quyền file).
- Tài khoản có quyền `sudo`. Bài 2, 4 (tuỳ chọn) và 5 có bước cần sudo; lab sẽ nói rõ từng bước và lý do.
- Kali có mạng Internet cho bài 5 (`apt install`).

## ▶️ Cách bắt đầu

Với mỗi bài:

1. Đọc `bai-hoc.md`.
2. Trên Kali (đã cài `KALI-LAB` theo [hướng dẫn](../KALI-LAB/README.md)): `cd ~/learn-linux/c4-b1` (đổi mã bài cho đúng), chạy `bash lab.sh setup`.
3. Làm theo `lab.md`, ghi câu trả lời vào `~/lab/<mã-bài>/answers/`.
4. Chấm điểm: `bash lab.sh check` (chấm lại thoải mái).
5. Dọn dẹp: `bash lab.sh reset`. Lab sẽ tự hoàn tác mọi thay đổi ngoài thư mục lab (dịch vụ, crontab, gói đã cài).
6. Cập nhật file Excel `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx`.

> ⚠️ Không chạy `lab.sh` bằng `sudo`. Lab tự hỏi mật khẩu sudo ở bước nào thật sự cần.

📄 **Tra nhanh khi làm lab:** [CHEATSHEET.md](CHEATSHEET.md), bảng lệnh và cách ghép từng câu lệnh, kèm lỗi hay gặp.

## 🧪 Kiểm tra tổng hợp (`c4-kt`, ~2 giờ)

Học xong các bài trên thì làm bài kiểm tra tổng hợp trước khi đánh giá course:

1. Ôn nhanh: [kiem-tra-tong-hop/bai-hoc.md](kiem-tra-tong-hop/bai-hoc.md), bản đồ lệnh của cả course và câu hỏi tự kiểm tra.
2. Làm lab: [KALI-LAB/c4-kt/lab.md](../KALI-LAB/c4-kt/lab.md) (trên Kali: `cd ~/learn-linux/c4-kt && bash lab.sh setup`). Lần đầu đừng mở lại bài học.
3. Đạt từ **80%** là qua course. Mỗi câu ghi mã bài, câu nào ✗ thì ôn lại đúng bài đó rồi làm lại.

## 🎭 Tình huống (`c4-th`, ~1 giờ)

Qua bài kiểm tra rồi thì thử sức với 3 sự cố: [KALI-LAB/c4-th/lab.md](../KALI-LAB/c4-th/lab.md) (trên Kali: `cd ~/learn-linux/c4-th && bash lab.sh setup`). Đề chỉ kể triệu chứng, bạn tự tìm nguyên nhân và tự chọn lệnh. Đạt từ **80%**.

## 🧠 Khi xong course

Mở Claude Code tại `D:\learn linux` và gõ:

```text
/danh-gia-course 4
```

AI sẽ đọc tiến độ, điểm lab và ghi chú của bạn, rồi đề xuất nên ôn lại gì và cách học course tiếp theo hiệu quả hơn.

➡️ Bắt đầu: [Bài 1 · Tiến trình và tín hiệu](bai-01-tien-trinh-tin-hieu/bai-hoc.md)
