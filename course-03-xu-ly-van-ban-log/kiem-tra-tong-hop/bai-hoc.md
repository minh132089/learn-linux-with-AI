# Course 3 · Ôn tập và kiểm tra tổng hợp

> **Course 3: Xử lý văn bản & phân tích log** · Mã bài: `c3-kt` · ⏱ ~2 giờ (30 phút ôn + 60–90 phút làm lab)

Trang này giúp bạn ôn nhanh cả course trước khi làm bài lab kiểm tra. Đọc lướt bản đồ kiến thức, tự trả lời các câu hỏi bên dưới, chỗ nào còn mơ hồ thì mở lại bài học tương ứng. Bài lab cuối course dùng **một tình huống** và buộc bạn nối nhiều lệnh với nhau, đúng như khi làm việc thật.

## 🗺️ Bản đồ kiến thức

### `c3-b1` · Chuyển hướng và pipe

| Lệnh | Dùng để làm gì |
|---|---|
| `cmd > f` / `cmd >> f` | Ghi đè / nối thêm stdout vào file |
| `cmd 2> f` / `cmd 2>> f` | Ghi đè / nối thêm stderr vào file |
| `cmd &> f` hoặc `cmd > f 2>&1` | Gộp cả hai luồng vào một file |
| `2>/dev/null` | Vứt bỏ thông báo lỗi |
| `cmd \| tee f` | Vừa xem trên màn hình vừa lưu file |
| `xargs -I {} cmd {}` | Biến mỗi dòng stdin thành đối số của lệnh |

⚠️ Lỗi hay gặp: `sort f > f` làm file **rỗng**, vì shell xoá trắng file đích trước khi lệnh kịp đọc. Ghi ra file tạm rồi `mv`.

### `c3-b2` · grep và biểu thức chính quy

| Lệnh | Dùng để làm gì |
|---|---|
| `grep -i` / `grep -v` | Không phân biệt hoa/thường / lấy dòng **không** khớp |
| `grep -c` | Đếm số **dòng** khớp |
| `grep -E 'a\|b'` | Regex mở rộng: `+ ? {n,m} \| ( )` viết thẳng |
| `grep -o` | Chỉ in phần khớp, mỗi phần một dòng |
| `grep -w` | Khớp nguyên từ |
| `grep -l` | Chỉ in tên file có khớp |
| `grep -F` | Tìm chuỗi cố định (dấu chấm là dấu chấm thật) |

⚠️ Lỗi hay gặp: quên `-E` nên `+`, `{4}`, `|` bị hiểu là ký tự thường; quên đặt mẫu trong nháy đơn `'...'`.

### `c3-b3` · cut, sort, uniq

| Lệnh | Dùng để làm gì |
|---|---|
| `cut -d' ' -f9` | Lấy cột 9, phân cách bằng dấu cách |
| `cut -d'"' -f6` | Lấy user agent trong log combined |
| `sort -n` / `sort -nr` / `sort -u` | Theo số / số giảm dần / bỏ trùng |
| `sort \| uniq -c \| sort -nr \| head` | Công thức xếp hạng kinh điển |
| `tr -d '\r'` / `tr 'A-Z' 'a-z'` | Xoá ký tự `\r` / đổi hoa thành thường |
| `wc -l < f` | Đếm dòng, chỉ in con số |
| `paste -sd,` | Nối nhiều dòng thành một |

⚠️ Lỗi hay gặp: `uniq -c` mà quên `sort` trước, nên cùng một giá trị bị đếm thành nhiều dòng.

### `c3-b4` · awk và sed

| Lệnh | Dùng để làm gì |
|---|---|
| `awk '$9 >= 500'` | Lọc dòng theo điều kiện số |
| `awk '$1 == "INFO" && $4 == "x"'` | Nhiều điều kiện, so sánh chuỗi phải có nháy kép |
| `awk '{ s += $5; n++ } END { print s / n }'` | Tổng, đếm, trung bình |
| `awk '{ t[$1]++ } END { for (k in t) print k, t[k] }'` | Gom nhóm bằng mảng |
| `split($7, a, "=")` | Tách một cột thành nhiều phần |
| `sed -E 's/mẫu/thay/g'` | Thay thế mọi chỗ khớp |
| `sed -e '/^#/d' -e '/^$/d'` | Xoá dòng chú thích và dòng trống |
| `sed -i.bak '...' f` | Sửa tại chỗ, giữ bản sao lưu |

⚠️ Lỗi hay gặp: viết chương trình awk trong **nháy kép** nên shell thay mất `$1`; quên cờ `g` trong `s///g`.

<!-- PHAN-B:BAT-DAU -->
### `c3-b5` · Điều tra auth.log

| Lệnh | Dùng để làm gì |
|---|---|
| `grep -c 'Failed password'` | Đếm số lần đăng nhập thất bại |
| `awk '... if ($i == "from") print $(i+1)'` | Lấy IP đứng sau chữ `from` |
| `awk '... if ($i == "from") print $(i-1)'` | Lấy username đứng trước chữ `from` |
| `grep 'Invalid user'` | Username không tồn tại bị dò |
| `grep Accepted \| grep -F IP` | Tìm lần đăng nhập thành công của một IP |
| `grep -E 'sudo:\|useradd\|usermod'` | Hành động sau khi vào được |

