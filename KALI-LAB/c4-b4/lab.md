# Lab c4-b4 · Cron và dấu hiệu persistence

> 📖 Lý thuyết của bài: [bai-hoc.md](../../course-04-tien-trinh-dich-vu/bai-04-cron-persistence/bai-hoc.md) · Chạy lab trên Kali tại `~/learn-linux/c4-b4`

> Tình huống: ca trực báo thư mục `~/lab/c4-b4/data/` cứ lớn dần dù không ai đụng vào. Xoá file đi thì một lúc sau nó lại xuất hiện. Nghi có thứ gì đó **tự chạy lại theo lịch**. Bạn phải tìm ra nó, ghi lại bằng chứng, gỡ đúng chỗ, và thay bằng một job sao lưu hợp lệ.

## Chuẩn bị

Trên Kali, mở terminal rồi chạy:

```bash
cd ~/learn-linux/c4-b4
bash lab.sh setup
```

- Môi trường lab nằm ở `~/lab/c4-b4`. Setup **thêm một dòng vào crontab của bạn** (job lạ, vô hại: chỉ ghi thêm một dòng chữ mỗi phút). Các job sẵn có của bạn được giữ nguyên.
- Mỗi câu trả lời ghi vào **một file** trong `~/lab/c4-b4/answers/`, ví dụ:

```bash
echo "câu trả lời" > ~/lab/c4-b4/answers/q1.txt
```

- Bài này **không cần sudo**: crontab của user thuộc về chính bạn. (Nếu setup báo cron chưa chạy, bạn có thể bật bằng `sudo systemctl start cron` để thấy job chạy thật; việc này không bắt buộc.)
- `bash lab.sh reset` sẽ gỡ mọi dòng crontab của lab, kể cả job hợp lệ bạn tạo ở nhiệm vụ 5.

> ⚠️ Đừng mở `lab.sh` để xem đáp án, vì như vậy là tự lừa mình. Kẹt thì mở gợi ý từng bước.

## Nhiệm vụ

### Nhiệm vụ 1: Tìm job lạ

Xem crontab của bạn và tìm dòng đáng ngờ.

- Ghi **lịch chạy** (đúng 5 trường thời gian) vào `q1.txt`.
- Ghi **đường dẫn đầy đủ** của script mà job đó chạy vào `q2.txt`.

<details><summary>💡 Gợi ý 1</summary><code>crontab -l</code>. Nhìn dòng chạy một script nằm trong thư mục <b>ẩn</b>.</details>
<details><summary>💡 Gợi ý 2</summary>5 trường đầu là lịch. Có thể ghi bằng lệnh: <code>echo '* * * ...' &gt; ~/lab/c4-b4/answers/q1.txt</code> (dùng ngoặc đơn để shell không bung dấu <code>*</code> thành tên file).</details>

### Nhiệm vụ 2: Script đó làm gì?

**Đọc** (không chạy!) script ở Q2. Nó ghi dữ liệu vào file nào? Ghi **đường dẫn đầy đủ** của file đó vào `q3.txt`.

<details><summary>💡 Gợi ý 1</summary><code>cat</code> script. Tìm dấu <code>&gt;&gt;</code>: thứ đứng sau nó là file đích.</details>
<details><summary>💡 Gợi ý 2</summary>Tên file bắt đầu bằng dấu chấm nên <code>ls data/</code> không thấy. Dùng <code>ls -la ~/lab/c4-b4/data/</code>.</details>

### Nhiệm vụ 3: Nó chạy dày cỡ nào?

Job lạ chạy **bao nhiêu lần mỗi giờ**? Ghi con số vào `q4.txt`.

<details><summary>💡 Gợi ý</summary>Dấu <code>*</code> ở trường phút nghĩa là "mọi phút".</details>

### Nhiệm vụ 4: Gỡ persistence đúng cách

Bằng chứng đã ghi xong ở Q1–Q3. Giờ hãy **xoá đúng dòng** job lạ khỏi crontab, và **giữ nguyên** mọi job khác (nếu có).

