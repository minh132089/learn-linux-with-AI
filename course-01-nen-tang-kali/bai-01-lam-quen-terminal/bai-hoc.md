# Bài 1 · Làm quen Kali và terminal

> **Course 1: Nền tảng Kali & Terminal** · Mã bài: `c1-b1` · ⏱ ~1,5 giờ · Độ khó: ★☆☆☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Hiểu terminal, shell và prompt là gì, và đọc được dòng `┌──(kali㉿kali)-[~]`.
- Lấy được thông tin cơ bản của máy: user, hostname, kernel, phiên bản Kali.
- Tự tra cứu lệnh bằng `man`, `--help` và `whatis`, không cần Google.
- Dùng phím Tab, lịch sử lệnh và vài phím tắt để gõ nhanh hơn, ít sai hơn.

## 🛡️ Vì sao quan trọng với cybersecurity

Hầu hết công cụ bảo mật trên Kali (nmap, hydra, john, metasploit...) chạy trong terminal. Khi vào được một máy mục tiêu, thứ đầu tiên pentester làm là **trinh sát cục bộ**: mình là ai (`whoami`, `id`), máy tên gì, chạy kernel nào (`uname -a`), hệ điều hành gì (`/etc/os-release`). Phiên bản kernel cũ có thể dính lỗ hổng leo thang đặc quyền đã công bố. Người làm blue team cũng làm đúng các bước đó để kiểm tra máy của mình. Bài này là nền móng cho mọi bài sau.

## 📘 Lý thuyết

### 1. Terminal, shell và prompt

- **Terminal** là cửa sổ để bạn gõ lệnh (trên Kali là *QTerminal*).
- **Shell** là chương trình đọc lệnh bạn gõ và chạy chúng. Kali dùng **zsh** làm shell mặc định (từ bản 2020.4). Phần lớn lệnh trong giáo trình chạy giống hệt trên `bash`; các script lab đều chạy bằng `bash`.
- **Prompt** là dòng chờ lệnh:

```text
┌──(kali㉿kali)-[~/Desktop]
└─$
```

| Phần | Ý nghĩa |
|---|---|
| `kali` (trước ㉿) | Tên user đang đăng nhập |
| `kali` (sau ㉿) | Hostname, tức tên máy |
| `~/Desktop` | Thư mục hiện tại (`~` là thư mục home của bạn) |
| `$` | User thường. Nếu thấy `#` nghĩa là bạn **đang là root**, nên cẩn thận |

### 2. Cấu trúc một lệnh

```text
lệnh   [tuỳ chọn]   [đối số]
ls     -l -a        /etc
```

- Tuỳ chọn ngắn có một gạch và gộp được: `ls -la` giống `ls -l -a`.
- Tuỳ chọn dài có hai gạch: `ls --all`.
- Linux **phân biệt chữ hoa/thường**: `ls` khác `LS`, `file.txt` khác `File.txt`.

### 3. Lấy thông tin hệ thống

```bash
whoami                 # tên user hiện tại
id                     # UID, GID và các nhóm của bạn
hostname               # tên máy
uname -r               # phiên bản kernel, ví dụ 6.12.13-amd64
uname -a               # toàn bộ thông tin kernel
cat /etc/os-release    # tên và phiên bản hệ điều hành
echo $SHELL            # shell mặc định của bạn
uptime                 # máy đã chạy bao lâu
```

Output mẫu của `cat /etc/os-release` trên Kali:

```text
PRETTY_NAME="Kali GNU/Linux Rolling"
NAME="Kali GNU/Linux"
VERSION_ID="2025.4"
VERSION="2025.4"
ID=kali
```

> 💡 Kali là bản **rolling**: cập nhật liên tục chứ không theo bản lớn như Ubuntu. `VERSION_ID` cho biết bản snapshot bạn đang dùng.

### 4. Tự tra cứu lệnh

