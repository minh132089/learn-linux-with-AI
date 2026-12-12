# Bài 6 · Trình soạn thảo nano và vim

> **Course 1: Nền tảng Kali & Terminal** · Mã bài: `c1-b6` · ⏱ ~1,5 giờ · Độ khó: ★★☆☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Mở, sửa, lưu và thoát file bằng **nano** mà không cần nhìn tài liệu.
- Hiểu vì sao **vim** có "chế độ" (mode), và đi lại, sửa, xoá, lưu, thoát được trong vim.
- Tìm chữ và thay chữ hàng loạt trong cả hai trình soạn thảo.
- Thoát được vim khi bị kẹt, kể cả khi màn hình báo lỗi lạ.
- Đặt biến `EDITOR` để `crontab -e`, `sudoedit`, `git commit` mở đúng trình soạn thảo bạn quen.

## 🛡️ Vì sao quan trọng với cybersecurity

Rất nhiều việc bảo mật là **sửa file cấu hình**: tắt đăng nhập root trong `sshd_config`, thêm rule vào cron, sửa `sudoers`, sửa wordlist, viết script khai thác. Ở các bài sau (c4-b4 cron, c6-b3 SSH) bạn sẽ cần sửa file ngay trong terminal.

Khi pentest, bạn thường chỉ có **một shell trên máy mục tiêu**, không có giao diện đồ hoạ. Máy chủ Linux gần như luôn có `vi`/`vim`, còn `nano` thì không chắc. Biết vim ở mức cơ bản là kỹ năng sinh tồn. Ngoài ra vim còn là một ví dụ kinh điển về **leo thang đặc quyền**: nếu `vim` được cho chạy bằng `sudo` mà không giới hạn, người dùng có thể mở shell root từ bên trong vim (xem GTFOBins ở bài c2-b4).

## 📘 Lý thuyết

### 1. nano: trình soạn thảo dễ nhất

```bash
nano ghi-chu.txt          # mở file, chưa có thì tạo mới khi lưu
nano -l app.conf          # hiện số dòng bên trái
nano +25 app.conf         # mở và nhảy tới dòng 25
```

Mở ra là gõ được ngay. Hai dòng cuối màn hình là danh sách phím tắt. Ký hiệu `^` nghĩa là `Ctrl`, `M-` nghĩa là `Alt`.

| Phím | Tác dụng |
|---|---|
| `Ctrl+O` rồi `Enter` | Lưu (*Write Out*) |
| `Ctrl+X` | Thoát. Nếu chưa lưu, nano hỏi `Save modified buffer?`: bấm `Y` để lưu, `N` để bỏ |
| `Ctrl+W` | Tìm chữ (*Where is*). Bấm `Alt+W` để tìm tiếp |
| `Ctrl+\` | Tìm và thay thế. Bấm `A` để thay **tất cả** |
| `Ctrl+K` / `Ctrl+U` | Cắt cả dòng / dán lại |
| `Ctrl+_` (hoặc `Alt+G`) | Nhảy tới dòng số mấy |
| `Ctrl+C` | Cho biết con trỏ đang ở dòng, cột nào |
| `Alt+U` | Hoàn tác (undo) |

> 💡 Trong QTerminal của Kali, dán chữ bằng `Ctrl+Shift+V`, không phải `Ctrl+V`.

### 2. vim: vì sao gõ chữ mà chẳng thấy gì?

vim (bản nâng cấp của `vi`) có nhiều **chế độ**. Người mới bị kẹt vì không biết mình đang ở chế độ nào.

```text
            i, a, o                    :
 NORMAL  ───────────►  INSERT    NORMAL ───►  COMMAND-LINE (gõ :w, :q ...)
 (mặc định) ◄───────────  (gõ chữ)          ◄───  Enter hoặc Esc
              Esc
