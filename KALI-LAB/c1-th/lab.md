# Lab c1-th · Tình huống Course 1

> 🎭 Bạn vào vai nhân viên IT mới của cửa hàng máy tính **An Tâm**. Sáng nay cả ba bộ phận cùng gọi báo lỗi. Đọc tin nhắn, tự tìm nguyên nhân, tự chọn lệnh. Chạy lab trên Kali tại `~/learn-linux/c1-th`

## Luật chơi

- Làm sau khi xong Course 1 và bài kiểm tra tổng hợp cuối course.
- Không mở lại bài học; chỉ được dùng `man` hoặc `--help` để tra lệnh.
- Thời gian khoảng 60 phút. Đạt khi được từ 80% (8/9 câu).
- Không mở `lab.sh` khi đang làm bài.

## Chuẩn bị

```bash
cd ~/learn-linux/c1-th
bash lab.sh setup
```

## Tình huống 1 · Đầy ổ đĩa lúc nửa đêm

> 📩 **07:45, chị Ngân (trưởng nhóm IT) nhắn:**
> "Em ơi cấp cứu! Sáng nay hệ thống báo đầy ổ đĩa, tối qua còn hơn nửa trống mà. Thư mục web của shop nằm ngay trong hiện trường. Em rà giúp chị xem thứ gì đã ăn hết chỗ, gấp nha!"

**Hiện trường:** `~/lab/c1-th/th1/`

**Bạn cần giao lại:**

1. Đường dẫn của thủ phạm chiếm chỗ, ghi vào `answers/th1-thu-pham.txt` — một dòng duy nhất, đường dẫn tính từ bên trong thư mục hiện trường `th1/` (dạng `thu-muc-con/file`).
2. Chuyển thủ phạm sang `th1/cach-ly/` để điều tra sau, giữ nguyên tên file.
3. Số file khác có cùng đuôi với thủ phạm (không tính chính nó), ghi vào `answers/th1-dem-file.txt` — chỉ một con số trên một dòng, đếm trong toàn bộ cây `th1/`. Đừng bỏ sót những thứ không hiện ra khi liệt kê bình thường.

<details><summary>🆘 Bí quá thì mở</summary>Thứ chiếm chỗ không phải lúc nào cũng hiện ra khi liệt kê bình thường. Hãy nhìn cả cây thư mục theo dung lượng, lớn nhất trước, rồi đối chiếu với những file "bình thường" xung quanh.</details>

## Tình huống 2 · File cấu hình bị lưu đè

> 📩 **09:20, chị Ngân (trưởng nhóm IT) nhắn:**
> "Bạn Tuấn thực tập sinh vừa làm hỏng file cấu hình hệ thống bán hàng. May mà hệ thống giám sát có chụp lại cấu hình đang chạy lúc xảy ra sự cố, để trong thư mục `giam-sat/`. Các bản sao lưu cũ nằm ở `sao-luu/`. Sổ bàn giao thì có ghi mã hash của bản đúng. Em tìm và khôi phục giúp chị, gấp gấp!"

**Hiện trường:** `~/lab/c1-th/th2/`

**Bạn cần giao lại:**

1. Tên bản sao lưu đúng theo sổ bàn giao, ghi vào `answers/th2-ban-sao.txt` — chỉ tên file, không kèm đường dẫn thư mục, một dòng.
2. Khôi phục `dich-vu.conf` đúng y như nội dung bản đúng đã xác minh.
3. Những dòng bị sửa sai, ghi vào `answers/th2-dong-sai.txt` — mỗi dòng sai một dòng, nguyên văn như trong bản hỏng (thứ tự không quan trọng). Nhớ ghi lại bằng chứng trước khi ghi đè bất cứ thứ gì.

<details><summary>🆘 Bí quá thì mở</summary>Sổ bàn giao có ghi mã hash của bản đúng. Hãy tính hash từng bản sao rồi đối chiếu — chỉ một bản khớp mà thôi. Dòng bị sửa sai là dòng có trong bản hỏng nhưng không có trong bản đúng.</details>

## Tình huống 3 · Ảnh sản phẩm không mở được

> 📩 **10:05, chị Hồng (marketing) nhắn:**
> "Em ơi, web shop tự nhiên không hiện vài ảnh sản phẩm, khách cứ phàn nàn mãi. Team em tải bộ ảnh từ một trang khuyến mại nào đó về hồi tối, chưa ai kiểm tra trước khi đăng. Em xem giúp chị mấy tấm ảnh này có vấn đề gì không?"

**Hiện trường:** `~/lab/c1-th/th3/`

**Bạn cần giao lại:**

1. Danh sách file mang đuôi `.jpg` nhưng bên trong **không phải ảnh JPEG** (có thể là ảnh loại khác, hoặc chẳng phải ảnh), ghi vào `answers/th3-danh-sach.txt` — mỗi dòng một đường dẫn tính từ `th3/` (dạng `anh/ten-file.jpg`), thứ tự không quan trọng.
2. Chuyển các file đó sang `th3/can-xem/` để điều tra, giữ nguyên tên. Ảnh thật phải nằm yên chỗ cũ.
3. Địa chỉ web nằm bên trong một trong các file nghi ngờ, ghi vào `answers/th3-dia-chi-web.txt` — nguyên văn địa chỉ, một dòng.

<details><summary>🆘 Bí quá thì mở</summary>Đuôi file chỉ là cái tên, không phải bản chất — mỗi file có mấy byte đầu nói thật nó là gì. Và chữ vẫn có thể nằm lẫn trong file không phải văn bản; hãy thử moi phần đọc được ra.</details>

## Viết báo cáo (không chấm điểm)

Với mỗi tình huống, viết 3 dòng vào `answers/bao-cao.md`:

1. Chuyện gì xảy ra
2. Bạn đã làm gì
3. Làm sao để không lặp lại

Xong có thể nhờ AI đọc và góp ý.

## Chấm điểm

```bash
bash lab.sh check
```

## Dọn dẹp

```bash
bash lab.sh reset
```
