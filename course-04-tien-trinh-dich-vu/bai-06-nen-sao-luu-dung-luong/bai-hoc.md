# Bài 6 · Nén, sao lưu và dung lượng đĩa

> **Course 4: Tiến trình, dịch vụ, lịch chạy & nhật ký** · Mã bài: `c4-b6` · ⏱ ~2 giờ · Độ khó: ★★★☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Đóng gói và nén thư mục bằng `tar` (gzip, xz), liệt kê và giải nén có chọn lọc.
- Dùng `gzip`, `zip`/`unzip` và biết khi nào dùng định dạng nào.
- Kiểm tra dung lượng đĩa bằng `df`, tìm thư mục "ăn" dung lượng bằng `du`.
- Sao lưu và **khôi phục đúng một file** từ bản sao lưu, kiểm tra bản sao lưu còn dùng được.
- Nhận ra **file backup bị lộ** (`.bak`, `.tar.gz`, `.zip`, `.old`...) trong thư mục web và xử lý an toàn.

## 🛡️ Vì sao quan trọng với cybersecurity

Sao lưu là tuyến phòng thủ cuối cùng trước **ransomware**: máy bị mã hoá hết thì chỉ bản sao lưu cứu được bạn, nếu nó còn đọc được và không nằm cùng chỗ với dữ liệu gốc. Nhưng bản sao lưu cũng là **mục tiêu béo bở**: một file `backup.tar.gz` hay `site.zip` quên trong thư mục web chứa toàn bộ mã nguồn, file cấu hình có mật khẩu database, đôi khi cả `/etc/shadow`. Tìm file backup lộ là một trong những bước đầu tiên khi pentest web (các công cụ như `gobuster`, `ffuf` đều có wordlist riêng cho đuôi backup).

Về phía phòng thủ, `df` và `du` giúp phát hiện sớm: đĩa đầy đột ngột có thể do log bị spam, do kẻ tấn công gom dữ liệu chuẩn bị tuồn ra ngoài (*staging*, MITRE ATT&CK T1074), hoặc đơn giản là dịch vụ ngừng ghi log vì hết chỗ, che giấu luôn dấu vết tấn công.

## 📘 Lý thuyết

### 1. Đóng gói và nén khác nhau thế nào

- **Đóng gói** (*archive*): gom nhiều file và thư mục thành một file, giữ cấu trúc, quyền, chủ sở hữu. Công cụ: `tar`.
- **Nén** (*compress*): làm một file nhỏ đi. Công cụ: `gzip` (`.gz`), `bzip2` (`.bz2`), `xz` (`.xz`).
- `tar` kết hợp được cả hai: `web.tar.gz` (hay `web.tgz`) là thư mục được đóng gói bằng tar rồi nén bằng gzip.
- `zip` làm cả hai cùng lúc, phổ biến khi trao đổi với Windows.

### 2. tar: lệnh sao lưu chính trên Linux

Nhớ các chữ cái: **c**reate (tạo), e**x**tract (giải nén), **t** (liệt kê), **z** (gzip), **J** (xz), **v**erbose (in chi tiết), **f** (file, luôn đứng cuối và ngay trước tên file).

```bash
tar -czvf web.tar.gz web/            # tạo bản nén gzip của thư mục web/
tar -cJf  web.tar.xz web/            # nén xz: chậm hơn, nhỏ hơn
tar -tzvf web.tar.gz                 # liệt kê nội dung, KHÔNG giải nén
tar -xzvf web.tar.gz                 # giải nén vào thư mục hiện tại
tar -xzf  web.tar.gz -C /tmp/khoi-phuc   # giải nén vào thư mục khác (phải có sẵn)
tar -xzf  web.tar.gz web/config/app.conf # chỉ lấy ra đúng một file
tar -xzOf web.tar.gz web/config/app.conf # in file ra màn hình, không ghi ra đĩa
tar -czf  web.tar.gz --exclude='*.log' web/   # bỏ qua file log
```

> 💡 Bản tar mới tự nhận ra kiểu nén khi giải nén, nên `tar -xf file.tar.xz` cũng được. Nhưng khi **tạo** thì phải chỉ rõ `z` hoặc `J`.

Đường dẫn trong file tar là đường dẫn **lúc bạn tạo**. Nếu tạo bằng `tar -czf b.tgz web/` thì bên trong là `web/...`. Luôn `tar -t` xem trước để biết giải nén ra sẽ nằm đâu.

