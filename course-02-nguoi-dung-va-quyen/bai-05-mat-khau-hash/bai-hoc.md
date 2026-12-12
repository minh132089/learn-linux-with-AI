# Bài 5 · Mật khẩu và hash

> **Course 2: Người dùng, quyền & kiểm soát truy cập** · Mã bài: `c2-b5` · ⏱ ~2 giờ · Độ khó: ★★★☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Đọc được định dạng `/etc/shadow` và hiểu từng trường.
- Nhận ra loại thuật toán băm qua **tiền tố** của hash (`$1$`, `$5$`, `$6$`, `$y$`).
- Tự tạo hash mật khẩu bằng `openssl passwd`.
- Hiểu thế nào là mật khẩu yếu và vì sao từ điển (wordlist) phá được chúng.
- Dùng `john` để kiểm tra mật khẩu yếu trên một tập hash **tự tạo trong lab**.

## 🛡️ Vì sao quan trọng với cybersecurity

Mật khẩu không bao giờ nên lưu dạng thô — nó được **băm** (hash) một chiều. Khi audit, bạn cần biết hệ thống dùng thuật toán nào: hash cũ, yếu (như MD5-crypt `$1$`) phá nhanh hơn nhiều so với hash hiện đại (`$y$` yescrypt). Một phần quan trọng của việc đánh giá bảo mật là **kiểm tra độ mạnh mật khẩu**: nếu người dùng đặt mật khẩu nằm trong từ điển phổ biến, kẻ tấn công lấy được file hash sẽ khôi phục chúng rất nhanh. Bạn làm đúng việc đó — trên tập hash của chính mình trong lab — để hiểu rủi ro và tư vấn chính sách mật khẩu tốt hơn.

## 📘 Lý thuyết

### 1. Định dạng `/etc/shadow`

File `/etc/shadow` chỉ root đọc được, lưu hash mật khẩu. Mỗi dòng có **9 trường** ngăn bởi `:`

```text
kali:$y$j9T$abc...xyz:19700:0:99999:7:::
 │    │              │     │ │     │ │││
 │    │              │     │ │     │ └┴┴─ (dự trữ / ngày vô hiệu hoá)
 │    │              │     │ │     └───── số ngày cảnh báo trước khi hết hạn
 │    │              │     │ └─────────── số ngày tối đa giữ mật khẩu
 │    │              │     └───────────── số ngày tối thiểu giữa 2 lần đổi
 │    │              └─────────────────── ngày đổi mật khẩu gần nhất (tính từ 1970)
 │    └────────────────────────────────── HASH mật khẩu
 └─────────────────────────────────────── tên user
```

Trường hash đặc biệt:
- `*` hoặc `!` → tài khoản **bị khoá**, không đăng nhập bằng mật khẩu.
- Rỗng → **không có mật khẩu** (rất nguy hiểm).

### 2. Nhận diện thuật toán qua tiền tố

Hash dạng crypt có cấu trúc `$id$salt$hash`. Tiền tố `id` cho biết thuật toán:

| Tiền tố | Thuật toán | Đánh giá |
|---------|-----------|----------|
| `$1$` | MD5-crypt | **Cũ, yếu** — tránh dùng |
| `$5$` | SHA-256-crypt | Ổn |
| `$6$` | SHA-512-crypt | Tốt, phổ biến |
| `$y$` | **yescrypt** | **Mặc định trên Kali/Debian mới** — mạnh, chống brute-force tốt |
| `$2a$`/`$2b$` | bcrypt | Mạnh (hay gặp ở ứng dụng web) |

`salt` là chuỗi ngẫu nhiên thêm vào trước khi băm, để hai người đặt mật khẩu giống nhau vẫn ra hash khác nhau (chống bảng tra sẵn — *rainbow table*).

### 3. Tự tạo hash bằng openssl

```bash
openssl passwd -6 "MatKhau123"              # SHA-512-crypt, salt ngẫu nhiên
openssl passwd -6 -salt abcd1234 "kali"     # salt cố định → hash lặp lại được
openssl passwd -1 "cu"                       # MD5-crypt (chỉ để minh hoạ cái cũ)
```

