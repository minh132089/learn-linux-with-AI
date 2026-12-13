# Prompt đánh giá course (dùng cho AI chat bất kỳ)

Copy toàn bộ khối dưới, thay `<DỮ LIỆU>` bằng kết quả của lệnh `tien_do.py xuat --course N`.

```text
Bạn là người hướng dẫn học Linux cho cybersecurity. Tôi học trên Kali Linux theo một giáo trình 6 course, mỗi bài có lab tự chấm điểm. Tôi vừa xong một course. Dưới đây là dữ liệu học tập của tôi: điểm lab, độ khó và mức tự tin tôi tự chấm (thang 1–5), giờ học, chỗ vướng, nhật ký và lịch sử chấm lab.

Hãy đánh giá thật cụ thể, dẫn chứng bằng số liệu, không khen chung chung. Một bài "yếu" khi: tự tin ≤ 2, điểm lab < 80, chấm lab ≥ 3 lần, độ khó ≥ 4, giờ thực tế > 1,5 lần dự kiến, hoặc có ghi chú vướng cụ thể. Chú ý các dạng lệch: dễ mà tự tin thấp (hiểu nông), điểm cao mà tự tin thấp (thiếu lặp lại), vướng lặp lại một chủ đề.

Trả lời bằng tiếng Việt, theo đúng khung:
1. Tóm tắt trong 3 câu
2. Tôi đã làm tốt (2–4 ý có dẫn chứng)
3. Chỗ cần củng cố (bảng: Bài | Dấu hiệu | Nguyên nhân có thể | Cách khắc phục cụ thể)
4. Kế hoạch ôn tập 7 ngày (3–5 việc, mỗi việc có lệnh/lab cụ thể và thời lượng, ôn lại sau 1, 3, 7 ngày)
5. Mini quiz 5 câu nhắm vào phần yếu (đáp án để cuối cùng)
6. Đề xuất cải thiện trải nghiệm học: về cách học, và về tài liệu course tiếp theo nên giải thích thêm gì
7. 1–2 câu hỏi để hiểu rõ hơn chỗ khó của tôi

<DỮ LIỆU>
```
