# Lab c2-b6 · Biến môi trường và PATH

> 📖 Lý thuyết của bài: [bai-hoc.md](../../course-02-nguoi-dung-va-quyen/bai-06-bien-moi-truong-path/bai-hoc.md) · Chạy lab trên Kali tại `~/learn-linux/c2-b6`

> Tình huống: bạn được mời audit một máy chủ nội bộ. Quản trị viên kể rằng có một script sao lưu chạy bằng root mỗi 5 phút và một dịch vụ nhận mật khẩu database qua biến môi trường. Nhiệm vụ của bạn: nắm vững biến môi trường, rồi tìm và vá hai điểm yếu đó.

## Chuẩn bị

Trên Kali, mở terminal rồi chạy:

```bash
cd ~/learn-linux/c2-b6
bash lab.sh setup
```

- Môi trường lab nằm ở `~/lab/c2-b6`. Vào đó trước: `cd ~/lab/c2-b6`
- Lab chạy nền một dịch vụ giả lập tên `lab-c2b6-worker` (chỉ ngủ chờ, không mở cổng mạng). `reset` sẽ tắt nó.
- Câu trả lời ghi vào `~/lab/c2-b6/answers/`, ví dụ:

```bash
echo "câu trả lời" > ~/lab/c2-b6/answers/q1.txt
```

- **Chạy `bash lab.sh check` trong cùng terminal** bạn đã làm NV1 → NV3, vì các thay đổi `export` chỉ sống trong terminal đó.

> ⚠️ Đừng mở `lab.sh` để xem đáp án, vì như vậy là tự lừa mình. Kẹt thì mở gợi ý từng bước.

## Nhiệm vụ

### Nhiệm vụ 1: PATH của bạn dài bao nhiêu?

Đếm xem biến `PATH` hiện tại của bạn có **bao nhiêu thư mục**. Ghi con số vào `q1.txt`.

<details><summary>💡 Gợi ý 1</summary>Các thư mục trong PATH cách nhau bằng dấu <code>:</code>. Lệnh <code>tr</code> đổi được một ký tự thành ký tự khác.</details>
<details><summary>💡 Gợi ý 2</summary><code>echo "$PATH" | tr ':' '\n'</code> in mỗi thư mục một dòng. Đếm dòng bằng <code>wc -l</code>.</details>

### Nhiệm vụ 2: Biến shell hay biến môi trường?

Script `kiem-tra-bien.sh` cần đọc biến `LAB_KEY` có giá trị bằng nội dung file `gia-tri.txt`.

1. Thử đặt biến **không** `export`: `LAB_KEY="$(cat gia-tri.txt)"`, rồi chạy `bash kiem-tra-bien.sh`. Script nói gì?
2. Sửa lại sao cho script thấy được biến, chạy lại tới khi script báo đúng.

<details><summary>💡 Gợi ý 1</summary><code>bash kiem-tra-bien.sh</code> chạy một tiến trình <b>con</b>. Tiến trình con chỉ nhận biến <b>môi trường</b>.</details>
<details><summary>💡 Gợi ý 2</summary><code>export LAB_KEY</code> rồi chạy lại. Hoặc đặt biến cho riêng lần chạy đó: <code>LAB_KEY="$(cat gia-tri.txt)" bash kiem-tra-bien.sh</code>.</details>

### Nhiệm vụ 3: Thêm công cụ của bạn vào PATH

Thư mục `~/lab/c2-b6/bin` có một lệnh tên `chao-lab`. Thêm thư mục này vào **cuối** PATH, rồi chạy lệnh bằng cách **chỉ gõ tên**: `chao-lab`. Lệnh phải chào bạn.

<details><summary>💡 Gợi ý 1</summary>Giữ PATH cũ và nối thêm: <code>export PATH="$PATH:..."</code>. Đừng ghi <code>export PATH=...</code> không có <code>$PATH</code>, kẻo mất hết lệnh.</details>
<details><summary>💡 Gợi ý 2</summary><code>export PATH="$PATH:$HOME/lab/c2-b6/bin"</code>, kiểm tra bằng <code>command -v chao-lab</code>, rồi gõ <code>chao-lab</code>. Trên zsh nếu báo không thấy, gõ <code>rehash</code>.</details>

### Nhiệm vụ 4: Script sao lưu có PATH nguy hiểm

Đọc `sao-luu.sh` (giả lập script root chạy qua cron). Trong dòng `PATH=` của nó có một thư mục **ai cũng ghi được**. Ghi **tên thư mục** đó (chỉ tên cuối, ví dụ `abc`) vào `q4.txt`.

<details><summary>💡 Gợi ý 1</summary><code>grep '^PATH=' sao-luu.sh | cut -d= -f2 | tr ':' '\n'</code> liệt kê từng thư mục.</details>
<details><summary>💡 Gợi ý 2</summary><code>ls -ld</code> từng thư mục và tìm quyền <code>drwxrwxrwx</code>, hoặc dùng <code>find ... -maxdepth 0 -perm -0002</code> như bài c1-b5.</details>

### Nhiệm vụ 5: Lệnh nào bị giả mạo?