<details><summary>💡 Gợi ý 1</summary><code>crontab -e</code>, xoá dòng chứa <code>.sys-update.sh</code>, lưu và thoát (nano: <code>Ctrl+O</code>, Enter, <code>Ctrl+X</code>).</details>
<details><summary>💡 Gợi ý 2</summary><b>Không</b> dùng <code>crontab -r</code>: nó xoá sạch cả bảng. Kiểm tra lại bằng <code>crontab -l</code>.</details>

Bước thêm (không chấm, nên làm): xoá script `.sys-update.sh` và file rác nó tạo ra. Một người điều tra thật sẽ copy chúng làm bằng chứng trước khi xoá.

### Nhiệm vụ 5: Thay bằng job hợp lệ

Tạo một cron job:

- Chạy **mỗi 30 phút**.
- Dùng `tar` nén thư mục `~/lab/c4-b4/notes` thành một file `.tar.gz` trong `~/lab/c4-b4/backup/`.
- Cuối dòng có nhãn `# lab-c4b4-legit` (để phân biệt job hợp lệ với job lạ).

Sau đó **chạy tay lệnh `tar` đó một lần** để chắc chắn nó hoạt động (phải có file `.tar.gz` trong `backup/`).

<details><summary>💡 Gợi ý 1</summary>Mẫu dòng crontab (thay <code>kali</code> bằng tên user của bạn):<br><code>*/30 * * * * tar -czf /home/kali/lab/c4-b4/backup/notes.tar.gz -C /home/kali/lab/c4-b4 notes # lab-c4b4-legit</code></details>
<details><summary>💡 Gợi ý 2</summary>Muốn tên file có ngày thì viết <code>notes-$(date +\%F).tar.gz</code> <b>trong crontab</b> (cron coi <code>%</code> là xuống dòng). Khi chạy tay ngoài terminal thì bỏ dấu <code>\</code>.</details>

### Nhiệm vụ 6: Persistence còn trốn ở đâu nữa?

- Ghi **lệnh** liệt kê mọi systemd timer (kể cả timer không hoạt động) vào `q5.txt`.
- Ghi **đường dẫn thư mục** chứa các file cron do gói phần mềm cài vào (định dạng có trường user) vào `q6.txt`.

<details><summary>💡 Gợi ý</summary>Xem mục 3 và 4 trong bài học.</details>

## 🏆 Thử thách thêm (không chấm điểm)

1. Chạy trọn danh sách "Săn persistence" trong mục 5 bài học trên máy Kali của bạn. Có timer hay file trong `/etc/cron.d/` nào bạn chưa biết nó làm gì? Tra bằng `systemctl cat` hoặc `cat`.
2. Viết một lịch cron chạy **9 giờ sáng các ngày trong tuần (thứ 2 đến thứ 6)**, rồi kiểm tra trên <https://crontab.guru>.
3. Nếu cron đang chạy: xem log cron thực thi job bằng `journalctl -u cron -n 20`.
4. Nghĩ như kẻ tấn công: ngoài crontab, `@reboot` hay một service systemd giả (bài 2) đều tạo được persistence. Bạn sẽ dùng lệnh nào để phát hiện từng loại?

## Chấm điểm

```bash
bash lab.sh check
```

Mục nào ✗ thì đọc gợi ý, sửa file câu trả lời rồi chấm lại, bao nhiêu lần cũng được.

## Dọn dẹp

```bash
bash lab.sh reset
```

Reset gỡ mọi dòng crontab có liên quan tới lab (job lạ nếu còn, và job `lab-c4b4-legit`), giữ nguyên các job khác của bạn, rồi xoá `~/lab/c4-b4`.

## Sau khi xong

Trên máy Windows, mở `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx`, sheet **Bài học**, dòng `c4-b4`:

- Trạng thái: **✅ Xong**
- Điểm lab (%), Độ khó (1-5), Tự tin (1-5), Giờ thực tế
- **Chỗ vướng / ghi chú**: ghi thật lòng chỗ nào khó hiểu. AI dựa vào đây để đánh giá sau mỗi course.
