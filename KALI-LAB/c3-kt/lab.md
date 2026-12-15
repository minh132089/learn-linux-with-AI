# Lab c3-kt · Kiểm tra tổng hợp Course 3

> 📖 Ôn tập trước khi làm: [bai-hoc.md](../../course-03-xu-ly-van-ban-log/kiem-tra-tong-hop/bai-hoc.md) · Chạy lab trên Kali tại `~/learn-linux/c3-kt`

> Tình huống: bạn là quản trị viên mới của cửa hàng online giả lập **Hoa Sen Mart** (máy chủ `hs-web01`). Ngày 12/12, website chạy chậm bất thường suốt buổi sáng, nhất là từ 10 giờ tới 11 giờ. Đội vận hành gửi bạn toàn bộ log của web và của ứng dụng bán hàng, kèm một file xuất đơn hàng còn lộn xộn. Bạn cần kiểm tra dịch vụ, thống kê log, trích dữ liệu và chuẩn bị bản log sạch để gửi cho đối tác.

## Luật chơi

- Làm bài này **sau khi đã xong cả 5 bài** của Course 3.
- Thời gian gợi ý: **60–90 phút**.
- Lần đầu làm, **không mở lại bài học**. Chỉ được dùng `man` và `--help`.
- Đạt từ **80%** số câu là qua course.
- Mục nào ✗ khi chấm sẽ ghi **mã bài** (ví dụ `[c3-b4]`). Đó là bài bạn cần ôn lại.
- Mỗi câu chỉ có **một gợi ý**. Mở gợi ý câu nào thì khi ghi Excel, tự trừ đi một chút ở cột "Tự tin".

## Chuẩn bị

Trên Kali, mở terminal rồi chạy:

```bash
cd ~/learn-linux/c3-kt
bash lab.sh setup
```

Môi trường lab nằm ở `~/lab/c3-kt`. Nên `cd ~/lab/c3-kt` trước khi làm. Các file chính:

- `logs/access.log`: log truy cập web (định dạng combined), 1200 request từ 08:00 tới 12:00.
- `logs/app.log`: log ứng dụng. Mỗi dòng dạng `MỨC NGÀY GIỜ module req=... user=... ms=... [code=...] [token=...]`.
- `logs/archive/`: log ứng dụng của 11 ngày trước.
- `logs/su-co.log`: sổ ghi sự cố dịch vụ, hiện có **2 dòng** lịch sử.
- `tools/kiem-tra-dich-vu.sh`: script kiểm tra dịch vụ (đọc `conf/dich-vu.txt`).
- `bao-cao/don-hang.csv`: file xuất đơn hàng từ hệ thống cũ.
<!-- PHAN-B:BAT-DAU -->
- `logs/auth.log`: log xác thực SSH của `hs-web01` (dùng cho Phần B).
<!-- PHAN-B:KET-THUC -->

Câu trả lời ghi vào `~/lab/c3-kt/answers/`. Câu nào hỏi **danh sách** thì ghi **mỗi giá trị một dòng**. Câu nào hỏi con số thì file chỉ cần chứa con số đó.

> ⚠️ Đừng mở `lab.sh` để xem đáp án, vì như vậy là tự lừa mình. Không sửa các file gốc trong `logs/`, `conf/`, `bao-cao/` (trừ khi đề yêu cầu).

## Nhiệm vụ

### Câu 1 · Kiểm tra dịch vụ · `[c3-b1]`

Chạy `bash tools/kiem-tra-dich-vu.sh` **đúng một lần** sao cho:

- Phần kết quả bình thường (stdout) nằm trong `answers/dich-vu-ok.txt`.
- Phần báo lỗi và cảnh báo (stderr) được **nối thêm** vào cuối `logs/su-co.log`. Hai dòng lịch sử cũ phải còn nguyên.

Lỡ tay làm hỏng `su-co.log` thì giữ lại 2 dòng đầu: ghi `head -n 2` ra một file tạm, rồi `mv` file tạm đè lên `su-co.log`, sau đó làm lại.

<details><summary>💡 Gợi ý</summary>Một lệnh có thể có cả chuyển hướng luồng 1 lẫn luồng 2. Luồng 2 cũng có dạng "nối thêm" giống <code>&gt;&gt;</code>.</details>

### Câu 2 · Gom log lưu trữ có lỗi nghiêm trọng · `[c3-b1 + c3-b2]`

Trong `logs/archive/`, vài file có dòng chứa chữ `FATAL` (viết hoa đúng như vậy). Tạo thư mục `answers/fatal/` rồi **chép** (không di chuyển) đúng những file đó vào đó, giữ nguyên tên. Dùng `grep` để tìm và `xargs` để chép.

Cẩn thận: một file có **dấu cách** trong tên. Chữ `fatal` viết thường không tính.

<details><summary>💡 Gợi ý</summary>Có tuỳ chọn của <code>grep</code> chỉ in tên file. Với <code>xargs</code>, tuỳ chọn <code>-I {}</code> lấy nguyên cả dòng làm một đối số, nên không bị tách ở dấu cách.</details>

