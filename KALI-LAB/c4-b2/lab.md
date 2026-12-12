# Lab c4-b2 · systemd và dịch vụ

> 📖 Lý thuyết của bài: [bai-hoc.md](../../course-04-tien-trinh-dich-vu/bai-02-systemd-dich-vu/bai-hoc.md) · Chạy lab trên Kali tại `~/learn-linux/c4-b2`

> Tình huống: nhóm cần một web server nội bộ nhỏ để chia sẻ file báo cáo trong đợt pentest. Bạn được giao biến nó thành một **dịch vụ systemd** đàng hoàng: chạy dưới user thường, chỉ nghe trên `127.0.0.1`, và **không tự bật khi khởi động** (đúng chính sách của Kali).

## Chuẩn bị

Trên Kali, mở terminal rồi chạy:

```bash
cd ~/learn-linux/c4-b2
bash lab.sh setup
```

- Môi trường lab nằm ở `~/lab/c4-b2`. Setup tạo sẵn một unit file mẫu `~/lab/c4-b2/lab-c4b2.service` và một trang web nhỏ.
- Mỗi câu trả lời ghi vào **một file** trong `~/lab/c4-b2/answers/`, ví dụ:

```bash
echo "câu trả lời" > ~/lab/c4-b2/answers/q1.txt
```

- 🔐 **Bài này cần sudo** ở các bước copy unit file vào `/etc/systemd/system/` và `start/enable/disable` dịch vụ, vì đó là cấu hình của **toàn hệ thống**. Các lệnh xem (`status`, `is-active`, `journalctl`) không cần sudo.
- `bash lab.sh reset` sẽ tự dừng, disable và xoá dịch vụ khỏi hệ thống.

> ⚠️ Đừng mở `lab.sh` để xem đáp án, vì như vậy là tự lừa mình. Kẹt thì mở gợi ý từng bước.

## Nhiệm vụ

### Nhiệm vụ 1: Cài unit file

1. Đọc unit file mẫu: `cat ~/lab/c4-b2/lab-c4b2.service`. Đối chiếu từng dòng với mục 5 của bài học: dịch vụ chạy lệnh gì, dưới user nào, nghe ở địa chỉ nào?
2. Copy nó vào thư mục unit của quản trị viên (cần sudo).
3. Báo systemd đọc lại unit file.

Ghi **lệnh ở bước 3** vào `q1.txt`.

<details><summary>💡 Gợi ý 1</summary>Thư mục dành cho quản trị viên là <code>/etc/systemd/system/</code>: <code>sudo cp ~/lab/c4-b2/lab-c4b2.service /etc/systemd/system/</code></details>
<details><summary>💡 Gợi ý 2</summary>Lệnh đọc lại có chữ <code>reload</code> và đi kèm <code>systemctl</code>. Xem mục 5 của bài học.</details>

### Nhiệm vụ 2: Chạy dịch vụ và đọc status

Chạy dịch vụ `lab-c4b2`, rồi xem trạng thái của nó. Ghi **Main PID** vào `q2.txt`.

<details><summary>💡 Gợi ý 1</summary><code>sudo systemctl start lab-c4b2</code>, rồi <code>systemctl status lab-c4b2</code>. Đuôi <code>.service</code> có thể bỏ.</details>
<details><summary>💡 Gợi ý 2</summary>Cách gọn cho script: <code>systemctl show -p MainPID --value lab-c4b2</code>.</details>

### Nhiệm vụ 3: Dịch vụ có hoạt động không?

Dịch vụ là một web server ở cổng `18420`. Truy cập trang chủ, ghi **flag** (dạng `FLAG{...}`) vào `q3.txt`.

<details><summary>💡 Gợi ý</summary><code>curl http://127.0.0.1:18420/</code></details>

### Nhiệm vụ 4: Đọc log của dịch vụ

