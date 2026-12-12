# Lab c1-b2 · Điều hướng hệ thống tệp

> 📖 Lý thuyết của bài: [bai-hoc.md](../../course-01-nen-tang-kali/bai-02-dieu-huong-he-thong-tep/bai-hoc.md) · Chạy lab trên Kali tại `~/learn-linux/c1-b2`

> Tình huống: nhóm bạn vừa lấy được bản sao thư mục của máy chủ `web01` để phân tích. Bản sao nằm ở `~/lab/c1-b2/server/` và giữ nguyên cấu trúc thật (`etc`, `var/log`, `home`, `tmp`, `opt`). Nhiệm vụ của bạn: đi một vòng, tìm thứ bị giấu và ghi lại những điểm đáng ngờ.

## Chuẩn bị

Trên Kali, mở terminal rồi chạy:

```bash
cd ~/learn-linux/c1-b2
bash lab.sh setup
```

- Môi trường lab nằm ở `~/lab/c1-b2`, bản sao máy chủ ở `~/lab/c1-b2/server`.
- Mỗi câu trả lời ghi vào **một file** trong `~/lab/c1-b2/answers/`, ví dụ:

```bash
echo "câu trả lời" > ~/lab/c1-b2/answers/q1.txt
```

> ⚠️ Đừng mở `lab.sh` để xem đáp án. Kẹt thì mở gợi ý từng bước.

## Nhiệm vụ

### Nhiệm vụ 1: Đường dẫn tuyệt đối

Ghi **đường dẫn tuyệt đối** của thư mục `var/log` trong bản sao máy chủ vào `q1.txt` (bắt đầu bằng `/`, ví dụ `/home/kali/...`).

<details><summary>💡 Gợi ý 1</summary><code>cd ~/lab/c1-b2/server/var/log</code> rồi dùng lệnh cho biết "tôi đang ở đâu".</details>
<details><summary>💡 Gợi ý 2</summary>Ghi thẳng output vào file: <code>pwd &gt; ~/lab/c1-b2/answers/q1.txt</code></details>

### Nhiệm vụ 2: Đường dẫn tương đối

Giả sử bạn đang đứng trong `server/home/alice`. Đường dẫn **tương đối ngắn nhất** để tới `server/var/log` là gì? Ghi vào `q2.txt`.

<details><summary>💡 Gợi ý 1</summary>Từ <code>alice</code> lên 1 cấp là <code>home</code>, lên 2 cấp là <code>server</code>.</details>
<details><summary>💡 Gợi ý 2</summary>Thử thật: <code>cd ~/lab/c1-b2/server/home/alice</code> rồi <code>cd ../../var/log</code> và <code>pwd</code> để kiểm tra.</details>

### Nhiệm vụ 3: Kẻ nấp trong /tmp

Thư mục `server/tmp` có một **file ẩn** đáng ngờ. Ghi **tên file** đó (gồm cả dấu chấm đầu) vào `q3.txt`.

<details><summary>💡 Gợi ý</summary><code>ls</code> thường không thấy. Thêm tuỳ chọn hiện file ẩn.</details>

### Nhiệm vụ 4: Flag của carol

Trong home của `carol` có một flag dạng `FLAG{...}`. Cẩn thận: file `flag.txt` ở ngoài cùng chỉ là **mồi nhử**. Ghi flag thật vào `q4.txt`.

<details><summary>💡 Gợi ý 1</summary>Flag thật nằm trong một <b>thư mục ẩn</b>, có thể lồng nhiều cấp.</details>
<details><summary>💡 Gợi ý 2</summary><code>ls -laR ~/lab/c1-b2/server/home/carol</code> liệt kê đệ quy cả file ẩn.</details>

### Nhiệm vụ 5: File log lớn nhất

Trong `server/var/log` (chỉ tính file nằm trực tiếp trong thư mục này), file nào **lớn nhất**? Ghi tên file vào `q5.txt`.

<details><summary>💡 Gợi ý</summary><code>ls -lhS</code> sắp theo dung lượng, lớn nhất ở trên cùng. Bỏ qua dòng là thư mục (bắt đầu bằng <code>d</code>).</details>

### Nhiệm vụ 6: Ai bị sửa gần nhất?

Trong `server/etc` (chỉ các mục nằm trực tiếp trong đó), mục nào có **thời gian sửa mới nhất**? Kẻ tấn công thường để lại dấu vết ở đây. Ghi tên vào `q6.txt`.

<details><summary>💡 Gợi ý 1</summary><code>ls -lt</code> sắp theo thời gian sửa, mới nhất trước.</details>
<details><summary>💡 Gợi ý 2</summary>Mở file đó ra xem bằng <code>cat</code>. Nó có liên quan gì tới Nhiệm vụ 3 không?</details>

### Nhiệm vụ 7: Đếm file ẩn

Trong `server/home/bob` có **bao nhiêu mục ẩn** (file và thư mục ẩn, không tính `.` và `..`)? Ghi con số vào `q7.txt`.

<details><summary>💡 Gợi ý</summary><code>ls -A</code> hiện file ẩn nhưng bỏ <code>.</code> và <code>..</code>. Đếm các mục bắt đầu bằng dấu chấm.</details>

### Nhiệm vụ 8: Wordlist trên Kali thật

Câu này hỏi về **máy Kali của bạn**, không phải bản sao: wordlist có sẵn trên Kali (ví dụ `rockyou.txt.gz`) nằm trong thư mục nào? Ghi **đường dẫn tuyệt đối** của thư mục vào `q8.txt`.

<details><summary>💡 Gợi ý</summary>Xem lại bảng FHS trong bài học. Kiểm tra bằng <code>ls -lh /usr/share/...</code></details>

## 🏆 Thử thách thêm (không chấm điểm)

1. Dùng `cd -` để nhảy qua lại giữa `server/etc` và `server/var/log` mà không gõ lại đường dẫn.
2. Cài `tree` (nếu chưa có) và chạy `tree -a ~/lab/c1-b2/server`. So sánh với `ls -laR`.
3. Trên máy thật, chạy `ls -la /tmp /dev/shm`. Có file ẩn nào không? Đó là của chương trình nào?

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

Trên máy Windows, mở `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx`, sheet **Bài học**, dòng `c1-b2`:

- Trạng thái: **✅ Xong**
- Điểm lab (%), Độ khó (1-5), Tự tin (1-5), Giờ thực tế
- **Chỗ vướng / ghi chú**: ghi thật lòng chỗ nào khó hiểu. AI dựa vào đây để đánh giá sau mỗi course.