### Câu 3 · Danh sách mã lỗi · `[c3-b2]`

Trong `app.log`, mã lỗi có dạng chữ `E` và **đúng 4 chữ số**, đứng thành một từ riêng (ví dụ `E1234`). Ghi mọi mã lỗi **khác nhau** vào `answers/ma-loi.txt`.

Cẩn thận: dòng khởi động có `build=E20241212`. Đó không phải mã lỗi.

<details><summary>💡 Gợi ý</summary>Trích phần khớp bằng <code>grep -Eo</code>, thêm tuỳ chọn khớp <b>nguyên từ</b>, rồi bỏ trùng.</details>

### Câu 4 · Dòng cần chú ý · `[c3-b2]`

Đếm số dòng của `app.log` **không** bắt đầu bằng `INFO` hoặc `DEBUG`. Không tính dòng chú thích (bắt đầu bằng `#`) và dòng trống. Ghi con số vào `answers/q4.txt`.

<details><summary>💡 Gợi ý</summary>Một lệnh <code>grep</code>: đảo ngược kết quả, đếm dòng, và một mẫu ERE neo ở đầu dòng gồm nhiều lựa chọn ngăn bởi <code>|</code> (kể cả lựa chọn "dòng trống").</details>

### Câu 5 · Phân bố mã trạng thái · `[c3-b3]`

Thống kê `access.log` theo mã trạng thái HTTP. Ghi vào `answers/ma-trang-thai.txt`, mỗi dòng dạng `SỐ_LẦN MÃ` (giống output của `uniq -c`), dòng có số lần **lớn nhất ở trên cùng**.

<details><summary>💡 Gợi ý</summary>Mã trạng thái là cột 9 khi cắt theo dấu cách. Sau đó là công thức xếp hạng quen thuộc, nhưng không cần <code>head</code>.</details>

### Câu 6 · Có bao nhiêu trang khác nhau? · `[c3-b3]`

Đếm số **đường dẫn khác nhau** trong `access.log`, **bỏ phần tham số** sau dấu `?` (ví dụ `/san-pham?id=3` và `/san-pham?id=9` tính là một: `/san-pham`). Ghi con số vào `answers/q6.txt`.

<details><summary>💡 Gợi ý</summary>Cắt lấy cột URL, rồi cắt thêm một lần nữa với dấu phân cách khác.</details>

### Câu 7 · Ai gặp lỗi máy chủ nhiều nhất? · `[c3-b3 + c3-b4 + c3-b1]`

Tìm **5 IP** nhận nhiều phản hồi lỗi máy chủ nhất (mã **từ 500 trở lên**). Kết quả phải **vừa hiện trên màn hình vừa được lưu** vào `answers/top5-5xx.txt`, mỗi IP một dòng, **nhiều nhất ở trên**. Có thể giữ cột số đếm của `uniq -c` phía trước IP.

<details><summary>💡 Gợi ý</summary>Dùng <code>awk</code> lọc theo giá trị số của cột mã trạng thái và in cột IP. Phần sau là công thức xếp hạng, cuối cùng là lệnh vừa xem vừa lưu.</details>

### Câu 8 · Checkout chậm tới đâu? · `[c3-b4]`

Tính **thời gian xử lý trung bình** (giá trị sau `ms=`) của các dòng trong `app.log` thoả **cả hai** điều kiện: mức là `INFO` và module là `checkout`. Ghi kết quả dạng **số nguyên** vào `answers/q8.txt` (làm tròn xuống hoặc làm tròn thường đều được).

<details><summary>💡 Gợi ý</summary>Điều kiện awk nối bằng <code>&amp;&amp;</code>. Giá trị <code>ms=289</code> nằm trong một cột; hàm <code>split</code> tách nó theo dấu <code>=</code>. Cộng dồn, đếm, rồi chia trong <code>END</code>.</details>

### Câu 9 · Giờ cao điểm lỗi · `[c3-b2 + c3-b4]`

Đếm số request trong `access.log` vào khung giờ **10:00:00 tới 10:59:59** ngày 12/12 có mã trạng thái **từ 500 trở lên**. Ghi con số vào `answers/q9.txt`.

<details><summary>💡 Gợi ý</summary>Lọc khung giờ bằng một chuỗi cố định trong phần thời gian (để ý dấu <code>:</code> đứng trước giờ), rồi lọc tiếp mã trạng thái bằng awk.</details>

### Câu 10 · Bản log gửi đối tác · `[c3-b4]`

Đối tác cần xem `app.log` nhưng không được thấy dữ liệu cá nhân. Tạo `answers/app-share.log` từ `logs/app.log`, trong đó:

- Mọi `token=<giá trị>` thành `token=***`.
- Mọi **địa chỉ email** thay bằng chữ `[email]`. Chỉ thay phần email, giữ nguyên `user=` phía trước (ví dụ `user=[email]`).
- Mọi thứ khác giữ nguyên. **Không sửa** `logs/app.log`.

