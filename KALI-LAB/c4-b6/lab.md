# Lab c4-b6 · Nén, sao lưu và dung lượng đĩa

> 📖 Lý thuyết của bài: [bai-hoc.md](../../course-04-tien-trinh-dich-vu/bai-06-nen-sao-luu-dung-luong/bai-hoc.md) · Chạy lab trên Kali tại `~/learn-linux/c4-b6`

> Tình huống: máy chủ web của một khách hàng (giả lập) vừa gặp ba chuyện cùng lúc: đĩa sắp đầy, một file cấu hình bị xoá nhầm, và nghi có file sao lưu bị bỏ quên trong thư mục web. Bạn được giao kiểm tra dung lượng, tạo bản sao lưu mới, khôi phục file bị mất và dọn các bản backup bị lộ.

## Chuẩn bị

Trên Kali, mở terminal rồi chạy:

```bash
cd ~/learn-linux/c4-b6
bash lab.sh setup
```

- Môi trường lab nằm ở `~/lab/c4-b6`. Vào đó trước: `cd ~/lab/c4-b6`
  - `du-lieu/`: dữ liệu trên đĩa · `web/`: thư mục web (giả lập web root) · `backup/`: bản sao lưu cũ · `nhan-duoc/`: file đối tác gửi tới
- Câu trả lời ghi vào `~/lab/c4-b6/answers/`, ví dụ:

```bash
echo "câu trả lời" > ~/lab/c4-b6/answers/q1.txt
```

> ⚠️ Đừng mở `lab.sh` để xem đáp án, vì như vậy là tự lừa mình. Kẹt thì mở gợi ý từng bước.

## Nhiệm vụ

### Nhiệm vụ 1: Đĩa đang đầy vì đâu?

1. Trong `du-lieu/` có 4 thư mục con. Thư mục nào **chiếm nhiều dung lượng nhất**? Ghi tên (chỉ tên, ví dụ `abc`) vào `q1.txt`.
2. Xem dung lượng của **phân vùng** chứa `~/lab`. Ghi **điểm gắn kết** (cột `Mounted on`) của nó vào `q2.txt`.

