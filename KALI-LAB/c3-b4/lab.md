# Lab c3-b4 · awk và sed

> 📖 Lý thuyết của bài: [bai-hoc.md](../../course-03-xu-ly-van-ban-log/bai-04-awk-sed/bai-hoc.md) · Chạy lab trên Kali tại `~/learn-linux/c3-b4`

> Tình huống: bạn được giao ba file từ một máy chủ nội bộ giả lập: log truy cập rút gọn (`traffic.log`), kết quả quét (`scan.txt`) và file cấu hình (`app.conf`). Cần tính vài số liệu, xuất danh sách cổng mở sang CSV cho đồng đội, và chuẩn bị các bản cấu hình **đã che mật khẩu** trước khi gửi cho đối tác.

## Chuẩn bị

Trên Kali, mở terminal rồi chạy:

```bash
cd ~/learn-linux/c3-b4
bash lab.sh setup
```

- Môi trường lab nằm ở `~/lab/c3-b4`, gồm `traffic.log`, `scan.txt`, `app.conf`.
- `traffic.log` có 5 cột cách nhau bởi dấu cách: `ip  phương-thức  đường-dẫn  mã-trạng-thái  bytes`.
- Câu trả lời ghi vào `~/lab/c3-b4/answers/`. **Không sửa file gốc `app.conf`.**

Gợi ý: `cd ~/lab/c3-b4` trước khi làm.

> ⚠️ Đừng mở `lab.sh` để xem đáp án, vì như vậy là tự lừa mình. Kẹt thì mở gợi ý từng bước.

## Nhiệm vụ

### Nhiệm vụ 1: Một IP tải bao nhiêu?

Tính **tổng bytes** (cột 5) của mọi request từ IP `10.0.0.5`. Ghi con số vào `answers/q1.txt`.

<details><summary>💡 Gợi ý 1</summary>Điều kiện <code>$1 == "10.0.0.5"</code>, hành động cộng dồn <code>s += $5</code>, in kết quả trong <code>END</code>.</details>
<details><summary>💡 Gợi ý 2</summary><code>awk '$1 == "10.0.0.5" { s += $5 } END { print s }' traffic.log</code></details>

### Nhiệm vụ 2: Bảng tổng bytes theo IP

Ghi vào `answers/bytes-per-ip.txt` **mỗi IP một dòng**, dạng `IP TỔNG` (IP, dấu cách, tổng bytes). Thứ tự dòng không quan trọng.

<details><summary>💡 Gợi ý 1</summary>Dùng mảng có key là IP: <code>t[$1] += $5</code>.</details>
<details><summary>💡 Gợi ý 2</summary>Trong <code>END</code>, duyệt mảng: <code>for (ip in t) print ip, t[ip]</code>.</details>

### Nhiệm vụ 3: Bao nhiêu request lỗi?

Đếm số request có mã trạng thái **từ 400 trở lên**. Ghi con số vào `answers/q3.txt`.

<details><summary>💡 Gợi ý</summary>So sánh số: <code>$4 &gt;= 400</code>. Đếm bằng <code>n++</code> rồi in trong <code>END</code>, hoặc nối sang <code>wc -l</code>.</details>

### Nhiệm vụ 4: Ai gây lỗi nhiều nhất?

Ghi **IP** có nhiều request lỗi (mã ≥ 400) nhất vào `answers/q4.txt`.

<details><summary>💡 Gợi ý</summary>Kết hợp với bài trước: <code>awk '$4 &gt;= 400 { print $1 }' traffic.log | sort | uniq -c | sort -nr</code></details>

### Nhiệm vụ 5: Kết quả quét sang CSV

Từ `scan.txt`, tạo `answers/open-ports.csv` chứa **chỉ các cổng đang `open`**:

```text
ip,port,service
10.10.20.X,22,ssh
...
```

Dòng đầu là tiêu đề `ip,port,service`. Mỗi dòng sau là một cổng mở; `port` chỉ là con số (không có `/tcp`).

<details><summary>💡 Gợi ý 1</summary>IP nằm ở cột cuối của dòng <code>Nmap scan report for ...</code>. Lưu nó vào biến, ví dụ <code>ip = $NF</code>, để dùng cho các dòng phía dưới.</details>
<details><summary>💡 Gợi ý 2</summary>In tiêu đề trong <code>BEGIN</code>. Với dòng có <code>$2 == "open"</code>, dùng <code>split($1, a, "/")</code> để lấy số cổng, rồi <code>print ip "," a[1] "," $3</code>.</details>

