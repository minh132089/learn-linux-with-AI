# Bài 6 · Biến môi trường và PATH

> **Course 2: Người dùng, quyền & kiểm soát truy cập** · Mã bài: `c2-b6` · ⏱ ~2 giờ · Độ khó: ★★★☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Phân biệt **biến shell** và **biến môi trường**, dùng được `env`, `printenv`, `export`, `unset`.
- Hiểu `PATH` quyết định lệnh nào được chạy khi bạn gõ một cái tên, và sửa `PATH` an toàn.
- Biết các file cấu hình shell (`~/.zshrc`, `~/.bashrc`, `~/.profile`) được đọc lúc nào.
- **Nhận diện và phòng thủ** PATH hijacking trong script chạy bằng quyền cao.
- Biết bí mật để trong biến môi trường có thể bị đọc qua `/proc/<pid>/environ`, history và log.

## 🛡️ Vì sao quan trọng với cybersecurity

Biến môi trường là nơi chương trình nhận cấu hình, và cũng là nơi hay **lộ bí mật**: mật khẩu database, token API, khoá cloud (`AWS_SECRET_ACCESS_KEY`) thường được truyền qua biến môi trường. Khi điều tra một máy, cả pentester và blue team đều chạy `env` và đọc `/proc/*/environ` để xem có gì bị lộ.

`PATH` là một trong những điểm yếu kinh điển của leo thang đặc quyền: nếu một script chạy bằng root gọi `tar` thay vì `/usr/bin/tar`, và `PATH` của nó có một thư mục mà user thường ghi được, kẻ tấn công chỉ cần đặt một file tên `tar` vào đó. Bài này dạy bạn **nhận ra** lỗi đó và **sửa** nó.

## 📘 Lý thuyết

### 1. Biến shell và biến môi trường

```bash
TEN=kali              # tạo biến shell (KHÔNG có dấu cách quanh dấu =)
echo "$TEN"           # đọc biến: thêm $ phía trước
bash -c 'echo "$TEN"' # chương trình con KHÔNG thấy biến shell → in dòng trống
export TEN            # biến thành biến môi trường
bash -c 'echo "$TEN"' # giờ chương trình con thấy: kali
unset TEN             # xoá biến
```

| Loại | Ai thấy | Tạo bằng |
|---|---|---|
| Biến shell | Chỉ shell hiện tại | `TEN=giatri` |
| Biến môi trường | Shell hiện tại **và mọi chương trình nó chạy** | `export TEN=giatri` |
| Biến cho một lệnh | Chỉ lệnh đó, chỉ lần đó | `TEN=giatri lenh` |

Mỗi tiến trình có **bản sao riêng** của môi trường, nhận từ tiến trình cha lúc khởi động. Con sửa biến không ảnh hưởng cha. Đó là lý do chạy `bash script.sh` có `export X=1` bên trong xong thì shell của bạn vẫn không có `X`. Muốn script đổi biến của shell hiện tại thì dùng `source script.sh`.

### 2. Xem biến môi trường

```bash
env                     # liệt kê mọi biến môi trường
printenv HOME           # in một biến
echo "$USER $HOME $SHELL $PWD"
env | grep -i -E 'pass|token|secret|key'   # săn bí mật nhanh
```

| Biến | Ý nghĩa |
|---|---|
| `HOME` | Thư mục home |
| `USER` | Tên user |
| `SHELL` | Shell đăng nhập |
| `PWD` | Thư mục hiện tại |
| `PATH` | Danh sách thư mục tìm lệnh |
| `EDITOR` | Trình soạn thảo mặc định (c1-b6) |
| `LANG` | Ngôn ngữ, bảng mã |
| `HISTFILE` | File lưu lịch sử lệnh (`~/.zsh_history`) |

### 3. PATH hoạt động thế nào

```bash
echo "$PATH"
# /usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
echo "$PATH" | tr ':' '\n'      # mỗi thư mục một dòng
```

Khi bạn gõ `ls`, shell lần lượt tìm file `ls` **trong từng thư mục của PATH, từ trái sang phải**, và chạy file đầu tiên tìm được. Nếu gõ có dấu `/` (ví dụ `./tool.sh` hay `/usr/bin/ls`) thì shell chạy đúng file đó, không tra PATH.

```bash
type -a ls             # mọi chỗ có lệnh ls, theo thứ tự ưu tiên
command -v nmap        # đường dẫn lệnh sẽ được chạy
```

Thêm thư mục vào PATH:

```bash
export PATH="$HOME/tools:$PATH"   # đặt TRƯỚC: ưu tiên công cụ của bạn
export PATH="$PATH:$HOME/tools"   # đặt SAU: an toàn hơn, không che lệnh hệ thống
hash -r                           # bash: quên đường dẫn đã nhớ (zsh: rehash)
```

> ⚠️ Đừng bao giờ thêm `.` (thư mục hiện tại) hoặc để trống một phần tử (`::`, `:` ở đầu/cuối) trong PATH. Phần tử rỗng cũng có nghĩa là thư mục hiện tại. Khi đó chỉ cần `cd` vào một thư mục có file độc tên `ls` là bạn tự chạy nó.

### 4. File cấu hình shell: biến sống lâu dài

`export` chỉ có tác dụng trong terminal hiện tại. Muốn giữ lâu dài thì ghi vào file cấu hình:

| File | Khi nào được đọc |
|---|---|
| `~/.zshrc` | Mỗi lần mở terminal zsh (Kali mặc định) |
| `~/.bashrc` | Mỗi lần mở terminal bash |
| `~/.profile`, `~/.zprofile` | Khi đăng nhập (login shell) |
| `/etc/environment`, `/etc/profile` | Cho mọi user (cần root để sửa) |

```bash
echo 'export PATH="$PATH:$HOME/tools"' >> ~/.zshrc
source ~/.zshrc
```

> 🔍 Các file này cũng là chỗ kẻ tấn công cài **persistence**: thêm một dòng vào `~/.bashrc` thì mỗi lần nạn nhân mở terminal, lệnh độc lại chạy (MITRE ATT&CK T1546.004). Khi điều tra, hãy đọc các file này.

### 5. Góc bảo mật 1: PATH hijacking

Giả sử root chạy định kỳ script sau (qua cron):

```bash
#!/bin/bash
PATH=/opt/shared:/usr/bin:/bin     # /opt/shared ai cũng ghi được (777)
tar czf /backup/web.tgz /var/www   # gọi "tar" không có đường dẫn đầy đủ
```

Vì `/opt/shared` đứng trước và ai cũng ghi được, một user thường đặt file `/opt/shared/tar` thì lần chạy sau **root sẽ chạy file đó**. Đây là PATH hijacking.

**Cách nhận diện:**

```bash
# 1. Script chạy bằng quyền cao (cron của root, SUID, sudo) có gọi lệnh không kèm đường dẫn?
grep -nE '^[^#]*\b(tar|cp|cat|ps|service)\b' script.sh
# 2. Trong PATH của nó có thư mục nào ai cũng ghi được, có ".", hay phần tử rỗng?
echo "$PATH" | tr ':' '\n' | while read -r d; do
  [ -z "$d" ] && echo "PHẦN TỬ RỖNG (= thư mục hiện tại)"
  [ -d "$d" ] && [ -w "$d" ] && echo "GHI ĐƯỢC: $d"
done
find / -xdev -type d -perm -0002 ! -perm -1000 2>/dev/null   # thư mục 777 không có sticky bit
```

**Cách phòng thủ:**

- Đầu script chạy bằng quyền cao, đặt **PATH cố định chỉ gồm thư mục hệ thống**: `PATH=/usr/sbin:/usr/bin:/sbin:/bin`.
- Hoặc gọi lệnh bằng **đường dẫn tuyệt đối**: `/usr/bin/tar`.
- Không để thư mục ghi được cho mọi người nằm trong PATH của root.
- `sudo` đã tự làm việc này nhờ dòng `Defaults secure_path=...` trong `/etc/sudoers`. Đừng xoá nó.

### 6. Góc bảo mật 2: bí mật lộ qua biến môi trường

Môi trường của mỗi tiến trình nằm trong file `/proc/<pid>/environ`, các biến cách nhau bằng ký tự NUL (`\0`):

```bash
pgrep -f ten-chuong-trinh              # tìm PID
tr '\0' '\n' < /proc/1234/environ      # đọc môi trường của PID 1234
ls -l /proc/1234/environ               # -r-------- : chỉ chủ tiến trình (và root) đọc được
```

Tức là: user khác không đọc được, nhưng **root, hoặc bất kỳ ai chiếm được tài khoản chạy dịch vụ**, thì đọc được hết. Bí mật trong biến môi trường còn lộ qua các đường:

- `history`: gõ `export DB_PASSWORD=...` thì mật khẩu nằm luôn trong `~/.zsh_history`.
- File `.env`, `~/.zshrc` bị commit lên git hoặc để quyền 644.
- Trang lỗi/debug của ứng dụng web in ra toàn bộ biến môi trường.
- Tiến trình con thừa hưởng biến, rồi ghi log hoặc gửi đi.

