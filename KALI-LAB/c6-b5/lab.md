# Lab c6-b5 · Mã hoá dữ liệu: encoding, openssl, gpg

> 📖 Lý thuyết của bài: [bai-hoc.md](../../course-06-bash-va-hardening/bai-05-ma-hoa-du-lieu/bai-hoc.md) · Chạy lab trên Kali tại `~/learn-linux/c6-b5`

> Tình huống: trong đợt pentest, bạn thu được một loạt chuỗi và file lạ trên máy mục tiêu (giả lập). Việc đầu tiên là nhận ra cái nào chỉ là encoding, cái nào là hash, cái nào được mã hoá thật. Sau đó, bạn phải mã hoá báo cáo và nhật ký của chính mình trước khi gửi cho khách hàng.

## Chuẩn bị

Trên Kali, mở terminal rồi chạy:

```bash
cd ~/learn-linux/c6-b5
bash lab.sh setup
```

- Môi trường lab nằm ở `~/lab/c6-b5`. Vào đó trước: `cd ~/lab/c6-b5`
- Lab cần `openssl`, `gpg`, `xxd`, `base64` (Kali có sẵn). Thiếu `xxd` thì `sudo apt install -y xxd`.
- Câu trả lời ghi vào `~/lab/c6-b5/answers/`, ví dụ:

```bash
echo "câu trả lời" > ~/lab/c6-b5/answers/q1.txt
```

> ⚠️ Đừng mở `lab.sh` để xem đáp án, vì như vậy là tự lừa mình. Kẹt thì mở gợi ý từng bước.

## Nhiệm vụ

### Nhiệm vụ 1: Tin nhắn base64

File `tin-nhan.b64` chứa một tin nhắn đã được base64. Giải mã và ghi **nội dung tin nhắn** vào `q1.txt`.

<details><summary>💡 Gợi ý</summary><code>base64 --help</code>, tìm tuỳ chọn <i>decode</i>. Có thể ghi thẳng: <code>base64 -d tin-nhan.b64 &gt; answers/q1.txt</code>.</details>

### Nhiệm vụ 2: Chuỗi hex

`du-lieu.hex` là dữ liệu viết dưới dạng hex thuần. Đổi về dạng gốc và ghi flag (`FLAG{...}`) vào `q2.txt`.

<details><summary>💡 Gợi ý</summary><code>xxd</code> có tuỳ chọn <code>-r</code> (đảo ngược) và <code>-p</code> (hex thuần, không có cột địa chỉ).</details>

### Nhiệm vụ 3: Encoding, hash hay mã hoá?

Ba file `mau-a`, `mau-b`, `mau-c`, mỗi file là **một** trong ba loại: encoding (base64), hash (SHA-256), hoặc dữ liệu đã mã hoá (`openssl enc`). Ghi vào `q3.txt` đúng 3 dòng theo mẫu:

```text
a=encoding
b=hash
c=ma-hoa
```

(Thứ tự trên chỉ là mẫu, chưa chắc đúng. Chỉ dùng các từ `encoding`, `hash`, `ma-hoa`.)

<details><summary>💡 Gợi ý 1</summary>Chạy <code>file mau-*</code> và <code>xxd mau-a | head -2</code> cho từng file.</details>
<details><summary>💡 Gợi ý 2</summary>Xem lại bảng "Nhận dạng nhanh" trong bài học: 64 ký tự hex, chữ <code>Salted__</code> ở đầu file, và chuỗi giải được bằng <code>base64 -d</code>.</details>

### Nhiệm vụ 4: File tải về có bị sửa không?

Thư mục `tai-ve/` có 4 file và danh sách hash `SHA256SUMS` của nhà phát hành. Một file đã bị sửa sau khi tải về. Ghi **tên** file đó vào `q4.txt`.

<details><summary>💡 Gợi ý</summary>Vào <code>tai-ve/</code> rồi dùng <code>sha256sum</code> với tuỳ chọn <code>-c</code>.</details>

### Nhiệm vụ 5: Giải mã báo cáo bằng openssl

Đối tác gửi `bao-cao.enc`, mã hoá bằng `openssl enc -aes-256-cbc -pbkdf2`. Mật khẩu được gửi qua "kênh riêng" là file `kenh-rieng.txt`. Giải mã và ghi flag bên trong vào `q5.txt`.

<details><summary>💡 Gợi ý 1</summary>Giải mã cần thêm <code>-d</code> và phải dùng đúng thuật toán, đúng <code>-pbkdf2</code> như lúc mã hoá.</details>
<details><summary>💡 Gợi ý 2</summary><code>openssl enc -d -aes-256-cbc -pbkdf2 -in bao-cao.enc -pass file:kenh-rieng.txt</code>. Không có <code>-out</code> thì kết quả in ra màn hình.</details>

