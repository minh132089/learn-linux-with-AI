# Lab c7-b6 · Dự án: ứng phó sự cố trên máy Linux

> 📖 Lý thuyết của bài: [bai-hoc.md](../../course-07-phong-thu-linux-security-plus/bai-06-du-an-ung-pho-su-co/bai-hoc.md) · Chạy lab trên Kali tại `~/learn-linux/c7-b6`

> Tình huống: 8 giờ sáng 11/12, quản trị viên `lan` của máy chủ web `srv-web02` thấy file `error.log` của Apache **trống trơn**, trong khi SIEM báo một cảnh báo SSH brute-force lúc nửa đêm. Bạn là người trực ứng phó sự cố (IR). Hãy thu chứng cứ đúng thứ tự, tìm ra kẻ tấn công đã làm gì, ngăn chặn, bảo quản chứng cứ và viết báo cáo.

Đây là bài dự án cuối course: gợi ý ít hơn các bài trước. Hãy tự áp dụng quy trình trong bài học trước khi mở gợi ý.

## Chuẩn bị

Trên Kali, mở terminal rồi chạy:

```bash
cd ~/learn-linux/c7-b6
bash lab.sh setup
```

Lab mô phỏng máy `srv-web02` bằng hai phần:

- **Phần đang chạy** nằm ngay trên Kali của bạn: lab tạo **2 tiến trình đáng ngờ** (vô hại, chỉ nghe trên `127.0.0.1`). Bạn điều tra chúng như đang SSH vào máy bị xâm nhập.
- **Phần trên đĩa** là bản sao **văn bản** của `srv-web02` trong `may-nghi-van/`: log, `/etc`, thư mục home, cron, thư mục web. Các file này chỉ để đọc. **Không** chép chúng vào `/etc`, `~/.ssh` hay crontab của máy bạn, không chạy file nào trong đó.

```text
~/lab/c7-b6/
├── may-nghi-van/          bản sao văn bản của srv-web02 (var/log, etc, home, var/spool/cron, var/www)
├── evidence/              chứng cứ: disk.img (chỉ đọc), chain-of-custody.txt, và dữ liệu bạn thu
├── work/                  nơi làm việc trên BẢN SAO
├── answers/               câu trả lời dạng chữ
└── mau-bao-cao-su-co.md   mẫu báo cáo
```

- Câu trả lời dạng chữ ghi vào **một file** trong `answers/`, ví dụ:

```bash
echo "câu trả lời" > ~/lab/c7-b6/answers/ip-tan-cong.txt
```

- Lab không cần sudo. `bash lab.sh reset` dừng mọi tiến trình lab tạo ra và xoá `~/lab/c7-b6`.

> ⚠️ **Làm đúng thứ tự.** Nhiệm vụ 1–3 cần 2 tiến trình đáng ngờ **còn sống**. Lỡ dừng chúng sớm thì phải `bash lab.sh setup` lại, và setup lại sẽ xoá bài làm cũ.

> ⚠️ Đừng mở `lab.sh` hay các thư mục ẩn (`.srv/`, `.cache/`) để xem đáp án, vì như vậy là tự lừa mình. Kẹt thì mở gợi ý từng bước.

## Phần A: Thu chứng cứ trên máy đang chạy (Detection & Analysis)

Làm trong thư mục lab: `cd ~/lab/c7-b6`.

### Nhiệm vụ 1: Thu dữ liệu dễ bay hơi theo đúng thứ tự

Lưu ba file vào `evidence/`, **lần lượt** theo order of volatility:

1. `01-ket-noi-mang.txt`: các cổng đang nghe và kết nối mạng, kèm tiến trình.
2. `02-tien-trinh.txt`: toàn bộ tiến trình với dòng lệnh đầy đủ.
3. `03-dang-nhap.txt`: ai đang đăng nhập và lịch sử đăng nhập.

