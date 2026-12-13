# Lab c1-b5 · Tìm kiếm file và nội dung

> 📖 Lý thuyết của bài: [bai-hoc.md](../../course-01-nen-tang-kali/bai-05-tim-kiem-file-noi-dung/bai-hoc.md) · Chạy lab trên Kali tại `~/learn-linux/c1-b5`

> Tình huống: máy chủ web của khách hàng bị tấn công vào khoảng **ngày 01/11/2025**. Bạn nhận được bản sao hệ thống tệp tại `~/lab/c1-b5/srv/`. Đội ứng cứu đã tạo sẵn file mốc `srv/.moc-su-co` mang đúng thời điểm đó. Hãy dùng `find` và `grep` để lần ra dấu vết.

## Chuẩn bị

Trên Kali, mở terminal rồi chạy:

```bash
cd ~/learn-linux/c1-b5
bash lab.sh setup
```

- Môi trường lab nằm ở `~/lab/c1-b5`, bản sao máy chủ ở `~/lab/c1-b5/srv`.
- Mỗi câu trả lời ghi vào **một file** trong `~/lab/c1-b5/answers/`. Câu nào hỏi danh sách thì ghi **mỗi tên một dòng** (thứ tự không quan trọng), ví dụ:

```bash
find ~/lab/c1-b5/srv -name "*.txt" -printf '%f\n' > ~/lab/c1-b5/answers/qX.txt
```

> ⚠️ Đừng mở `lab.sh` để xem đáp án. Kẹt thì mở gợi ý từng bước.

## Nhiệm vụ

### Nhiệm vụ 1: Đếm file PHP

Trong toàn bộ `srv/` có **bao nhiêu file `.php`** (tính cả file ẩn)? Ghi con số vào `q1.txt`.

<details><summary>💡 Gợi ý 1</summary><code>find ~/lab/c1-b5/srv -type f -name "*.php"</code></details>
<details><summary>💡 Gợi ý 2</summary>Nối thêm <code>| wc -l</code> để đếm. Để ý: <code>find</code> thấy cả file ẩn, còn <code>ls</code> thì không.</details>

### Nhiệm vụ 2: File lớn bất thường

Có một file **lớn hơn 1 MB** (1M theo cách tính của `find`). Ghi **tên file** vào `q2.txt`.

<details><summary>💡 Gợi ý</summary>Điều kiện <code>-size +1M</code>. Thêm <code>-printf '%f\n'</code> để chỉ in tên.</details>

### Nhiệm vụ 3: Bị sửa sau sự cố

Liệt kê **mọi file** (chỉ file, không tính thư mục) bị sửa **sau** thời điểm của `srv/.moc-su-co`. Ghi **tên các file**, mỗi tên một dòng, vào `q3.txt`.

<details><summary>💡 Gợi ý 1</summary>Điều kiện <code>-newer ~/lab/c1-b5/srv/.moc-su-co</code>, kết hợp <code>-type f</code>.</details>
<details><summary>💡 Gợi ý 2</summary>Có đúng 3 file. Kiểm tra thời gian bằng <code>ls -l --time-style=long-iso</code>.</details>

### Nhiệm vụ 4: Ai cũng ghi được

Một script trong `srv/` cho phép **mọi người (other) ghi vào**. Đây là lỗ hổng leo thang đặc quyền kinh điển. Ghi **tên file** vào `q4.txt`.

<details><summary>💡 Gợi ý</summary>Điều kiện <code>-perm -o+w</code> kết hợp <code>-type f</code>. Xem lại bằng <code>ls -l</code>: quyền sẽ có dạng <code>-rwxrwxrwx</code>.</details>

### Nhiệm vụ 5: File sao lưu bị bỏ quên

Liệt kê mọi file có đuôi `.bak`. Ghi **tên các file**, mỗi tên một dòng, vào `q5.txt`.

<details><summary>💡 Gợi ý</summary><code>-name "*.bak"</code>. Nhớ để mẫu trong ngoặc kép.</details>

### Nhiệm vụ 6: Mật khẩu để lộ

Tìm mọi file trong `srv/` có chứa chuỗi `password=`, **không phân biệt hoa/thường** (tức là `PASSWORD=` cũng tính). Ghi **tên các file** (chỉ tên, không kèm đường dẫn), mỗi tên một dòng, vào `q6.txt`.

<details><summary>💡 Gợi ý 1</summary><code>grep</code> với ba tuỳ chọn: đệ quy, không phân biệt hoa thường, chỉ in tên file.</details>
<details><summary>💡 Gợi ý 2</summary><code>grep -ril "password=" ~/lab/c1-b5/srv</code> in ra đường dẫn đầy đủ. Lấy tên file bằng <code>xargs -n1 basename</code>.</details>

### Nhiệm vụ 7: Nmap nằm ở đâu?

Câu này hỏi về **máy Kali của bạn**: ghi **đường dẫn đầy đủ** tới file chương trình `nmap` vào `q7.txt`.

<details><summary>💡 Gợi ý</summary>Trên zsh dùng <code>which -p nmap</code>, hoặc <code>whereis nmap</code> (lấy đường dẫn đầu tiên).</details>

### Nhiệm vụ 8: Webshell trong thư mục ảnh

Thư mục `srv/var/www/html/uploads/` lẽ ra chỉ chứa ảnh người dùng tải lên. Nhưng có một file **PHP** nấp trong đó. Ghi **tên file** vào `q8.txt`.

<details><summary>💡 Gợi ý</summary>Tên file bắt đầu bằng dấu chấm. <code>find</code> thấy được, <code>ls</code> không có <code>-a</code> thì không.</details>

## 🏆 Thử thách thêm (không chấm điểm)

1. Dùng một lệnh `find ... -exec ls -lh {} \;` để xem chi tiết 3 file bị sửa sau sự cố.
2. Tìm mọi file **nhỏ hơn 1 KB** trong `srv/`. Vì sao `-size -1k` cho kết quả lạ? Thử `-size -1024c`.
3. Trên máy thật, chạy `find / -perm -o+w -type f 2>/dev/null | grep -v proc | head`. Bạn thấy những gì?
4. Cài `plocate` nếu chưa có, chạy `sudo updatedb`, rồi `locate rockyou`.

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

Trên máy Windows, mở `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx`, sheet **Bài học**, dòng `c1-b5`:

- Trạng thái: **✅ Xong**
- Điểm lab (%), Độ khó (1-5), Tự tin (1-5), Giờ thực tế
- **Chỗ vướng / ghi chú**: ghi thật lòng chỗ nào khó hiểu. AI dựa vào đây để đánh giá sau mỗi course.

➡️ Bài tiếp theo: [c1-b6 · Trình soạn thảo nano và vim](../../course-01-nen-tang-kali/bai-06-trinh-soan-thao-nano-vim/bai-hoc.md), bài học cuối của Course 1 (sau đó là bài kiểm tra tổng hợp).
