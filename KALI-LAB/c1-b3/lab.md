# Lab c1-b3 · Thao tác file và thư mục

> 📖 Lý thuyết của bài: [bai-hoc.md](../../course-01-nen-tang-kali/bai-03-thao-tac-file-thu-muc/bai-hoc.md) · Chạy lab trên Kali tại `~/learn-linux/c1-b3`

> Tình huống: sau một ngày quét mạng, mọi kết quả đang nằm lộn xộn trong `~/lab/c1-b3/inbox/`. Trưởng nhóm yêu cầu bạn dựng cấu trúc thư mục chuẩn cho dự án, sắp xếp từng file vào đúng chỗ, và dọn rác mà **không xoá nhầm** thứ quan trọng.

## Chuẩn bị

Trên Kali, mở terminal rồi chạy:

```bash
cd ~/learn-linux/c1-b3
bash lab.sh setup
```

- Môi trường lab nằm ở `~/lab/c1-b3` (có sẵn `inbox/`, `templates/`, `trash/`).
- Lab này chấm chủ yếu theo **trạng thái thư mục** sau khi bạn làm. Riêng Nhiệm vụ 1 có thêm một câu trả lời ghi vào `~/lab/c1-b3/answers/`.
- Làm việc tại thư mục lab cho gọn:

```bash
cd ~/lab/c1-b3
```

> ⚠️ Đừng mở `lab.sh` để xem đáp án. Kẹt thì mở gợi ý từng bước.

## Nhiệm vụ

### Nhiệm vụ 1: Dựng cấu trúc dự án

Tạo thư mục `~/lab/c1-b3/engagement` với cấu trúc sau, **chỉ bằng một lệnh `mkdir`**:

```text
engagement/
├── recon/
├── scans/
│   ├── nmap/
│   └── web/
├── loot/
└── report/
```

Sau đó ghi **đúng lệnh `mkdir` bạn đã dùng** vào `q1.txt`.

<details><summary>💡 Gợi ý 1</summary>Cần <code>-p</code> để tạo cả thư mục cha, và brace expansion <code>{...}</code> để gom nhiều tên. Brace có thể lồng nhau.</details>
<details><summary>💡 Gợi ý 2</summary>Dạng: <code>mkdir -p engagement/{recon,scans/{...},...}</code>. Ghi lệnh vào file bằng <code>echo 'mkdir -p ...' &gt; answers/q1.txt</code> (dùng ngoặc đơn để shell không bung brace).</details>

### Nhiệm vụ 2: Kết quả nmap

Di chuyển **mọi file kết quả nmap** trong `inbox/` (đuôi `.nmap` và `.xml`) vào `engagement/scans/nmap/`.

<details><summary>💡 Gợi ý</summary>Một lệnh <code>mv</code> nhận được nhiều mẫu wildcard cùng lúc: <code>mv inbox/*.nmap inbox/*.xml ĐÍCH/</code></details>

### Nhiệm vụ 3: Kết quả quét web

Di chuyển các file có tên kết thúc bằng `-web.txt` vào `engagement/scans/web/`.

<details><summary>💡 Gợi ý</summary>Thử trước bằng <code>ls inbox/*-web.txt</code> để chắc mẫu khớp đúng.</details>

### Nhiệm vụ 4: Chiến lợi phẩm và ảnh chụp

- Di chuyển `users.txt` và `hashes.txt` vào `engagement/loot/`.
- Di chuyển mọi ảnh `.png` vào `engagement/report/`.

<details><summary>💡 Gợi ý</summary>Hai lệnh <code>mv</code>: một lệnh ghi rõ hai tên file, một lệnh dùng <code>*.png</code>.</details>

### Nhiệm vụ 5: Đổi tên ghi chú

Chuyển `inbox/notes.md` vào `engagement/recon/` và **đổi tên** thành `ghi-chu.md`, trong một lệnh.

<details><summary>💡 Gợi ý</summary><code>mv</code> vừa di chuyển vừa đổi tên được: <code>mv NGUỒN ĐƯỜNG-DẪN-MỚI/TÊN-MỚI</code>.</details>

### Nhiệm vụ 6: Sao chép mẫu báo cáo

Sao chép **cả thư mục** `templates/report-template` thành `engagement/report/template`. Bản gốc phải **còn nguyên**.

<details><summary>💡 Gợi ý</summary>Sao chép thư mục cần tuỳ chọn đệ quy. Kiểm tra lại bằng <code>ls -R engagement/report/template</code>.</details>

### Nhiệm vụ 7: Lối tắt

Tạo symlink `~/lab/c1-b3/current` trỏ tới thư mục `~/lab/c1-b3/engagement`.

<details><summary>💡 Gợi ý 1</summary>Thứ tự: <code>ln -s ĐÍCH TÊN-LINK</code>.</details>
<details><summary>💡 Gợi ý 2</summary>Kiểm tra bằng <code>ls -l current</code> (phải thấy mũi tên <code>-&gt;</code>) và <code>readlink -f current</code>.</details>

### Nhiệm vụ 8: Dọn rác an toàn

Trong `trash/` có 5 file `tmp-1.log` … `tmp-5.log` và một file `keep.log`. Xoá **hết các file tmp** nhưng **giữ lại** `keep.log`. Đồng thời không được xoá nhầm `inbox/draft-report.md`.

<details><summary>💡 Gợi ý 1</summary>Chạy <code>ls trash/tmp-*.log</code> trước. Thấy đúng 5 file rồi mới xoá.</details>
<details><summary>💡 Gợi ý 2</summary>Thử <code>rm -i trash/tmp-*.log</code> để tập thói quen xác nhận từng file.</details>

## 🏆 Thử thách thêm (không chấm điểm)

1. Xoá thư mục gốc `engagement` (đừng làm thật! hãy tưởng tượng), rồi chạy `ls current`. Chuyện gì xảy ra với symlink?
2. Tạo 100 file `test-1.txt` … `test-100.txt` bằng một lệnh `touch` (gợi ý: `{1..100}`), rồi xoá chúng bằng một lệnh.
3. So sánh `cp a b` và `cp -p a b` bằng `ls -l --time-style=full-iso`.

## Chấm điểm

```bash
bash lab.sh check
```

Mục nào ✗ thì đọc gợi ý, sửa lại rồi chấm lại, bao nhiêu lần cũng được. Lỡ tay làm hỏng thì `bash lab.sh setup` để làm lại từ đầu.

## Dọn dẹp

```bash
bash lab.sh reset
```

## Sau khi xong

Trên máy Windows, mở `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx`, sheet **Bài học**, dòng `c1-b3`:

- Trạng thái: **✅ Xong**
- Điểm lab (%), Độ khó (1-5), Tự tin (1-5), Giờ thực tế
- **Chỗ vướng / ghi chú**: ghi thật lòng chỗ nào khó hiểu. AI dựa vào đây để đánh giá sau mỗi course.