<details><summary>💡 Gợi ý 1</summary><code>du -sh du-lieu/*</code> in dung lượng từng thư mục con. Thêm <code>| sort -h</code> để sắp xếp.</details>
<details><summary>💡 Gợi ý 2</summary><code>df -h ~/lab</code>. Cột cuối cùng là điểm gắn kết, thường là <code>/</code> trên máy Kali cài một phân vùng.</details>

### Nhiệm vụ 2: Tạo bản sao lưu

Tạo bản sao lưu nén gzip của **cả thư mục `web/`** tại đúng đường dẫn `~/lab/c4-b6/sao-luu/web.tar.gz`. Bên trong file nén, các đường dẫn phải bắt đầu bằng `web/`.

Kiểm tra lại: `gzip -t` không báo lỗi, `tar -tzf` liệt kê được `web/index.php`.

<details><summary>💡 Gợi ý 1</summary>Thư mục <code>sao-luu/</code> chưa có, phải tạo trước bằng <code>mkdir</code>.</details>
<details><summary>💡 Gợi ý 2</summary>Đứng ở <code>~/lab/c4-b6</code>: <code>tar -czvf sao-luu/web.tar.gz web/</code>.</details>

### Nhiệm vụ 3: Xem trước khi mở

Đối tác gửi `nhan-duoc/goi-doi-tac.tar.gz`. Đừng giải nén vội. **Liệt kê** nội dung và đếm xem có bao nhiêu **file** (không tính thư mục). Ghi con số vào `q3.txt`.

<details><summary>💡 Gợi ý 1</summary><code>tar -tzvf</code> in chi tiết giống <code>ls -l</code>. Dòng bắt đầu bằng <code>d</code> là thư mục, bằng <code>-</code> là file.</details>
<details><summary>💡 Gợi ý 2</summary><code>tar -tzvf nhan-duoc/goi-doi-tac.tar.gz | grep -c '^-'</code></details>

### Nhiệm vụ 4: Khôi phục file bị xoá nhầm

File `web/config/app.conf` đã bị xoá. Bản sao lưu `backup/web-2025-11-01.tar.gz` có chứa nó. Khôi phục **chỉ đúng file đó** về chỗ cũ.

Không được giải nén cả bản sao lưu: trong đó có một trang cũ đã bị gỡ khỏi web có chủ đích, giải nén cả gói sẽ đưa nó quay lại.

<details><summary>💡 Gợi ý 1</summary>Trước tiên <code>tar -tzf backup/web-2025-11-01.tar.gz</code> để xem đường dẫn chính xác của file bên trong.</details>
<details><summary>💡 Gợi ý 2</summary>Đứng ở <code>~/lab/c4-b6</code> (thư mục cha của <code>web/</code>): <code>tar -xzvf backup/web-2025-11-01.tar.gz web/config/app.conf</code>.</details>

### Nhiệm vụ 5: File zip

Đối tác gửi thêm `nhan-duoc/tai-lieu.zip`. Liệt kê nội dung, rồi đọc file `flag.txt` bên trong (dạng `FLAG{...}`). Ghi flag vào `q5.txt`.

<details><summary>💡 Gợi ý</summary><code>unzip -l</code> để liệt kê. <code>unzip -p file.zip đường/dẫn/flag.txt</code> in một file ra màn hình mà không giải nén.</details>

### Nhiệm vụ 6: Săn file backup bị lộ

Trong `web/` có **4 file** là bản sao lưu hoặc bản cũ bị bỏ quên (bất kỳ ai truy cập web cũng tải được). Tìm và ghi **tên** của chúng vào `q6.txt`, mỗi tên một dòng.

<details><summary>💡 Gợi ý 1</summary><code>ls -la web/</code>. Đuôi file đáng ngờ: <code>.bak</code>, <code>.old</code>, <code>~</code>, <code>.tar.gz</code>, <code>.zip</code>, <code>.swp</code>, <code>.sql</code>.</details>
<details><summary>💡 Gợi ý 2</summary>Lệnh <code>find</code> trong mục 6 của bài học. Thêm <code>-printf '%f\n'</code> để chỉ in tên.</details>

### Nhiệm vụ 7: Backup lộ những gì?

Một trong các file đó là bản nén của mã nguồn web. Đọc file `config.php` bên trong nó (không cần giải nén ra đĩa) và ghi **giá trị `$db_pass`** (chỉ phần trong ngoặc kép) vào `q7.txt`.

Đây chính là thứ kẻ tấn công lấy được nếu tải file đó về.

<details><summary>💡 Gợi ý</summary><code>tar -tzf web/backup.tar.gz</code> xem đường dẫn, rồi <code>tar -xzOf web/backup.tar.gz &lt;đường-dẫn&gt;</code> in file ra màn hình.</details>

### Nhiệm vụ 8: Dọn dẹp an toàn

Chuyển **cả 4 file** ở NV6 ra khỏi `web/` vào thư mục `~/lab/c4-b6/thu-hoi/` (giữ nguyên tên), rồi đặt quyền `600` cho chúng. Không xoá, vì có thể cần làm bằng chứng.

<details><summary>💡 Gợi ý 1</summary><code>mkdir -p thu-hoi</code> rồi <code>mv web/config.php.bak thu-hoi/</code>... Tên <code>index.php~</code> có dấu <code>~</code>, nên đặt trong ngoặc đơn: <code>'web/index.php~'</code>.</details>
<details><summary>💡 Gợi ý 2</summary><code>chmod 600 thu-hoi/*</code> rồi <code>ls -l thu-hoi/</code> phải thấy <code>-rw-------</code>.</details>

## 🏆 Thử thách thêm (không chấm điểm)

1. Tạo bản sao lưu có ngày: `tar -czf sao-luu/web-$(date +%F).tar.gz web/`. So sánh kích thước bản `.tar.gz` với bản `.tar.xz` (`tar -cJf`).
2. Lưu hash bản sao lưu: `sha256sum sao-luu/*.tar.gz > sao-luu/SHA256SUMS`, rồi kiểm tra lại bằng `sha256sum -c`.
3. Đọc log đã nén của chính máy Kali: `ls /var/log/*.gz` rồi `zcat` hoặc `zgrep` một file.
4. Viết dòng crontab sao lưu `web/` mỗi đêm lúc 2h30 vào `sao-luu/` (chỉ viết ra giấy, hoặc thêm rồi gỡ ngay). Nhớ viết `\%` trong crontab.
5. Tìm 5 thư mục lớn nhất trong home của bạn: `du -h --max-depth=1 ~ 2>/dev/null | sort -h | tail -5`.

## Chấm điểm

```bash
bash lab.sh check
```

Mục nào ✗ thì đọc gợi ý, sửa file câu trả lời rồi chấm lại, bao nhiêu lần cũng được. Lỡ giải nén cả gói ở NV4 thì xoá trang thừa đi hoặc chạy lại `bash lab.sh setup`.

## Dọn dẹp

```bash
bash lab.sh reset
```

## Sau khi xong

Trên máy Windows, mở `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx`, sheet **Bài học**, dòng `c4-b6`:

- Trạng thái: **✅ Xong**
- Điểm lab (%), Độ khó (1-5), Tự tin (1-5), Giờ thực tế
- **Chỗ vướng / ghi chú**: ghi thật lòng chỗ nào khó hiểu. AI dựa vào đây để đánh giá sau mỗi course.

🎉 Đây là bài học cuối của Course 4. Tiếp theo, làm [🧪 bài kiểm tra tổng hợp Course 4](../c4-kt/lab.md) (đạt từ 80% là qua), ghi điểm vào Excel, rồi mở Claude Code tại `D:\learn linux` và gõ `/danh-gia-course 4`.
