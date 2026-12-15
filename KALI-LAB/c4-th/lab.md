# Lab c4-th · Tình huống Course 4

> 🎭 Bạn vào vai người trực hệ thống của cửa hàng máy tính **An Tâm**. Sáng thứ Hai, ba người nhắn cùng lúc. Đọc tin nhắn, tự tìm nguyên nhân, tự chọn lệnh. Chạy lab trên Kali tại `~/learn-linux/c4-th`

## Luật chơi

- Làm sau khi xong Course 4 và bài kiểm tra tổng hợp cuối course.
- Không mở lại bài học; chỉ được dùng `man` hoặc `--help` để tra lệnh.
- Thời gian khoảng 60 phút. Đạt khi được từ 80% (8/9 câu).
- Không mở `lab.sh` và thư mục ẩn `.state/` khi đang làm bài.
- Tình huống 1 có tiến trình chạy thật. Nếu khởi động lại máy giữa chừng thì phải `setup` lại.

## Chuẩn bị

```bash
cd ~/learn-linux/c4-th
bash lab.sh setup
```

## Tình huống 1 · Xoá rồi mà file cứ mọc lại

> 📩 **08:05, chị Thu (phòng kinh doanh) nhắn:**
> "Em ơi ma ám hay sao ấy! Thư mục `xuat` của chị có mấy file `tam-...dat` lạ hoắc. Chị xoá, quay đi quay lại nó lại nằm đó. Xoá chục lần rồi! À mà trong đó có file `nhip-tim.txt` của hệ thống giám sát, sếp dặn cái đó phải chạy suốt, em đừng làm nó ngừng nha."

**Hiện trường:** `~/lab/c4-th/th1/`

**Bạn cần giao lại:**

1. Số PID của thứ đang tạo lại các file đó, ghi vào `answers/th1-pid.txt` (chỉ một con số). Ghi **trước khi** xử lý nó.
2. Các file `tam-...dat` không mọc lại nữa. `nhip-tim.txt` vẫn phải được cập nhật đều.
3. Nơi đặt script gốc, ghi vào `answers/th1-script.txt`: một dòng, đường dẫn tính từ bên trong `th1/` (dạng `thu-muc/file.sh`).

<details><summary>🆘 Bí quá thì mở</summary>File không tự sinh ra. Có thứ gì đó đang sống trên máy và viết ra nó. Muốn hết file thì phải xử lý kẻ viết, không phải xử lý file. Có nhiều hơn một kẻ đang viết vào thư mục này, hãy phân biệt cho kỹ.</details>

## Tình huống 2 · Nhật ký báo thành công, mở ra thì rỗng

> 📩 **09:20, anh Dũng (quản lý cửa hàng) nhắn:**
> "Ổ cứng máy bán hàng hỏng, anh mất sạch danh sách khách. May mà có sao lưu hằng ngày, nhật ký ngày nào cũng ghi THÀNH CÔNG. Nhưng anh mở bản mới nhất thì file khách hàng trống trơn! Em cứu anh. Với lại anh dặn sao lưu lúc 2 giờ 30 **sáng**, sao file nào cũng ghi 2 giờ 30 chiều, toàn lúc đông khách? Bây giờ thì còn chẳng thấy nó chạy nữa."

**Hiện trường:** `~/lab/c4-th/th2/` (các bản sao lưu, nhật ký, và `lich-chay.txt` là bản sao lịch chạy của máy)

**Bạn cần giao lại:**

1. Tên bản sao lưu **mới nhất mà vẫn còn dữ liệu khách hàng**, ghi vào `answers/th2-ban-tot.txt` (chỉ tên file, một dòng).
2. Danh sách khách hàng lấy từ bản đó, đặt tại `th2/khoi-phuc/khach-hang.csv`.
3. Sửa `lich-chay.txt` để việc sao lưu chạy lúc 2 giờ 30 sáng mỗi ngày. Các dòng khác giữ nguyên.

<details><summary>🆘 Bí quá thì mở</summary>Nhật ký chỉ nói "đã chạy", không nói "đã chạy đúng". Hãy tự nhìn vào bên trong từng bản, đi từ mới về cũ. Dung lượng file cũng là một lời khai. Với lịch chạy, đọc dòng chú thích về thứ tự các cột rồi đọc lại con số.</details>

## Tình huống 3 · Khởi động lại máy xong thì trang đặt lịch biến mất

> 📩 **10:40, bạn Tuấn (thực tập sinh) nhắn:**
> "Anh/chị ơi cứu em! Hôm qua em nâng cấp trang đặt lịch sửa máy, chạy thử ngon lành. Sáng nay máy chủ khởi động lại thì trang chết luôn. Em bấm chạy tay cũng không lên. Em gửi file dịch vụ, nhật ký và ghi chú của em. Nhớ làm sao để lần sau máy khởi động lại thì nó **tự lên** giúp em với ạ."

**Hiện trường:** `~/lab/c4-th/th3/` (chỉ là bản sao, không cài gì vào máy bạn)

**Bạn cần giao lại:**

1. Dòng sai trong `dat-lich.service` khiến dịch vụ không chạy được, ghi nguyên văn vào `answers/th3-dong-sai.txt` (một dòng). Ghi trước khi sửa.
2. Sửa `dat-lich.service` để nó chạy đúng chương trình, và bật tự khởi động được theo cách chuẩn của một máy chủ (chế độ nhiều người dùng, không cần màn hình). Các dòng khác giữ nguyên.
3. Lúc dịch vụ này báo lỗi **lần đầu tiên**, ghi vào `answers/th3-luc-loi.txt` (dạng `giờ:phút:giây` như trong nhật ký).

<details><summary>🆘 Bí quá thì mở</summary>Nhật ký có nhiều dịch vụ cùng than phiền, chỉ nghe đúng kẻ bạn cần. Câu lỗi nói thẳng nó tìm cái gì mà không thấy. Đối chiếu với ghi chú của Tuấn. Còn chuyện tự lên cùng máy: so file này với một file dịch vụ khác trên máy bạn, xem thiếu hẳn phần nào.</details>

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