```

| Chế độ | Vào bằng | Dùng để |
|---|---|---|
| **Normal** | Mở vim, hoặc bấm `Esc` | Di chuyển, xoá, sao chép, dán. Phím bấm là **lệnh**, không phải chữ |
| **Insert** | `i` (chèn trước con trỏ), `a` (sau con trỏ), `o` (dòng mới bên dưới) | Gõ chữ như bình thường. Góc dưới hiện `-- INSERT --` |
| **Command-line** | Gõ `:` khi đang ở Normal | Lưu, thoát, thay thế, đặt tuỳ chọn |
| **Visual** | `v` (theo ký tự), `V` (theo dòng) | Bôi đen một đoạn để xoá hoặc chép |

Quy tắc vàng: **không biết đang ở đâu thì bấm `Esc` vài lần**, bạn sẽ về Normal.

### 3. Lưu và thoát vim

| Lệnh (gõ ở Normal) | Tác dụng |
|---|---|
| `:w` | Lưu |
| `:q` | Thoát (chỉ được khi đã lưu) |
| `:wq` hoặc `:x` hoặc `ZZ` | Lưu rồi thoát |
| `:q!` | **Thoát, bỏ mọi thay đổi** |
| `:w ten-moi.txt` | Lưu ra file khác |

### 4. Di chuyển và sửa trong Normal

| Phím | Tác dụng |
|---|---|
| `h` `j` `k` `l` (hoặc phím mũi tên) | Trái, xuống, lên, phải |
| `gg` / `G` | Về đầu / cuối file |
| `25G` hoặc `:25` | Nhảy tới dòng 25 |
| `0` / `$` | Đầu / cuối dòng |
| `w` / `b` | Tới từ sau / từ trước |
| `x` | Xoá một ký tự |
| `dd` / `3dd` | Xoá (cắt) một dòng / ba dòng |
| `yy` / `p` | Chép dòng / dán bên dưới |
| `u` / `Ctrl+R` | Hoàn tác / làm lại |
| `:set number` | Hiện số dòng (`:set nonumber` để tắt) |

### 5. Tìm và thay

**Tìm** trong vim: ở Normal gõ `/từ-khoá` rồi `Enter`. Bấm `n` tới kết quả sau, `N` về kết quả trước. Gõ `?từ-khoá` để tìm ngược lên.

**Thay** bằng lệnh `:s` (substitute):

```text
:s/cu/moi/          thay chữ "cu" đầu tiên trên dòng hiện tại
:s/cu/moi/g         thay mọi "cu" trên dòng hiện tại
:%s/cu/moi/g        thay mọi "cu" trong cả file  (% = mọi dòng)
:%s/cu/moi/gc       như trên nhưng hỏi xác nhận từng chỗ (y/n)
:%s#http://#https://#g   đổi dấu phân cách thành # khi chữ cần thay có dấu /
:g/tam-thoi/d       xoá mọi dòng có chữ "tam-thoi"
```

Cú pháp `s/cu/moi/g` giống hệt `sed` bạn sẽ học ở c3-b4, nên học một lần dùng được hai nơi.

### 6. Thoát vim khi bị kẹt

| Tình huống | Cách thoát |
|---|---|
| Gõ chữ loạn xạ, không biết đang ở đâu | `Esc` vài lần, rồi `:q!` và `Enter` |
| Báo `E37: No write since last change` | Bạn đã sửa mà chưa lưu. `:wq` để lưu, `:q!` để bỏ |
| Báo `E45: 'readonly' option is set` hoặc `E212: Can't open file for writing` | Không có quyền ghi. `:q!` rồi mở lại bằng `sudoedit file` nếu thật sự cần sửa |
| Mở file thấy `Found a swap file by the name ".app.conf.swp"` | Lần trước vim bị tắt ngang. Bấm `R` để khôi phục, hoặc `Q` để thoát. Xong việc thì xoá file `.swp` |
| Bấm nhầm `Ctrl+Z`, vim biến mất | vim chỉ bị tạm dừng. Gõ `fg` để quay lại |
| Bấm nhầm `q` + chữ, góc dưới hiện `recording @a` | Đang ghi macro. Bấm `q` lần nữa để dừng |

> 🔍 File `.swp` của vim cũng là **dấu vết điều tra**: nó chứa nội dung file đang sửa dở. Pentester hay tìm `.config.php.swp` bị bỏ quên trong thư mục web để đọc mật khẩu.

### 7. Chọn trình soạn thảo mặc định với `EDITOR`

Các lệnh như `crontab -e`, `sudoedit`, `git commit`, `visudo` mở trình soạn thảo theo biến môi trường `VISUAL` hoặc `EDITOR`. Biến môi trường sẽ học kỹ ở c2-b6, giờ chỉ cần biết cách đặt:

```bash
EDITOR=nano crontab -e                      # chỉ áp dụng cho lần chạy này
echo 'export EDITOR=nano' >> ~/.zshrc       # áp dụng lâu dài (Kali dùng zsh)
source ~/.zshrc                             # nạp lại cấu hình ngay
echo $EDITOR
```

