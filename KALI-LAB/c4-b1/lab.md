# Lab c4-b1 · Tiến trình và tín hiệu

> 📖 Lý thuyết của bài: [bai-hoc.md](../../course-04-tien-trinh-dich-vu/bai-01-tien-trinh-tin-hieu/bai-hoc.md) · Chạy lab trên Kali tại `~/learn-linux/c4-b1`

> Tình huống: một đồng nghiệp chạy công cụ tạo báo cáo rồi về nhà. Công cụ bị treo, cứ ghi log liên tục làm file phình to. Trên máy còn một tiến trình tên lạ là `report-viewer`. Bạn phải lập "hồ sơ" cho hai tiến trình này rồi dừng công cụ treo **một cách gọn gàng**.

## Chuẩn bị

Trên Kali, mở terminal rồi chạy:

```bash
cd ~/learn-linux/c4-b1
bash lab.sh setup
```

- Môi trường lab nằm ở `~/lab/c4-b1`. Setup sẽ chạy nền vài tiến trình giả lập (chỉ là Python và `sleep`, vô hại).
- Mỗi câu trả lời ghi vào **một file** trong `~/lab/c4-b1/answers/`, ví dụ:

```bash
echo "1234" > ~/lab/c4-b1/answers/q1.txt
```

- Bài này **không cần sudo**: mọi tiến trình đều thuộc user của bạn.

> ⚠️ Đừng mở `lab.sh` để xem đáp án, vì như vậy là tự lừa mình. Kẹt thì mở gợi ý từng bước.

Xem công cụ đang ghi log thế nào (bấm `Ctrl+C` để thoát `tail`, việc này không ảnh hưởng công cụ):

```bash
tail -f ~/lab/c4-b1/reports/report.log
```

## Nhiệm vụ

### Nhiệm vụ 1: Tìm PID của công cụ treo

Công cụ là script `report-tool.py`. Ghi **PID** của nó vào `q1.txt`.

<details><summary>💡 Gợi ý 1</summary>Thử <code>pgrep report-tool</code>. Không ra gì? Tên tiến trình là <code>python3</code>, còn tên script nằm trong <i>tham số</i>.</details>
<details><summary>💡 Gợi ý 2</summary><code>pgrep -af report-tool.py</code> tìm trong cả dòng lệnh và in kèm dòng lệnh.</details>

### Nhiệm vụ 2: Ai sinh ra nó?

- Ghi **PPID** (PID của tiến trình cha) của `report-tool.py` vào `q2.txt`.
- Tiến trình cha là `bash` đang chạy một script. Ghi **tên file script** đó (ví dụ `abc.sh`) vào `q3.txt`.

<details><summary>💡 Gợi ý 1</summary><code>ps -o pid,ppid,cmd -p &lt;PID&gt;</code> cho biết PPID.</details>
<details><summary>💡 Gợi ý 2</summary>Có PPID rồi thì xem dòng lệnh của cha: <code>ps -o args= -p &lt;PPID&gt;</code>. Hoặc nhìn cả cây bằng <code>ps -ef --forest</code> hay <code>pstree -p</code>.</details>

### Nhiệm vụ 3: Nó đang đứng ở thư mục nào?

Ghi **thư mục làm việc hiện tại** (cwd) của `report-tool.py` (đường dẫn đầy đủ) vào `q4.txt`.

<details><summary>💡 Gợi ý</summary><code>ls -l /proc/&lt;PID&gt;/cwd</code> hoặc <code>pwdx &lt;PID&gt;</code>.</details>

### Nhiệm vụ 4: Dòng lệnh đầy đủ

Ghi **toàn bộ dòng lệnh** đã chạy công cụ (chương trình + mọi tham số, trên một dòng) vào `q5.txt`.

