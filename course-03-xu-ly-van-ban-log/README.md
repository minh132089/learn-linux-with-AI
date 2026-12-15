# Course 3 · Xử lý văn bản & phân tích log

> Course thứ 3/7 của giáo trình **Linux cho Cybersecurity trên Kali** · Tổng thời lượng: ~11,5 giờ (kể cả bài kiểm tra tổng hợp)

## 🎯 Mục tiêu của course

Công cụ bảo mật nào cũng nhả ra rất nhiều chữ: kết quả quét, log máy chủ, dữ liệu rò rỉ. Course này dạy bạn biến đống chữ đó thành **thông tin có ích** chỉ bằng vài lệnh nối nhau qua pipe. Học xong, bạn sẽ:

- Điều khiển được output và lỗi của lệnh (`>`, `2>`, `|`, `tee`, `xargs`).
- Trích IP, email, URL ra khỏi một file lộn xộn bằng `grep` và biểu thức chính quy.
- Thống kê log web: IP nào gửi nhiều request nhất, bao nhiêu lỗi 404, user agent nào là công cụ quét.
- Dùng `awk` và `sed` để tính tổng theo cột, đổi định dạng, che mật khẩu trong file cấu hình.
- Tự điều tra một vụ brute-force SSH từ `auth.log` và viết báo cáo sự cố ngắn.

## 📚 Danh sách bài học

| # | Bài | Mã | Thời lượng | Độ khó |
|---|---|---|---|---|
| 1 | [Chuyển hướng và pipe](bai-01-chuyen-huong-pipe/bai-hoc.md) | `c3-b1` | ~1,5 giờ | ★★☆☆☆ |
| 2 | [grep và biểu thức chính quy](bai-02-grep-regex/bai-hoc.md) | `c3-b2` | ~2 giờ | ★★★☆☆ |
| 3 | [cut, sort, uniq: thống kê dữ liệu](bai-03-cut-sort-uniq/bai-hoc.md) | `c3-b3` | ~1,5 giờ | ★★☆☆☆ |
| 4 | [awk và sed](bai-04-awk-sed/bai-hoc.md) | `c3-b4` | ~2 giờ | ★★★☆☆ |
| 5 | [Dự án: điều tra auth.log bị brute-force](bai-05-du-an-dieu-tra-auth-log/bai-hoc.md) | `c3-b5` | ~2,5 giờ | ★★★☆☆ |

Mỗi bài có hai phần: đọc `bai-hoc.md` trong thư mục bài trước, rồi làm lab trên Kali ở `~/learn-linux/c3-bX/` (đề `lab.md`, script tự chấm `lab.sh`). Cách cài phần lab: [KALI-LAB/README.md](../KALI-LAB/README.md).

## 🧰 Cần chuẩn bị

- Đã xong Course 1 (terminal, file, `find`) và Course 2 (quyền).
- Không cần cài thêm gì: `grep`, `sort`, `awk` (Kali dùng **mawk**), `sed` đều có sẵn trên Kali.
- Lab của course này **không cần sudo**. Toàn bộ dữ liệu là dữ liệu giả lập, được tạo trong `~/lab/c3-bX/`.

## ▶️ Cách bắt đầu

```bash
# 1. Đọc course-03-xu-ly-van-ban-log/bai-01-chuyen-huong-pipe/bai-hoc.md
# 2. Trên Kali, làm theo lab.md:
cd ~/learn-linux/c3-b1
bash lab.sh setup
# ... làm các nhiệm vụ ...
bash lab.sh check
```

Sau mỗi bài, mở `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx` và cập nhật dòng của bài đó: trạng thái, điểm lab, độ khó, mức tự tin, chỗ vướng.

📄 **Tra nhanh khi làm lab:** [CHEATSHEET.md](CHEATSHEET.md), bảng lệnh và cách ghép từng câu lệnh, kèm lỗi hay gặp.

## 🧪 Kiểm tra tổng hợp (`c3-kt`, ~2 giờ)

Học xong các bài trên thì làm bài kiểm tra tổng hợp trước khi đánh giá course:

1. Ôn nhanh: [kiem-tra-tong-hop/bai-hoc.md](kiem-tra-tong-hop/bai-hoc.md), bản đồ lệnh của cả course và câu hỏi tự kiểm tra.
2. Làm lab: [KALI-LAB/c3-kt/lab.md](../KALI-LAB/c3-kt/lab.md) (trên Kali: `cd ~/learn-linux/c3-kt && bash lab.sh setup`). Lần đầu đừng mở lại bài học.
3. Đạt từ **80%** là qua course. Mỗi câu ghi mã bài, câu nào ✗ thì ôn lại đúng bài đó rồi làm lại.

## 🎭 Tình huống (`c3-th`, ~1 giờ)

Qua bài kiểm tra rồi thì thử sức với 3 sự cố: [KALI-LAB/c3-th/lab.md](../KALI-LAB/c3-th/lab.md) (trên Kali: `cd ~/learn-linux/c3-th && bash lab.sh setup`). Đề chỉ kể triệu chứng, bạn tự tìm nguyên nhân và tự chọn lệnh. Đạt từ **80%**.

## 🏁 Khi xong course

Mở Claude Code tại thư mục `D:\learn linux` và gõ:

```text
/danh-gia-course 3
```

AI sẽ đọc tiến độ và ghi chú của bạn, chỉ ra phần nào nên ôn lại, và đề xuất điều chỉnh cho Course 4 để hợp với cách bạn học.

---

⬅️ Course trước: [Course 2 · Người dùng, quyền & kiểm soát truy cập](../course-02-nguoi-dung-va-quyen/README.md) · ➡️ Course sau: [Course 4 · Tiến trình, dịch vụ, lịch chạy & nhật ký](../course-04-tien-trinh-dich-vu/README.md)
