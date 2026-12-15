# Lab c5-th · Tình huống Course 5

> 🎭 Bạn vào vai người phụ trách mạng của cửa hàng máy tính **An Tâm**. Hôm nay mọi thứ liên quan tới mạng đều rủ nhau giở chứng. Đọc tin nhắn, tự tìm nguyên nhân, tự chọn lệnh. Chạy lab trên Kali tại `~/learn-linux/c5-th`

## Luật chơi

- Làm sau khi xong Course 5 và bài kiểm tra tổng hợp cuối course.
- Không mở lại bài học; chỉ được dùng `man` hoặc `--help` để tra lệnh.
- Thời gian khoảng 60 phút. Đạt khi được từ 80% (8/9 câu).
- Không mở `lab.sh` và thư mục ẩn `.state/` khi đang làm bài.
- Mọi dịch vụ đều chạy trên chính máy bạn (`127.0.0.1`), dải cổng `18850–18859`. Không đụng tới máy khác.
- Nếu khởi động lại máy giữa chừng thì phải `setup` lại.

## Chuẩn bị

```bash
cd ~/learn-linux/c5-th
bash lab.sh setup
```

## Tình huống 1 · Gõ số thì vào được, gõ tên thì không

> 📩 **08:15, bạn Hà (thu ngân) nhắn:**
> "Anh/chị ơi, từ lúc chuyển phòng máy chủ cuối tuần rồi, máy em không vào được một trang nội bộ, mấy máy khác thì vào bình thường. Anh Dũng đọc cho em dãy số gì đó, gõ vào thì lại được. Mà em chịu, không nhớ nổi dãy số đâu!"

**Hiện trường:** `~/lab/c5-th/th1/`. `hosts` là bản sao lấy từ máy của Hà. Thư mục `dig/` là kết quả hỏi máy chủ tên miền của công ty, do đồng nghiệp chạy giúp sáng nay và luôn đúng.

**Bạn cần giao lại:**

1. Tên miền mà máy của Hà đang hiểu sai, ghi vào `answers/th1-ten-mien.txt` (đầy đủ, một dòng).
2. Sửa bản sao `hosts` để máy của Hà vào đúng chỗ. Các dòng khác giữ nguyên. Đừng sửa file thật của máy bạn.
3. Địa chỉ IP của máy chủ DNS đã đưa ra các câu trả lời trong `dig/`, ghi vào `answers/th1-may-dns.txt` (chỉ địa chỉ IP).

<details><summary>🆘 Bí quá thì mở</summary>Các máy khác hỏi tên miền ở một nơi, máy của Hà lại tin vào cuốn sổ riêng của nó trước. Cuốn sổ đó viết từ trước khi chuyển phòng máy. So từng dòng trong sổ với câu trả lời chính thức.</details>

## Tình huống 2 · Trang quản trị mở toang cửa

> 📩 **10:05, anh Minh (trưởng nhóm IT) nhắn:**
> "Gấp! Có người gửi anh ảnh chụp một trang quản trị của mình, vào thẳng không hỏi mật khẩu. Anh không nhớ mình còn chạy cái nào như vậy. Danh sách dịch vụ được duyệt anh để trong hiện trường. Tìm ra nó, ghi lại nó là phần mềm gì để anh báo cáo, rồi tắt đi. Cẩn thận, trang bảng giá và tra kho khách đang dùng, tắt nhầm là anh em mình đi bán máy luôn đó."

**Hiện trường:** `~/lab/c5-th/th2/`, và các dịch vụ **đang chạy thật** trên máy bạn. Tình huống này chỉ xét các cổng `18850–18855`.

**Bạn cần giao lại:**

1. Số cổng của dịch vụ không được duyệt, ghi vào `answers/th2-cong-la.txt` (chỉ con số).
2. Tên và phiên bản phần mềm mà nó tự khai trong câu trả lời HTTP, ghi vào `answers/th2-phien-ban.txt` (nguyên văn, dạng `Ten/x.y.z`). Lấy **trước khi** tắt.
3. Dịch vụ đó đã tắt. Hai dịch vụ được duyệt vẫn chạy.

<details><summary>🆘 Bí quá thì mở</summary>Danh sách nói cái gì nên có. Máy của bạn nói cái gì đang có. Lấy hai bên so với nhau. Muốn tắt đúng thì phải biết tiến trình nào đứng sau cánh cửa đó. Và một dịch vụ web thường tự giới thiệu ngay ở phần đầu câu trả lời, trước cả nội dung trang.</details>

## Tình huống 3 · Máy bán hàng cứ báo hết phiên

> 📩 **14:30, chị Thu (phòng kinh doanh) nhắn:**
> "Máy bán hàng cứ hiện *Hết phiên, hãy đăng nhập lại*, chị đăng nhập hoài mà vẫn vậy. Bên viết phần mềm bảo tại máy chủ, bên máy chủ bảo tại phần mềm. Em tự nói chuyện với máy chủ giúp chị, xem rốt cuộc nó đòi gì. Chị cần mã đơn hàng mới nhất để giao cho khách đang đợi!"

**Hiện trường:** `~/lab/c5-th/th3/` (có tài liệu của máy chủ đơn hàng), và máy chủ đơn hàng đang chạy trên máy bạn.

**Bạn cần giao lại:**

1. Phần mềm đang gọi đường dẫn cũ `/v1/don-hang`. Ghi đường dẫn mới mà máy chủ chỉ sang vào `answers/th3-duong-dan-moi.txt` (bắt đầu bằng `/`).
2. Mã trạng thái HTTP khi gọi đường dẫn mới mà **không** đăng nhập, ghi vào `answers/th3-ma-loi.txt` (3 chữ số).
3. Mã đơn hàng mới nhất, lấy được khi gọi đúng cách, ghi vào `answers/th3-ma-don.txt` (chỉ mã đơn).

<details><summary>🆘 Bí quá thì mở</summary>Đăng nhập xong, máy chủ đưa cho bạn một "vé". Lần gọi sau phải chìa vé đó ra, nếu không máy chủ coi bạn là người lạ. Phần mềm của chị Thu quên cất vé. Đọc kỹ tài liệu, và nhìn cả phần đầu của câu trả lời chứ đừng chỉ nhìn nội dung.</details>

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