Với **cùng salt và cùng mật khẩu**, kết quả luôn giống nhau — đó là cách để kiểm chứng một mật khẩu có khớp một hash hay không.

### 4. Mật khẩu yếu và tấn công từ điển

Một "tấn công từ điển" đơn giản là: thử lần lượt từng từ trong một danh sách (wordlist), băm nó, so với hash mục tiêu. Nếu mật khẩu người dùng là `password`, `123456`, `iloveyou`... thì nó nằm sẵn trong mọi wordlist và bị khôi phục gần như tức thì.

Kali có sẵn wordlist nổi tiếng **rockyou**:

```bash
ls -l /usr/share/wordlists/rockyou.txt.gz
sudo gunzip /usr/share/wordlists/rockyou.txt.gz   # giải nén khi cần (lab này KHÔNG cần)
```

> Trong lab này bạn dùng một wordlist **nhỏ, tự tạo** — không cần rockyou.

### 5. `john` (John the Ripper) — kiểm tra mật khẩu yếu

`john` nhận file dạng `user:hash` và thử phá bằng wordlist:

```bash
# Phá bằng một wordlist cụ thể
john --wordlist=wordlist.txt hashes.txt

# Xem các mật khẩu đã khôi phục
john --show hashes.txt
```

`john` tự nhận diện loại hash từ tiền tố. Kết quả khôi phục được lưu lại (`john.pot`), nên lần chạy sau nó nhớ luôn.

> ⚖️ **Lưu ý đạo đức & pháp lý:** chỉ kiểm tra mật khẩu trên hệ thống **của bạn** hoặc khi **được cho phép bằng văn bản**. Trong giáo trình này, mọi hash đều do lab tự sinh ra trên máy của bạn.

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Tác dụng |
|---|---|
| `sudo cat /etc/shadow` | Xem file hash mật khẩu |
| `openssl passwd -6 pw` | Tạo hash SHA-512-crypt |
| `openssl passwd -6 -salt S pw` | Tạo hash với salt cố định |
| `john --wordlist=w h` | Phá hash bằng wordlist |
| `john --show h` | Xem mật khẩu đã khôi phục |
| `chage -l user` | Xem chính sách hết hạn mật khẩu |

## ⚠️ Lỗi hay gặp

- **Nhầm hash bị khoá (`!`/`*`) là hash thật**: đó là tài khoản không đăng nhập bằng mật khẩu.
- **Quên salt khi muốn so khớp**: không có đúng salt thì hash ra khác, không so được.
- **Chạy `john` rồi tưởng nó "không ra"**: thực ra nó đã lưu kết quả cũ trong `john.pot`; dùng `john --show`.
- **Dùng wordlist khổng lồ cho bài tập nhỏ**: chậm không cần thiết. Wordlist nhỏ của lab là đủ.

## ✅ Tự kiểm tra nhanh

1. Hash bắt đầu bằng `$6$` là thuật toán gì?
   <details><summary>Đáp án</summary>SHA-512-crypt (sha512crypt).</details>
2. Tiền tố mặc định của Kali hiện nay là gì?
   <details><summary>Đáp án</summary><code>$y$</code> — yescrypt.</details>
3. `/etc/shadow` có bao nhiêu trường mỗi dòng?
   <details><summary>Đáp án</summary><b>9</b> trường, ngăn bởi dấu <code>:</code>.</details>
4. Vì sao salt khiến rainbow table kém hiệu quả?
   <details><summary>Đáp án</summary>Mỗi mật khẩu băm kèm salt riêng, nên bảng tra sẵn (tính trước cho mật khẩu không salt) không dùng được.</details>

## 🔗 Tham khảo thêm

- 🎓 Slide Security+ ở trung tâm: Lesson 3 – Salting, Key Stretching, lưu mật khẩu đúng cách; Lesson 13 – Password Attacks
- LabEx: *Kali Password Cracking with John*, *Recover Weak Passwords with John*
- `man 5 shadow`, `man openssl-passwd`, `man john`
- GTFOBins và chính sách mật khẩu NIST SP 800-63B (khái niệm)

---

➡️ **Tiếp theo:** làm [KALI-LAB/c2-b5/lab.md](../../KALI-LAB/c2-b5/lab.md) (trên Kali: `cd ~/learn-linux/c2-b5`).
