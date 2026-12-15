# Lab c2-kt · Kiểm tra tổng hợp Course 2

> 📖 Ôn tập trước khi làm: [bai-hoc.md](../../course-02-nguoi-dung-va-quyen/kiem-tra-tong-hop/bai-hoc.md) · Chạy lab trên Kali tại `~/learn-linux/c2-kt`

> Tình huống: bạn vừa tiếp nhận một **máy chủ dùng chung của nhóm phát triển `devteam`**. Người bàn giao đi vội, để lại vài bản sao "hiện vật": `/etc/passwd`, `/etc/group`, một bản sao `sudoers`, cây thư mục dự án và một script bảo trì chạy định kỳ bằng root. Nhiệm vụ của bạn: kiểm kê tài khoản, siết quyền file dự án, rà quyền `sudo`, và vá điểm yếu trong script định kỳ. Mọi dữ liệu là bản sao giả lập trong thư mục lab — không đụng tới hệ thống thật.

## Luật chơi

- Chỉ làm bài này **sau khi đã xong cả 6 bài** của Course 2.
- Thời gian gợi ý: **60–90 phút**.
- Lần đầu: **không mở lại bài học**, chỉ được tra `man` và `--help`.
- Đạt từ **80%** số câu là qua Course 2 (dòng cuối của `bash lab.sh check` sẽ báo).
- Mỗi mục ✗ có ghi **mã bài cần ôn** — sai câu nào thì biết đọc lại bài nào.
- Mỗi câu chỉ có **một gợi ý**. Mở gợi ý thì khi ghi Excel tự trừ bớt một chút điểm "tự tin".

## Chuẩn bị

```bash
cd ~/learn-linux/c2-kt
bash lab.sh setup
cd ~/lab/c2-kt
```

- Môi trường lab ở `~/lab/c2-kt`. Câu trả lời ghi vào `~/lab/c2-kt/answers/qN.txt`.
- Câu nào hỏi **danh sách** thì ghi **mỗi giá trị một dòng** (thứ tự không quan trọng).

## Nhiệm vụ

### Câu 1 · Đếm tài khoản đăng nhập được · `[c2-b1]`

Trong `passwd.sao-luu`, đếm số tài khoản có **shell đăng nhập thật** (`/bin/bash`, `/bin/sh` hoặc `/usr/bin/zsh`). Ghi **số** vào `answers/q1.txt`.

<details><summary>💡 Gợi ý</summary>Shell là trường cuối cùng. Lọc bằng <code>grep -E</code> với mẫu kết thúc dòng <code>$</code> rồi đếm bằng <code>wc -l</code>.</details>

### Câu 2 · Tài khoản UID 0 bất thường · `[c2-b1]`

`passwd.sao-luu` có **hai** tài khoản UID 0. Một là `root` hợp lệ. Ghi **tên** tài khoản UID 0 còn lại (kẻ khả nghi) vào `answers/q2.txt`.

<details><summary>💡 Gợi ý</summary>UID là trường thứ 3. <code>awk -F: '$3==0 {print $1}'</code>, bỏ <code>root</code> ra.</details>

### Câu 3 · Thành viên nhóm devteam · `[c2-b1]`

Trong `group.sao-luu`, liệt kê **các thành viên phụ** của nhóm `devteam` vào `answers/q3.txt` (mỗi tên một dòng).

<details><summary>💡 Gợi ý</summary>Lấy trường 4 của dòng bắt đầu bằng <code>devteam:</code>, đổi dấu phẩy thành xuống dòng: <code>... | tr ',' '\n'</code>.</details>

### Câu 4 · umask · `[c2-b2]`

Với `umask 027`, một **thư mục** mới tạo sẽ có quyền số là bao nhiêu? Ghi **số** vào `answers/q4.txt`.

<details><summary>💡 Gợi ý</summary>Thư mục mới = 777 − umask.</details>

### Câu 5 · Tìm khoá riêng bị lộ · `[c1-b5 + c2-b2]`

Trong cây thư mục `du-an/` có **một file chứa khoá riêng** (dòng `-----BEGIN ... PRIVATE KEY-----`). Tìm nó, rồi ghi **đường dẫn tương đối tính từ `du-an/`** (ví dụ `config/abc`) vào `answers/q5.txt`.