Script chấm kiểm tra cả **nội dung** và **thứ tự tạo file**. Nếu phải làm lại một file, làm lại cả các file đứng sau nó.

<details><summary>💡 Gợi ý 1</summary>Mục 2 bài học có đủ ba lệnh. Nên ghi thêm <code>date -u</code> vào <code>evidence/00-thoi-gian.txt</code> trước tiên (không chấm, nhưng là thói quen tốt).</details>
<details><summary>💡 Gợi ý 2</summary><code>ss -tunap &gt; evidence/01-ket-noi-mang.txt</code>, rồi <code>ps auxww &gt; evidence/02-tien-trinh.txt</code>, rồi <code>{ who; last -n 20; } &gt; evidence/03-dang-nhap.txt</code>. Máy báo không có <code>last</code> thì thay bằng <code>wtmpdb last</code>.</details>

### Nhiệm vụ 2: Tiến trình chạy từ file đã bị xoá

Một tiến trình đang chạy mà **file chương trình của nó đã bị xoá khỏi đĩa**, và nó còn đội tên của một luồng kernel. Ghi **PID** của nó vào `pid-file-xoa.txt`.

Sau đó tự trả lời: tên hiển thị trong `ps aux` là gì, tên thật (`comm`) là gì, file gốc từng nằm ở đâu?

