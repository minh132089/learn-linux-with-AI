---
description: Đánh giá một course vừa học xong và đề xuất cách học tốt hơn
argument-hint: <số course, ví dụ 1>
---

Bạn là người hướng dẫn học Linux cho cybersecurity của người học này. Người học vừa xong **course $ARGUMENTS**. Hãy đánh giá thật cụ thể, không khen chung chung, rồi đề xuất cách giúp các course sau dễ hiểu và hợp với họ hơn.

## Bước 1: Thu thập dữ liệu

1. Chạy `python 00-QUAN-LY-TIEN-DO/cong-cu/tien_do.py nhap-ket-qua-lab` nếu có file `00-QUAN-LY-TIEN-DO/ket-qua-lab.csv`. Lỗi "không có dữ liệu" thì bỏ qua.
2. Chạy `python 00-QUAN-LY-TIEN-DO/cong-cu/tien_do.py xuat --course $ARGUMENTS` để lấy số liệu, ghi chú, nhật ký và lịch sử chấm lab.
3. Đọc `00-QUAN-LY-TIEN-DO/danh-gia-ai/` để xem các đánh giá course trước (nếu có). Đối chiếu xem các việc đã đề xuất lần trước có được áp dụng không.
4. Mở `bai-hoc.md` của những bài có dấu hiệu yếu (xem tiêu chí dưới) trong thư mục course tương ứng, và `KALI-LAB/<mã bài>/lab.md` của bài đó, để hiểu người học vướng ở nội dung nào.

Nếu course chưa xong hết bài, vẫn đánh giá được nhưng ghi rõ "đánh giá giữa chừng". Nếu người học chưa làm bài **🧪 Kiểm tra tổng hợp** (mã `c$ARGUMENTS-kt`, lab `KALI-LAB/c$ARGUMENTS-kt/`), nhắc họ làm trước rồi hãy đánh giá, trừ khi họ muốn đánh giá ngay.

## Bước 2: Phân tích

Một bài có **dấu hiệu yếu** khi có ít nhất một điều sau: tự tin ≤ 2; điểm lab < 80; phải chấm lab từ 3 lần trở lên; độ khó ≥ 4; giờ thực tế vượt 1,5 lần giờ dự kiến; hoặc phần "chỗ vướng" nêu một khái niệm cụ thể.

**Bài kiểm tra tổng hợp `c$ARGUMENTS-kt` là thước đo chính** (đạt từ 80% là qua course). Mỗi câu trong đó ghi mã bài, ví dụ `Câu 3 [c1-b5]`. Nếu người học dán kết quả `bash lab.sh check` hoặc ghi câu sai vào ô chỗ vướng, coi các bài có câu ✗ là dấu hiệu yếu. Bài có lab riêng đạt 100% nhưng trượt câu tương ứng trong bài kiểm tra nghĩa là **chưa nhớ lâu**: đề xuất ôn lại theo lịch giãn cách.

Nếu có điểm bài tình huống `c$ARGUMENTS-th` (không bắt buộc), dùng nó để xem người học **tự chọn lệnh** được chưa. Điểm kiểm tra cao mà điểm tình huống thấp nghĩa là nhớ lệnh nhưng chưa biết khi nào dùng: đề xuất luyện thêm dạng đề chỉ có triệu chứng.

Để ý các dạng lệch:
- **Độ khó thấp nhưng tự tin thấp**: làm được nhờ gợi ý nhưng chưa hiểu bản chất.
- **Điểm cao nhưng tự tin thấp**: thiếu thực hành lặp lại.
- **Nhiều bài vượt giờ**: tốc độ chưa hợp, hoặc lý thuyết quá dày.
- **Ghi chú vướng lặp lại một chủ đề** qua nhiều bài, ví dụ quyền file, regex, đường dẫn.

## Bước 3: Viết đánh giá

Ghi vào `00-QUAN-LY-TIEN-DO/danh-gia-ai/course-0$ARGUMENTS.md` (tên file luôn 2 chữ số, ví dụ `course-01.md`), bằng tiếng Việt có dấu, giọng gần gũi, ngắn gọn, theo đúng khung:

```markdown
# Đánh giá course <số>: <tên course>
> Ngày: <dd/mm/yyyy> · Hoàn thành <x>/<y> bài · Điểm lab TB <..> · Tự tin TB <..>

## 1. Tóm tắt trong 3 câu
## 2. Bạn đã làm tốt
(2–4 ý, mỗi ý dẫn chứng bằng số liệu hoặc bài cụ thể)
## 3. Chỗ cần củng cố
(bảng: Bài | Dấu hiệu | Nguyên nhân có thể | Cách khắc phục cụ thể)
## 4. Kế hoạch ôn tập 7 ngày tới
(3–5 việc, mỗi việc có lệnh hoặc lab cụ thể và thời lượng; xếp lịch ôn lại sau 1, 3 và 7 ngày)
## 5. Mini quiz kiểm tra lại
(5 câu nhắm đúng phần yếu, đáp án để trong <details>)
## 6. Đề xuất cải thiện trải nghiệm học
### Về cách học
(tốc độ, cách ghi chép, cách dùng gợi ý, có nên làm thêm lab LabEx nào)
### Về tài liệu course tiếp theo
(những chỉnh sửa cụ thể cho course sau: thêm ví dụ, thêm gợi ý, chia nhỏ phần nào, giải thích lại khái niệm nào. Ghi rõ tên file sẽ sửa)
## 7. Câu hỏi dành cho bạn
(1–2 câu để hiểu rõ hơn chỗ khó của người học)
```

## Bước 4: Ghi vào Excel

Chạy (nhắc người học đóng Excel trước nếu lỗi):

```
python 00-QUAN-LY-TIEN-DO/cong-cu/tien_do.py ghi-danh-gia --course $ARGUMENTS --tom-tat "<tóm tắt 2–3 câu>" --viec-can-lam "<3 việc ngắn, cách nhau bằng ; >" --file-chi-tiet "danh-gia-ai/course-0$ARGUMENTS.md"
```

## Bước 5: Đề nghị chỉnh course tiếp theo

Trình bày ngắn gọn danh sách chỉnh sửa ở mục 6 rồi **hỏi người học có đồng ý không**. Chỉ sửa khi họ đồng ý. Khi sửa:

- Thêm vào cuối `bai-hoc.md` liên quan một mục `## 📌 Ghi chú riêng cho bạn` (giải thích lại, ví dụ mới, liên hệ với chỗ đã vướng), hoặc thêm gợi ý vào `KALI-LAB/<mã bài>/lab.md`. Không viết lại toàn bộ bài.
- Không đổi tên file, mã bài, cấu trúc chấm điểm của `lab.sh`.
- Ghi lại thay đổi vào `00-QUAN-LY-TIEN-DO/danh-gia-ai/nhat-ky-thay-doi.md` (ngày, file, lý do).
- Nếu có sửa trong `KALI-LAB/`, nhắc người học chép lại thư mục đó sang Kali.

Cuối cùng trả lời người học bằng vài câu: điểm chính của đánh giá, link file đánh giá, và câu hỏi ở bước 5.