<details><summary>💡 Gợi ý</summary>Một lệnh <code>sed -E</code> với hai biểu thức <code>-e</code>, mỗi cái là <code>s///g</code>, rồi chuyển hướng ra file mới. Mẫu email đã gặp ở bài grep; đừng dùng mẫu "mọi thứ trước @" vì nó nuốt luôn <code>user=</code>.</details>

### Câu 11 · Đơn hàng thất bại · `[c3-b4 + c3-b3]`

File `bao-cao/don-hang.csv` có 4 cột `ma_don,thanh_pho,so_tien,trang_thai` nhưng rất bẩn: xuống dòng kiểu Windows, có dòng chú thích, chỗ có dấu cách quanh dấu phẩy, tên thành phố và trạng thái viết hoa/thường lẫn lộn (`Da Nang`, `DA NANG`, `da nang` là cùng một nơi).

Làm sạch dữ liệu rồi tìm **thành phố có nhiều đơn `FAILED` nhất** (không phân biệt hoa/thường). Ghi tên thành phố, viết **chữ thường**, vào `answers/q11.txt` (ví dụ `can tho`).

<details><summary>💡 Gợi ý</summary>Làm theo thứ tự: bỏ <code>\r</code> và đổi về chữ thường bằng <code>tr</code>, xoá chú thích và dấu cách quanh dấu phẩy bằng <code>sed</code>, rồi lọc cột trạng thái, cắt cột thành phố và xếp hạng.</details>

<!-- PHAN-B:BAT-DAU -->
## Phần B · Điều tra đăng nhập SSH `[c3-b5]`

> Trong lúc xem log, bạn thấy `logs/auth.log` của `hs-web01` có rất nhiều lần đăng nhập SSH thất bại lúc nửa đêm. Hãy điều tra xem có ai vào được không.

### Câu 12 · Tên đăng nhập không tồn tại · `[c3-b5]`

Liệt kê mọi **username không tồn tại** trên máy đã bị thử (các dòng có `invalid user`), từ **mọi IP**, không trùng, vào `answers/invalid-users.txt`.

<details><summary>💡 Gợi ý</summary>Lọc dòng báo user không tồn tại, rồi lấy từ đứng <b>ngay sau</b> chữ <code>user</code> (vòng <code>for</code> trong awk như cách tìm chữ <code>from</code>).</details>

### Câu 13 · Kẻ dò mật khẩu nhiều nhất · `[c3-b5 + c3-b3]`

IP nào có **nhiều dòng `Failed password` nhất**? Ghi IP vào `answers/q13.txt`.

<details><summary>💡 Gợi ý</summary>IP là từ đứng ngay sau chữ <code>from</code>. Lấy ra rồi xếp hạng.</details>

### Câu 14 · Ai đã vào được? · `[c3-b5 + c3-b4]`

Trong các IP có **từ 10 dòng `Failed password` trở lên**, có đúng một IP sau đó **đăng nhập thành công** (`Accepted`). Ghi vào `answers/xam-nhap.txt` **một dòng** gồm 3 giá trị cách nhau bởi dấu cách: `IP USER HH:MM:SS` (thời điểm `Accepted` đầu tiên của IP đó). Ví dụ dạng: `192.0.2.1 nobody 01:02:03`.

Cẩn thận: có người dùng nội bộ gõ nhầm mật khẩu một lần rồi vào được. Đó không phải tấn công.

<details><summary>💡 Gợi ý</summary>Bước 1: đếm số lần thất bại theo IP và giữ những IP có số đếm từ 10 trở lên. Bước 2: với từng IP đó, tìm dòng <code>Accepted</code> chứa IP (dùng <code>grep -F</code>), lấy user trước <code>from</code> và cột giờ.</details>
<!-- PHAN-B:KET-THUC -->

## Chấm điểm

```bash
cd ~/learn-linux/c3-kt
bash lab.sh check
```

Mục nào ✗ thì xem mã bài trong ngoặc vuông, sửa câu trả lời rồi chấm lại. Nhớ: mục tiêu là **từ 80%** trở lên.

## Dọn dẹp

```bash
bash lab.sh reset
```

## Sau khi xong

Trên máy Windows, mở `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx`, sheet **Bài học**, dòng `c3-kt`:

- Trạng thái, Điểm lab (%), Độ khó (1-5), Tự tin (1-5, nhớ trừ bớt nếu đã mở gợi ý), Giờ thực tế.
- **Chỗ vướng / ghi chú**: ghi các mã bài xuất hiện ở mục ✗.

Nếu **dưới 80%**: ôn lại các bài có nhãn ở mục ✗, rồi chạy `bash lab.sh setup` và làm lại từ đầu.

Nếu **đạt**: mở Claude Code tại `D:\learn linux` và gõ `/danh-gia-course 3`.

🎭 Muốn thử sức thêm: [c3-th · Tình huống Course 3](../c3-th/lab.md), 3 sự cố chỉ có triệu chứng, bạn tự xoay xở.

➡️ Course tiếp theo: [Course 4 · Tiến trình, dịch vụ, lịch chạy & nhật ký](../../course-04-tien-trinh-dich-vu/README.md)
