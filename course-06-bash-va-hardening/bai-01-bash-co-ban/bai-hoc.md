# Bài 1 · Bash cơ bản: biến, điều kiện, tham số

> **Course 6: Bash scripting & hardening** · Mã bài: `c6-b1` · ⏱ ~2 giờ · Độ khó: ★★☆☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Viết, cấp quyền và chạy được một script Bash hoàn chỉnh.
- Dùng biến, ngoặc kép, thay thế lệnh `$(...)` và tham số dòng lệnh `$1`, `$#`, `$@`.
- Hiểu **mã thoát** (exit code) và dùng nó để báo kết quả cho người/script khác.
- Rẽ nhánh bằng `if` / `[[ ... ]]` / `case` để xử lý đúng từng tình huống.

## 🛡️ Vì sao quan trọng với cybersecurity

Người làm bảo mật lặp lại rất nhiều thao tác: kiểm tra quyền file, gom log, chạy công cụ với cùng bộ tham số. Script Bash biến chuỗi thao tác đó thành **một lệnh**, chạy giống hệt nhau mọi lần, không quên bước nào. Khi vào một máy mục tiêu, nhiều khi bạn không có Python hay công cụ quen thuộc, chỉ có Bash. Biết viết Bash là biết "sống bằng những gì máy có sẵn" (*living off the land*).

Ngoài ra, lỗi quoting trong script là nguồn gốc của nhiều sự cố thật: một biến rỗng không được đặt trong ngoặc kép có thể biến `rm -rf "$DIR/"*` thành xoá nhầm cả hệ thống. Viết script cẩn thận cũng là một kỹ năng bảo mật.

## 📘 Lý thuyết

### 1. Script đầu tiên

```bash
#!/usr/bin/env bash
# chao.sh: ví dụ script đầu tiên
TEN="${1:-bạn}"
echo "Xin chào, $TEN! Hôm nay là $(date +%d/%m/%Y)."
```

- Dòng 1 là **shebang** `#!`: cho hệ thống biết dùng chương trình nào để chạy file. `#!/usr/bin/env bash` tìm `bash` trong `PATH`, chạy được trên nhiều máy.
- Dòng bắt đầu bằng `#` (trừ shebang) là chú thích.

Chạy script có hai cách:

```bash
bash chao.sh Kali          # gọi bash trực tiếp, không cần quyền thực thi
chmod +x chao.sh           # cấp quyền thực thi một lần
./chao.sh Kali             # chạy như một chương trình (đọc shebang)
```

```text
Xin chào, Kali! Hôm nay là 12/12/2026.
```

> 💡 Phải có `./` vì thư mục hiện tại không nằm trong `PATH`. Đây cũng là một biện pháp an toàn: kẻ xấu không thể đặt file tên `ls` trong thư mục của bạn để lừa bạn chạy.

### 2. Biến và ngoặc kép

```bash
MUC_TIEU="10.10.14.5"        # KHÔNG có dấu cách quanh dấu =
CONG=4444
echo "Lắng nghe tại $MUC_TIEU:$CONG"
echo 'Lắng nghe tại $MUC_TIEU'     # ngoặc đơn: in nguyên văn, không thay biến
HOM_NAY="$(date +%F)"              # lưu output của một lệnh vào biến
TONG=$(( CONG + 1 ))               # tính toán số nguyên
```

| Cách viết | Kết quả |
|---|---|
| `"$BIEN"` | Thay giá trị biến, **giữ nguyên** dấu cách. Nên dùng gần như mọi lúc |
| `'$BIEN'` | In nguyên văn chuỗi `$BIEN` |
| `$BIEN` (trần) | Thay giá trị rồi **tách theo dấu cách**. Dễ gây lỗi với tên file có dấu cách |
| `${BIEN:-mặc định}` | Dùng giá trị mặc định nếu biến rỗng |

### 3. Tham số dòng lệnh

| Biến | Ý nghĩa | Với `./scan.sh 10.0.0.1 80` |
|---|---|---|
| `$0` | Tên script | `./scan.sh` |
| `$1`, `$2`... | Tham số thứ 1, 2... | `10.0.0.1`, `80` |
| `$#` | Số tham số | `2` |
| `"$@"` | Tất cả tham số, mỗi cái giữ nguyên | `"10.0.0.1" "80"` |
| `$?` | Mã thoát của lệnh **vừa chạy** | `0` nếu thành công |

Đọc dữ liệu từ bàn phím:

```bash
read -r -p "Nhập IP mục tiêu: " IP
echo "Bạn nhập: $IP"
```

### 4. Mã thoát (exit code)

Mọi lệnh khi kết thúc đều trả về một số: **0 là thành công**, khác 0 là có lỗi.

```bash
ls /etc/passwd ; echo $?        # 0
ls /khong-co   ; echo $?        # 2 (ls báo "không truy cập được")
```

Trong script, dùng `exit N` để trả mã thoát của riêng bạn. Script khác (hoặc cron, CI) dựa vào mã này để biết kết quả, nên hãy chọn mã có ý nghĩa và ghi chú lại.

Toán tử `&&` và `||` dựa trên mã thoát:

```bash
ping -c1 -W1 127.0.0.1 >/dev/null && echo "Sống" || echo "Không phản hồi"
```

### 5. Điều kiện với `if` và `[[ ... ]]`

```bash
if [[ ! -e "$1" ]]; then
  echo "Không tồn tại"
  exit 1
elif [[ -d "$1" ]]; then
  echo "Là thư mục"
else
  echo "Là file, quyền: $(stat -c '%a' "$1")"
fi
```