<details><summary>💡 Gợi ý</summary>Tìm file theo nội dung: <code>grep -rl 'PRIVATE KEY' du-an</code>. Bỏ phần đầu <code>du-an/</code> khỏi đường dẫn.</details>

### Câu 6 · Siết quyền file bí mật · `[c1-b5 + c2-b2]`

File khoá riêng ở Câu 5 đang để quyền lỏng. Đặt lại quyền cho nó sao cho **chỉ chủ** đọc/ghi (khoá riêng chuẩn).

<details><summary>💡 Gợi ý</summary>Khoá riêng nên để <code>600</code>: <code>chmod 600 du-an/&lt;đường-dẫn&gt;</code>.</details>

### Câu 7 · Binary SUID lạ · `[c2-b3]`

Trong `du-an/bin/` có vài file mang bit đặc biệt. File `baseline.txt` liệt kê những file SUID/SGID **được coi là bình thường**. Tìm file có SUID **hoặc** SGID mà **không** có trong baseline, ghi **tên** (basename) vào `answers/q7.txt`.

<details><summary>💡 Gợi ý</summary><code>find du-an/bin -perm /6000 -type f</code> liệt kê file SUID/SGID; đối chiếu với <code>baseline.txt</code>, file nào lạ chính là kẻ khả nghi.</details>

### Câu 8 · Chủ của binary lạ · `[c2-b1 + c2-b3]`

Mở bản chụp quyền `du-an/quyen-bin.txt`. Tìm **chủ sở hữu** (cột thứ 3) của chính binary lạ ở Câu 7, rồi xác nhận đó là **một tài khoản có thật trong `passwd.sao-luu`**. Ghi **tên chủ** vào `answers/q8.txt`.

<details><summary>💡 Gợi ý</summary>Dòng của file lạ trong <code>quyen-bin.txt</code> có chữ <code>s</code> trong chuỗi quyền. Cột thứ 3 là chủ. Kiểm tra lại tên đó trong <code>passwd.sao-luu</code>.</details>

### Câu 9 · Lệnh bị chiếm qua PATH · `[c2-b4 + c2-b6]`

Đọc `cron/bao-tri.sh` — script mà `root` chạy mỗi đêm (và `deploy` được phép chạy dưới quyền root qua sudo). Dòng `PATH=` của nó đặt một thư mục **ai cũng ghi được** lên **trước** thư mục hệ thống (xem `cron/quyen-path.txt`). Ghi **tên lệnh đầu tiên** mà script gọi **không kèm đường dẫn tuyệt đối** — tức lệnh dễ bị chiếm nhất — vào `answers/q9.txt`.

<details><summary>💡 Gợi ý</summary>Bỏ các dòng chú thích và dòng <code>PATH=</code>. Lệnh thực thi đầu tiên gọi trần (không có <code>/</code> ở đầu) là lệnh sẽ bị tra trong PATH — và thư mục ghi được đứng đầu PATH khiến nó bị chiếm.</details>

### Câu 10 · Rà sudoers quá rộng · `[c2-b4]`

Đọc `sudoers.sao-luu` (5 đoạn A–E). Ghi vào `answers/q10.txt` các **nhãn** (chữ cái) của những đoạn **quá rộng / nguy hiểm**, mỗi nhãn một dòng.

<details><summary>💡 Gợi ý</summary>Để ý: <code>NOPASSWD: ALL</code>, cho chạy trình xem file (<code>less</code>) dưới root (thoát ra shell được), và quy tắc cấp <code>(ALL:ALL) ALL</code>. Đoạn chỉ cho đúng một lệnh cụ thể thì thường an toàn.</details>

<!-- PHAN-B:BAT-DAU -->
## Phần B · Kiểm toán chính sách mật khẩu · `[c2-b5]`

> Người bàn giao còn để lại `shadow.sao-luu` — một bản sao `/etc/shadow` giả lập của máy chủ devteam (mọi hash do lab tự sinh, hoàn toàn hợp pháp để thực hành). Với vai một quản trị viên **rà soát chính sách mật khẩu**, bạn nhận diện thuật toán băm, tìm tài khoản bất ổn và chứng minh các mật khẩu yếu cần bắt đổi.

