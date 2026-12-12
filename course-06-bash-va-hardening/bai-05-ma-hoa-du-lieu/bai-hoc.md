# Bài 5 · Mã hoá dữ liệu: encoding, openssl, gpg

> **Course 6: Bash scripting & hardening** · Mã bài: `c6-b5` · ⏱ ~2 giờ · Độ khó: ★★★☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Phân biệt rõ **encoding**, **hash** và **mã hoá**, và biết mỗi thứ dùng để làm gì.
- Mã hoá và giải mã dữ liệu dạng base64 và hex (`base64`, `xxd`).
- Dùng hash (`sha256sum`) để kiểm tra file có bị sửa hay không.
- Mã hoá và giải mã file bằng mật khẩu với `openssl enc` và `gpg -c`.
- Tránh các lỗi kinh điển: coi base64 là "mã hoá", đưa mật khẩu lên dòng lệnh, quên xoá bản rõ.

## 🛡️ Vì sao quan trọng với cybersecurity

Trong CTF và pentest, bạn gặp base64 và hex **liên tục**: trong cookie, token JWT, header HTTP `Authorization: Basic`, payload trong log, file cấu hình. Nhận ra ngay "đây chỉ là base64" giúp bạn đọc được thứ người khác tưởng là bí mật. Kubernetes Secret là ví dụ nổi tiếng: giá trị chỉ được base64, ai đọc được file YAML là đọc được mật khẩu.

Ở phía phòng thủ, bạn cần **mã hoá thật** khi cất bản sao lưu (c4-b6), khi gửi file nhạy cảm, và dùng **hash** để kiểm tra công cụ tải về có bị sửa không (c1-b4). Bài này cũng nối lại với c2-b5: hash mật khẩu trong `/etc/shadow` là hash một chiều, không "giải mã" được, chỉ đoán được.

## 📘 Lý thuyết

### 1. Encoding, hash, mã hoá: ba thứ khác hẳn nhau

| | Encoding | Hash | Mã hoá (encryption) |
|---|---|---|---|
| Mục đích | Đổi cách **biểu diễn** để truyền/lưu được | Tạo **dấu vân tay** cố định của dữ liệu | **Giữ bí mật** dữ liệu |
| Cần khoá/mật khẩu? | Không | Không | **Có** |
| Đảo ngược được? | Có, ai cũng làm được | **Không** (một chiều) | Có, nếu có khoá |
| Ví dụ | base64, hex, URL encoding | SHA-256, MD5, SHA-512 | AES, ChaCha20, RSA, GPG |
| Lệnh | `base64`, `xxd` | `sha256sum`, `md5sum` | `openssl enc`, `gpg` |

> 🧠 Câu cần nhớ: **encoding không phải bảo mật**. Base64 chỉ là một bảng chữ cái khác. Ai có dữ liệu base64 là có dữ liệu gốc.

Nhận dạng nhanh khi gặp một chuỗi lạ:

| Trông như thế nào | Nhiều khả năng là |
|---|---|
| Chữ hoa, chữ thường, số, `+`, `/`, thường kết thúc bằng `=` hoặc `==` | base64 |
| Chỉ có `0-9a-f`, độ dài chẵn | hex. Đúng **64** ký tự hex thì thường là SHA-256, **32** là MD5 |
| Bắt đầu bằng `$6$`, `$y$` | Hash mật khẩu Linux (c2-b5) |
| File bắt đầu bằng chữ `Salted__` | File mã hoá bằng `openssl enc` |
| `file x.gpg` báo `GPG symmetrically encrypted data` | File mã hoá bằng `gpg -c` |

### 2. base64

```bash
echo -n 'admin:Passw0rd' | base64          # YWRtaW46UGFzc3cwcmQ=
echo 'YWRtaW46UGFzc3cwcmQ=' | base64 -d    # admin:Passw0rd
base64 anh.png > anh.b64                   # mã hoá cả file nhị phân thành chữ
base64 -d anh.b64 > anh-goc.png
```

`echo -n` để không thêm ký tự xuống dòng vào dữ liệu. Thiếu `-n` thì kết quả base64 sẽ khác.

> 🔍 Header `Authorization: Basic YWRtaW46UGFzc3cwcmQ=` trong một gói tin HTTP (c5-b5) chính là `user:mật-khẩu` được base64. Ai bắt được gói tin là đọc được mật khẩu. Vì vậy Basic Auth bắt buộc phải đi qua HTTPS.

### 3. Hex với xxd

```bash
echo -n 'Kali' | xxd          # 00000000: 4b61 6c69   Kali
echo -n 'Kali' | xxd -p       # 4b616c69   (hex thuần)
echo '4b616c69' | xxd -r -p   # Kali       (đổi hex về dữ liệu)
xxd /bin/ls | head -3         # xem byte đầu của file nhị phân: 7f45 4c46 = ".ELF"
```

