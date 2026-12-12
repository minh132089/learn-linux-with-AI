# Lab c4-b3 · Nhật ký hệ thống

> 📖 Lý thuyết của bài: [bai-hoc.md](../../course-04-tien-trinh-dich-vu/bai-03-nhat-ky-he-thong/bai-hoc.md) · Chạy lab trên Kali tại `~/learn-linux/c4-b3`

> Tình huống: sáng nay, công việc sao lưu cơ sở dữ liệu ban đêm báo lỗi, và hệ thống giám sát còn nhắc tới một lần đăng nhập bất thường. Mọi thứ đều nằm trong journal với tag `lab-c4b3`. Bạn là người trực ca: lọc đúng dòng log, lấy đúng thông tin để báo cáo.

## Chuẩn bị

Trên Kali, mở terminal rồi chạy:

```bash
cd ~/learn-linux/c4-b3
bash lab.sh setup
```

- Setup ghi 7 dòng log giả lập vào journal với tag `lab-c4b3`. Thư mục lab nằm ở `~/lab/c4-b3`.
- Mỗi câu trả lời ghi vào **một file** trong `~/lab/c4-b3/answers/`, ví dụ:

```bash
echo "câu trả lời" > ~/lab/c4-b3/answers/q1.txt
```

- Bài này **không cần sudo** nếu user của bạn thuộc nhóm `adm` (kiểm tra bằng `id`). Nếu `journalctl` báo thiếu quyền, thêm `sudo` trước lệnh đọc log.

> ⚠️ Đừng mở `lab.sh` để xem đáp án, vì như vậy là tự lừa mình. Kẹt thì mở gợi ý từng bước.

Bắt đầu bằng việc nhìn toàn cảnh:

```bash
journalctl -t lab-c4b3 --no-pager
```

> 💡 Nếu bạn chạy setup nhiều lần, các dòng log sẽ lặp lại (journal không bị xoá khi reset). Nội dung giống nhau nên không ảnh hưởng đáp án.

## Nhiệm vụ

### Nhiệm vụ 1: Lỗi nào làm hỏng bản sao lưu?

Chỉ xem các dòng log của `lab-c4b3` có mức độ **err trở lên**. Ghi **mã lỗi** (dạng `E-XX-0000`) vào `q1.txt`.

<details><summary>💡 Gợi ý 1</summary>Kết hợp hai bộ lọc: <code>-t</code> cho tag và <code>-p</code> cho mức độ.</details>
<details><summary>💡 Gợi ý 2</summary><code>journalctl -t lab-c4b3 -p err --no-pager</code>. Cẩn thận: có một mã khác nằm ở mức info để đánh lạc hướng người chỉ dùng <code>grep</code>.</details>

### Nhiệm vụ 2: Sự cố đăng nhập

Tìm dòng log nói về **lần đăng nhập bất thường**. Ghi **mã sự cố** (dạng `INC-...`) vào `q2.txt`.

<details><summary>💡 Gợi ý</summary><code>journalctl -t lab-c4b3 --no-pager | grep -i unusual</code></details>

### Nhiệm vụ 3: Mức độ thật sự là bao nhiêu?

Xem dòng cảnh báo dung lượng đĩa ở định dạng **verbose**. Ghi giá trị của trường `PRIORITY=` vào `q3.txt`.

<details><summary>💡 Gợi ý 1</summary>Thêm <code>-o verbose</code>. Dùng <code>-p warning..warning</code> để chỉ còn đúng mức warning.</details>
<details><summary>💡 Gợi ý 2</summary><code>journalctl -t lab-c4b3 -p warning..warning -o verbose --no-pager | grep PRIORITY</code></details>

### Nhiệm vụ 4: Máy đã khởi động bao nhiêu lần?

Ghi **số lần khởi động** mà journal trên máy bạn còn lưu vào `q4.txt`.

