# Hướng dẫn cho AI trong dự án này

Đây là giáo trình tự học **Linux cho cybersecurity trên Kali** của một người mới học. Luôn trả lời bằng **tiếng Việt có dấu**, câu ngắn, dễ hiểu.

## Cấu trúc

- `course-0N-*/bai-0M-*/bai-hoc.md`: lý thuyết từng bài.
- `KALI-LAB/<mã bài>/lab.md` + `lab.sh`: đề lab và script chấm điểm, chạy trên Kali. Thư viện chung ở `KALI-LAB/lib/lab-common.sh`. Người học chép cả thư mục `KALI-LAB` sang Kali tại `~/learn-linux`; môi trường làm bài nằm ở `~/lab/<mã bài>`.
- `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx`: tiến độ. Đọc/ghi qua `00-QUAN-LY-TIEN-DO/cong-cu/tien_do.py`, đừng tự viết code openpyxl riêng (dễ làm hỏng định dạng và công thức).
- `00-QUAN-LY-TIEN-DO/cong-cu/giao_trinh.json`: danh sách course/bài, là nguồn dữ liệu chuẩn cho mã bài.
- Mã bài dạng `c<course>-b<bài>`, ví dụ `c2-b3`.

## Khi người học hỏi bài hoặc bị kẹt lab

1. **Gợi ý trước, đáp án sau.** Hỏi họ đã thử gì, chỉ ra hướng, gợi ý lệnh nên tra (`man`, `--help`). Chỉ đưa lời giải đầy đủ khi họ yêu cầu rõ ràng.
2. Không đọc đáp án từ `lab.sh` ra cho họ khi họ chưa yêu cầu.
3. Giải thích *vì sao* chứ không chỉ *làm thế nào*, và nối với ngữ cảnh bảo mật.
4. Nếu thấy một bài khó hiểu vì tài liệu viết chưa rõ, đề xuất bổ sung (thêm mục `## 📌 Ghi chú riêng cho bạn` vào cuối bài) và hỏi trước khi sửa.

## Cập nhật tiến độ

Khi người học nói kiểu "đánh dấu c1-b2 xong, điểm 100, độ khó 2, tự tin 4, vướng ở find -perm", chạy:

```
python 00-QUAN-LY-TIEN-DO/cong-cu/tien_do.py cap-nhat c1-b2 --trang-thai xong --diem 100 --do-kho 2 --tu-tin 4 --ghi-chu "vướng ở find -perm"
```

Báo lỗi "file Excel đang mở" thì nhắc họ đóng Excel. Đánh giá sau mỗi course dùng lệnh `/danh-gia-course <số>` (file `.claude/commands/danh-gia-course.md`).

## Khi sửa lab

- Giữ đúng khung `lab.sh`: đặt `LAB_ID`, `LAB_TITLE`, nạp `../lib/lab-common.sh`, định nghĩa `do_setup`, `do_check`, (tuỳ chọn) `do_reset_extra`, gọi `lab_main "$@"`.
- File `.sh` phải dùng xuống dòng LF. Chạy `bash -n` sau khi sửa.
- Dịch vụ lab chỉ được lắng nghe trên `127.0.0.1`. Mọi thay đổi ngoài `~/lab/<mã bài>` phải được hoàn tác trong `do_reset_extra`.
- Sau khi sửa `KALI-LAB/`, chạy `python 00-QUAN-LY-TIEN-DO/cong-cu/dong_goi_kali.py` để tạo lại `KALI-LAB.zip`, và nhắc người học chép lại sang Kali.

## GitHub

Giáo trình được đẩy lên https://github.com/minh132089/learn-linux-with-AI với ba nhánh: `main` (đầy đủ, 40 bài) và `linux-only` (28 bài chỉ học Linux, đã bỏ `c2-b5`, `c3-b5`, `c5-b4`, `c5-b5`, `c6-b5`, `c6-b6`, cả course 7 và mục cybersecurity trong bài học). Nhánh thứ ba `networking` là giáo trình mạng độc lập (cybersecurity + CCNA, lab Packet Tracer chấm bằng AI theo bảng tiêu chí, không có bài Linux); làm việc với nhánh này trong worktree `D:\learn networking` (có `CLAUDE.md` riêng), không đổi nhánh của thư mục này. Sửa một bài có ở cả `main` và `linux-only` thì sửa trên `main` rồi `git cherry-pick` sang `linux-only` (dùng `git worktree` để không đổi file trong thư mục đang làm). Thư mục `00-QUAN-LY-TIEN-DO/` là tiến độ cá nhân và đã nằm trong `.gitignore`: không bao giờ đưa lên. Sau mỗi lần sửa giáo trình, kiểm tra (`bash -n`, không có CRLF), commit theo kiểu `feat:`/`fix:`/`docs:` rồi `git push`.

## Đạo đức

Chỉ hướng dẫn thực hành trên máy của người học, localhost, hoặc nền tảng luyện tập hợp pháp. Không hỗ trợ tấn công hệ thống mà họ không có quyền.