> ⚠️ File tar lạ có thể chứa đường dẫn như `../../home/kali/.bashrc` để ghi đè file ngoài thư mục (*path traversal*, lỗ hổng kiểu "Zip Slip"). GNU tar mặc định đã bỏ `../` và `/` ở đầu, nhưng hãy **luôn liệt kê trước khi giải nén** file không rõ nguồn, và giải nén vào một thư mục trống riêng.

### 3. gzip, zip và unzip

```bash
gzip access.log            # tạo access.log.gz, XOÁ file gốc
gzip -k access.log         # giữ file gốc
gunzip access.log.gz       # giải nén (hoặc gzip -d)
zcat access.log.gz | grep 'Failed'   # đọc thẳng file nén, dùng cho log đã xoay vòng
zip -r site.zip web/       # nén thư mục thành zip
unzip -l site.zip          # liệt kê
unzip site.zip -d /tmp/x   # giải nén vào thư mục khác
unzip -p site.zip web/config.php    # in một file ra màn hình
```

> 🔍 Trong `/var/log` bạn sẽ thấy `auth.log.2.gz`, `syslog.3.gz`: đó là log cũ đã được *logrotate* nén. Khi điều tra, dùng `zcat`, `zgrep` để đọc mà không cần giải nén.

### 4. Dung lượng đĩa: df và du

```bash
df -h                  # dung lượng từng phân vùng, dạng dễ đọc (G, M)
df -h ~                # phân vùng chứa thư mục home
df -i                  # số inode còn lại (hết inode cũng không tạo được file)
du -sh ~/Downloads     # tổng dung lượng một thư mục
du -sh ~/lab/*         # dung lượng từng mục con
du -h --max-depth=1 /var | sort -h      # thư mục con nào lớn nhất, sắp tăng dần
free -h                # RAM và swap (không phải đĩa, nhưng hay xem cùng)
```

| Cột của `df` | Ý nghĩa |
|---|---|
| `Filesystem` | Thiết bị hoặc loại hệ thống tệp |
| `Size` / `Used` / `Avail` | Tổng / đã dùng / còn trống |
| `Use%` | Phần trăm đã dùng. Trên 90% là nên xử lý |
| `Mounted on` | Điểm gắn kết: thư mục mà phân vùng đó xuất hiện |

### 5. Sao lưu và khôi phục đúng cách

1. **Đặt tên có ngày**: `tar -czf web-$(date +%F).tar.gz web/` → `web-2026-12-12.tar.gz`.
2. **Kiểm tra bản sao lưu** ngay sau khi tạo: `gzip -t file.tar.gz` (file không hỏng) và `tar -tzf file.tar.gz | head` (có đúng nội dung).
3. **Lưu hash** để biết về sau có bị sửa không: `sha256sum web-*.tar.gz > SHA256SUMS` (c1-b4).
4. **Cất ở chỗ khác**: không để trong thư mục web, không để cùng ổ với dữ liệu gốc. Quy tắc **3-2-1**: 3 bản, 2 loại thiết bị, 1 bản ở nơi khác.
5. **Bảo vệ quyền**: bản sao lưu chứa mọi bí mật của hệ thống, nên `chmod 600`. Cần thì mã hoá (c6-b5).
6. **Tập khôi phục**: một bản sao lưu chưa bao giờ thử khôi phục thì chưa chắc dùng được.

Tự động sao lưu hằng đêm bằng cron (c4-b4):

```text
30 2 * * * tar -czf /backup/web-$(date +\%F).tar.gz -C /var/www html
```

Trong crontab phải viết `\%` vì `%` có nghĩa đặc biệt.

### 6. Góc bảo mật: file backup bị lộ

Lập trình viên hay sửa file trên máy chủ và để lại "rác": `config.php.bak`, `index.php~`, `.config.php.swp` (vim, c1-b6), `site.zip`, `backup.tar.gz`, `db.sql.old`. Web server không chạy các file này như mã PHP mà **trả nguyên nội dung**, tức là lộ mã nguồn và mật khẩu.

Săn file backup trong thư mục web:

```bash
find /var/www -type f \( -name '*.bak' -o -name '*.old' -o -name '*~' \
  -o -name '*.swp' -o -name '*.zip' -o -name '*.tar*' -o -name '*.tgz' -o -name '*.sql' \)
```

Xử lý khi phát hiện:

1. **Chuyển** ra khỏi thư mục web (đừng xoá vội, có thể cần làm bằng chứng): `mv site.zip /root/thu-hoi/`.
2. `chmod 600` bản đã chuyển.
3. **Đổi mọi mật khẩu** có trong file đó, vì phải coi như đã bị lộ.
4. Xem log web (`access.log`) có ai đã tải file đó chưa.
5. Chặn tận gốc: cấu hình web server từ chối các đuôi backup, và sao lưu ra thư mục ngoài web root.

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Tác dụng | Ví dụ |
|---|---|---|
| `tar -czf` | Tạo bản nén gzip | `tar -czf web.tgz web/` |
| `tar -tzf` | Liệt kê nội dung | `tar -tzf web.tgz` |
| `tar -xzf` | Giải nén | `tar -xzf web.tgz -C /tmp/r` |
| `gzip` / `gunzip` | Nén / giải nén một file | `gzip -k app.log` |
| `zcat` / `zgrep` | Đọc / tìm trong file .gz | `zgrep Failed auth.log.2.gz` |
| `zip -r` / `unzip` | Nén / giải nén zip | `unzip -l site.zip` |
| `df -h` | Dung lượng phân vùng | `df -h /` |
| `du -sh` | Dung lượng thư mục | `du -sh /var/log/*` |
| `free -h` | RAM, swap | `free -h` |

## ⚠️ Lỗi hay gặp

- **`tar: Cowardly refusing to create an empty archive`**: thiếu tên thư mục cần đóng gói ở cuối lệnh.
- **Đặt `f` không ở cuối cụm** (`tar -cfz web.tgz`): tar hiểu `z` là tên file. Viết `-czf`.
- **Giải nén ra lung tung**: không `tar -t` trước nên không biết file bên trong có thư mục gốc hay không. Luôn liệt kê trước, hoặc dùng `-C thư-mục-trống`.
- **`gzip file` làm mất file gốc**: đó là hành vi mặc định. Dùng `gzip -k`.
- **Xoá file log đang được ghi mà `df` không giảm**: tiến trình vẫn giữ file mở. Khởi động lại dịch vụ, hoặc làm rỗng file bằng `: > app.log` thay vì xoá.
- **`du` báo `Permission denied` đầy màn hình**: thêm `2>/dev/null` (c3-b1), hoặc dùng `sudo du` khi thật sự cần.

## ✅ Tự kiểm tra nhanh

1. Lệnh nào xem bên trong `web.tar.gz` có gì mà không giải nén?
   <details><summary>Đáp án</summary><code>tar -tzf web.tar.gz</code> (thêm <code>v</code> để xem quyền, kích thước, ngày).</details>
2. Lỡ xoá `web/config/app.conf`, có bản `web.tgz` chứa nó. Khôi phục **chỉ file đó** thế nào?
   <details><summary>Đáp án</summary>Đứng ở thư mục cha của <code>web/</code>: <code>tar -xzf web.tgz web/config/app.conf</code>. Đường dẫn phải ghi đúng như <code>tar -t</code> in ra.</details>
3. `df -h` và `du -sh` khác nhau thế nào?
   <details><summary>Đáp án</summary><code>df</code> xem dung lượng của cả phân vùng. <code>du</code> cộng dung lượng các file trong một thư mục.</details>
4. Vì sao file `config.php.bak` trong thư mục web nguy hiểm hơn `config.php`?
   <details><summary>Đáp án</summary>Web server chạy <code>config.php</code> như mã PHP nên người xem không thấy mã nguồn. Còn <code>.bak</code> không phải đuôi PHP nên được trả về nguyên văn, lộ cả mật khẩu bên trong.</details>
5. Đọc `auth.log.2.gz` mà không giải nén ra đĩa thế nào?
   <details><summary>Đáp án</summary><code>zcat auth.log.2.gz | less</code> hoặc <code>zgrep 'Failed password' auth.log.2.gz</code>.</details>

## 🔗 Tham khảo thêm

- 🎓 Slide Security+ ở trung tâm: Lesson 7 – Quy tắc 3-2-1-1-0, Kiểm tra backup; Lesson 16 – Data Retention & Disposal
- LabEx: *Linux for Noobs › File Packaging and Compression, Scheduled Backup and Recovery*; *Linux+ › Back Up and Restore with tar*; *DevSecOps › Remove Exposed Backup Archive*; *CTF › Exposed Backup*
- `man tar`, `man gzip`, `man zip`, `man unzip`, `man df`, `man du`
- OWASP WSTG, *Review Old Backup and Unreferenced Files* (WSTG-CONF-04)

---

➡️ **Tiếp theo:** làm [KALI-LAB/c4-b6/lab.md](../../KALI-LAB/c4-b6/lab.md) (trên Kali: `cd ~/learn-linux/c4-b6`)
