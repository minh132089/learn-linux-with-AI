# Lab c1-b6 · Trình soạn thảo nano và vim

> 📖 Lý thuyết của bài: [bai-hoc.md](../../course-01-nen-tang-kali/bai-06-trinh-soan-thao-nano-vim/bai-hoc.md) · Chạy lab trên Kali tại `~/learn-linux/c1-b6`

> Tình huống: bạn vừa có shell trên một máy chủ nội bộ (của lab). Không có giao diện đồ hoạ, chỉ có terminal. Trưởng nhóm giao bạn sửa vài file cấu hình và trích thông tin từ log, tất cả phải làm bằng **nano** hoặc **vim** ngay trong terminal.

## Chuẩn bị

Trên Kali, mở terminal rồi chạy:

```bash
cd ~/learn-linux/c1-b6
bash lab.sh setup
```

- Môi trường lab nằm ở `~/lab/c1-b6`. Vào đó trước: `cd ~/lab/c1-b6`
- Phần lớn nhiệm vụ là **sửa file** trong `~/lab/c1-b6/`. Câu trả lời dạng chữ ghi vào `~/lab/c1-b6/answers/`, ví dụ:

```bash
echo "câu trả lời" > ~/lab/c1-b6/answers/q3.txt
```

> ⚠️ Đừng mở `lab.sh` để xem đáp án, và đừng dùng `sed`/`echo` để làm hộ các nhiệm vụ sửa file. Mục tiêu là quen tay với trình soạn thảo.

## Nhiệm vụ

### Nhiệm vụ 1: File đầu tiên bằng nano

Dùng **nano** tạo file `~/lab/c1-b6/ghi-chu.txt` có đúng 2 dòng:

```text
muc-tieu: 127.0.0.1
nguoi-lam: <tên user của bạn>
```

Thay `<tên user của bạn>` bằng kết quả lệnh `whoami`. Lưu rồi thoát.

<details><summary>💡 Gợi ý 1</summary><code>nano ghi-chu.txt</code>, gõ nội dung, <code>Ctrl+O</code> rồi <code>Enter</code> để lưu, <code>Ctrl+X</code> để thoát.</details>
<details><summary>💡 Gợi ý 2</summary>Kiểm tra lại bằng <code>cat ghi-chu.txt</code>. Sau dấu hai chấm có đúng một dấu cách.</details>

### Nhiệm vụ 2: Sửa cấu hình nguy hiểm

File `app.conf` đang bật chế độ debug và nghe trên **mọi** địa chỉ mạng (`0.0.0.0`). Dùng nano sửa để:

- `debug=true` thành `debug=false`
- `listen=0.0.0.0` thành `listen=127.0.0.1`

Giữ nguyên các dòng còn lại.

<details><summary>💡 Gợi ý</summary>Thử <code>Ctrl+\</code> (tìm và thay) với <code>0.0.0.0</code> → <code>127.0.0.1</code>. Hoặc di chuyển bằng phím mũi tên và sửa tay.</details>

### Nhiệm vụ 3: Mò kim đáy bể với nano

`cau-hinh-dai.conf` có 300 dòng. Ở đâu đó có một dòng `api_key=...`. Dùng chức năng **tìm** của nano để thấy nó, ghi **giá trị sau dấu `=`** vào `q3.txt`.

<details><summary>💡 Gợi ý</summary><code>nano cau-hinh-dai.conf</code>, bấm <code>Ctrl+W</code>, gõ <code>api_key</code>, <code>Enter</code>. Thoát mà không sửa gì bằng <code>Ctrl+X</code>.</details>

### Nhiệm vụ 4: Dòng cảnh báo ở đâu?

Mở `nhat-ky.txt` bằng **vim**. Hiện số dòng, tìm dòng bắt đầu bằng `ALERT`, ghi **số thứ tự dòng** đó vào `q4.txt`.

<details><summary>💡 Gợi ý 1</summary><code>vim nhat-ky.txt</code>, gõ <code>:set number</code> rồi <code>Enter</code>.</details>
<details><summary>💡 Gợi ý 2</summary>Gõ <code>/ALERT</code> rồi <code>Enter</code>, nhìn số ở cột trái. Thoát bằng <code>:q</code>.</details>

### Nhiệm vụ 5: Thay hàng loạt bằng vim

Mọi URL trong `targets.txt` đang dùng `http://`. Dùng **một lệnh thay thế của vim** đổi hết thành `https://`, rồi lưu.

<details><summary>💡 Gợi ý 1</summary>Lệnh có dạng <code>:%s/cũ/mới/g</code>. Vì chữ cần thay có dấu <code>/</code>, hãy đổi dấu phân cách thành <code>#</code>.</details>
<details><summary>💡 Gợi ý 2</summary><code>:%s#http://#https://#g</code> rồi <code>:wq</code>.</details>

