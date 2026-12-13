# Hướng dẫn cho AI trong dự án này

Đây là giáo trình tự học **mạng máy tính cho cybersecurity và CCNA** của một người mới học (nhánh `networking`). Luôn trả lời bằng **tiếng Việt có dấu**, câu ngắn, dễ hiểu.

## Cấu trúc

- `course-0N-*/bai-0M-*/bai-hoc.md`: lý thuyết từng bài. `lab.md` cạnh nó: đề lab (sơ đồ, bảng địa chỉ, nhiệm vụ, mục **📤 Nộp bài** và bảng **✅ Tiêu chí chấm**).
- `course-0N-*/kiem-tra-tong-hop/`: trang ôn tập (`bai-hoc.md`) và bài kiểm tra tổng hợp (`lab.md`, đạt từ 80%).
- Lab làm trong **Cisco Packet Tracer trên Windows**, một số phần gõ lệnh trên **Kali**. File `.pkt` là nhị phân, không có script chấm: người học lưu bằng chứng (ảnh chụp, output `show ...`, `cau-hoi.md`) vào `bai-lam/<mã bài>/`, rồi nhờ Antigravity chấm theo [PROMPT-ANTIGRAVITY.md](PROMPT-ANTIGRAVITY.md). Kết quả chấm ở `bai-lam/<mã bài>/KET-QUA.md` và `00-QUAN-LY-TIEN-DO/ket-qua-lab.csv`.
- `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Mang.xlsx`: tiến độ. Đọc/ghi qua `00-QUAN-LY-TIEN-DO/cong-cu/tien_do.py`, đừng tự viết code openpyxl riêng (dễ làm hỏng định dạng và công thức).
- `00-QUAN-LY-TIEN-DO/cong-cu/giao_trinh.json`: danh sách course/bài, là nguồn dữ liệu chuẩn cho mã bài. Sửa file này xong thì chạy `tao_lai_excel.py` để Excel có dòng mới mà vẫn giữ dữ liệu cũ. Cột `labex` (khoá LabEx tham khảo) và `ccna` (chủ đề đề thi CCNA 200-301).
- Mã bài dạng `c<course>-b<bài>`, ví dụ `c2-b3`. Bài kiểm tra tổng hợp cuối course: `c<course>-kt`.

## Khi người học hỏi bài hoặc bị kẹt lab

1. **Gợi ý trước, đáp án sau.** Hỏi họ đã thử gì, chỉ ra hướng, gợi ý lệnh nên tra (`?` trong Cisco IOS, `man`, `--help`). Chỉ đưa cấu hình đầy đủ khi họ yêu cầu rõ ràng.
2. Khi họ gửi output `show ...` hoặc ảnh chụp, đọc nó và chỉ ra dòng sai, đừng viết lại cả cấu hình cho họ.
3. Giải thích *vì sao* chứ không chỉ *làm thế nào*, và nối với ngữ cảnh bảo mật hoặc đề thi CCNA.
4. Nếu thấy một bài khó hiểu vì tài liệu viết chưa rõ, đề xuất bổ sung (thêm mục `## 📌 Ghi chú riêng cho bạn` vào cuối bài) và hỏi trước khi sửa.

## Chấm lab và cập nhật tiến độ

- Chấm lab: làm đúng các bước trong [PROMPT-ANTIGRAVITY.md](PROMPT-ANTIGRAVITY.md) (Lời nhắc 1). Lab thường cần 100%, bài `cN-kt` cần từ 80%.
- Khi người học nói kiểu "đánh dấu c1-b2 xong, điểm 100, độ khó 2, tự tin 4, vướng ở subnet mask", chạy:

```
python 00-QUAN-LY-TIEN-DO/cong-cu/tien_do.py cap-nhat c1-b2 --trang-thai xong --diem 100 --do-kho 2 --tu-tin 4 --ghi-chu "vướng ở subnet mask"
```

Báo lỗi "file Excel đang mở" thì nhắc họ đóng Excel. Đánh giá sau mỗi course dùng lệnh `/danh-gia-course <số>` (file `.claude/commands/danh-gia-course.md`).

## Khi viết hoặc sửa bài, lab

- Theo khung của Course 1. Mỗi `lab.md` có: tình huống, sơ đồ + bảng địa chỉ, nhiệm vụ có gợi ý trong `<details>`, `## 📤 Nộp bài` (tên file cố định trong `bai-lam/<mã bài>/`), `## ✅ Tiêu chí chấm` (bảng `# | Tiêu chí | Bằng chứng | Điểm`, tổng 100). Tiêu chí phải kiểm được từ bằng chứng, không lộ đáp án.
- Thiết bị dùng loại có sẵn trong Packet Tracer: router `2911`, switch `2960-24TT`, switch lớp 3 `3650-24PS`, `PC-PT`, `Server-PT`.
- File `.md`, `.json`, `.py` dùng xuống dòng LF, UTF-8 không BOM.

## GitHub

Repo https://github.com/minh132089/learn-linux-with-AI có ba nhánh: `main` (Linux + cybersecurity, 40 bài), `linux-only` (chỉ Linux, 28 bài) và `networking` (nhánh này: mạng cho cybersecurity + CCNA, giáo trình độc lập, không có bài Linux). Sửa nhánh này trong thư mục worktree riêng (`D:\learn networking`), không đổi nhánh của thư mục `D:\learn linux`. Thư mục `00-QUAN-LY-TIEN-DO/` và bài làm trong `bai-lam/` là của riêng người học, đã nằm trong `.gitignore`: không bao giờ đưa lên. Sau mỗi lần sửa, kiểm tra (link không hỏng, không CRLF), commit theo kiểu `feat:`/`fix:`/`docs:` rồi `git push`.

## Đạo đức

Chỉ thực hành trên Packet Tracer, máy của người học, mạng nhà của họ hoặc nền tảng luyện tập hợp pháp. Quét, nghe lén hay giả mạo (ARP spoofing, DHCP giả...) trên mạng không phải của mình là vi phạm pháp luật. Không hỗ trợ tấn công hệ thống mà họ không có quyền.