### Câu 11 · Thuật toán băm cũ/yếu · `[c2-b5]`

Nhìn **tiền tố** hash của từng dòng trong `shadow.sao-luu`. Một tài khoản vẫn dùng thuật toán **cũ và yếu** (tiền tố `$1$`). Ghi **tên tài khoản** đó vào `answers/q11.txt`.

<details><summary>💡 Gợi ý</summary><code>$1$</code> là MD5-crypt. Lọc dòng có hash bắt đầu bằng <code>$1$</code>: <code>awk -F: '$2 ~ /^\$1\$/ {print $1}'</code>.</details>

### Câu 12 · Tự dựng lại hash để so khớp · `[c2-b5]`

Tài khoản `devops` được đặt mật khẩu `DevOps2024` với **salt cố định** `labshadow`. Dùng `openssl` tạo lại đúng hash **SHA-512-crypt** đó và ghi **toàn bộ chuỗi hash** vào `answers/q12.txt`. (So nó với trường hash của `devops` trong `shadow.sao-luu` — phải trùng khít.)

<details><summary>💡 Gợi ý</summary><code>openssl passwd -6 -salt labshadow DevOps2024</code> — chép nguyên kết quả. Cùng salt + cùng mật khẩu luôn ra cùng hash.</details>

### Câu 13 · Tài khoản khoá / không mật khẩu · `[c2-b5]`

Liệt kê mọi tài khoản trong `shadow.sao-luu` **bị khoá** (trường hash là `!` hoặc `*`) **hoặc không có mật khẩu** (trường hash rỗng). Ghi **tên** (mỗi tên một dòng) vào `answers/q13.txt`.

<details><summary>💡 Gợi ý</summary>Trường hash là trường 2. Lọc khi nó bằng <code>""</code>, <code>!</code> hoặc <code>*</code>.</details>

### Câu 14 · Chứng minh mật khẩu yếu bằng John · `[c2-b5]`

`hash-yeu.txt` là tập `user:hash` trích từ hệ thống thử nghiệm. Dùng `john` với từ điển `tu-dien.txt` để bẻ, rồi ghi **các mật khẩu khôi phục được** vào `answers/q14.txt` (mỗi mật khẩu một dòng). Đây là bằng chứng để bắt các tài khoản đó đổi mật khẩu.

<details><summary>💡 Gợi ý</summary><code>john --wordlist=tu-dien.txt hash-yeu.txt</code> rồi <code>john --show hash-yeu.txt</code>. Kết quả dạng <code>user:matkhau:...</code> — lấy trường 2.</details>
<!-- PHAN-B:KET-THUC -->

## Chấm điểm

```bash
bash lab.sh check
```

Mục nào ✗ thì đọc mã bài cần ôn ở cuối dòng, sửa file trả lời rồi chấm lại, bao nhiêu lần cũng được.

> ℹ️ Vài câu cần công cụ chỉ có trên **Kali thật**: Câu 6 và Câu 7 phụ thuộc quyền file/bit SUID (Windows/WSL mô phỏng có thể không giữ đúng), Câu 14 cần `john`. Hãy làm bài này trên Kali để chấm đầy đủ.

## Dọn dẹp

```bash
bash lab.sh reset
```

## Sau khi xong

Ghi điểm vào dòng `c2-kt` trong Excel (`00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx`), kèm độ khó, tự tin, giờ thực tế và ghi chú.

- **Dưới 80%**: đọc lại các bài có nhãn ở những mục ✗, rồi chạy lại `bash lab.sh setup` và làm lại.
- **Đạt 80% trở lên**: mở Claude Code tại `D:\learn linux` và gõ `/danh-gia-course 2`.

🎭 Muốn thử sức thêm: [c2-th · Tình huống Course 2](../c2-th/lab.md), 3 sự cố chỉ có triệu chứng, bạn tự xoay xở.

➡️ Course tiếp theo: [Course 3 · Xử lý văn bản & phân tích log](../../course-03-xu-ly-van-ban-log/README.md).