Lần đầu chạy `crontab -e` mà chưa đặt `EDITOR`, Debian/Kali có thể hỏi `Select an editor`. Chọn số của `/bin/nano`. Muốn chọn lại thì chạy `select-editor`.

## 🧾 Bảng lệnh tóm tắt

| Việc | nano | vim |
|---|---|---|
| Mở file | `nano file` | `vim file` |
| Bắt đầu gõ | Gõ luôn | `i` |
| Lưu | `Ctrl+O`, `Enter` | `Esc`, `:w` |
| Thoát | `Ctrl+X` | `:q` |
| Thoát không lưu | `Ctrl+X`, `N` | `:q!` |
| Tìm | `Ctrl+W` | `/chữ`, `n` |
| Thay tất cả | `Ctrl+\`, `A` | `:%s/cu/moi/g` |
| Xoá dòng | `Ctrl+K` | `dd` |
| Hoàn tác | `Alt+U` | `u` |
| Số dòng | `nano -l` | `:set number` |
| Nhảy tới dòng | `Ctrl+_` | `:25` |

## ⚠️ Lỗi hay gặp

- **Gõ `:wq` nhưng chữ `:wq` lại hiện trong file**: bạn đang ở Insert. Bấm `Esc` trước.
- **Bấm `Ctrl+S` trong nano làm terminal đứng**: bấm `Ctrl+Q`. Lưu trong nano là `Ctrl+O`.
- **Sửa file hệ thống rồi lưu không được**: file thuộc root. Thoát ra, dùng `sudoedit /etc/...` hoặc `sudo nano`. Đừng mở cả vim bằng `sudo vim` khi không cần.
- **Dán đoạn code vào vim bị thụt lề lệch dần**: gõ `:set paste` trước khi dán, xong `:set nopaste`.
- **Dùng `nano` mà file bị thêm xuống dòng kiểu Windows (CRLF)**: xảy ra khi bạn sửa file trên Windows rồi chép sang. Kiểm tra bằng `file app.conf`, sửa bằng `sed -i 's/\r$//' app.conf`.

## ✅ Tự kiểm tra nhanh

1. Trong vim, bạn gõ `dd` nhưng thấy chữ `dd` hiện ra trong file. Vì sao?
   <details><summary>Đáp án</summary>Bạn đang ở chế độ Insert. Bấm <code>Esc</code> để về Normal, <code>u</code> để xoá chữ vừa gõ nếu cần, rồi mới gõ <code>dd</code>.</details>
2. Lệnh vim nào thay mọi chữ `0.0.0.0` thành `127.0.0.1` trong cả file?
   <details><summary>Đáp án</summary><code>:%s/0.0.0.0/127.0.0.1/g</code>. Cẩn thận hơn: <code>:%s/0\.0\.0\.0/127.0.0.1/g</code>, vì dấu <code>.</code> trong regex khớp mọi ký tự.</details>
3. Bạn sửa linh tinh trong vim và muốn bỏ hết, thoát ra. Gõ gì?
   <details><summary>Đáp án</summary><code>Esc</code> rồi <code>:q!</code> và <code>Enter</code>.</details>
4. Lưu file trong nano bằng phím gì?
   <details><summary>Đáp án</summary><code>Ctrl+O</code> rồi <code>Enter</code>. <code>Ctrl+X</code> là thoát.</details>
5. Vì sao cho user chạy `sudo vim` không giới hạn là nguy hiểm?
   <details><summary>Đáp án</summary>Từ trong vim có thể chạy lệnh shell (<code>:!bash</code>). Khi vim chạy bằng root thì shell mở ra cũng là root, tức là user đã leo thang đặc quyền. Nên cấp <code>sudoedit</code> thay vì <code>sudo vim</code>.</details>

## 🔗 Tham khảo thêm

- 🎓 Slide Security+ ở trung tâm: Lesson 14 – Quản lý thay đổi (sửa cấu hình có bản sao lưu, có thể quay lui)
- LabEx: *Linux+ › Edit Text with Vim and Nano*
- Gõ `vimtutor` trong terminal: bài học vim tương tác khoảng 30 phút, rất đáng làm.
- `man nano`, `:help` trong vim (`:q` để thoát trang help)
- GTFOBins, mục vim: <https://gtfobins.github.io/gtfobins/vim/>

---

➡️ **Tiếp theo:** làm [KALI-LAB/c1-b6/lab.md](../../KALI-LAB/c1-b6/lab.md) (trên Kali: `cd ~/learn-linux/c1-b6`)
