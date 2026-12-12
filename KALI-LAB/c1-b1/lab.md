# Lab c1-b1 · Làm quen Kali và terminal

> 📖 Lý thuyết của bài: [bai-hoc.md](../../course-01-nen-tang-kali/bai-01-lam-quen-terminal/bai-hoc.md) · Chạy lab trên Kali tại `~/learn-linux/c1-b1`

> Tình huống: bạn vừa được giao một máy Kali mới cho đợt pentest. Trước khi làm gì khác, trưởng nhóm muốn bạn ghi lại "chứng minh thư" của máy và chứng tỏ bạn biết tự tra cứu lệnh.

## Chuẩn bị

Trên Kali, mở terminal rồi chạy:

```bash
cd ~/learn-linux/c1-b1
bash lab.sh setup
```

- Môi trường lab nằm ở `~/lab/c1-b1`.
- Mỗi câu trả lời ghi vào **một file** trong `~/lab/c1-b1/answers/`, ví dụ:

```bash
echo "câu trả lời" > ~/lab/c1-b1/answers/q1.txt
```

> ⚠️ Đừng mở `lab.sh` để xem đáp án, vì như vậy là tự lừa mình. Kẹt thì mở gợi ý từng bước.

## Nhiệm vụ

### Nhiệm vụ 1: Bạn là ai?

Ghi **tên user** bạn đang dùng vào `q1.txt`.

<details><summary>💡 Gợi ý</summary>Có một lệnh tên đúng như câu hỏi "who am I".</details>

### Nhiệm vụ 2: Kernel nào?

Ghi **phiên bản kernel** (chỉ chuỗi phiên bản, ví dụ `6.12.13-amd64`) vào `q2.txt`.

<details><summary>💡 Gợi ý 1</summary>Lệnh <code>uname</code>. Xem <code>uname --help</code> để chọn tuỳ chọn chỉ in <i>kernel release</i>.</details>
<details><summary>💡 Gợi ý 2</summary>Bạn có thể ghi thẳng output của lệnh vào file: <code>uname -r &gt; ~/lab/c1-b1/answers/q2.txt</code></details>

### Nhiệm vụ 3: Bản Kali nào?

Ghi giá trị **`VERSION_ID`** của hệ điều hành (ví dụ `2025.4`, không kèm dấu ngoặc kép) vào `q3.txt`.

<details><summary>💡 Gợi ý</summary>Thông tin hệ điều hành nằm trong file <code>/etc/os-release</code>. Dùng <code>cat</code> để đọc.</details>

### Nhiệm vụ 4: Shell mặc định

Ghi **tên** shell mặc định của bạn (chỉ tên, ví dụ `bash`, không ghi cả đường dẫn) vào `q4.txt`.

<details><summary>💡 Gợi ý</summary>Biến môi trường <code>$SHELL</code> chứa đường dẫn tới shell. Bạn chỉ cần phần cuối của đường dẫn.</details>

### Nhiệm vụ 5: Tự tra `man`

Dùng `man ls` để tìm tuỳ chọn giúp `ls` **sắp xếp theo thời gian sửa đổi, mới nhất trước**. Ghi tuỳ chọn đó (ví dụ `-x`) vào `q5.txt`.

<details><summary>💡 Gợi ý</summary>Trong <code>man ls</code>, gõ <code>/modification</code> rồi Enter, bấm <code>n</code> để tới kết quả tiếp.</details>

### Nhiệm vụ 6: Luyện phím Tab

Trong `~/lab/c1-b1/` có một thư mục với **tên rất dài**, bên trong có file `flag.txt`. Đọc nội dung flag (dạng `FLAG{...}`) và ghi vào `q6.txt`.

Thử thách: **không gõ hết tên thư mục**, chỉ gõ vài chữ đầu rồi bấm `Tab`.

<details><summary>💡 Gợi ý</summary><code>cat ~/lab/c1-b1/thu</code> rồi bấm <code>Tab</code>, gõ <code>/fl</code> và bấm <code>Tab</code> lần nữa.</details>

### Nhiệm vụ 7: Lệnh nằm ở đâu?

Ghi **đường dẫn đầy đủ** tới file chương trình của lệnh `ls` vào `q7.txt`.

<details><summary>💡 Gợi ý 1</summary>Thử <code>which ls</code>. Nếu nó trả lời <code>ls: aliased to ls --color=auto</code> thì <code>ls</code> đang là một <b>alias</b>, chưa phải đường dẫn file.</details>
<details><summary>💡 Gợi ý 2</summary>Trên zsh dùng <code>which -p ls</code> để bỏ qua alias và in đường dẫn file thật.</details>

## 🏆 Thử thách thêm (không chấm điểm)

1. Chạy `type cd` và `type ls`. Vì sao kết quả khác nhau?
2. Tạo alias `ll='ls -lah'` trong `~/.zshrc`, chạy `source ~/.zshrc` rồi thử `ll`.
3. Dùng `Ctrl+R` tìm lại lệnh `uname` bạn đã gõ.

## Chấm điểm

```bash
bash lab.sh check
```

Mục nào ✗ thì đọc gợi ý, sửa file câu trả lời rồi chấm lại, bao nhiêu lần cũng được.

## Dọn dẹp

```bash
bash lab.sh reset
```

## Sau khi xong

Trên máy Windows, mở `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx`, sheet **Bài học**, dòng `c1-b1`:

- Trạng thái: **✅ Xong**
- Điểm lab (%), Độ khó (1-5), Tự tin (1-5), Giờ thực tế
- **Chỗ vướng / ghi chú**: ghi thật lòng chỗ nào khó hiểu. AI dựa vào đây để đánh giá sau mỗi course.