<details><summary>💡 Gợi ý 1</summary><code>journalctl --list-boots --no-pager</code></details>
<details><summary>💡 Gợi ý 2</summary>Nếu output có dòng tiêu đề <code>IDX BOOT ID FIRST ENTRY LAST ENTRY</code> thì đừng đếm dòng đó. <code>... | grep -cE '^ *-?[0-9]+ '</code> chỉ đếm các dòng boot.</details>

### Nhiệm vụ 5: Log bảo mật nằm ở đâu?

- Ghi **tên unit** của SSH server trên Kali (tên bạn sẽ đưa vào `journalctl -u`) vào `q5.txt`.
- File `/var/log/auth.log` có tồn tại trên máy bạn không? Ghi `co` hoặc `khong` vào `q6.txt`.

<details><summary>💡 Gợi ý 1</summary><code>systemctl list-unit-files | grep -i ssh</code></details>
<details><summary>💡 Gợi ý 2</summary><code>ls -l /var/log/auth.log</code>. Báo <code>No such file or directory</code> nghĩa là không có, và đó là chuyện bình thường trên Kali mới không cài rsyslog.</details>

### Nhiệm vụ 6: Lọc theo thời gian

Viết **lệnh journalctl** hiển thị log trong **1 giờ gần nhất**. Chạy thử, rồi ghi chính câu lệnh đó vào `q7.txt`.

```bash
echo 'journalctl ...' > ~/lab/c4-b3/answers/q7.txt
```

<details><summary>💡 Gợi ý</summary>Tuỳ chọn <code>--since</code> nhận chuỗi kiểu <code>"30 min ago"</code>. Nhớ đặt trong ngoặc kép.</details>

### Nhiệm vụ 7: Ghi log của riêng bạn

Dùng `logger` ghi **một dòng log** với tag `lab-c4b3-me`, mức **warning**, nội dung tuỳ ý (ví dụ ghi chú ca trực). Kiểm tra lại bằng `journalctl -t lab-c4b3-me`.

<details><summary>💡 Gợi ý</summary><code>logger -t lab-c4b3-me -p user.warning "Da kiem tra loi sao luu, chuyen cho DBA"</code></details>

## 🏆 Thử thách thêm (không chấm điểm)

1. Ai đã dùng `sudo` trên máy bạn hôm nay, để chạy lệnh gì? (`journalctl _COMM=sudo --since today`)
2. Xuất log của `lab-c4b3` ra JSON và chỉ lấy trường `MESSAGE` bằng `jq`: `journalctl -t lab-c4b3 -o json | jq -r .MESSAGE`
3. So sánh `journalctl -t lab-c4b3 -o verbose` của dòng do setup ghi với dòng bạn tự ghi: trường `_PID`, `_COMM` khác nhau thế nào?
4. `journalctl --disk-usage` cho biết journal chiếm bao nhiêu dung lượng? Đọc `man journalctl` phần `--vacuum-time` để biết cách dọn bớt (đừng chạy trên máy điều tra!).

## Chấm điểm

```bash
bash lab.sh check
```

Mục nào ✗ thì đọc gợi ý, sửa file câu trả lời rồi chấm lại, bao nhiêu lần cũng được.

## Dọn dẹp

```bash
bash lab.sh reset
```

Reset xoá `~/lab/c4-b3`. Các dòng log đã ghi vẫn nằm trong journal (log không nên bị xoá tuỳ tiện); chúng vô hại và sẽ tự bị dọn theo chính sách lưu trữ của journald.

## Sau khi xong

Trên máy Windows, mở `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx`, sheet **Bài học**, dòng `c4-b3`:

- Trạng thái: **✅ Xong**
- Điểm lab (%), Độ khó (1-5), Tự tin (1-5), Giờ thực tế
- **Chỗ vướng / ghi chú**: ghi thật lòng chỗ nào khó hiểu. AI dựa vào đây để đánh giá sau mỗi course.