### Nhiệm vụ 6: Dọn tài khoản tạm

`users.txt` có vài tài khoản kiểu `ten:tam-thoi`. Dùng vim **xoá hết các dòng có chữ `tam-thoi`**, giữ nguyên các dòng còn lại và thứ tự của chúng.

<details><summary>💡 Gợi ý 1</summary>Cách thủ công: tìm <code>/tam-thoi</code>, bấm <code>dd</code>, bấm <code>n</code> tới chỗ tiếp, lặp lại.</details>
<details><summary>💡 Gợi ý 2</summary>Cách nhanh: <code>:g/tam-thoi/d</code>. Nhầm thì <code>u</code> để hoàn tác.</details>

### Nhiệm vụ 7: Thoát hiểm

Bạn mở một file bằng vim, gõ nhầm lung tung và chỉ muốn **thoát mà không lưu gì**. Ghi lệnh vim cần gõ (sau khi đã bấm `Esc`) vào `q7.txt`.

Thử thật: `vim nhat-ky.txt`, bấm `i`, gõ vài chữ, rồi dùng lệnh đó để thoát. Kiểm tra lại bằng `head -3 nhat-ky.txt` xem file có bị đổi không.

<details><summary>💡 Gợi ý</summary>Lệnh thoát là <code>:q</code>, thêm một ký tự để ép thoát.</details>

### Nhiệm vụ 8: Chọn trình soạn thảo cho crontab

Đặt trình soạn thảo mặc định (`nano` hoặc `vim`, tuỳ bạn thích) **lâu dài** bằng cách thêm dòng `export EDITOR=...` vào `~/.zshrc`. Nạp lại cấu hình và kiểm tra bằng `echo $EDITOR`.

Thử luôn: `crontab -l` để xem, rồi `crontab -e` phải mở đúng trình soạn thảo bạn chọn. Thoát ra **không lưu** (bài c4-b4 mới dùng cron thật).

<details><summary>💡 Gợi ý 1</summary>Mở <code>nano ~/.zshrc</code>, thêm dòng ở cuối file, hoặc dùng <code>echo '...' &gt;&gt; ~/.zshrc</code>. Nhớ là <code>&gt;&gt;</code> (thêm vào cuối), <b>không phải</b> <code>&gt;</code> (ghi đè cả file).</details>
<details><summary>💡 Gợi ý 2</summary><code>source ~/.zshrc</code> để nạp lại ngay trong terminal đang mở.</details>

## 🏆 Thử thách thêm (không chấm điểm)

1. Chạy `vimtutor` và làm hết bài 1 và 2 (khoảng 15 phút).
2. Trong vim, mở `nhat-ky.txt`, dùng `:w ban-sao.txt` để lưu một bản sao, rồi `:q`.
3. Mở `app.conf` bằng vim, bấm `Ctrl+Z` để tạm dừng. Gõ `jobs` xem gì, rồi `fg` để quay lại.
4. Đọc mục vim trên GTFOBins và giải thích bằng lời vì sao dòng `kali ALL=(root) NOPASSWD: /usr/bin/vim` trong sudoers là nguy hiểm.

## Chấm điểm

```bash
bash lab.sh check
```

Mục nào ✗ thì đọc gợi ý, sửa file rồi chấm lại, bao nhiêu lần cũng được. Sửa hỏng file NV5 hay NV6 thì chạy lại `bash lab.sh setup` để làm lại từ đầu.

## Dọn dẹp

```bash
bash lab.sh reset
```

`reset` chỉ xoá `~/lab/c1-b6`. Dòng `export EDITOR=...` bạn thêm vào `~/.zshrc` là cấu hình của chính bạn nên được **giữ lại**. Muốn bỏ thì tự xoá dòng đó bằng nano.

## Sau khi xong

Trên máy Windows, mở `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx`, sheet **Bài học**, dòng `c1-b6`:

- Trạng thái: **✅ Xong**
- Điểm lab (%), Độ khó (1-5), Tự tin (1-5), Giờ thực tế
- **Chỗ vướng / ghi chú**: ghi thật lòng chỗ nào khó hiểu. AI dựa vào đây để đánh giá sau mỗi course.

🎉 Đây là bài học cuối của Course 1. Tiếp theo, làm [🧪 bài kiểm tra tổng hợp Course 1](../c1-kt/lab.md) (đạt từ 80% là qua), ghi điểm vào Excel, rồi mở Claude Code tại `D:\learn linux` và gõ `/danh-gia-course 1`.
