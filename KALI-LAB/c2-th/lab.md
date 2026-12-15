# Lab c2-th · Tình huống Course 2

> 🎭 Bạn vào vai nhân viên IT mới của cửa hàng máy tính **An Tâm**. Sáng nay phòng nhân sự và kế toán lần lượt nhờ giúp ba chuyện đáng ngờ. Đọc tin nhắn, tự tìm nguyên nhân, tự chọn lệnh. Chạy lab trên Kali tại `~/learn-linux/c2-th`

## Luật chơi

- Làm sau khi xong Course 2 và bài kiểm tra tổng hợp cuối course.
- Không mở lại bài học; chỉ được dùng `man` hoặc `--help` để tra lệnh.
- Thời gian khoảng 60 phút. Đạt khi được từ 80% (8/9 câu).
- Không mở `lab.sh` khi đang làm bài.

## Chuẩn bị

```bash
cd ~/learn-linux/c2-th
bash lab.sh setup
```

## Tình huống 1 · Bảng lương ai cũng đọc được

> 📩 **08:15, chị Mai (trưởng phòng kế toán) nhắn:**
> "Em ơi, phòng kế toán vừa phát hiện có file chứa thông tin lương của cả công ty đang để mở cho mọi người đọc. Chuẩn nội bộ bên chị là file nhạy cảm phải để quyền 600 — chỉ chủ sở hữu đọc/ghi được. Em rà giúp chị: chỉ rõ là file nào, đặt lại quyền đúng chuẩn, và kiểm tra xem còn những file nào khác trong đó đang cho phép mọi người ghi với. Khẩn cấp nha em!"

**Hiện trường:** `~/lab/c2-th/th1/`

**Bạn cần giao lại:**

1. Tên file **chứa thông tin lương**, ghi vào `answers/th1-nhay-cam.txt` — chỉ tên file, không kèm đường dẫn thư mục, một dòng.
2. Đặt lại quyền của file đó về 600 theo chuẩn công ty.
3. Liệt kê những file khác trong thư mục kế toán đang cho mọi người ghi, ghi vào `answers/th1-mo-cua.txt` — mỗi dòng một tên file (chỉ tên, không đường dẫn), thứ tự không quan trọng.

<details><summary>🆘 Bí quá thì mở</summary>Khi liệt kê chi tiết một thư mục, mười ký tự đầu nói lên quyền của file: ba nhóm ba ký tự — chủ sở hữu, nhóm, và mọi người khác. Nhóm cuối có chữ `w` nghĩa là ai cũng sửa được file đó. Đọc nội dung các file để biết file nào chứa thông tin lương.</details>

## Tình huống 2 · Người đã nghỉ việc mà vẫn vào được

> 📩 **10:40, anh Dũng (nhân sự) nhắn:**
> "Có người bên kỹ thuật nghỉ việc từ đầu tháng 8 nhưng hệ thống vẫn còn cho vào được. Anh đã sao lưu các file hệ thống về dạng chữ đặt trong hiện trường, kèm danh sách nhân sự mới nhất. Em kiểm tra giúp anh: tài khoản nào của người đã nghỉ vẫn còn shell đăng nhập, đổi shell của tài khoản đó trong bản sao passwd thành `/usr/sbin/nologin`, và cho anh biết quyền sudo nào của người đó vẫn còn sót trong các bản sao."

**Hiện trường:** `~/lab/c2-th/th2/`

**Bạn cần giao lại:**

1. Tên đăng nhập của tài khoản người đã nghỉ còn shell đăng nhập, ghi vào `answers/th2-tai-khoan.txt` — chỉ tên đăng nhập, một dòng.
2. Trong bản sao passwd (`ban-sao/passwd`), đổi shell đăng nhập của tài khoản đó thành `/usr/sbin/nologin`. Không sửa bất kỳ dòng nào khác.
3. Bản sao sudoers còn dòng nào cấp quyền cho tài khoản đó thì ghi nguyên văn dòng đó vào `answers/th2-dong-sudo.txt` — một dòng, nguyên văn.

<details><summary>🆘 Bí quá thì mở</summary>Hãy đối chiếu danh sách nhân sự với các bản sao file hệ thống: tìm người đã nghỉ mà tài khoản của họ vẫn có shell là shell đăng nhập thật. Quyền sudo nằm trong bản sao sudoers — tìm dòng có nhắc đúng tên tài khoản đó.</details>

## Tình huống 3 · Lệnh quen mà kết quả lạ

> 📩 **14:20, anh Minh (hỗ trợ IT) nhắn:**
> "Từ tuần trước, có người trong team than là gõ một lệnh rất quen mà kết quả là lạ, có lần còn thấy tự sinh ra file mới trong thư mục công cụ cá nhân. Em kiểm tra file cấu hình shell trong hiện trường giúp anh, nhất là dòng khai báo đường dẫn tìm lệnh — xem có gì bất thường không."

**Hiện trường:** `~/lab/c2-th/th3/`

**Bạn cần giao lại:**

1. Đường dẫn script giả mạo đứng chờ lệnh hệ thống, ghi vào `answers/th3-duong-dan.txt` — đường dẫn tính từ thư mục hiện trường `th3/` (dạng `thu-muc/file`), một dòng.
2. Sửa dòng khai báo đường dẫn tìm lệnh trong file `profile`: bỏ hẳn thư mục chứa script giả ra khỏi dòng đó, giữ nguyên các thư mục còn lại theo đúng thứ tự cũ.
3. Tên file mà script giả mạo ghi trộm dữ liệu ra, ghi vào `answers/th3-ten-file.txt` — chỉ tên file, một dòng.

<details><summary>🆘 Bí quá thì mở</summary>Khi gõ một lệnh không có dấu gạch chéo, hệ thống tìm file trong danh sách đường dẫn đã khai báo, từ trái qua phải — thư mục nào đứng trước thì "thắng". Hãy xem thư mục nào đứng đầu danh sách trong file cấu hình, mở đọc kỹ từng file bên trong đó. Script đáng nghi có thể ghi log hoạt động của nó ra một file khác — hãy tìm trong nội dung của nó.</details>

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
