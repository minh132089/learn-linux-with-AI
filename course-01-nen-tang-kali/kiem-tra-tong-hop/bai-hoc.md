# Course 1 · Ôn tập và kiểm tra tổng hợp

> **Course 1: Nền tảng Kali & Terminal** · Mã bài: `c1-kt` · ⏱ ~2 giờ (30 phút ôn + 60–90 phút làm lab)

Bạn đã học xong 6 bài của Course 1. Trang này giúp bạn ôn nhanh toàn bộ lệnh của course, tự hỏi mình vài câu, rồi làm một bài lab tổng hợp. Lab trộn kiến thức của nhiều bài trong cùng một tình huống, giống công việc thật.

## 🗺️ Bản đồ kiến thức

### c1-b1 · Làm quen Kali và terminal

| Lệnh | Dùng để làm gì |
|---|---|
| `whoami`, `id` | Mình là ai, thuộc nhóm nào |
| `uname -r` | Phiên bản kernel |
| `man lệnh` | Đọc tài liệu; `/từ` để tìm, `n` tới kết quả sau, `q` thoát |
| `lệnh --help` | Xem nhanh các tuỳ chọn |
| `apropos từ-khoá` | Tìm lệnh theo chủ đề |
| `type lệnh` | Lệnh là builtin, alias hay file chương trình |
| `which -p lệnh` | Đường dẫn file chương trình (zsh) |

**Lỗi hay gặp:** trên zsh, `which ls` báo *alias* chứ không ra đường dẫn. Dùng `which -p ls` hoặc `type -a ls`.

### c1-b2 · Điều hướng hệ thống tệp

| Lệnh | Dùng để làm gì |
|---|---|
| `pwd` | Thư mục đang đứng |
| `cd ..`, `cd -`, `cd` | Lên một cấp, quay lại chỗ cũ, về home |
| `ls -la` | Chi tiết, cả file ẩn |
| `ls -A` | File ẩn nhưng bỏ `.` và `..` (dễ đếm) |
| `ls -lhS`, `ls -lt` | Sắp theo dung lượng, theo thời gian sửa |
| `tree -a` | Vẽ cây thư mục, cả mục ẩn |

**Lỗi hay gặp:** quên file ẩn. Tên bắt đầu bằng dấu chấm thì `ls` thường không hiện, kể cả **thư mục** ẩn.

### c1-b3 · Thao tác file và thư mục

| Lệnh | Dùng để làm gì |
|---|---|
| `mkdir -p a/{b,c/{d,e}}` | Tạo cả cây thư mục bằng một lệnh |
| `cp -r`, `cp -p` | Chép thư mục; chép giữ nguyên quyền và thời gian sửa |
| `mv` | Di chuyển hoặc đổi tên |
| `rm -i`, `rmdir` | Xoá có hỏi; xoá thư mục rỗng |
| `*`, `?`, `[0-9]` | Wildcard: chuỗi bất kỳ, đúng một ký tự, một ký tự trong khoảng |
| `ln -s ĐÍCH TÊN-LINK` | Tạo symlink |
| `readlink -f` | Xem symlink trỏ thật tới đâu |

**Lỗi hay gặp:** `*` bắt quá rộng, và **không** bắt file ẩn. Luôn `ls` với đúng mẫu đó trước khi `mv` hay `rm`.

### c1-b4 · Đọc và so sánh nội dung file

| Lệnh | Dùng để làm gì |
|---|---|
| `head -n`, `tail -n`, `less` | Đọc đầu, cuối, từng trang |
| `wc -l < file` | Đếm dòng, chỉ in con số |
| `file` | Loại thật của file (magic bytes), không tin đuôi |
| `xxd file \| head` | Xem byte thô |
| `strings` | Rút chuỗi đọc được từ file nhị phân |
| `diff a b` | So hai file: `<` của file a, `>` của file b |
| `sha256sum` | Tính hash để xác minh file |

**Lỗi hay gặp:** đọc nhầm chiều `diff`. Dấu `>` là dòng của file đứng **sau** trong lệnh.

### c1-b5 · Tìm kiếm file và nội dung

| Lệnh | Dùng để làm gì |
|---|---|
| `find DIR -name "*.php"` | Tìm theo tên (nhớ ngoặc kép) |
| `find DIR -type f -size +1M` | Tìm theo dung lượng |
| `find DIR -newer MỐC` | File sửa sau file mốc |
| `find DIR -perm -o+w` | File ai cũng ghi được |
| `find ... -printf '%f\n'` | Chỉ in tên file |
| `find ... -delete`, `-exec` | Xoá hoặc chạy lệnh cho từng kết quả |
| `grep -ril "chữ" DIR` | Tên file chứa từ khoá, đệ quy, không phân biệt hoa thường |

**Lỗi hay gặp:** chạy `-delete` mà chưa xem danh sách trước. Luôn chạy lệnh không có `-delete` một lần.