<details><summary>💡 Gợi ý 1</summary>Mục 3 bài học: file thật của tiến trình nằm ở <code>/proc/&lt;PID&gt;/exe</code>. Tìm dòng có chữ <code>deleted</code>.</details>
<details><summary>💡 Gợi ý 2</summary><code>ls -l /proc/*/exe 2&gt;/dev/null | grep deleted</code>. PID là số nằm giữa <code>/proc/</code> và <code>/exe</code>. Rồi so tên: <code>ps -o pid,user,comm,args -p &lt;PID&gt;</code>.</details>

### Nhiệm vụ 3: Ai đang giữ cổng 18766?

Trong `01-ket-noi-mang.txt` có một cổng lạ: **18766**, không nằm trong danh sách dịch vụ được phép. Ghi **PID** của tiến trình đang nghe cổng này vào `pid-cong-la.txt`.

Tự trả lời thêm: nó là chương trình gì, chạy file nào, từ thư mục nào?

<details><summary>💡 Gợi ý 1</summary><code>ss -tlnp | grep 18766</code>. PID nằm trong phần <code>users:(("...",pid=...,fd=...))</code>.</details>
<details><summary>💡 Gợi ý 2</summary><code>tr '\0' ' ' &lt; /proc/&lt;PID&gt;/cmdline; echo</code> và <code>ls -l /proc/&lt;PID&gt;/cwd</code>.</details>

## Phần B: Ngăn chặn (Containment)

### Nhiệm vụ 4: Giữ mẫu rồi mới dừng

1. **Trước khi dừng**, chép file thực thi của tiến trình ở nhiệm vụ 2 ra `evidence/kworkerd.bin` và tính SHA-256 của nó.
2. Dừng **cả hai** tiến trình ở nhiệm vụ 2 và 3 bằng tín hiệu SIGTERM, chỉ theo đúng PID đã xác minh.
3. Kiểm tra lại: hai PID không còn, cổng 18766 không còn nghe.

<details><summary>💡 Gợi ý 1</summary>File đã bị xoá khỏi đĩa nhưng vẫn đọc được qua <code>/proc/&lt;PID&gt;/exe</code> khi tiến trình còn sống. Xem khung 🧪 ở mục 3 bài học.</details>
<details><summary>💡 Gợi ý 2</summary><code>cp /proc/&lt;PID-NV2&gt;/exe evidence/kworkerd.bin &amp;&amp; sha256sum evidence/kworkerd.bin</code>, rồi <code>kill &lt;PID-NV2&gt; &lt;PID-NV3&gt;</code>, rồi <code>ps -p &lt;PID-NV2&gt;,&lt;PID-NV3&gt;</code> và <code>ss -tln | grep 18766</code> (cả hai phải không còn gì).</details>

Ghi lại vào nháp: bạn dừng lúc mấy giờ, bằng lệnh gì. Phần "Ngăn chặn đã làm" của báo cáo sẽ cần.

## Phần C: Bảo quản chứng cứ tĩnh

### Nhiệm vụ 5: Bản làm việc và phiếu chain of custody

`evidence/disk.img` là ảnh đĩa của `srv-web02`. Lab đã đặt nó **chỉ đọc**, giống tác dụng của write blocker. Hãy:

1. Tính SHA-256 của bản gốc `evidence/disk.img`.
2. Tạo bản làm việc `work/disk-copy.img` bằng `dd`.
3. Tính SHA-256 của bản làm việc. Hai hash phải trùng nhau.
4. Mở `evidence/chain-of-custody.txt`, điền hash vào hai dòng `SHA-256 bản gốc` và `SHA-256 bản làm việc`. **Giữ nguyên nhãn** bên trái dấu `:`. Điền cả các dòng khác cho đầy đủ (không chấm).

Từ đây trở đi, mọi phân tích ảnh đĩa chỉ làm trên `work/disk-copy.img`.

<details><summary>💡 Gợi ý 1</summary>Mục 6 bài học: <code>sha256sum</code> → <code>dd if=... of=... bs=1M status=progress</code> → <code>sha256sum</code>.</details>
<details><summary>💡 Gợi ý 2</summary>Sửa phiếu bằng <code>nano evidence/chain-of-custody.txt</code>, dán hash vào sau dấu <code>:</code> của đúng hai dòng SHA-256.</details>

## Phần D: Phân tích log và persistence

Các file log nằm trong `may-nghi-van/var/log/`. Đọc lướt bằng `less` trước khi lọc. Giờ trong log là giờ của máy (+07:00).

### Nhiệm vụ 6: Kẻ tấn công vào bằng SSH như thế nào? (`auth.log`)

Ghi vào `answers/`:

- `ip-tan-cong.txt`: IP có **nhiều lần đăng nhập thất bại nhất** và sau đó **vào được**.
- `tk-bi-chiem.txt`: **tài khoản bị chiếm** (IP đó đăng nhập thành công bằng mật khẩu).
- `tk-moi.txt`: **tài khoản mới** kẻ tấn công tạo ra sau khi vào.
- `gio-persistence.txt`: **giờ** (dạng `HH:MM:SS`) tài khoản mới đó **đăng nhập lần đầu bằng khoá SSH**.

<details><summary>💡 Gợi ý 1</summary>Mục 4 bài học có chuỗi lệnh lọc. Làm theo thứ tự: <code>Failed password</code> → <code>Accepted password</code> → <code>sudo:</code> và <code>useradd</code> → <code>Accepted publickey</code>.</details>
<details><summary>💡 Gợi ý 2</summary><code>grep 'new user' may-nghi-van/var/log/auth.log</code> và <code>grep 'Accepted publickey' may-nghi-van/var/log/auth.log</code>. Đọc thêm mọi dòng <code>sudo:</code> của tài khoản bị chiếm: nó còn làm gì với log và với <code>/tmp</code>?</details>

### Nhiệm vụ 7: Tấn công qua web (`apache2/access.log`)

Ghi vào `answers/`:

- `so-traversal.txt`: **số request thử directory traversal**, tính mọi dạng: `../` thường và các dạng đã mã hoá (`..%2f`, `%2e%2e%2f`, `..%252f`, cả chữ hoa).
- `webshell.txt`: **đường dẫn URL của webshell** mà kẻ tấn công đã tải lên rồi dùng để chạy lệnh (dạng `/thu-muc/ten-file.php`, không kèm phần sau dấu `?`).

<details><summary>💡 Gợi ý 1</summary>Lọc riêng các dòng của IP tấn công rồi đọc theo thời gian: dò thư mục (nhiều 404) → thử traversal → tải file lên → gọi file đó với tham số chạy lệnh. Bảng mẫu log ở mục 4 bài học.</details>
<details><summary>💡 Gợi ý 2</summary>Mọi dạng traversal ở đây đều chứa <code>..</code> hoặc <code>%2e%2e</code>: <code>grep -ciE '\.\.|%2e%2e' access.log</code>. Webshell: <code>awk '$7 ~ /cmd=/ { print $7 }' access.log</code>.</details>

### Nhiệm vụ 8: Kẻ tấn công cài cửa hậu ở đâu?

Tìm **mọi vị trí persistence** trên `srv-web02`. Ghi vào `persistence.txt`, mỗi vị trí một dòng, dạng đường dẫn trên máy `srv-web02` (ví dụ `/etc/...`, không cần tiền tố `may-nghi-van`). Tối thiểu phải có: khoá SSH lạ, cron lạ, webshell.

Mở từng file ra đọc. Với dòng cron: nó chạy bao lâu một lần, gọi tới đâu? Đó là chỉ dấu gì trong Lesson 13?

<details><summary>💡 Gợi ý 1</summary>Đối chiếu với các lệnh <code>sudo</code> ở nhiệm vụ 6. Bảng các kiểu persistence ở mục 5 bài học.</details>
<details><summary>💡 Gợi ý 2</summary>Tìm file bị sửa trong đêm 11/12: <code>find may-nghi-van -type f -newermt '2026-12-11 00:00' -ls</code>. Bỏ qua các file log, xem các file còn lại.</details>

## Phần E: Báo cáo

### Nhiệm vụ 9: Viết báo cáo sự cố

```bash
cp ~/lab/c7-b6/mau-bao-cao-su-co.md ~/lab/c7-b6/bao-cao-su-co.md
nano ~/lab/c7-b6/bao-cao-su-co.md
```

Giữ nguyên 6 tiêu đề `##`. Khung báo cáo (giống file mẫu):

```markdown
# Báo cáo sự cố: <tiêu đề ngắn>

- Mã vụ việc: IR-2026-1211-01
- Người điều tra: <tên bạn>
- Ngày lập: <ngày>
- Máy bị ảnh hưởng: srv-web02 (bản sao trong may-nghi-van/)
- Giai đoạn IR hiện tại: <ví dụ: đã ngăn chặn, chuẩn bị loại bỏ>

## Tóm tắt

<3-4 câu: chuyện gì đã xảy ra, kẻ tấn công vào bằng đường nào, mức độ nghiêm trọng>

## Dòng thời gian

| Thời điểm (giờ máy, +07:00) | Nguồn log | Sự kiện |
|---|---|---|
| ... | ... | ... |

## IoC

- IP tấn công:
- Tài khoản bị chiếm:
- Tài khoản lạ được tạo:
- Webshell:
- Địa chỉ C2 (beacon):
- Tiến trình chạy từ file đã xoá (tên giả, PID):
- Cổng lắng nghe lạ:
- Dấu hiệu xoá dấu vết:

## Sự thật và suy luận

| Sự thật (có bằng chứng) | Bằng chứng |
|---|---|
| ... | file + dòng log |

| Suy luận (khả năng) | Dựa trên |
|---|---|
| ... | ... |

## Ngăn chặn đã làm

1. ...

## Khuyến nghị

1. Loại bỏ (eradication): ...
2. Phục hồi (recovery): ...
3. Bài học (lessons learned): ...
```

Yêu cầu tối thiểu:

- **Dòng thời gian**: ít nhất 8 sự kiện, ghép cả `access.log` và `auth.log`: dò thư mục, traversal, tải webshell, brute-force SSH, vào được, tạo tài khoản, cài khoá SSH và cron, xoá dấu vết, quay lại bằng khoá SSH.
- **IoC**: điền đủ các dòng, có địa chỉ C2 đọc được trong file cron.
- **Sự thật và suy luận**: ít nhất 3 sự thật (kèm file và dòng log) và 2 suy luận (dùng chữ "có khả năng").
- **Khuyến nghị**: viết lệnh loại bỏ bạn **sẽ** chạy trên `srv-web02` thật, nhưng **không** chạy trên Kali.

<details><summary>💡 Gợi ý cho phần Khuyến nghị</summary>Nghĩ theo ba giai đoạn: (1) Loại bỏ: khoá rồi xoá tài khoản lạ, xoá khoá SSH và cron lạ, xoá webshell, sửa lỗi ở <code>upload.php</code> và <code>download.php</code>. (2) Phục hồi: đổi mật khẩu tài khoản bị chiếm, khôi phục từ bản sao lưu sạch, theo dõi kết nối ra IP C2. (3) Bài học: đọc <code>may-nghi-van/etc/ssh/sshd_config</code> và đề xuất sửa; gửi log ra máy khác để kẻ tấn công không xoá được.</details>

Script chỉ kiểm tra được báo cáo có đủ 6 mục và có nêu các IoC chính. Chất lượng câu chữ thì do bạn tự đánh giá, hoặc nhờ AI nhận xét khi đánh giá course.

## 🏆 Thử thách thêm (không chấm điểm)

1. Theo `auth.log`, kẻ tấn công đã xoá một file trong `/tmp`. Tìm lại nội dung của nó trong **bản làm việc** của ảnh đĩa: `strings work/disk-copy.img | grep ...`. Trong ảnh đĩa còn giấu một `FLAG{...}`.
2. `error.log` có kích thước 0 byte. Dòng nào trong `auth.log` giải thích chuyện đó? Đây là dấu hiệu gì trong danh sách của slide Lesson 12?
3. Trong các request traversal, request nào trả `200`? Kẻ tấn công nhiều khả năng đã đọc được file gì, và điều đó liên quan gì tới cuộc brute-force SSH ngay sau đó?
4. Viết một luật phát hiện (correlation rule) bằng lời, kiểu bài thực hành 3 trong slide Lesson 12, để bắt được chuỗi hành vi ở nhiệm vụ 6. Luật này dựa trên IoC hay TTP?
5. Lấy hash của `evidence/kworkerd.bin`, rồi tìm nó trong `sha256sum /usr/bin/* 2>/dev/null | grep <hash>`. "Mã độc" giả lập thật ra là chương trình nào? Đây cũng là cách tra một mẫu lạ với danh sách hash đã biết.

## Chấm điểm

```bash
bash lab.sh check
```

Mục nào ✗ thì đọc gợi ý, sửa file rồi chấm lại, bao nhiêu lần cũng được. Các mục NV1–NV4 chỉ làm được trên Linux vì cần `/proc` và `ss`.

## Dọn dẹp

```bash
bash lab.sh reset
```

Lệnh này dừng mọi tiến trình lab đã tạo (nếu còn) và xoá toàn bộ `~/lab/c7-b6`. Lab không thay đổi gì ngoài thư mục đó.

> 💾 Muốn giữ báo cáo làm portfolio thì sao chép `bao-cao-su-co.md` ra chỗ khác **trước** khi reset.

## Sau khi xong

Trên máy Windows, mở `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx`, sheet **Bài học**, dòng `c7-b6`:

- Trạng thái: **✅ Xong**
- Điểm lab (%), Độ khó (1-5), Tự tin (1-5), Giờ thực tế
- **Chỗ vướng / ghi chú**: ghi thật lòng chỗ nào khó hiểu. AI dựa vào đây để đánh giá sau mỗi course.

🎉 Đây là bài học cuối của Course 7. Tiếp theo, làm [🧪 bài kiểm tra tổng hợp Course 7](../c7-kt/lab.md) (đạt từ 80% là qua), ghi điểm vào Excel, rồi mở Claude Code tại `D:\learn linux` và gõ `/danh-gia-course 7`.