### Nhiệm vụ 6: Mã hoá bí mật của bạn bằng openssl

1. Mã hoá `bi-mat.txt` thành `bi-mat.txt.enc`, dùng AES-256-CBC, có `-pbkdf2` và salt. Để openssl **tự hỏi mật khẩu** (đừng dùng `-pass pass:`).
2. Ghi mật khẩu bạn vừa đặt vào `q6.txt` (chỉ để lab chấm, ngoài đời không ai làm vậy).
3. Chạy `bash lab.sh check`. Khi `NV6a` đạt, **xoá bản rõ** bằng `shred -u bi-mat.txt`.

<details><summary>💡 Gợi ý 1</summary>Xem mục 5 của bài học. Lệnh có <code>-in bi-mat.txt -out bi-mat.txt.enc</code>.</details>
<details><summary>💡 Gợi ý 2</summary>Tự kiểm tra trước khi xoá: <code>openssl enc -d -aes-256-cbc -pbkdf2 -in bi-mat.txt.enc</code> phải in lại đúng nội dung.</details>

### Nhiệm vụ 7: Mã hoá nhật ký bằng gpg

1. Mã hoá `nhat-ky.txt` bằng **gpg** theo kiểu đối xứng (mật khẩu), tạo ra `nhat-ky.txt.gpg`.
2. Ghi mật khẩu vào `q7.txt`.
3. Kiểm tra bằng `file nhat-ky.txt.gpg`, chấm điểm, rồi xoá bản rõ bằng `shred -u nhat-ky.txt`.

<details><summary>💡 Gợi ý 1</summary><code>gpg -c nhat-ky.txt</code>. Một hộp thoại (pinentry) sẽ hỏi mật khẩu hai lần.</details>
<details><summary>💡 Gợi ý 2</summary>Báo lỗi <code>Inappropriate ioctl for device</code> thì chạy <code>export GPG_TTY=$(tty)</code> rồi thử lại.</details>

### Nhiệm vụ 8: "Secret" chẳng bí mật

`secret.yaml` là một Kubernetes Secret thu được từ máy mục tiêu. Nhiều người tưởng giá trị trong đó đã được mã hoá. Lấy **mật khẩu** (dòng `password:`) ở dạng rõ, ghi vào `q8.txt`.

<details><summary>💡 Gợi ý</summary>Giá trị dưới <code>data:</code> chỉ là base64. <code>grep password secret.yaml</code>, lấy phần sau dấu cách, rồi <code>base64 -d</code>.</details>

## 🏆 Thử thách thêm (không chấm điểm)

1. Bản rõ `nhat-ky.txt` đã xoá. Giải mã lại bằng `gpg -d nhat-ky.txt.gpg`. Có bị hỏi mật khẩu không? Chạy `gpgconf --kill gpg-agent` rồi thử lại.
2. Thử giải mã `bao-cao.enc` mà **bỏ `-pbkdf2`**. Lỗi gì hiện ra? Vì sao?
3. `openssl rand -base64 24` sinh mật khẩu ngẫu nhiên. Dùng nó làm mật khẩu cho một file thử.
4. Tạo cặp khoá gpg (`gpg --full-generate-key`), mã hoá một file cho chính bạn bằng `gpg -e -r <email>`, rồi giải mã. So sánh với cách đối xứng: ai cần biết bí mật gì?
5. `echo -n 'admin:admin' | base64` rồi dùng `curl -H "Authorization: Basic ..."` với một trang thử trên localhost (c5-b3). Bạn hiểu vì sao Basic Auth bắt buộc phải đi qua HTTPS.

## Chấm điểm

```bash
bash lab.sh check
```

Mục nào ✗ thì đọc gợi ý, sửa file câu trả lời rồi chấm lại, bao nhiêu lần cũng được. Nếu lỡ xoá bản rõ trước khi NV6a/NV7a đạt, chạy lại `bash lab.sh setup` để làm lại.

## Dọn dẹp

```bash
bash lab.sh reset
```

`reset` xoá `~/lab/c6-b5` và tắt gpg-agent tạm mà lab dùng khi chấm. Keyring gpg của bạn trong `~/.gnupg` không bị đụng tới.

## Sau khi xong

Trên máy Windows, mở `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx`, sheet **Bài học**, dòng `c6-b5`:

- Trạng thái: **✅ Xong**
- Điểm lab (%), Độ khó (1-5), Tự tin (1-5), Giờ thực tế
- **Chỗ vướng / ghi chú**: ghi thật lòng chỗ nào khó hiểu. AI dựa vào đây để đánh giá sau mỗi course.