`xxd` rất hữu ích để xem **magic bytes** ở đầu file (giống lệnh `file` ở c1-b4): PNG bắt đầu bằng `89 50 4e 47`, ZIP bằng `50 4b` (`PK`), ELF bằng `7f 45 4c 46`.

### 4. Hash: kiểm tra toàn vẹn

```bash
sha256sum tool.deb                    # in hash
sha256sum *.deb > SHA256SUMS          # lưu hash nhiều file
sha256sum -c SHA256SUMS               # kiểm tra lại: OK hoặc FAILED
echo -n 'abc' | sha256sum             # hash một chuỗi
```

Chỉ cần sửa **một byte**, hash đổi hoàn toàn. Hash không giấu được nội dung, nó chỉ chứng minh nội dung **không đổi**. MD5 và SHA-1 đã bị phá về độ chống trùng (*collision*), nên dùng SHA-256 trở lên.

### 5. Mã hoá đối xứng bằng openssl enc

**Đối xứng** nghĩa là cùng một mật khẩu (khoá) dùng để mã hoá và giải mã.

```bash
# Mã hoá: AES-256-CBC, khoá sinh từ mật khẩu bằng PBKDF2, có salt
openssl enc -aes-256-cbc -pbkdf2 -salt -in bao-cao.txt -out bao-cao.txt.enc
# Giải mã: thêm -d, phải dùng đúng thuật toán và -pbkdf2 như lúc mã hoá
openssl enc -d -aes-256-cbc -pbkdf2 -in bao-cao.txt.enc -out bao-cao.txt
# Thêm -a (hoặc -base64) để kết quả là chữ, dán được vào email/chat
openssl enc -aes-256-cbc -pbkdf2 -a -in bao-cao.txt
```

| Tuỳ chọn | Ý nghĩa |
|---|---|
| `-aes-256-cbc` | Thuật toán AES, khoá 256 bit, chế độ CBC |
| `-pbkdf2` | Sinh khoá từ mật khẩu bằng PBKDF2 (chậm, khó dò). **Luôn dùng**. Thiếu nó openssl sẽ cảnh báo `deprecated key derivation` |
| `-iter 100000` | Số vòng PBKDF2, nhiều hơn thì khó dò mật khẩu hơn |
| `-salt` | Thêm muối ngẫu nhiên (mặc định đã bật). File ra bắt đầu bằng `Salted__` |
| `-d` | Giải mã |
| `-pass file:mk.txt` | Đọc mật khẩu từ file thay vì gõ tay |

> ⚠️ **Đừng** dùng `-pass pass:MatKhau` trên dòng lệnh: mật khẩu sẽ nằm trong `history` và hiện trong `ps` cho user khác thấy (c4-b1). Để openssl tự hỏi mật khẩu, hoặc dùng `-pass file:` với file quyền `600`.

Giải mã sai mật khẩu thì openssl báo `bad decrypt`. Lưu ý: `openssl enc` không kiểm tra file có bị sửa hay không (không có xác thực). Với file quan trọng, nên dùng `gpg`.

### 6. Mã hoá file bằng gpg -c

GnuPG (`gpg`) có sẵn trên Kali. `gpg -c` (*symmetric*) mã hoá bằng mật khẩu, mặc định dùng AES và có kiểm tra toàn vẹn.

```bash
gpg -c nhat-ky.txt                 # hỏi mật khẩu 2 lần, tạo nhat-ky.txt.gpg
gpg -c --armor nhat-ky.txt         # tạo nhat-ky.txt.asc dạng chữ (base64)
gpg -d nhat-ky.txt.gpg             # giải mã ra màn hình
gpg -o nhat-ky.txt -d nhat-ky.txt.gpg   # giải mã ra file
file nhat-ky.txt.gpg               # GPG symmetrically encrypted data (AES256 cipher)
```

> 💡 gpg-agent **nhớ mật khẩu** vài phút, nên giải mã ngay sau khi mã hoá có thể không hỏi lại mật khẩu. Muốn thử thật: `gpgconf --kill gpg-agent` rồi giải mã lại.

gpg còn làm được mã hoá **bất đối xứng** (cặp khoá công khai/bí mật, giống SSH ở c6-b3) và **ký số**: `gpg --full-generate-key`, `gpg -e -r ban@vd.com file`, `gpg --verify`. Kali dùng chữ ký gpg để chứng minh file ISO và gói `apt` là thật (c4-b5).

### 7. Thói quen an toàn khi mã hoá