**Phòng thủ:** đọc bí mật từ file quyền `600` hoặc trình quản lý bí mật, `unset` biến ngay khi dùng xong, gõ lệnh có bí mật với **dấu cách ở đầu** để không vào history (bash cần `HISTCONTROL=ignorespace`, zsh cần `setopt HIST_IGNORE_SPACE`).

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Tác dụng | Ví dụ |
|---|---|---|
| `env` / `printenv` | Xem biến môi trường | `printenv PATH` |
| `export` | Đưa biến vào môi trường | `export EDITOR=nano` |
| `unset` | Xoá biến | `unset DB_PASSWORD` |
| `VAR=x lệnh` | Đặt biến cho riêng một lệnh | `LANG=C ls` |
| `source` | Chạy file trong shell hiện tại | `source ~/.zshrc` |
| `type -a` / `command -v` | Lệnh sẽ chạy là file nào | `type -a python3` |
| `tr ':' '\n'` | Tách PATH thành từng dòng | `echo $PATH \| tr ':' '\n'` |
| `/proc/<pid>/environ` | Môi trường của một tiến trình | `tr '\0' '\n' < /proc/$$/environ` |

## ⚠️ Lỗi hay gặp

- **`TEN = kali` báo `command not found`**: không được có dấu cách quanh `=`.
- **Ghi `export PATH=~/tools` làm mất hết lệnh**: bạn đã **thay** PATH thay vì **thêm**. Luôn giữ `$PATH` cũ: `export PATH="$PATH:$HOME/tools"`. Lỡ rồi thì đóng terminal mở lại, hoặc gõ `export PATH=/usr/local/bin:/usr/bin:/bin`.
- **Sửa `~/.zshrc` xong không thấy tác dụng**: phải `source ~/.zshrc` hoặc mở terminal mới.
- **Dùng `>` thay vì `>>` khi thêm vào `~/.zshrc`**: ghi đè mất cả file cấu hình.
- **Thêm thư mục vào PATH rồi gõ tên lệnh vẫn `command not found`**: file chưa có quyền chạy (`chmod +x`), hoặc shell còn nhớ đường dẫn cũ (`hash -r` / `rehash`).

## ✅ Tự kiểm tra nhanh

1. Vì sao `TEN=kali` rồi `bash -c 'echo $TEN'` lại in ra dòng trống?
   <details><summary>Đáp án</summary>Đó là biến shell, chưa <code>export</code>, nên chương trình con (<code>bash -c</code>) không nhận được.</details>
2. PATH là `/home/kali/bin:/usr/bin`, cả hai thư mục đều có file `ls`. Gõ `ls` thì chạy file nào?
   <details><summary>Đáp án</summary><code>/home/kali/bin/ls</code>, vì shell tìm từ trái sang phải và dừng ở chỗ đầu tiên.</details>
3. PATH `/usr/bin::/bin` có gì nguy hiểm?
   <details><summary>Đáp án</summary>Phần tử rỗng giữa hai dấu <code>:</code> nghĩa là thư mục hiện tại. Shell sẽ tìm lệnh trong thư mục bạn đang đứng.</details>
4. Hai cách sửa một script cron của root đang gọi `tar` không kèm đường dẫn?
   <details><summary>Đáp án</summary>Đặt <code>PATH=/usr/sbin:/usr/bin:/sbin:/bin</code> ở đầu script, hoặc gọi <code>/usr/bin/tar</code> bằng đường dẫn tuyệt đối.</details>
5. User thường có đọc được `/proc/<pid>/environ` của tiến trình do root chạy không?
   <details><summary>Đáp án</summary>Không, file đó chỉ chủ tiến trình và root đọc được. Nhưng ai chiếm được root hoặc tài khoản chạy dịch vụ thì đọc được toàn bộ bí mật trong đó.</details>

## 🔗 Tham khảo thêm

- 🎓 Slide Security+ ở trung tâm: Lesson 8 – Misconfiguration Vulnerability; Lesson 13 – Privilege Escalation
- LabEx: *Linux for Noobs › Environment Variables in Linux*; *DevSecOps › Safe Script PATH, Process Env Secret*; *CTF › Environment Variable Leak*
- `man 7 environ`, `man bash` (mục *ENVIRONMENT*), `man 5 proc` (mục */proc/pid/environ*)
- MITRE ATT&CK T1574.007 (Path Interception by PATH Environment Variable): <https://attack.mitre.org/techniques/T1574/007/>

---

➡️ **Tiếp theo:** làm [KALI-LAB/c2-b6/lab.md](../../KALI-LAB/c2-b6/lab.md) (trên Kali: `cd ~/learn-linux/c2-b6`)
