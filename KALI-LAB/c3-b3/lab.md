# Lab c3-b3 · cut, sort, uniq: thống kê dữ liệu

> 📖 Lý thuyết của bài: [bai-hoc.md](../../course-03-xu-ly-van-ban-log/bai-03-cut-sort-uniq/bai-hoc.md) · Chạy lab trên Kali tại `~/learn-linux/c3-b3`

> Tình huống: website bán hàng giả lập của khách hàng chạy chậm bất thường sáng 10/12. Họ gửi bạn file `access.log` (220 request) và hỏi: "Có ai đang tấn công không?". Hãy trả lời bằng số liệu, chỉ dùng `cut`, `sort`, `uniq`, `tr`, `wc`, `head`, `paste`.

## Chuẩn bị

Trên Kali, mở terminal rồi chạy:

```bash
cd ~/learn-linux/c3-b3
bash lab.sh setup
```

- Môi trường lab nằm ở `~/lab/c3-b3`, gồm file `access.log`.
- Câu trả lời ghi vào `~/lab/c3-b3/answers/`.

Trước khi làm, hãy `cd ~/lab/c3-b3` và xem vài dòng đầu: `head -3 access.log`. Đối chiếu với bảng cột trong bài học.

> ⚠️ Đừng mở `lab.sh` để xem đáp án, vì như vậy là tự lừa mình. Kẹt thì mở gợi ý từng bước.

## Nhiệm vụ

### Nhiệm vụ 1: Bao nhiêu request?

Ghi tổng số request (số dòng của `access.log`) vào `answers/q1.txt`.

<details><summary>💡 Gợi ý</summary><code>wc -l &lt; access.log</code></details>

### Nhiệm vụ 2: Ai gửi nhiều nhất?

Ghi **địa chỉ IP** gửi nhiều request nhất (chỉ IP) vào `answers/q2.txt`.

<details><summary>💡 Gợi ý 1</summary>IP là cột 1. Dùng công thức <code>cut | sort | uniq -c | sort -nr | head</code>.</details>
<details><summary>💡 Gợi ý 2</summary><code>cut -d' ' -f1 access.log | sort | uniq -c | sort -nr | head -1</code>, rồi chỉ chép phần IP.</details>

### Nhiệm vụ 3: Bao nhiêu lỗi 404?

Đếm số request có mã trạng thái **404**. Ghi con số vào `answers/q3.txt`.

<details><summary>💡 Gợi ý 1</summary>Mã trạng thái là cột 9 (cắt theo dấu cách).</details>
<details><summary>💡 Gợi ý 2</summary>Cắt cột 9, rồi đếm số dòng đúng bằng <code>404</code>: <code>cut -d' ' -f9 access.log | grep -c '^404$'</code>. Hoặc dùng <code>sort | uniq -c</code> để xem tất cả mã cùng lúc.</details>

### Nhiệm vụ 4: URL bị nhắm nhiều nhất

Ghi **URL** được request nhiều nhất vào `answers/q4.txt` (ví dụ `/abc.html`).

<details><summary>💡 Gợi ý</summary>Giống nhiệm vụ 2 nhưng với cột 7.</details>

### Nhiệm vụ 5: Bao nhiêu user agent?

Đếm số **user agent khác nhau** trong log. Ghi con số vào `answers/q5.txt`.

Xem luôn danh sách đó. User agent nào là của công cụ quét?

<details><summary>💡 Gợi ý 1</summary>User agent có dấu cách bên trong, nên hãy cắt theo dấu nháy kép: <code>cut -d'"' -f6</code>.</details>
<details><summary>💡 Gợi ý 2</summary>Nối tiếp <code>sort -u | wc -l</code>.</details>

### Nhiệm vụ 6: Top 3 IP

Ghi **3 IP** gửi nhiều request nhất vào `answers/top3.txt`, **mỗi IP một dòng, xếp từ nhiều đến ít**. Có thể giữ cả cột số đếm của `uniq -c` (dạng `     70 1.2.3.4`) hoặc chỉ ghi IP; script chỉ đọc cột IP.

<details><summary>💡 Gợi ý</summary>Như nhiệm vụ 2 nhưng dùng <code>head -3</code>, rồi ghi vào file bằng <code>&gt;</code>.</details>

### Nhiệm vụ 7: Phản hồi nặng nhất

Request nào có **dung lượng phản hồi lớn nhất** (cột 10)? Ghi **URL** của request đó vào `answers/q7.txt`.

<details><summary>💡 Gợi ý 1</summary>Sắp toàn bộ file theo cột 10, kiểu số, giảm dần, rồi lấy dòng đầu.</details>
<details><summary>💡 Gợi ý 2</summary><code>sort -t' ' -k10,10nr access.log | head -1 | cut -d' ' -f7</code></details>

### Nhiệm vụ 8: Tổng hợp mã trạng thái

Liệt kê tất cả **mã trạng thái khác nhau**, sắp **tăng dần**, nối thành **một dòng** ngăn bởi dấu phẩy (dạng `200,301,500`). Ghi vào `answers/q8.txt`.

<details><summary>💡 Gợi ý 1</summary><code>cut</code> cột 9 rồi <code>sort -un</code> (số, không trùng).</details>
<details><summary>💡 Gợi ý 2</summary>Nối dòng bằng <code>paste -sd,</code> hoặc <code>tr '\n' ','</code> (cách sau để lại dấu phẩy thừa ở cuối, không sao).</details>

## 🏆 Thử thách thêm (không chấm điểm)

1. IP tấn công đã nhận bao nhiêu phản hồi 404? (gợi ý: `grep` IP đó trước, rồi đếm cột 9.)
2. Liệt kê các URL mà IP tấn công đã dò, không trùng. Bạn thấy nó tìm những gì?
3. Thống kê số request theo **phút** (gợi ý: `cut -d: -f2,3 access.log | sort | uniq -c`). Phút nào tăng vọt?
4. Viết một câu kết luận cho khách hàng: ai, lúc nào, làm gì, có nguy hiểm không.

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

Trên máy Windows, mở `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx`, sheet **Bài học**, dòng `c3-b3`:

- Trạng thái: **✅ Xong**
- Điểm lab (%), Độ khó (1-5), Tự tin (1-5), Giờ thực tế
- **Chỗ vướng / ghi chú**: ghi thật lòng chỗ nào khó hiểu. AI dựa vào đây để đánh giá sau mỗi course.
