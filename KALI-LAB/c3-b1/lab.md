# Lab c3-b1 · Chuyển hướng và pipe

> 📖 Lý thuyết của bài: [bai-hoc.md](../../course-03-xu-ly-van-ban-log/bai-01-chuyen-huong-pipe/bai-hoc.md) · Chạy lab trên Kali tại `~/learn-linux/c3-b1`

> Tình huống: nhóm bạn vừa chạy một công cụ quét giả lập (`tool.sh`). Nó in kết quả lẫn lộn với cảnh báo, còn thư mục chiến lợi phẩm (`loot/`) đầy file tạm. Trưởng nhóm cần bạn sắp xếp lại output và dọn thư mục trước khi viết báo cáo.

## Chuẩn bị

Trên Kali, mở terminal rồi chạy:

```bash
cd ~/learn-linux/c3-b1
bash lab.sh setup
```

- Môi trường lab nằm ở `~/lab/c3-b1`, gồm `tool.sh`, `targets.txt`, `danh-sach-xoa.txt` và thư mục `loot/`.
- Câu trả lời ghi vào `~/lab/c3-b1/answers/`. Lab này có nhiều file kết quả, ghi đúng tên file mà đề yêu cầu.

Để gõ ngắn hơn, bạn có thể `cd ~/lab/c3-b1` trước khi làm.

> ⚠️ Đừng mở `lab.sh` để xem đáp án, vì như vậy là tự lừa mình. Kẹt thì mở gợi ý từng bước.

## Nhiệm vụ

### Nhiệm vụ 1: Tách kết quả và cảnh báo

Chạy `bash ~/lab/c3-b1/tool.sh` **một lần duy nhất** sao cho:

- Chỉ phần **kết quả** (stdout) nằm trong `answers/ket-qua.txt`
- Chỉ phần **cảnh báo** (stderr) nằm trong `answers/loi.txt`

<details><summary>💡 Gợi ý 1</summary>Chạy thử <code>bash tool.sh &gt; /dev/null</code>: những dòng còn lại trên màn hình là stderr.</details>
<details><summary>💡 Gợi ý 2</summary>Một lệnh có thể có cả <code>&gt;</code> và <code>2&gt;</code>: <code>lệnh &gt; file1 2&gt; file2</code>.</details>

### Nhiệm vụ 2: Ghi nối thêm

Chạy `tool.sh` **hai lần**, mỗi lần nối kết quả (chỉ stdout) vào cuối `answers/tich-luy.txt`. File cuối cùng phải chứa đúng 2 bản kết quả, nối tiếp nhau.

<details><summary>💡 Gợi ý</summary>Dùng <code>&gt;&gt;</code> chứ không phải <code>&gt;</code>. Lỡ chạy quá 2 lần thì xoá file (<code>rm answers/tich-luy.txt</code>) rồi làm lại.</details>

### Nhiệm vụ 3: Gộp tất cả vào một file

Chạy `tool.sh` sao cho **cả kết quả lẫn cảnh báo** cùng nằm trong `answers/tat-ca.txt`.

<details><summary>💡 Gợi ý</summary><code>&amp;&gt;</code>, hoặc <code>&gt; file 2&gt;&amp;1</code> (để ý thứ tự).</details>

### Nhiệm vụ 4: Dẹp lỗi gây nhiễu

Đếm xem trong `/etc` (tìm đệ quy cả thư mục con) có **bao nhiêu file có đuôi `.conf`**. Lệnh `find` sẽ in vài dòng `Permission denied`; hãy vứt chúng vào `/dev/null` để chỉ còn kết quả. Ghi **con số** vào `answers/q4.txt`.

<details><summary>💡 Gợi ý 1</summary><code>find /etc -name "*.conf"</code> liệt kê file; thêm <code>2&gt;/dev/null</code> để bỏ lỗi.</details>
<details><summary>💡 Gợi ý 2</summary>Nối tiếp bằng pipe sang <code>wc -l</code> để đếm số dòng.</details>

### Nhiệm vụ 5: Vừa xem vừa lưu

Chạy `tool.sh`, lọc lấy **những dòng có chữ `open`** bằng `grep`, và dùng `tee` để kết quả vừa hiện trên màn hình vừa được lưu vào `answers/open.txt`.

<details><summary>💡 Gợi ý</summary>Chuỗi ba lệnh: <code>bash tool.sh | grep open | tee ...</code>. Cảnh báo (stderr) không đi qua pipe nên không lẫn vào file.</details>

### Nhiệm vụ 6: Dọn thư mục loot bằng xargs

File `~/lab/c3-b1/danh-sach-xoa.txt` liệt kê các file tạm cần xoá trong `loot/`. Dùng **`xargs`** để xoá đúng những file đó. Các file khác trong `loot/` phải còn nguyên.

<details><summary>💡 Gợi ý 1</summary>Tên trong danh sách là tên file nằm trong <code>loot/</code>, nên hãy <code>cd ~/lab/c3-b1/loot</code> trước.</details>
<details><summary>💡 Gợi ý 2</summary><code>xargs rm &lt; ../danh-sach-xoa.txt</code>. Muốn xem trước nó sẽ chạy lệnh gì thì thay <code>rm</code> bằng <code>echo rm</code>.</details>

### Nhiệm vụ 7: Chỉ lấy con số

Đếm số dòng của `targets.txt` sao cho output **chỉ có con số**, không kèm tên file. Ghi output đó vào `answers/q7.txt` (file chỉ chứa một con số).

<details><summary>💡 Gợi ý</summary>So sánh <code>wc -l targets.txt</code> với <code>wc -l &lt; targets.txt</code>.</details>

## 🏆 Thử thách thêm (không chấm điểm)

1. Chạy `bash tool.sh 2>&1 > /dev/null`. Vì sao bạn vẫn thấy chữ trên màn hình, và đó là những dòng nào?
2. Đếm số cảnh báo của `tool.sh` **mà không tạo file nào** (gợi ý: `2>&1 >/dev/null | wc -l`).
3. Dùng `xargs -I {}` để in ra câu `Đang quét {}` cho mỗi IP trong `targets.txt`.

## Chấm điểm

```bash
bash lab.sh check
```

Mục nào ✗ thì đọc gợi ý, sửa file câu trả lời rồi chấm lại, bao nhiêu lần cũng được. Nếu lỡ xoá nhầm file trong `loot/`, chạy lại `bash lab.sh setup` để làm từ đầu.

## Dọn dẹp

```bash
bash lab.sh reset
```

## Sau khi xong

Trên máy Windows, mở `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx`, sheet **Bài học**, dòng `c3-b1`:

- Trạng thái: **✅ Xong**
- Điểm lab (%), Độ khó (1-5), Tự tin (1-5), Giờ thực tế
- **Chỗ vướng / ghi chú**: ghi thật lòng chỗ nào khó hiểu. AI dựa vào đây để đánh giá sau mỗi course.