### c1-b6 · Trình soạn thảo nano và vim

| Thao tác | nano | vim |
|---|---|---|
| Lưu / thoát | `Ctrl+O` / `Ctrl+X` | `:w` / `:q`, `:wq` |
| Thoát không lưu | `Ctrl+X`, `N` | `:q!` |
| Tìm | `Ctrl+W` | `/chữ`, `n` |
| Thay tất cả | `Ctrl+\`, `A` | `:%s/cu/moi/g` |
| Xoá dòng | `Ctrl+K` | `dd`, `:g/mẫu/d` |
| Thêm dòng cuối file | `Alt+/` rồi gõ | `G` rồi `o` |

**Lỗi hay gặp:** gõ `:wq` khi đang ở Insert nên chữ hiện vào file. Bấm `Esc` trước.

## ✅ Tự hỏi mình trước khi làm

1. Làm sao biết `echo` là builtin hay chương trình riêng?
   <details><summary>Đáp án</summary><code>type echo</code>. Kết quả "shell builtin" nghĩa là shell tự làm, không gọi file chương trình.</details>
2. Trong `man`, muốn tìm chữ `case` thì gõ gì?
   <details><summary>Đáp án</summary><code>/case</code> rồi Enter, bấm <code>n</code> để tới chỗ tiếp theo.</details>
3. Đang ở `/srv/a/b`, đường dẫn tương đối tới `/srv/c/x.txt` là gì?
   <details><summary>Đáp án</summary><code>../../c/x.txt</code>: lên 2 cấp tới <code>/srv</code>, rồi vào <code>c</code>.</details>
4. Một thư mục tên `.cu` có hiện khi chạy `ls` không?
   <details><summary>Đáp án</summary>Không. Cần <code>ls -a</code> hoặc <code>ls -A</code>. <code>find</code> thì thấy luôn.</details>
5. `mv log-2024-*.log` có bắt file `log-2024-tong-hop.log` không? Muốn chỉ bắt `log-2024-01.log` … `log-2024-12.log` thì viết mẫu nào?
   <details><summary>Đáp án</summary>Có bắt. Dùng <code>log-2024-??.log</code>: mỗi <code>?</code> khớp đúng một ký tự.</details>
6. Sao chép bằng chứng mà muốn giữ thời gian sửa của file gốc thì dùng gì?
   <details><summary>Đáp án</summary><code>cp -p</code> (hoặc <code>cp -a</code>).</details>
7. File tên `anh.jpg` nhưng `file` báo `shell script`. Bạn kết luận gì?
   <details><summary>Đáp án</summary>Đuôi chỉ là tên. Nội dung thật là script, có thể cố tình nguỵ trang.</details>
8. Có nhiều bản tải về và một hash công bố. Làm sao tìm bản đúng mà khỏi so bằng mắt?
   <details><summary>Đáp án</summary>Tính <code>sha256sum</code> cho tất cả rồi <code>grep</code> theo hash công bố.</details>
9. Vì sao điều tra sự cố nên dùng `find -newer MỐC` thay cho `-mtime`?
   <details><summary>Đáp án</summary><code>-newer</code> so với một thời điểm cố định. <code>-mtime</code> tính từ lúc chạy lệnh nên kết quả đổi theo ngày.</details>
10. `grep -r` có tìm trong file ẩn không? Còn `grep "x" *` thì sao?
    <details><summary>Đáp án</summary><code>grep -r</code> có. <code>*</code> do shell bung nên bỏ qua file ẩn.</details>
11. Trong vim, lệnh nào đổi mọi `0.0.0.0` thành `127.0.0.1` trong cả file?
    <details><summary>Đáp án</summary><code>:%s/0\.0\.0\.0/127.0.0.1/g</code>. Dấu <code>\.</code> để chấm không khớp ký tự bất kỳ.</details>
12. File `.app.conf.swp` là gì, có nên để lại không?
    <details><summary>Đáp án</summary>File tạm của vim khi bị tắt ngang. Nó chứa nội dung đang sửa dở, nên xoá sau khi đã khôi phục hoặc bỏ.</details>

## 🧪 Bài lab kiểm tra

Làm lab tại [KALI-LAB/c1-kt/lab.md](../../KALI-LAB/c1-kt/lab.md) (trên Kali: `cd ~/learn-linux/c1-kt`).

- 14 câu, xoay quanh một tình huống: tiếp nhận thư mục dữ liệu của người quản trị cũ.
- Đạt từ **80%** là qua Course 1. Mục ✗ ghi mã bài cần ôn.
- Lần đầu làm, đừng mở lại bài học. Chỉ dùng `man` và `--help`.

---

➡️ **Tiếp theo:** làm [KALI-LAB/c1-kt/lab.md](../../KALI-LAB/c1-kt/lab.md), xong thì chạy `/danh-gia-course 1`.
