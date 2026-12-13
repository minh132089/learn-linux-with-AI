# Course 2 · Địa chỉ IP & chia mạng

> Course thứ hai của giáo trình **Mạng máy tính cho Cybersecurity & CCNA**. Tổng thời lượng: **~13 giờ** (5 bài, mỗi bài có một lab tính tay + dựng trong Packet Tracer, và 1 bài kiểm tra tổng hợp).

## 🎯 Mục tiêu của course

Học xong course này, bạn có thể:

- Đổi qua lại giữa nhị phân và thập phân, giữa subnet mask và prefix (`255.255.255.192` = `/26`), dùng phép AND để tìm địa chỉ mạng.
- Chia một khối địa chỉ thành các subnet bằng nhau (FLSM): biết mượn bao nhiêu bit, mỗi subnet có bao nhiêu host, liệt kê đủ các subnet.
- Lập kế hoạch địa chỉ VLSM cho cả công ty, dùng `/30` cho đường nối router, gộp nhiều mạng thành một tuyến tổng hợp (summary).
- Nhận ra ngay một địa chỉ thuộc loại gì: private, public, loopback, APIPA, multicast, CGNAT, dải tài liệu, và biết nó nói gì khi xuất hiện trong log.
- Đọc, viết gọn và mở rộng địa chỉ IPv6, cấu hình IPv6 trên router và cho PC tự lấy địa chỉ bằng SLAAC.

## 📚 Danh sách bài học

| # | Bài | Mã | Thời lượng | Kỹ năng chính | Học | Lab |
|---|---|---|---|---|---|---|
| 1 | Nhị phân, subnet mask và CIDR | `c2-b1` | ~2 giờ | đổi nhị phân, mask ↔ prefix, phép AND | [bai-hoc](bai-01-nhi-phan-subnet-mask/bai-hoc.md) | [lab](bai-01-nhi-phan-subnet-mask/lab.md) |
| 2 | Chia subnet đều (FLSM) | `c2-b2` | ~2,5 giờ | mượn bit, số subnet, số host, block size | [bai-hoc](bai-02-chia-subnet-flsm/bai-hoc.md) | [lab](bai-02-chia-subnet-flsm/lab.md) |
| 3 | VLSM và tổng hợp tuyến | `c2-b3` | ~2,5 giờ | VLSM, `/30` cho đường nối router, summarization | [bai-hoc](bai-03-vlsm/bai-hoc.md) | [lab](bai-03-vlsm/lab.md) |
| 4 | Các loại địa chỉ IPv4 | `c2-b4` | ~1,5 giờ | private/public, loopback, APIPA, multicast, bogon | [bai-hoc](bai-04-loai-dia-chi-ipv4/bai-hoc.md) | [lab](bai-04-loai-dia-chi-ipv4/lab.md) |
| 5 | IPv6 cơ bản | `c2-b5` | ~2,5 giờ | viết gọn IPv6, global unicast, link-local, SLAAC, EUI-64 | [bai-hoc](bai-05-ipv6-co-ban/bai-hoc.md) | [lab](bai-05-ipv6-co-ban/lab.md) |

Học **theo thứ tự**: mỗi bài dùng phép tính của bài trước. Bài 1 và 2 là nền của cả giáo trình, đừng vội.

## 🚀 Cách bắt đầu

Với mỗi bài:

1. Đọc `bai-hoc.md` với **giấy và bút**. Tự làm lại mọi ví dụ tính toán trước khi đọc kết quả.
2. Làm `lab.md`: phần tính tay trước, rồi dựng trong Packet Tracer để chứng minh kế hoạch chạy được. Kẹt thì mở **💡 Gợi ý** từng nấc, hoặc hỏi AI kèm ảnh chụp/output.
3. Lưu bằng chứng vào `bai-lam/<mã bài>/` theo mục **📤 Nộp bài** cuối lab. Mẹo copy output và chụp màn hình: [bai-lam/README.md](../bai-lam/README.md).
4. Mở Antigravity tại thư mục giáo trình, dán **Lời nhắc 1** trong [PROMPT-ANTIGRAVITY.md](../PROMPT-ANTIGRAVITY.md). AI chấm theo bảng **✅ Tiêu chí chấm**, ghi điểm vào Excel. Lab thường cần **100%**: chưa đạt thì sửa và nộp lại.
5. Trả lời AI: độ khó (1–5), mức tự tin (1–5), giờ học và chỗ vướng.

> 💡 Không dùng trang tính subnet online khi làm bài. Mỗi lab có bước **tự kiểm lại bằng `python3`** trên Kali *sau khi* đã tính tay: sai chỗ nào thì ghi vào ô "chỗ vướng".

## 🧪 Kiểm tra tổng hợp (`c2-kt`, ~2 giờ)

Học xong 5 bài thì làm bài kiểm tra tổng hợp trước khi đánh giá course:

1. Ôn nhanh: [kiem-tra-tong-hop/bai-hoc.md](kiem-tra-tong-hop/bai-hoc.md), bản đồ kiến thức và câu hỏi tự kiểm tra.
2. Làm lab: [kiem-tra-tong-hop/lab.md](kiem-tra-tong-hop/lab.md). Lập bảng địa chỉ cho chi nhánh mới của Sao Mai. Lần đầu đừng mở lại bài học, chỉ dùng `?` trong CLI.
3. Đạt từ **80%** là qua course. Mỗi tiêu chí ghi mã bài, tiêu chí nào chưa đạt thì ôn lại đúng bài đó.

## ✅ Khi xong course

1. Kiểm tra 6 dòng `c2-b1` → `c2-kt` trong Excel đã là **✅ Xong**, có điểm lab và ghi chú chỗ vướng.
2. Mở **Claude Code** tại thư mục giáo trình và gõ:

   ```text
   /danh-gia-course 2
   ```

3. AI đọc tiến độ, kết quả chấm và ghi chú của bạn, rồi chỉ ra điểm mạnh, chỗ cần ôn và cách học Course 3 hiệu quả hơn.

➡️ **Course tiếp theo:** [Course 3 · Switching & VLAN](../course-03-switching-vlan/README.md)
