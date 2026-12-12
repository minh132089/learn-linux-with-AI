# Lab c3-b2 · grep và biểu thức chính quy

> 📖 Lý thuyết của bài: [bai-hoc.md](../../course-03-xu-ly-van-ban-log/bai-02-grep-regex/bai-hoc.md) · Chạy lab trên Kali tại `~/learn-linux/c3-b2`

> Tình huống: đội SOC vừa thu được một bản dump giả lập bị rao bán trên diễn đàn (`leak.txt`), cùng log (`server.log`) và file cấu hình (`config.conf`) của một máy chủ nghi bị xâm nhập. Bạn cần trích IOC và trả lời vài câu hỏi điều tra, **chỉ bằng `grep`** (và `sort`, `wc` khi cần).

## Chuẩn bị

Trên Kali, mở terminal rồi chạy:

```bash
cd ~/learn-linux/c3-b2
bash lab.sh setup
```

- Môi trường lab nằm ở `~/lab/c3-b2`, gồm `leak.txt`, `server.log`, `config.conf`.
- Câu trả lời ghi vào `~/lab/c3-b2/answers/`. Các file danh sách ghi **mỗi giá trị một dòng, không trùng lặp**.

Gợi ý: `cd ~/lab/c3-b2` trước khi làm cho gọn.

> ⚠️ Đừng mở `lab.sh` để xem đáp án, vì như vậy là tự lừa mình. Kẹt thì mở gợi ý từng bước.

## Nhiệm vụ

### Nhiệm vụ 1: Bao nhiêu dòng nhắc tới mật khẩu?

Đếm số dòng trong `leak.txt` chứa chữ `password`, **không phân biệt hoa/thường** (`Password`, `PASSWORD` cũng tính). Ghi con số vào `answers/q1.txt`.

<details><summary>💡 Gợi ý</summary>Hai tuỳ chọn: một cái bỏ phân biệt hoa/thường, một cái đếm dòng.</details>

### Nhiệm vụ 2: Trích email

Trích **tất cả địa chỉ email** trong `leak.txt`, mỗi email một dòng, không trùng, vào `answers/emails.txt`.

<details><summary>💡 Gợi ý 1</summary>Cần <code>grep -Eo</code> với một mẫu dạng <code>phần-tên@tên-miền.đuôi</code>.</details>
<details><summary>💡 Gợi ý 2</summary>Mẫu trong bài học: <code>'[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}'</code>, rồi nối pipe sang <code>sort -u</code>.</details>

### Nhiệm vụ 3: Trích địa chỉ IP

Trích **tất cả địa chỉ IPv4** trong `leak.txt` (kể cả IP nằm trong URL), không trùng, vào `answers/ips.txt`.

Cẩn thận bẫy: `v2.4.1` hay `10.2.33` **không phải** IP vì không đủ 4 nhóm số.

<details><summary>💡 Gợi ý 1</summary>IPv4 là 4 nhóm số ngăn bởi dấu chấm. Dấu chấm trong regex phải viết <code>\.</code></details>
<details><summary>💡 Gợi ý 2</summary><code>grep -Eo '([0-9]{1,3}\.){3}[0-9]{1,3}' leak.txt | sort -u</code></details>

### Nhiệm vụ 4: Trích URL

Trích **tất cả URL** bắt đầu bằng `http://` hoặc `https://` trong `leak.txt`, không trùng, vào `answers/urls.txt`.

<details><summary>💡 Gợi ý</summary><code>s?</code> nghĩa là "có hoặc không có chữ s". Phần sau <code>://</code> là "mọi ký tự trừ dấu cách": <code>[^ ]+</code>.</details>

### Nhiệm vụ 5: Cấu hình thật sự có hiệu lực

Trong `config.conf`, đếm số dòng **không phải chú thích** (chú thích bắt đầu bằng `#`, có thể có khoảng trắng phía trước) và **không trống** (kể cả dòng chỉ chứa dấu cách). Ghi con số vào `answers/q5.txt`.

<details><summary>💡 Gợi ý 1</summary>Dùng <code>grep -v</code> để loại bỏ những dòng khớp mẫu "chú thích hoặc trống".</details>
<details><summary>💡 Gợi ý 2</summary><code>grep -Evc '^[[:space:]]*(#|$)' config.conf</code>. Hãy tự giải thích từng phần của mẫu này.</details>

### Nhiệm vụ 6: Sự cố nghiêm trọng ở dòng nào?

`server.log` có đúng **một** dòng chứa `CRITICAL`. Ghi **số thứ tự dòng** đó vào `answers/q6.txt` (chỉ con số).

<details><summary>💡 Gợi ý</summary>Tuỳ chọn <code>-n</code> in số dòng ở đầu, trước dấu <code>:</code></details>

### Nhiệm vụ 7: Ai sửa file?

Ngay sau dòng `CRITICAL` có vài dòng chi tiết. Một dòng cho biết **user** đã sửa file (dạng `user=...`). Ghi **tên user** đó (chỉ tên, không ghi `user=`) vào `answers/q7.txt`.

<details><summary>💡 Gợi ý</summary>Dùng <code>-A</code> để xem các dòng ngay sau dòng khớp.</details>

### Nhiệm vụ 8: Bắt đầu bằng ERROR

Đếm số dòng trong `server.log` **bắt đầu bằng** chữ `ERROR`. Ghi con số vào `answers/q8.txt`.

Thử so sánh với kết quả của `grep -c ERROR server.log`. Vì sao hai con số khác nhau?

<details><summary>💡 Gợi ý</summary>Ký hiệu <code>^</code> neo mẫu vào đầu dòng.</details>

## 🏆 Thử thách thêm (không chấm điểm)

1. Liệt kê **tên miền** (phần sau `@`) của các email, không trùng: `grep -Eo '@[A-Za-z0-9.-]+' ... | cut -c2- | sort -u`.
2. Tìm trong `leak.txt` các dòng có **cả** `user:` **và** `password` (gợi ý: nối hai `grep`).
3. Thử viết lại mẫu IPv4 bằng BRE (không dùng `-E`) để thấy vì sao nên dùng ERE.

## Chấm điểm

```bash
bash lab.sh check
```

Mục nào ✗ thì đọc gợi ý, sửa file câu trả lời rồi chấm lại, bao nhiêu lần cũng được.

## Dọn dẹp

```bash
bash lab.sh reset
```

## Sau khi xong

Trên máy Windows, mở `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx`, sheet **Bài học**, dòng `c3-b2`:

- Trạng thái: **✅ Xong**
- Điểm lab (%), Độ khó (1-5), Tự tin (1-5), Giờ thực tế
- **Chỗ vướng / ghi chú**: ghi thật lòng chỗ nào khó hiểu. AI dựa vào đây để đánh giá sau mỗi course.