| Cách | Khi nào dùng |
|---|---|
| `man ls` | Đọc tài liệu đầy đủ. Bấm `/` để tìm, `n` để tới kết quả tiếp, `q` để thoát |
| `ls --help` | Xem nhanh danh sách tuỳ chọn |
| `whatis ls` | Một dòng mô tả lệnh làm gì |
| `apropos password` | Tìm lệnh liên quan tới một từ khoá |
| `type cd` | Cho biết lệnh là builtin của shell, alias hay file chương trình |
| `which -p ls` | Đường dẫn tới file chương trình của lệnh. Trên zsh, `which ls` sẽ báo *alias* vì Kali đặt sẵn `alias ls='ls --color=auto'` |

### 5. Gõ nhanh và an toàn

| Phím | Tác dụng |
|---|---|
| `Tab` | Tự hoàn thành tên lệnh/file. Bấm 2 lần để xem các lựa chọn |
| `↑` / `↓` | Gọi lại lệnh trước/sau |
| `Ctrl+R` | Tìm trong lịch sử lệnh (gõ vài chữ, bấm tiếp để lùi) |
| `Ctrl+C` | Dừng lệnh đang chạy |
| `Ctrl+L` | Xoá màn hình (giống `clear`) |
| `Ctrl+A` / `Ctrl+E` | Về đầu / cuối dòng |
| `history` | Xem các lệnh đã gõ |
| `!!` | Chạy lại lệnh vừa gõ (`sudo !!` rất hay dùng) |

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Tác dụng | Ví dụ |
|---|---|---|
| `whoami` | User hiện tại | `whoami` |
| `id` | UID/GID/nhóm | `id` |
| `hostname` | Tên máy | `hostname` |
| `uname` | Thông tin kernel | `uname -r` |
| `man` | Tài liệu lệnh | `man uname` |
| `type` / `which` | Lệnh nằm ở đâu, loại gì | `type -a ls` |
| `history` | Lịch sử lệnh | `history \| tail -5` |
| `clear` | Xoá màn hình | `clear` |

## ⚠️ Lỗi hay gặp

- **`command not found`**: gõ sai tên lệnh, hoặc công cụ chưa được cài. Kiểm tra chính tả trước, rồi thử `sudo apt install <tên-gói>`.
- **Gõ `Ctrl+S` làm terminal "đứng"**: đó là lệnh tạm dừng hiển thị. Bấm `Ctrl+Q` để chạy tiếp.
- **Không thoát được `man` hay `less`**: bấm `q`.
- **Dùng `sudo` cho mọi thứ**: chỉ dùng khi thật sự cần quyền root. Thói quen này về sau giúp bạn hiểu nguyên tắc *least privilege*.

## ✅ Tự kiểm tra nhanh

1. Prompt kết thúc bằng `#` nghĩa là gì?
   <details><summary>Đáp án</summary>Bạn đang là <b>root</b>, user có toàn quyền trên máy.</details>
2. Lệnh nào cho biết phiên bản kernel?
   <details><summary>Đáp án</summary><code>uname -r</code> (hoặc <code>uname -a</code> để xem đầy đủ).</details>
3. Trong `man`, làm sao tìm chữ `sort`?
   <details><summary>Đáp án</summary>Gõ <code>/sort</code> rồi Enter, bấm <code>n</code> để tới kết quả tiếp theo.</details>
4. Vì sao pentester quan tâm phiên bản kernel của máy mục tiêu?
   <details><summary>Đáp án</summary>Kernel cũ có thể dính lỗ hổng leo thang đặc quyền đã công bố (ví dụ Dirty Pipe, CVE-2022-0847).</details>

## 🔗 Tham khảo thêm

- 🎓 Slide Security+ ở trung tâm: Lesson 8 – Bề mặt tấn công Windows, Linux & macOS (kernel, phiên bản hệ thống)
- LabEx: *Meet Kali Linux*, *Your First Linux Lab*
- `man intro`, `man bash`
- Tài liệu Kali: <https://www.kali.org/docs/>

---

➡️ **Tiếp theo:** làm [KALI-LAB/c1-b1/lab.md](../../KALI-LAB/c1-b1/lab.md) (trên Kali: `cd ~/learn-linux/c1-b1`)