⚠️ Lỗi hay gặp: lấy username bằng cột cố định (`$9`), lúc ra tên user, lúc ra chữ `invalid`.
<!-- PHAN-B:KET-THUC -->

## ✅ Tự hỏi mình trước khi làm

1. Muốn **nối thêm** lỗi của một lệnh vào cuối file log có sẵn thì viết thế nào?
   <details><summary>Đáp án</summary><code>cmd 2&gt;&gt; file.log</code>. Viết <code>2&gt;</code> thì mất hết nội dung cũ.</details>
2. `xargs cp -t dich/` gặp tên file `bao cao.log` thì chuyện gì xảy ra? Sửa thế nào?
   <details><summary>Đáp án</summary>Bị tách thành hai đối số <code>bao</code> và <code>cao.log</code>, nên lỗi. Dùng <code>xargs -I {} cp {} dich/</code> (mỗi dòng là một đối số) hoặc <code>find -print0 | xargs -0</code>.</details>
3. Vì sao `grep -Eo 'E[0-9]{4}'` lấy được `E2024` từ chuỗi `build=E20241212`? Thêm gì để tránh?
   <details><summary>Đáp án</summary>Mẫu khớp 4 chữ số đầu của chuỗi dài hơn. Thêm <code>-w</code> để phần khớp phải đứng thành một từ riêng.</details>
4. Mẫu ERE nào khớp cả dòng chú thích lẫn dòng trống?
   <details><summary>Đáp án</summary><code>^(#|$)</code>. Kết hợp với <code>-v</code> để lấy phần còn lại.</details>
5. `grep -c` đếm gì: số dòng hay số lần xuất hiện?
   <details><summary>Đáp án</summary>Số <b>dòng</b> khớp. Muốn đếm từng lần thì <code>grep -o ... | wc -l</code>.</details>
6. Làm sao bỏ phần `?id=3` khỏi URL `/san-pham?id=3` chỉ bằng `cut`?
   <details><summary>Đáp án</summary><code>cut -d'?' -f1</code>. Dòng không có <code>?</code> thì được giữ nguyên.</details>
7. File CSV từ Windows có `\r` cuối dòng. Điều đó làm hỏng phép so sánh nào?
   <details><summary>Đáp án</summary>Cột cuối thành <code>FAILED\r</code> nên <code>$4 == "FAILED"</code> sai. Xoá trước bằng <code>tr -d '\r'</code>.</details>
8. Tính trung bình cột 7 dạng `ms=123` cho các dòng thoả hai điều kiện bằng awk thế nào?
   <details><summary>Đáp án</summary><code>awk 'đk1 &amp;&amp; đk2 { split($7, a, "="); s += a[2]; n++ } END { print s / n }'</code></details>
9. Che email bằng `sed 's/[^ ]*@[^ ]*/[email]/g'` có vấn đề gì với dòng `user=lan@x.vn`?
   <details><summary>Đáp án</summary><code>[^ ]*</code> nuốt luôn <code>user=</code>, kết quả là <code>[email]</code> thay vì <code>user=[email]</code>. Dùng mẫu email chặt hơn, chỉ gồm ký tự hợp lệ của email.</details>
10. Muốn vừa xem top 5 trên màn hình vừa lưu vào file thì thêm gì ở cuối pipeline?
    <details><summary>Đáp án</summary><code>| tee file.txt</code></details>
<!-- PHAN-B:BAT-DAU -->
11. Một lần thử user không tồn tại sinh ra mấy dòng trong `auth.log`?
    <details><summary>Đáp án</summary>Hai dòng: <code>Invalid user X from ...</code> và <code>Failed password for invalid user X from ...</code>. Đếm lần thất bại thì chỉ đếm dòng <code>Failed password</code>.</details>
12. Một IP có 1 lần `Failed` rồi `Accepted` ngay sau đó. Có chắc là bị tấn công không?
    <details><summary>Đáp án</summary>Chưa chắc. Thường đó là người dùng gõ nhầm mật khẩu. Brute-force là <b>chuỗi dài</b> thất bại (hàng chục lần) rồi mới thành công.</details>
<!-- PHAN-B:KET-THUC -->

## 🧪 Bài lab kiểm tra

Làm bài lab: [KALI-LAB/c3-kt/lab.md](../../KALI-LAB/c3-kt/lab.md) (trên Kali: `cd ~/learn-linux/c3-kt`).

- Lần đầu làm, không mở lại bài học. Chỉ dùng `man` và `--help`.
- Đạt từ **80%** số câu là qua course. Mục nào ✗ sẽ ghi mã bài cần ôn.
- Đạt rồi thì mở Claude Code tại `D:\learn linux` và gõ `/danh-gia-course 3`.