1. Gửi một yêu cầu tới đường dẫn không tồn tại: `curl http://127.0.0.1:18420/kiem-tra-log`
2. Xem log của dịch vụ bằng `journalctl`.

Theo log, dịch vụ đã trả **mã HTTP** nào cho yêu cầu `/kiem-tra-log`? Ghi con số đó vào `q4.txt`.

<details><summary>💡 Gợi ý</summary><code>journalctl -u lab-c4b2 -n 10</code>. Tìm dòng có <code>"GET /kiem-tra-log HTTP/1.1"</code>, con số ngay sau là mã HTTP.</details>

### Nhiệm vụ 5: Enable rồi disable

1. Cho dịch vụ tự chạy khi khởi động. Lệnh sẽ in ra dòng `Created symlink ... → ...`. Ghi **đường dẫn của symlink** (phần bên trái mũi tên) vào `q5.txt`.
2. Kiểm tra bằng `systemctl is-enabled lab-c4b2`.
3. Theo chính sách của Kali, dịch vụ mạng không nên tự bật khi boot. **Disable** nó lại, nhưng **giữ cho nó vẫn đang chạy**.

<details><summary>💡 Gợi ý 1</summary><code>sudo systemctl enable lab-c4b2</code>, sau đó <code>sudo systemctl disable lab-c4b2</code>.</details>
<details><summary>💡 Gợi ý 2</summary><code>disable</code> không dừng dịch vụ. Kiểm tra lại bằng <code>systemctl is-active lab-c4b2</code> (phải là <code>active</code>) và <code>systemctl is-enabled lab-c4b2</code> (phải là <code>disabled</code>).</details>

### Nhiệm vụ 6: Kiểm tra chính sách của Kali

Dịch vụ SSH server trên Kali tên là `ssh`. Nó có tự chạy khi khởi động không? Ghi **đúng chữ** mà `systemctl is-enabled ssh` in ra vào `q6.txt`.

<details><summary>💡 Gợi ý</summary><code>systemctl is-enabled ssh &gt; ~/lab/c4-b2/answers/q6.txt</code></details>

## 🏆 Thử thách thêm (không chấm điểm)

> Nên làm **sau khi** đã chấm đạt 100%, vì thử thách 3 làm đổi Main PID.

1. `systemctl cat lab-c4b2` khác gì `cat /etc/systemd/system/lab-c4b2.service`?
2. Liệt kê mọi dịch vụ đang enabled: `systemctl list-unit-files --type=service --state=enabled`. Có cái tên nào bạn chưa biết nó làm gì không? Tra bằng `systemctl status <tên>`.
3. Thử `sudo kill -9 <Main PID>` rồi xem `systemctl status lab-c4b2` sau vài giây. Vì sao dịch vụ sống lại? (Gợi ý: dòng `Restart=` trong unit file.) Đây cũng là cách mã độc dùng systemd để "bất tử".
4. Sửa unit file trong `/etc/systemd/system/` (ví dụ đổi `Description=`), chạy `systemctl status` khi **chưa** `daemon-reload` và đọc cảnh báo.

## Chấm điểm

```bash
bash lab.sh check
```

Mục nào ✗ thì đọc gợi ý, sửa file câu trả lời rồi chấm lại, bao nhiêu lần cũng được.

## Dọn dẹp

```bash
bash lab.sh reset
```

Reset sẽ hỏi mật khẩu sudo để dừng, disable và xoá `lab-c4b2.service` khỏi `/etc/systemd/system/`, rồi xoá `~/lab/c4-b2`.

## Sau khi xong

Trên máy Windows, mở `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx`, sheet **Bài học**, dòng `c4-b2`:

- Trạng thái: **✅ Xong**
- Điểm lab (%), Độ khó (1-5), Tự tin (1-5), Giờ thực tế
- **Chỗ vướng / ghi chú**: ghi thật lòng chỗ nào khó hiểu. AI dựa vào đây để đánh giá sau mỗi course.