<details><summary>💡 Gợi ý 1</summary><code>ps aux</code> có thể cắt cụt dòng dài theo độ rộng màn hình. Dùng <code>ps -ww -o args= -p &lt;PID&gt;</code>.</details>
<details><summary>💡 Gợi ý 2</summary>Hoặc đọc thẳng từ kernel: <code>tr '\0' ' ' &lt; /proc/&lt;PID&gt;/cmdline &gt; ~/lab/c4-b1/answers/q5.txt</code></details>

### Nhiệm vụ 5: Tiến trình giả tên

Trong `ps aux` có một tiến trình hiển thị là `report-viewer`.

- Ghi **PID** của nó vào `q6.txt`.
- Tìm **chương trình thật** mà nó đang chạy. Ghi tên file chương trình (ví dụ `cat`) vào `q7.txt`.

<details><summary>💡 Gợi ý 1</summary><code>pgrep report-viewer</code> không ra gì, vì tên hiển thị khác tên tiến trình thật. Thử <code>pgrep -af report-viewer</code>.</details>
<details><summary>💡 Gợi ý 2</summary><code>ls -l /proc/&lt;PID&gt;/exe</code> chỉ thẳng tới file thật. Đây chính là cách bắt mã độc giả tên <code>[kworker]</code>.</details>

### Nhiệm vụ 6: Tín hiệu lịch sự

Ghi **số hiệu** của tín hiệu `SIGTERM` vào `q8.txt`.

<details><summary>💡 Gợi ý</summary><code>kill -l</code> liệt kê mọi tín hiệu kèm số.</details>

### Nhiệm vụ 7: Dừng công cụ treo đúng cách

Dừng `report-tool.py` bằng **SIGTERM** (không dùng `-9`), rồi kiểm tra:

```bash
pgrep -af report-tool.py               # không còn dòng nào là được
tail -n 2 ~/lab/c4-b1/reports/report.log
```

Nếu dừng đúng cách, dòng cuối log sẽ là `STOPPED-CLEANLY signal=15`: công cụ đã kịp "dọn dẹp" trước khi thoát.

<details><summary>💡 Gợi ý</summary><code>kill &lt;PID&gt;</code> mặc định đã gửi SIGTERM. Viết rõ thì là <code>kill -15 &lt;PID&gt;</code> hoặc <code>kill -TERM &lt;PID&gt;</code>.</details>
<details><summary>💡 Gợi ý 2</summary>Lỡ dùng <code>kill -9</code> thì log không có dòng STOPPED-CLEANLY. Chạy <code>bash lab.sh setup</code> để làm lại. Bạn vừa thấy tận mắt vì sao <code>-9</code> là phương án cuối.</details>

## 🏆 Thử thách thêm (không chấm điểm)

1. Chạy lại setup. Lần này dừng **tiến trình cha** (`report-launcher.sh`) thay vì công cụ. Công cụ có dừng theo không? PPID mới của nó là gì?
2. Chạy `sleep 500`, bấm `Ctrl+Z`, rồi dùng `jobs`, `bg`, `fg` để điều khiển nó. Cột `STAT` trong `ps` đổi thế nào khi job bị tạm dừng?
3. Mở `htop`, bấm `F5` để xem dạng cây, `F3` để tìm `report`.
4. Dùng `cat /proc/<PID>/status | grep -E 'Name|PPid|Uid'` để so với kết quả của `ps`.

## Chấm điểm

```bash
bash lab.sh check
```

Mục nào ✗ thì đọc gợi ý, sửa file câu trả lời rồi chấm lại, bao nhiêu lần cũng được.

## Dọn dẹp

```bash
bash lab.sh reset
```

Reset sẽ dừng mọi tiến trình giả lập còn sót và xoá `~/lab/c4-b1`.

## Sau khi xong

Trên máy Windows, mở `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx`, sheet **Bài học**, dòng `c4-b1`:

- Trạng thái: **✅ Xong**
- Điểm lab (%), Độ khó (1-5), Tự tin (1-5), Giờ thực tế
- **Chỗ vướng / ghi chú**: ghi thật lòng chỗ nào khó hiểu. AI dựa vào đây để đánh giá sau mỗi course.