| Phép thử | Đúng khi |
|---|---|
| `-e PATH` | Đường dẫn tồn tại |
| `-f PATH` / `-d PATH` | Là file thường / là thư mục |
| `-r` / `-w` / `-x PATH` | Đọc / ghi / thực thi được |
| `-s PATH` | File tồn tại và không rỗng |
| `-z "$S"` / `-n "$S"` | Chuỗi rỗng / không rỗng |
| `"$A" == "$B"` | Hai chuỗi bằng nhau |
| `"$S" =~ ^[0-9]+$` | Chuỗi khớp biểu thức chính quy |
| `$A -eq $B`, `-ne`, `-lt`, `-le`, `-gt`, `-ge` | So sánh **số** |

> 💡 Luôn dùng `[[ ... ]]` thay cho `[ ... ]` trong Bash: an toàn hơn với biến rỗng và hỗ trợ `=~`. Nhớ có **dấu cách** sau `[[` và trước `]]`.

### 6. Rẽ nhánh với `case`

```bash
case "$1" in
  start)        echo "Khởi động" ;;
  stop)         echo "Dừng" ;;
  -h|--help)    echo "Cách dùng: $0 {start|stop}" ;;
  *)            echo "Lệnh không hợp lệ: $1" >&2; exit 3 ;;
esac
```

`>&2` in thông báo ra **stderr** (luồng lỗi), để không lẫn vào kết quả chính.

### 7. Thói quen tốt

- `set -u` báo lỗi khi dùng biến chưa đặt; `set -e` dừng ngay khi một lệnh lỗi. Dùng có cân nhắc vì `set -e` có nhiều ngoại lệ khó đoán.
- Cài `shellcheck` (`sudo apt install shellcheck`) rồi chạy `shellcheck script.sh`: công cụ chỉ ra lỗi quoting và lỗi logic phổ biến.

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Tác dụng | Ví dụ |
|---|---|---|
| `#!/usr/bin/env bash` | Shebang, dòng đầu script | |
| `chmod +x` | Cấp quyền thực thi | `chmod +x scan.sh` |
| `$(...)` | Lấy output của lệnh | `NOW="$(date +%F)"` |
| `$(( ))` | Tính số nguyên | `echo $(( 6 * 7 ))` |
| `read -r -p` | Đọc dữ liệu nhập | `read -r -p "IP: " IP` |
| `exit N` | Thoát với mã N | `exit 1` |
| `[[ ... ]]` | Phép thử điều kiện | `[[ -f "$1" ]]` |
| `case ... esac` | Rẽ nhiều nhánh | `case "$1" in ...` |
| `stat -c '%a'` | Quyền file dạng số | `stat -c '%a' /etc/shadow` |
| `shellcheck` | Kiểm tra lỗi script | `shellcheck scan.sh` |

## ⚠️ Lỗi hay gặp

- **`TEN = kali` báo `TEN: command not found`**: gán biến không được có dấu cách quanh `=`.
- **`/usr/bin/env: 'bash\r': No such file or directory`**: file được soạn trên Windows nên có ký tự xuống dòng CRLF. Sửa bằng `sed -i 's/\r$//' script.sh` (hoặc `dos2unix script.sh`).
- **`Permission denied` khi chạy `./script.sh`**: chưa `chmod +x`. Hoặc chạy bằng `bash script.sh`.
- **`unary operator expected`**: viết `[ $x == 1 ]` khi `$x` rỗng. Dùng `[[ "$x" == 1 ]]`.
- **Script hỏng với tên file có dấu cách**: quên ngoặc kép, viết `$1` thay vì `"$1"`.
- **Shebang không có tác dụng**: dòng `#!` phải là dòng **đầu tiên**, không có khoảng trắng hay dòng trống phía trước.

## ✅ Tự kiểm tra nhanh

1. `echo '$HOME'` và `echo "$HOME"` khác nhau thế nào?
   <details><summary>Đáp án</summary>Ngoặc đơn in nguyên văn chữ <code>$HOME</code>; ngoặc kép thay bằng đường dẫn thư mục home, ví dụ <code>/home/kali</code>.</details>
2. Chạy `./scan.sh a "b c" d` thì `$#` bằng mấy?
   <details><summary>Đáp án</summary><b>3</b>: <code>a</code>, <code>b c</code> (nhờ ngoặc kép nên là một tham số) và <code>d</code>.</details>
3. Mã thoát 0 nghĩa là gì?
   <details><summary>Đáp án</summary>Lệnh chạy <b>thành công</b>. Mọi giá trị khác 0 đều báo một loại lỗi.</details>
4. Vì sao nên đặt `"$1"` trong ngoặc kép?
   <details><summary>Đáp án</summary>Để giá trị có dấu cách (ví dụ <code>bao cao.txt</code>) vẫn được coi là một đối số duy nhất, không bị tách thành hai.</details>

## 🔗 Tham khảo thêm

- 🎓 Slide Security+ ở trung tâm: Lesson 14 – Automation (tự động hoá việc lặp lại)
- LabEx: *Shell for Beginners*
- `man bash` (mục *CONDITIONAL EXPRESSIONS*, *Special Parameters*)
- ShellCheck: <https://www.shellcheck.net/>

---

➡️ **Tiếp theo:** làm [KALI-LAB/c6-b1/lab.md](../../KALI-LAB/c6-b1/lab.md) (trên Kali: `cd ~/learn-linux/c6-b1`)