### Nhiệm vụ 6: Che mật khẩu, giữ bản sao lưu

1. Sao chép: `cp app.conf answers/app-redacted.conf`
2. Dùng **`sed -i.bak`** sửa **tại chỗ** file `answers/app-redacted.conf` sao cho giá trị của mọi khoá có chữ `password` thành `****` (ví dụ `db_password=****`). Mọi dòng khác giữ nguyên.

Kết quả gồm hai file: `answers/app-redacted.conf` (đã che) và `answers/app-redacted.conf.bak` (bản gốc do sed tạo).

<details><summary>💡 Gợi ý 1</summary>Chạy thử không có <code>-i</code> để xem trước. Mẫu cần khớp từ <code>password=</code> tới hết dòng: <code>password=.*</code></details>
<details><summary>💡 Gợi ý 2</summary><code>sed -i.bak -E 's/(password=).*/\1****/' answers/app-redacted.conf</code></details>

### Nhiệm vụ 7: Đổi máy chủ cơ sở dữ liệu

Máy `db01.internal.lab` sắp được thay bằng `db02.internal.lab`. Tạo `answers/app-moved.conf` từ `app.conf`, trong đó **mọi** chỗ `db01.internal.lab` đổi thành `db02.internal.lab`. Phần còn lại giữ nguyên, và vẫn giữ mật khẩu gốc (file này dùng nội bộ).

<details><summary>💡 Gợi ý 1</summary>Dùng <code>sed 's/.../.../' app.conf &gt; answers/app-moved.conf</code> (không cần <code>-i</code>).</details>
<details><summary>💡 Gợi ý 2</summary>Có một dòng chứa <b>hai</b> lần <code>db01.internal.lab</code>. Nhớ cờ <code>g</code>.</details>

### Nhiệm vụ 8: Bản cấu hình gọn

Tạo `answers/app-clean.conf` từ `app.conf`, **bỏ hết dòng chú thích** (bắt đầu bằng `#`) **và dòng trống**.

Cẩn thận: có một mật khẩu chứa ký tự `#` ở **giữa** dòng. Dòng đó không phải chú thích, phải giữ lại.

<details><summary>💡 Gợi ý</summary><code>sed -e '/^#/d' -e '/^$/d' app.conf &gt; answers/app-clean.conf</code>. Thử thay <code>/^#/</code> bằng <code>/#/</code> để thấy điều gì xảy ra.</details>

## 🏆 Thử thách thêm (không chấm điểm)

1. In bảng tổng bytes theo IP, sắp **giảm dần**, căn lề đẹp bằng `printf "%-12s %10d\n"`.
2. Dùng `awk -F: '$3 >= 1000 { print $1 }' /etc/passwd` để liệt kê user thường trên máy bạn. Vì sao lại là `>= 1000`?
3. Dùng `sed -n` in ra phần kết quả quét của riêng máy `10.10.20.9` (gợi ý: khoảng `/10.10.20.9/,/^$/p`).

## Chấm điểm

```bash
bash lab.sh check
```

Mục nào ✗ thì đọc gợi ý, sửa file câu trả lời rồi chấm lại, bao nhiêu lần cũng được. Làm hỏng `app-redacted.conf` thì xoá nó cùng file `.bak` rồi làm lại từ bước sao chép.

## Dọn dẹp

```bash
bash lab.sh reset
```

## Sau khi xong

Trên máy Windows, mở `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx`, sheet **Bài học**, dòng `c3-b4`:

- Trạng thái: **✅ Xong**
- Điểm lab (%), Độ khó (1-5), Tự tin (1-5), Giờ thực tế
- **Chỗ vướng / ghi chú**: ghi thật lòng chỗ nào khó hiểu. AI dựa vào đây để đánh giá sau mỗi course.

🎉 Đây là bài học cuối của Course 3. Tiếp theo, làm [🧪 bài kiểm tra tổng hợp Course 3](../c3-kt/lab.md) (đạt từ 80% là qua), ghi điểm vào Excel, rồi mở Claude Code tại `D:\learn linux` và gõ `/danh-gia-course 3`.