Trong thư mục ở NV4, kẻ tấn công đã đặt sẵn một file **trùng tên với một lệnh mà `sao-luu.sh` gọi**. Ghi tên lệnh bị giả mạo vào `q5.txt`.

Chạy thử `bash sao-luu.sh`, rồi `cat .bi-chiem-quyen`. Bạn vừa thấy tận mắt PATH hijacking: script tưởng mình chạy lệnh thật nhưng chạy file của kẻ tấn công. Nếu đây là cron của root thì file đó chạy bằng root.

<details><summary>💡 Gợi ý</summary><code>ls -l</code> thư mục đó. File nào có quyền <code>x</code> và tên xuất hiện trong <code>sao-luu.sh</code>? <code>cat</code> nó ra xem (file vô hại).</details>

### Nhiệm vụ 6: Vá script

Sửa `sao-luu.sh` (bằng nano hoặc vim) để script **vẫn sao lưu được** nhưng **lệnh giả mạo không thể chạy nữa**.

Yêu cầu:

- Dòng `PATH=` chỉ còn thư mục hệ thống, ví dụ `PATH=/usr/sbin:/usr/bin:/sbin:/bin`. Hoặc gọi lệnh bằng đường dẫn tuyệt đối.
- **Đừng xoá** file giả mạo trong thư mục chia sẻ. Đó là bằng chứng, và xoá nó không sửa được gốc rễ (ngày mai kẻ tấn công lại đặt file khác).

Kiểm tra: `rm -f .bi-chiem-quyen; bash sao-luu.sh; ls -la .bi-chiem-quyen backup/`. Không được có `.bi-chiem-quyen`, phải có `backup/web.tgz`.

<details><summary>💡 Gợi ý</summary>Chỉ cần sửa đúng một dòng <code>PATH=</code>. Tìm đường dẫn thật của lệnh bằng <code>command -v tar</code> (sau khi đã bỏ <code>~/lab/c2-b6/bin</code> ra cũng được, lệnh này chỉ đọc PATH của <b>bạn</b>).</details>

### Nhiệm vụ 7: Bí mật trong /proc

Dịch vụ `lab-c2b6-worker` nhận mật khẩu database qua biến môi trường `DB_PASSWORD`. Nhìn `ps` thì không thấy mật khẩu, nhưng môi trường của tiến trình vẫn đọc được. Tìm mật khẩu và ghi vào `q7.txt`.

<details><summary>💡 Gợi ý 1</summary>Tìm PID: <code>pgrep -f lab-c2b6-worker</code> hoặc <code>ps aux | grep lab-c2b6</code>.</details>
<details><summary>💡 Gợi ý 2</summary>Môi trường nằm ở <code>/proc/&lt;PID&gt;/environ</code>, các biến cách nhau bằng ký tự NUL. Dùng <code>tr '\0' '\n' &lt; /proc/&lt;PID&gt;/environ</code> rồi <code>grep</code>.</details>

## 🏆 Thử thách thêm (không chấm điểm)

1. `ls -l /proc/<PID>/environ` của worker. Ai đọc được file này? Thử `sudo cat /proc/1/environ | tr '\0' '\n'` xem tiến trình số 1 có gì.
2. Đặt `PATH` lâu dài: thêm `export PATH="$PATH:$HOME/tools"` vào `~/.zshrc`, mở terminal mới, kiểm tra.
3. Gõ ` export TEST_SECRET=abc` (có **dấu cách ở đầu**) rồi `history | tail -3`. Lệnh có vào history không? Đọc `man zshoptions`, mục `HIST_IGNORE_SPACE`.
4. Viết vòng lặp in mọi thư mục trong PATH của bạn mà user hiện tại ghi được (xem mục 5 trong bài học). Có thư mục nào đáng lo không?

## Chấm điểm

```bash
bash lab.sh check
```

Mục nào ✗ thì đọc gợi ý, sửa file câu trả lời rồi chấm lại, bao nhiêu lần cũng được. Khi chấm NV6, lab sẽ tự chạy thử `sao-luu.sh` một lần trong môi trường sạch.

## Dọn dẹp

```bash
bash lab.sh reset
```

`reset` tắt dịch vụ `lab-c2b6-worker` và xoá `~/lab/c2-b6`. Thay đổi `PATH` của NV3 chỉ sống trong terminal hiện tại, đóng terminal là hết. Nếu bạn đã thêm vào `~/.zshrc` ở Thử thách 2 thì tự xoá dòng đó khi không cần nữa.

## Sau khi xong

Trên máy Windows, mở `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx`, sheet **Bài học**, dòng `c2-b6`:

- Trạng thái: **✅ Xong**
- Điểm lab (%), Độ khó (1-5), Tự tin (1-5), Giờ thực tế
- **Chỗ vướng / ghi chú**: ghi thật lòng chỗ nào khó hiểu. AI dựa vào đây để đánh giá sau mỗi course.

🎉 Đây là bài học cuối của Course 2. Tiếp theo, làm [🧪 bài kiểm tra tổng hợp Course 2](../c2-kt/lab.md) (đạt từ 80% là qua), ghi điểm vào Excel, rồi mở Claude Code tại `D:\learn linux` và gõ `/danh-gia-course 2`.
