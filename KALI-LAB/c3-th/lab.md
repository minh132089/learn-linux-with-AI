# Lab c3-th · Tình huống Course 3

> 🎭 Bạn vào vai nhân viên IT mới của cửa hàng máy tính **An Tâm**. Chiều nay team bán hàng và team dev lần lượt gửi cho bạn ba đống dữ liệu đang gặp vấn đề. Đọc tin nhắn, tự tìm nguyên nhân, tự chọn lệnh. Chạy lab trên Kali tại `~/learn-linux/c3-th`

## Luật chơi

- Làm sau khi xong Course 3 và bài kiểm tra tổng hợp cuối course.
- Không mở lại bài học; chỉ được dùng `man` hoặc `--help` để tra lệnh.
- Thời gian khoảng 60 phút. Đạt khi được từ 80% (8/9 câu).
- Không mở `lab.sh` khi đang làm bài.

## Chuẩn bị

```bash
cd ~/learn-linux/c3-th
bash lab.sh setup
```

## Tình huống 1 · Khách kêu thanh toán lỗi

> 📩 **21:35, chị Hòa (trưởng phòng bán hàng) nhắn:**
> "Em ơi, từ tối qua tới giờ khách cứ báo thanh toán không xong, mà ngoài giờ cao điểm vẫn còn lỗi nên không phải do đông. Máy chủ vẫn chạy bình thường, chỉ chuyện thanh toán là hay thất bại. Em xem giúp chị file log truy cập web trong hiện trường: đường dẫn nào trả về lỗi máy chủ (mã 5xx) nhiều nhất, có bao nhiêu khách khác nhau bị dính lỗi đó, và gom riêng các dòng lỗi đó gửi sang team dev với. Khẩn cấp nha em!"

**Hiện trường:** `~/lab/c3-th/th1/`

**Bạn cần giao lại:**

1. Đường dẫn trả về lỗi 5xx nhiều nhất, ghi vào `answers/th1-duong-dan.txt` — chỉ đường dẫn (bắt đầu bằng dấu `/`), một dòng.
2. Số IP khách hàng khác nhau từng bị lỗi trên đường dẫn đó, ghi vào `answers/th1-so-ip.txt` — chỉ một con số, một dòng.
3. Tạo file `th1/cac-dong-loi.txt` chứa riêng các dòng lỗi của đường dẫn đó (mọi dòng có mã 5xx trên đường dẫn đó), mỗi dòng giữ nguyên văn như trong log gốc.

<details><summary>🆘 Bí quá thì mở</summary>Mỗi dòng trong log truy cập là một request; dãy số ba chữ cho biết request thành công hay lỗi — mã bắt đầu bằng 5 là lỗi phía máy chủ. Hãy tìm đường dẫn có nhiều dòng lỗi nhất, rồi đếm số người gửi khác nhau trên đúng các dòng lỗi đó, và trích riêng các dòng đó ra file mới. Log có vài trăm dòng, đừng đọc bằng mắt.</details>

## Tình huống 2 · Gửi log cho đối tác mà quên che dữ liệu

> 📩 **10:05, anh Minh (hỗ trợ IT) nhắn:**
> "Tuần trước mình gửi log ứng dụng sang đối tác để họ dò lỗi, giờ phát hiện trong đó còn nguyên địa chỉ email khách hàng với token gọi api. Phải làm ngay một bản đã che để gửi lại, đồng thời báo cáo số email và số token khác nhau đã bị lộ. Đối tác xác nhận chưa chuyển file đi đâu. Hiện trường có đúng file đã gửi hôm đó."

**Hiện trường:** `~/lab/c3-th/th2/`

**Bạn cần giao lại:**

1. Số địa chỉ email khác nhau bị lộ trong log, ghi vào `answers/th2-so-email.txt` — chỉ một con số, một dòng.
2. Số token khác nhau bị lộ (phần giá trị sau `token=`), ghi vào `answers/th2-so-token.txt` — chỉ một con số, một dòng.
3. Tạo file `th2/log-da-che.txt` là bản log đã che: mỗi địa chỉ email thay bằng `[EMAIL]`, mỗi token (phần sau `token=`, tới khoảng trắng hoặc hết dòng) thay bằng `[TOKEN]`, chữ `token=` giữ lại, tức là thành `token=[TOKEN]`. Mọi ký tự khác, kể cả những dòng không có dữ liệu nhạy cảm, phải giữ nguyên y như bản gốc.

<details><summary>🆘 Bí quá thì mở</summary>Email luôn chứa dấu `@` ở giữa; token trong log này luôn viết dạng `token=` rồi tới một chuỗi ký tự không có dấu cách. Muốn đếm số giá trị khác nhau thì tách hết chúng ra, bỏ trùng, rồi mới đếm. Để che dữ liệu hàng loạt trong file, tìm công cụ thay thế văn bản theo mẫu.</details>

## Tình huống 3 · Doanh thu hai bảng không khớp

> 📩 **15:10, chị Hòa (trưởng phòng bán hàng) nhắn:**
> "Hai bảng bán hàng tuần này của team em không khớp doanh thu — bảng thứ hai chắc lúc export bị lỗi: có đơn bị đếm hai lần, có dòng dữ liệu rác. Em gộp giúp chị hai bảng thành một bảng sạch: bỏ đơn trùng, bỏ dòng sai, rồi tính tổng doanh thu đúng gửi ban giám đốc trước cuộc họp 16h nha!"

**Hiện trường:** `~/lab/c3-th/th3/` (có hai bảng `ban-1.csv` và `ban-2.csv`)

**Bạn cần giao lại:**

1. Mã đơn bị trùng trong bảng thứ hai (`ban-2.csv`), ghi vào `answers/th3-ma-trung.txt` — mỗi dòng một mã, thứ tự không quan trọng.
2. Tạo file sạch `th3/don-hang-sach.csv`: gộp dữ liệu từ hai bảng (chỉ một dòng tiêu đề duy nhất), bỏ các dòng trùng nhau và các dòng sai (cột tiền không phải số nguyên dương), sắp xếp các dòng dữ liệu theo mã đơn tăng dần (A→Z), phân cách bằng dấu phẩy, đúng định dạng như hai bảng gốc.
3. Tổng doanh thu đúng từ bảng đã làm sạch, ghi vào `answers/th3-tong-tien.txt` — chỉ một con số (VNĐ, viết số thường không dấu chấm cũng không dấu phẩy), một dòng.

<details><summary>🆘 Bí quá thì mở</summary>Dòng trùng trong bảng thứ hai là dòng lặp lại y hệt một dòng khác (trùng mã đơn). Dòng sai là dòng có cột tiền không phải số nguyên dương. Để gộp: chồng dữ liệu của hai bảng lại (nhớ bỏ dòng tiêu đề của bảng sau), rồi lọc bỏ dòng sai, bỏ trùng theo mã đơn, và sắp xếp theo mã đơn. Tổng doanh thu là cộng toàn bộ cột tiền của bảng sạch.</details>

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