1. Dùng mật khẩu dài (cụm từ 4–5 từ). Mã hoá mạnh mà mật khẩu yếu thì `john` (c2-b5) vẫn đoán được.
2. Mã hoá xong thì **xoá bản rõ**: `shred -u bao-cao.txt` (ghi đè rồi xoá, có tác dụng trên ổ HDD; với SSD thì nên mã hoá cả ổ).
3. Gửi file mã hoá và mật khẩu qua **hai kênh khác nhau** (file qua email, mật khẩu qua điện thoại).
4. Không tự chế thuật toán. Không dùng `-aes-256-ecb`, không bỏ `-pbkdf2`.

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Tác dụng | Ví dụ |
|---|---|---|
| `base64` / `base64 -d` | Mã hoá / giải mã base64 | `echo 'aGk=' \| base64 -d` |
| `xxd` / `xxd -p` / `xxd -r -p` | Xem hex / hex thuần / hex về dữ liệu | `xxd -p file` |
| `sha256sum` / `-c` | Tính / kiểm tra hash | `sha256sum -c SHA256SUMS` |
| `openssl enc -aes-256-cbc -pbkdf2` | Mã hoá bằng mật khẩu | `... -in a -out a.enc` |
| `openssl enc -d ...` | Giải mã | `... -d -in a.enc -out a` |
| `openssl rand -base64 24` | Sinh mật khẩu ngẫu nhiên | `openssl rand -hex 16` |
| `gpg -c` / `gpg -d` | Mã hoá / giải mã đối xứng | `gpg -c bao-cao.txt` |
| `shred -u` | Ghi đè rồi xoá file | `shred -u bao-cao.txt` |

## ⚠️ Lỗi hay gặp

- **Gọi base64 là "mã hoá" nên yên tâm để mật khẩu base64 trong file cấu hình**: ai cũng giải được trong một giây.
- **`base64: invalid input`**: chuỗi bị thiếu ký tự, có dấu cách hoặc xuống dòng kiểu Windows. Thử `tr -d '\r '` trước khi `base64 -d`.
- **Hash của chuỗi khác với trên mạng**: quên `echo -n`, nên có thêm ký tự xuống dòng.
- **`bad decrypt`**: sai mật khẩu, hoặc lúc mã hoá có `-pbkdf2` mà lúc giải mã quên (hay ngược lại), hoặc khác thuật toán.
- **`gpg: problem with the agent: Inappropriate ioctl for device`**: gpg không hỏi được mật khẩu. Chạy `export GPG_TTY=$(tty)` rồi thử lại.
- **Mã hoá xong để nguyên bản rõ bên cạnh**: chẳng khác gì không mã hoá.

## ✅ Tự kiểm tra nhanh

1. `cGFzc3dvcmQxMjM=` là encoding, hash hay mã hoá? Nội dung là gì?
   <details><summary>Đáp án</summary>Base64 (encoding). <code>echo cGFzc3dvcmQxMjM= | base64 -d</code> ra <code>password123</code>.</details>
2. Vì sao không "giải mã" được hash SHA-256?
   <details><summary>Đáp án</summary>Hash là hàm một chiều, không giữ đủ thông tin để tính ngược. Chỉ có thể đoán dữ liệu gốc rồi hash thử và so sánh (cách John làm ở c2-b5).</details>
3. Lệnh giải mã file `a.enc` được tạo bằng `openssl enc -aes-256-cbc -pbkdf2`?
   <details><summary>Đáp án</summary><code>openssl enc -d -aes-256-cbc -pbkdf2 -in a.enc -out a</code></details>
4. Vì sao `openssl enc ... -pass pass:123456` là thói quen xấu?
   <details><summary>Đáp án</summary>Mật khẩu nằm trong history và hiện trong danh sách tiến trình (<code>ps</code>) cho user khác thấy. Ngoài ra 123456 quá yếu.</details>
5. File tải về kèm `SHA256SUMS`. Lệnh kiểm tra?
   <details><summary>Đáp án</summary><code>sha256sum -c SHA256SUMS</code>. Dòng nào báo <code>FAILED</code> là file đó đã bị thay đổi.</details>

## 🔗 Tham khảo thêm

- 🎓 Slide Security+ ở trung tâm: Lesson 3 – Encoding không phải Encryption, Mã hoá đối xứng; Lesson 16 – Kỹ thuật bảo vệ dữ liệu
- LabEx: *Cyber Labs › Introduction to Encryption with OpenSSL, Encrypt Files in OpenSSL*; *Linux+ › Encrypt and Decrypt Files with GPG*; *Crypto › Hash Data with SHA-256*
- `man base64`, `man xxd`, `man openssl-enc`, `man gpg`
- CyberChef (công cụ giải mã/encoding trong trình duyệt, chạy được offline): <https://gchq.github.io/CyberChef/>

---

➡️ **Tiếp theo:** làm [KALI-LAB/c6-b5/lab.md](../../KALI-LAB/c6-b5/lab.md) (trên Kali: `cd ~/learn-linux/c6-b5`)
