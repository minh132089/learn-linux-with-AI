# Lab c2-b5 · Mật khẩu và hash

> 📖 Lý thuyết của bài: [bai-hoc.md](../../course-02-nguoi-dung-va-quyen/bai-05-mat-khau-hash/bai-hoc.md) · Chạy lab trên Kali tại `~/learn-linux/c2-b5`

> Tình huống: sau một vụ rò rỉ, bạn nhận được file hash mật khẩu trích từ một hệ thống **thử nghiệm của công ty bạn**. Nhiệm vụ: nhận diện thuật toán băm, và kiểm tra xem có bao nhiêu tài khoản đặt mật khẩu yếu nằm trong từ điển.

## Chuẩn bị

```bash
cd ~/learn-linux/c2-b5
bash lab.sh setup
cd ~/lab/c2-b5
```

- `hashes.txt` — vài dòng `user:hash` do lab tự sinh (SHA-512-crypt).
- `wordlist.txt` — một từ điển nhỏ để thử.
- `samples.txt` — vài hash mẫu các loại để bạn nhận diện.
- Câu trả lời ghi vào `~/lab/c2-b5/answers/`.

> ℹ️ Lab này **không cần sudo**. Mọi hash đều do lab tự tạo trên máy của bạn — hoàn toàn hợp pháp để thực hành.

## Nhiệm vụ

### Nhiệm vụ 1: Nhận diện thuật toán `$6$`

Ghi tên thuật toán ứng với tiền tố `$6$` vào `answers/q1.txt` (ví dụ dạng `sha512` hoặc `sha-512`).

<details><summary>💡 Gợi ý</summary>Xem bảng tiền tố trong bài học. <code>$6$</code> là họ SHA-512.</details>

### Nhiệm vụ 2: Tiền tố của yescrypt

Ghi **tiền tố** của hash yescrypt (mặc định trên Kali) vào `answers/q2.txt`. Viết đúng dạng `$y$`.

<details><summary>💡 Gợi ý</summary>Ba ký tự, bắt đầu và kết thúc bằng <code>$</code>.</details>

### Nhiệm vụ 3: Số trường của `/etc/shadow`

Ghi **số** trường (field) trên mỗi dòng của `/etc/shadow` vào `answers/q3.txt`.

<details><summary>💡 Gợi ý</summary>Đếm số dấu <code>:</code> cộng 1. Xem bài học.</details>

### Nhiệm vụ 4: Tự tạo hash để kiểm chứng

Dùng `openssl` tạo hash **SHA-512-crypt** cho mật khẩu `kali` với **salt cố định** `labsalt`, rồi ghi **toàn bộ chuỗi hash** vào `answers/q4.txt`.

<details><summary>💡 Gợi ý</summary><code>openssl passwd -6 -salt labsalt kali</code> — chép nguyên kết quả vào file.</details>

### Nhiệm vụ 5: Khôi phục mật khẩu yếu bằng John

Dùng `john` với `wordlist.txt` để phá `hashes.txt`. Ghi các **mật khẩu khôi phục được** vào `answers/q5.txt`, mỗi mật khẩu một dòng (thứ tự không quan trọng).

<details><summary>💡 Gợi ý 1</summary><code>john --wordlist=wordlist.txt hashes.txt</code> rồi <code>john --show hashes.txt</code>.</details>
<details><summary>💡 Gợi ý 2</summary><code>john --show hashes.txt</code> in ra dạng <code>user:matkhau:...</code> — lấy cột mật khẩu (trường 2) cho vào file.</details>

### Nhiệm vụ 6: Vì sao chính sách mật khẩu quan trọng (lý thuyết)

Viết **một câu** nêu lý do nên bắt buộc mật khẩu đủ dài và không nằm trong từ điển. Ghi vào `answers/q6.txt`.

<details><summary>💡 Gợi ý</summary>Nghĩ tới tấn công từ điển / brute-force và tốc độ khôi phục mật khẩu yếu.</details>

## 🏆 Thử thách thêm (không chấm điểm)

1. Chạy `openssl passwd -1 kali` hai lần — vì sao kết quả khác nhau? (gợi ý: salt ngẫu nhiên)
2. Xem `john --show hashes.txt` sau khi phá: tài khoản nào đặt mật khẩu mạnh (không khôi phục được)?
3. Trên Kali thật, `sudo cat /etc/shadow | cut -d: -f1,2` — các tài khoản đang dùng tiền tố hash nào?

## Chấm điểm

```bash
bash lab.sh check
```

## Dọn dẹp

```bash
bash lab.sh reset
```

## Sau khi xong

Trên máy Windows, mở `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx`, sheet **Bài học**, dòng `c2-b5`: đánh dấu ✅ Xong và điền điểm, độ khó, tự tin, giờ, ghi chú.

➡️ Bài tiếp theo: [c2-b6 · Biến môi trường và PATH](../../course-02-nguoi-dung-va-quyen/bai-06-bien-moi-truong-path/bai-hoc.md), bài học cuối của Course 2 (sau đó là bài kiểm tra tổng hợp).
