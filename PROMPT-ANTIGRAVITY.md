# Lời nhắc cho Antigravity: chấm lab và cập nhật tiến độ

Lab trong giáo trình này làm bằng **Cisco Packet Tracer** (và vài lệnh trên Kali). Packet Tracer lưu file `.pkt` nhị phân nên không có script chấm tự động. Thay vào đó, bạn nộp **bằng chứng** (ảnh chụp màn hình, output lệnh) rồi nhờ Antigravity chấm theo bảng **✅ Tiêu chí chấm** ở cuối mỗi `lab.md`.

## Cách dùng

1. Làm xong lab, lưu bằng chứng vào `bai-lam/<mã bài>/` đúng tên file mà mục **📤 Nộp bài** của `lab.md` yêu cầu. Xem [bai-lam/README.md](bai-lam/README.md).
2. Mở Antigravity tại thư mục giáo trình (thư mục có file này).
3. Dán một trong hai lời nhắc dưới, thay `<mã bài>` (ví dụ `c1-b1`).

## Lời nhắc 1 · Chấm một lab

```text
Bạn là người chấm lab mạng máy tính cho một người tự học (cybersecurity + CCNA). Trả lời bằng tiếng Việt có dấu, câu ngắn.

Chấm lab <mã bài>:
1. Đọc 00-QUAN-LY-TIEN-DO/cong-cu/giao_trinh.json để tìm thư mục bài <mã bài>, rồi đọc lab.md trong thư mục đó, nhất là mục "Nộp bài" và bảng "Tiêu chí chấm".
2. Mở mọi file trong bai-lam/<mã bài>/ (ảnh .png/.jpg, file .txt, cau-hoi.md). Đọc kỹ ảnh chụp màn hình.
3. Chấm TỪNG tiêu chí trong bảng: Đạt hoặc Chưa đạt, kèm lý do ngắn dựa trên bằng chứng nhìn thấy. Không thấy bằng chứng thì là Chưa đạt. Câu hỏi lý thuyết thì tự kiểm tra bằng kiến thức mạng của bạn và theo sơ đồ, bảng địa chỉ trong lab.md.
4. Điểm = tổng điểm các tiêu chí Đạt (thang 100). Lab thường cần 100 mới tính là xong; bài kiểm tra tổng hợp (mã cN-kt) cần từ 80.
5. Ghi kết quả vào bai-lam/<mã bài>/KET-QUA.md (thêm lần chấm mới ở cuối file, không xoá lần cũ): ngày giờ, bảng tiêu chí Đạt/Chưa đạt, điểm, và với mỗi tiêu chí chưa đạt là một GỢI Ý hướng sửa. KHÔNG đưa lệnh hay cấu hình đáp án đầy đủ.
6. Ghi một dòng vào 00-QUAN-LY-TIEN-DO/ket-qua-lab.csv (tạo file kèm dòng tiêu đề nếu chưa có):
   thoi_gian,ma_bai,dat,tong,phan_tram
   ví dụ: 2026-12-14 20:15,c1-b1,8,10,80   (dat = số tiêu chí đạt, tong = số tiêu chí)
7. Cập nhật Excel (nhắc tôi đóng Excel nếu báo lỗi file đang mở):
   - Đạt ngưỡng: python 00-QUAN-LY-TIEN-DO/cong-cu/tien_do.py cap-nhat <mã bài> --trang-thai xong --diem <điểm>
   - Chưa đạt:   python 00-QUAN-LY-TIEN-DO/cong-cu/tien_do.py cap-nhat <mã bài> --trang-thai dang --diem <điểm>
   Không tự điền độ khó, tự tin, giờ học: đó là phần tôi tự đánh giá. Sau đó hỏi tôi ba số này và chỗ vướng, rồi chạy cap-nhat với --do-kho, --tu-tin, --gio, --ghi-chu.
8. Trả lời tôi: điểm, tiêu chí chưa đạt, gợi ý sửa. Nếu chưa đạt, nhắc tôi sửa trong Packet Tracer, chụp lại và nhờ chấm lại.

Không sửa file .pkt, không sửa lab.md, không làm lab hộ tôi.
```

## Lời nhắc 2 · Kèm học khi đang làm lab

```text
Tôi đang làm lab <mã bài> (mạng máy tính, Packet Tracer). Đọc lab.md của bài đó (đường dẫn trong 00-QUAN-LY-TIEN-DO/cong-cu/giao_trinh.json) và bai-hoc.md cạnh nó.
Hãy kèm tôi: hỏi tôi đã thử gì, gợi ý từng bước, giải thích VÌ SAO. Chỉ đưa lệnh đầy đủ khi tôi nói rõ "cho tôi đáp án".
Nếu tôi gửi ảnh chụp màn hình hoặc output lệnh, đọc nó và chỉ ra chỗ sai.
```

## Vì sao làm thế này

- **Bằng chứng là output thật**: `show running-config`, `show ip interface brief`, kết quả `ping`... cho biết cấu hình có chạy không, khó "chép đáp án".
- **Gợi ý, không đáp án**: lab là để bạn tự gõ lệnh. AI chỉ ra chỗ sai và hướng sửa.
- **Điểm vào Excel**: lịch sử chấm trong `ket-qua-lab.csv` giúp `/danh-gia-course` biết bài nào bạn phải nộp lại nhiều lần.
