# Lab c5-b2 · Cổng và kết nối mạng

> 📖 Lý thuyết của bài: [bai-hoc.md](../../course-05-mang-tren-linux/bai-02-cong-ket-noi/bai-hoc.md) · Chạy lab trên Kali tại `~/learn-linux/c5-b2`

> Tình huống: một máy chủ nội bộ có dấu hiệu lạ. Quản trị viên đưa bạn **danh sách dịch vụ được phép chạy** và nhờ bạn kiểm tra (audit): cổng nào đang mở, tiến trình nào đứng sau, có gì nằm ngoài danh sách không. Có thì ghi lại bằng chứng rồi dừng nó, nhưng **không được làm sập** dịch vụ hợp lệ.

## Chuẩn bị

Trên Kali, mở terminal rồi chạy:

```bash
cd ~/learn-linux/c5-b2
bash lab.sh setup
```

- Môi trường lab nằm ở `~/lab/c5-b2`. Danh sách dịch vụ được duyệt: `~/lab/c5-b2/approved-services.txt`.
- Lab mở **3 cổng TCP** trên `127.0.0.1` (chỉ trong máy bạn, không lộ ra mạng).
- Mỗi câu trả lời ghi vào **một file** trong `~/lab/c5-b2/answers/`, ví dụ:

```bash
echo "câu trả lời" > ~/lab/c5-b2/answers/q1.txt
```

> ⚠️ Đừng mở `lab.sh` hay các file trong `.srv/` để xem đáp án, vì như vậy là tự lừa mình. Kẹt thì mở gợi ý từng bước.

## Nhiệm vụ

### Nhiệm vụ 1: Cổng ngoài danh sách

Đọc `approved-services.txt`, rồi liệt kê các cổng TCP đang lắng nghe trên `127.0.0.1`. Cổng nào lab mở mà **không có** trong danh sách duyệt? Ghi số cổng vào `q1.txt`.

<details><summary>💡 Gợi ý 1</summary><code>ss -tln</code> liệt kê cổng TCP đang lắng nghe. Lọc bằng <code>| grep 127.0.0.1</code>.</details>
<details><summary>💡 Gợi ý 2</summary>Các cổng của lab nằm cạnh nhau trong output. So từng cổng với danh sách duyệt.</details>

### Nhiệm vụ 2: PID của cổng lạ

Ghi **PID** của tiến trình đang lắng nghe ở cổng tìm được ở Nhiệm vụ 1 vào `q2.txt`.

<details><summary>💡 Gợi ý</summary>Thêm <code>-p</code>: <code>ss -tlnp</code>. PID nằm trong cột Process, dạng <code>pid=1234</code>.</details>

### Nhiệm vụ 3: Thủ phạm là file nào?

Cột Process chỉ ghi `python3`. Tìm **lệnh đầy đủ** của tiến trình đó và ghi **tên file script** (chỉ tên file, ví dụ `abc.py`) vào `q3.txt`.

Đây chính là bằng chứng cần ghi lại trước khi dừng tiến trình.

<details><summary>💡 Gợi ý 1</summary><code>ps -p &lt;PID&gt; -o pid,user,args</code></details>
<details><summary>💡 Gợi ý 2</summary>Hoặc: <code>cat /proc/&lt;PID&gt;/cmdline | tr '\0' ' '</code></details>

### Nhiệm vụ 4: PID của dịch vụ web hợp lệ

Ghi **PID** của tiến trình đang phục vụ cổng `18520` vào `q4.txt`.

<details><summary>💡 Gợi ý</summary><code>ss -tlnp | grep 18520</code></details>

### Nhiệm vụ 5: `lsof` cho biết ai chạy dịch vụ

Dùng `lsof` xem cổng `18521`. Tiến trình đó chạy dưới quyền **user** nào? Ghi tên user vào `q5.txt`.

<details><summary>💡 Gợi ý</summary><code>lsof -i :18521</code>, xem cột <code>USER</code>.</details>

### Nhiệm vụ 6: Tra `/etc/services`

Theo `/etc/services`, cổng `3306/tcp` được quy ước cho dịch vụ **tên gì**? Ghi tên dịch vụ vào `q6.txt`.

<details><summary>💡 Gợi ý</summary><code>grep -w 3306/tcp /etc/services</code> hoặc <code>getent services 3306</code></details>

### Nhiệm vụ 7: Dừng dịch vụ lạ, giữ dịch vụ hợp lệ

Dừng tiến trình ở cổng ngoài danh sách. Sau đó kiểm tra bằng `ss -tln` rằng:

- cổng lạ **đã đóng**;
- hai cổng `18520` và `18521` **vẫn mở**.

Không cần ghi file trả lời; bộ chấm sẽ kiểm tra trạng thái thật.

<details><summary>💡 Gợi ý</summary><code>kill &lt;PID ở Nhiệm vụ 2&gt;</code>. Kiểm tra lại PID trước khi bấm Enter.</details>

## 🏆 Thử thách thêm (không chấm điểm)

1. Chạy `sudo ss -tulpn`. Ngoài lab, máy bạn còn mở cổng nào? Có cổng nào lắng nghe trên `0.0.0.0` không?
2. Xem thư mục làm việc của tiến trình web: `ls -l /proc/<PID>/cwd`.
3. Kết nối thử tới dịch vụ echo: `exec 3<>/dev/tcp/127.0.0.1/18521; echo xin-chao >&3; head -n1 <&3; exec 3>&-`. Netcat sẽ học ở bài 4.
4. Tính hash của script lạ bằng `sha256sum`. Đây là bước lưu bằng chứng trong điều tra thật.

## Chấm điểm

```bash
bash lab.sh check
```

Mục nào ✗ thì đọc gợi ý, sửa file câu trả lời rồi chấm lại, bao nhiêu lần cũng được.

> Lỡ kill nhầm dịch vụ hợp lệ? Chạy `bash lab.sh setup` để tạo lại lab từ đầu.

## Dọn dẹp

```bash
bash lab.sh reset
```

## Sau khi xong

Trên máy Windows, mở `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx`, sheet **Bài học**, dòng `c5-b2`:

- Trạng thái: **✅ Xong**
- Điểm lab (%), Độ khó (1-5), Tự tin (1-5), Giờ thực tế
- **Chỗ vướng / ghi chú**: ghi thật lòng chỗ nào khó hiểu. AI dựa vào đây để đánh giá sau mỗi course.
