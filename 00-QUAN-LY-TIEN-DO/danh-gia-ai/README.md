# Đánh giá của AI sau mỗi course

Thư mục này chứa các bản đánh giá AI viết cho bạn sau mỗi course (`course-01.md`, `course-02.md`, ...) và nhật ký những lần AI chỉnh tài liệu cho hợp với bạn (`nhat-ky-thay-doi.md`).

## Khi nào nhờ AI đánh giá?

Ngay khi xong bài cuối của một course, lúc trí nhớ còn mới.

## Trước khi nhờ, hãy chuẩn bị

1. Trong file Excel, sheet **Bài học**: mọi bài của course đã có trạng thái, điểm lab, độ khó, tự tin, giờ thực tế và **chỗ vướng**. Phần chỗ vướng quan trọng nhất, ghi càng cụ thể AI càng giúp đúng.
2. Sheet **Đánh giá course**: điền cột *Tự nhận xét của bạn* (học course này thấy thế nào, phần nào thích, phần nào chán).
3. Nếu làm lab trên máy Kali riêng: chép file `~/lab/ket-qua-lab.csv` từ Kali vào thư mục `00-QUAN-LY-TIEN-DO/` để AI thấy bạn đã chấm lab bao nhiêu lần.
4. **Đóng file Excel** để AI ghi được vào đó.

## Cách 1: Claude Code (khuyên dùng)

Mở Claude Code tại thư mục `D:\learn linux` rồi gõ:

```
/danh-gia-course 1
```

AI sẽ tự đọc dữ liệu, viết `course-01.md`, ghi tóm tắt vào Excel, rồi hỏi bạn có muốn chỉnh course tiếp theo cho hợp với bạn không.

## Cách 2: AI chat bất kỳ (ChatGPT, Gemini, Claude.ai...)

1. Chạy lệnh sau và copy toàn bộ kết quả:

   ```powershell
   python "00-QUAN-LY-TIEN-DO/cong-cu/tien_do.py" xuat --course 1
   ```

2. Mở [prompt-danh-gia.md](prompt-danh-gia.md), copy prompt, dán vào AI chat kèm dữ liệu vừa copy.
3. Lưu câu trả lời vào `course-01.md` trong thư mục này.
