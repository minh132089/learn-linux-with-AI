# Lab c2-b4 · sudo và đặc quyền

> 📖 Lý thuyết của bài: [bai-hoc.md](../../course-02-nguoi-dung-va-quyen/bai-04-sudo-dac-quyen/bai-hoc.md) · Chạy lab trên Kali tại `~/learn-linux/c2-b4`

> Tình huống: bạn review cấu hình `sudo` của một máy chủ trước khi nó lên production. Có vài file trong `/etc/sudoers.d/` cần bạn đánh giá, và team cần một quy tắc mới cho tài khoản vận hành theo đúng *least privilege*.

## Chuẩn bị

```bash
cd ~/learn-linux/c2-b4
bash lab.sh setup
cd ~/lab/c2-b4
```

- File `snippets.txt` chứa 4 đoạn cấu hình sudoers (A, B, C, D) để bạn đánh giá.
- Câu trả lời ghi vào `~/lab/c2-b4/answers/`.

> ⚠️ **Tuyệt đối không** chép các đoạn này vào `/etc/sudoers.d/` thật. Bạn chỉ **đọc và đánh giá**, rồi viết quy tắc mới vào một file **trong thư mục lab**. Nhiệm vụ 4 có thể hỏi mật khẩu sudo chỉ để **kiểm tra cú pháp** bằng `visudo -cf` (không cài đặt gì).

## Nhiệm vụ

### Nhiệm vụ 1: Bạn có trong nhóm sudo không?

Kiểm tra xem tài khoản bạn đang dùng có thuộc nhóm `sudo` không. Ghi `yes` hoặc `no` vào `answers/q1.txt`.

<details><summary>💡 Gợi ý</summary><code>id -nG</code> rồi xem có chữ <code>sudo</code> không. (Trên Kali, user mặc định thường có.)</details>

### Nhiệm vụ 2: Chỉ ra cấu hình quá rộng

Mở `snippets.txt`, đọc 4 đoạn A, B, C, D. Ghi vào `answers/q2.txt` các **nhãn** (chữ cái) của những đoạn **quá rộng / nguy hiểm**, mỗi nhãn một dòng.

<details><summary>💡 Gợi ý 1</summary>Để ý <code>NOPASSWD: ALL</code>, và việc cho chạy trình soạn thảo/trình xem file dưới quyền root.</details>
<details><summary>💡 Gợi ý 2</summary>Đoạn chỉ cho chạy đúng một lệnh cụ thể, đường dẫn tuyệt đối, dưới một user xác định thì thường là an toàn.</details>

### Nhiệm vụ 3: Viết quy tắc least-privilege

Tạo file `answers/least-privilege.sudoers` cấp cho user `labuser1` quyền chạy **đúng một lệnh**: `/usr/bin/systemctl status ssh` (và chỉ lệnh đó), dưới quyền root.

<details><summary>💡 Gợi ý 1</summary>Mẫu: <code>&lt;user&gt; ALL=(root) &lt;đường-dẫn-lệnh và tham số&gt;</code></details>
<details><summary>💡 Gợi ý 2</summary><code>labuser1 ALL=(root) /usr/bin/systemctl status ssh</code></details>

### Nhiệm vụ 4: Kiểm tra cú pháp (nếu máy có visudo)

Kiểm cú pháp file bạn vừa viết:

```bash
sudo visudo -cf ~/lab/c2-b4/answers/least-privilege.sudoers
```

Nếu in `parsed OK` là đạt. (Bước chấm điểm sẽ tự chạy lại lệnh này.)

<details><summary>💡 Gợi ý</summary>Nếu báo lỗi, kiểm tra lại: đúng một dòng, không thừa khoảng trắng lạ, đường dẫn lệnh tuyệt đối.</details>

### Nhiệm vụ 5: su vs sudo (lý thuyết)

Viết **một câu** nêu điểm khác nhau cơ bản giữa `su` và `sudo`. Ghi vào `answers/q5.txt` (cần nhắc tới `sudo`).

<details><summary>💡 Gợi ý</summary><code>sudo</code> chạy một lệnh với quyền cao và hỏi mật khẩu của chính bạn; <code>su</code> chuyển hẳn sang shell của user khác.</details>

## 🏆 Thử thách thêm (không chấm điểm)

1. Chạy `sudo -l` trên máy bạn. Bạn được chạy những gì?
2. Vào GTFOBins, tra `vim` ở mục *Sudo* để hiểu vì sao cho `vim` chạy root là nguy hiểm.
3. Vì sao nên ghi đường dẫn tuyệt đối (`/usr/bin/systemctl`) thay vì chỉ `systemctl` trong sudoers?

## Chấm điểm

```bash
bash lab.sh check
```

## Dọn dẹp

```bash
bash lab.sh reset
```

## Sau khi xong

Trên máy Windows, mở `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx`, sheet **Bài học**, dòng `c2-b4`: đánh dấu ✅ Xong và điền điểm, độ khó, tự tin, giờ, ghi chú.
