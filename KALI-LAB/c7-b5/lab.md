# Lab c7-b5 · Chữ ký số, chứng chỉ và TLS với openssl

> 📖 Lý thuyết của bài: [bai-hoc.md](../../course-07-phong-thu-linux-security-plus/bai-05-chu-ky-so-chung-chi-tls/bai-hoc.md) · Chạy lab trên Kali tại `~/learn-linux/c7-b5`

> Tình huống: công ty dựng một cổng nội bộ `portal.lab`, dùng chứng chỉ do **CA riêng** của nhóm Blue Team cấp. Trưởng nhóm giao bạn bốn việc: xin chứng chỉ cho máy SIEM mới, kiểm tra chứng chỉ và cấu hình TLS của `portal.lab`, ký số báo cáo ca trực, và xác minh xem bản tin cập nhật phần mềm vừa nhận có bị giả mạo không.

## Chuẩn bị

Trên Kali, mở terminal rồi chạy:

```bash
cd ~/learn-linux/c7-b5
bash lab.sh setup
```

- Lab chạy một máy chủ HTTPS giả lập `portal.lab` tại **`127.0.0.1:18750`** (chỉ trong máy bạn).
- Môi trường lab nằm ở `~/lab/c7-b5`:

```text
~/lab/c7-b5/
├── pki/      lab-root-ca.crt (root CA), lab-issuing-ca.crt (CA trung gian), portal.crt (chứng chỉ máy chủ)
├── ky-so/    nha-phat-hanh.pub, cap-nhat-A.txt, cap-nhat-B.txt, cap-nhat.txt.sig, webhook.json, hmac-key.txt
├── work/     bao-cao.txt (bạn sẽ ký) và các file bạn tự tạo: my.key, my.pub, my.csr, bao-cao.txt.sig
└── answers/  câu trả lời dạng chữ
```

- Câu trả lời dạng chữ ghi vào **một file** trong `answers/`, ví dụ:

```bash
echo "câu trả lời" > ~/lab/c7-b5/answers/issuer.txt
```

- Lab không cần sudo và không đụng vào trust store của máy. Root CA của lab chỉ được dùng qua tuỳ chọn `-CAfile`.

> ⚠️ Đừng mở `lab.sh` hay các file trong `.srv/` để xem đáp án, vì như vậy là tự lừa mình. Kẹt thì mở gợi ý từng bước.

## Nhiệm vụ

Làm trong thư mục lab cho gọn: `cd ~/lab/c7-b5`.

### Nhiệm vụ 1: Tạo khoá riêng của bạn

Tạo khoá riêng **RSA 3072 bit** tại `work/my.key`, rồi đặt quyền **`600`**. Đừng đặt passphrase cho khoá này (script chấm cần đọc được nó). Khoá thật ngoài lab thì nên có passphrase.

<details><summary>💡 Gợi ý 1</summary>Xem mục 1 bài học: <code>openssl genpkey</code> với <code>-algorithm RSA</code> và <code>-pkeyopt rsa_keygen_bits:...</code>.</details>
<details><summary>💡 Gợi ý 2</summary>Kiểm tra lại: <code>openssl pkey -in work/my.key -noout -text | head -1</code> phải in <code>3072 bit</code>, và <code>ls -l work/my.key</code> phải là <code>-rw-------</code>.</details>

### Nhiệm vụ 2: Xin chứng chỉ cho máy SIEM

Tạo CSR `work/my.csr` từ khoá ở nhiệm vụ 1, với:

- Subject: `/C=VN/O=Blue Team Lab/CN=siem.blue.lab`
- SAN: `DNS:siem.blue.lab` và `DNS:logs.blue.lab`

Sau đó đọc lại CSR và kiểm tra chữ ký của nó. Tự hỏi: trong file này có khoá riêng không?

<details><summary>💡 Gợi ý 1</summary>Mục 5 bài học. Dùng <code>openssl req -new -key ... -subj "..." -addext "subjectAltName=DNS:...,DNS:..." -out work/my.csr</code>.</details>
<details><summary>💡 Gợi ý 2</summary><code>openssl req -in work/my.csr -noout -text</code> để xem Subject và phần <i>Requested Extensions</i>. Thêm <code>-verify</code> để thấy dòng <code>verify OK</code>.</details>

### Nhiệm vụ 3: Đọc chứng chỉ của portal.lab

Đọc `pki/portal.crt` và ghi:

- **CN của bên phát hành** (Issuer), chỉ phần tên sau `CN=`, vào `issuer.txt`.
- **Toàn bộ tên trong SAN**, mỗi tên một dòng (có cả địa chỉ IP, không cần ghi tiền tố `DNS:`), vào `san.txt`.
- **Ngày hết hạn** dạng `YYYY-MM-DD` (hoặc chép nguyên dòng `notAfter=...`) vào `het-han.txt`.

<details><summary>💡 Gợi ý 1</summary><code>openssl x509 -in pki/portal.crt -noout -issuer -dates -ext subjectAltName</code></details>
<details><summary>💡 Gợi ý 2</summary>Issuer có dạng <code>C=VN, O=..., CN=...</code>: chỉ lấy phần sau <code>CN=</code>. Ngày hết hạn là dòng <code>notAfter</code>. Đổi sang <code>YYYY-MM-DD</code> bằng: <code>date -u -d "Mar 12 12:34:35 2027 GMT" +%F</code> (thay bằng ngày của bạn).</details>

### Nhiệm vụ 4: Kiểm tra TLS của portal.lab bằng s_client

Đây chính là *Lab 1 – Kiểm tra TLS với OpenSSL* trong slide Lesson 11, chạy trên máy chủ của lab.

**Bước 1.** Kết nối **không** có `-CAfile`:

```bash
openssl s_client -connect 127.0.0.1:18750 -servername portal.lab </dev/null
```

Đọc dòng `Verify return code`. Trong 6 điều kiện kiểm tra chứng chỉ, điều kiện nào đang hỏng? Vì sao?

**Bước 2.** Kết nối lại, lần này tin root CA của lab:

```bash
openssl s_client -connect 127.0.0.1:18750 -servername portal.lab -CAfile pki/lab-root-ca.crt </dev/null
```

Từ output của bước 2, ghi:

- **Phiên bản TLS** (ví dụ `TLSv1.2`) vào `tls-version.txt`. Đừng ép phiên bản bằng `-tls1_2` hay `-tls1_3`.
- **Mã số** trong dòng `Verify return code` vào `verify.txt`.

Tự đọc thêm (không chấm): cipher suite là gì, có PFS không, máy chủ gửi bao nhiêu chứng chỉ trong chuỗi.

<details><summary>💡 Gợi ý 1</summary>Output rất dài. Lọc nhanh: thêm <code>2&gt;&amp;1 | grep -E 'Protocol|Cipher is|Verify return code|Temp Key'</code> vào cuối lệnh.</details>
<details><summary>💡 Gợi ý 2</summary>Bảng mã lỗi ở mục 7 bài học: mã <code>20</code> là thiếu CA tin cậy để hoàn thành chuỗi. Có <code>-CAfile</code> rồi thì kết quả mong đợi là <code>0 (ok)</code>.</details>

### Nhiệm vụ 5: Ký số báo cáo ca trực

1. Tách khoá công khai của bạn ra `work/my.pub`.
2. Ký file `work/bao-cao.txt` bằng khoá riêng, SHA-256, lưu chữ ký vào `work/bao-cao.txt.sig`.
3. Tự xác minh lại bằng `work/my.pub` cho tới khi thấy `Verified OK`.

Ký xong thì **đừng sửa** `bao-cao.txt` nữa.

<details><summary>💡 Gợi ý 1</summary>Mục 1 (tách khoá công khai) và mục 2 (ký, xác minh) của bài học: <code>openssl pkey ... -pubout</code>, <code>openssl dgst -sha256 -sign</code>, <code>openssl dgst -sha256 -verify</code>.</details>
<details><summary>💡 Gợi ý 2</summary><code>openssl dgst -sha256 -sign work/my.key -out work/bao-cao.txt.sig work/bao-cao.txt</code></details>

### Nhiệm vụ 6: Bản tin cập nhật nào là thật?

Nhà phát hành `log-shipper` gửi một bản tin kèm chữ ký `ky-so/cap-nhat.txt.sig` và khoá công khai `ky-so/nha-phat-hanh.pub`. Trong thư mục có **hai** bản tin gần giống hệt nhau. Một bản đã bị sửa trên đường truyền. Ghi **tên file thật** (ví dụ `cap-nhat-X.txt`) vào `file-that.txt`.

Nhìn bằng mắt không đủ: hãy xác minh chữ ký.

<details><summary>💡 Gợi ý 1</summary>Xác minh từng file với cùng một chữ ký và cùng một khoá công khai. Chỉ một file cho <code>Verified OK</code>.</details>
<details><summary>💡 Gợi ý 2</summary><code>for f in ky-so/cap-nhat-*.txt; do echo "$f"; openssl dgst -sha256 -verify ky-so/nha-phat-hanh.pub -signature ky-so/cap-nhat.txt.sig "$f"; done</code>. Sau đó dùng <code>diff</code> để xem kẻ giả mạo đã sửa gì.</details>

### Nhiệm vụ 7: HMAC của webhook

Hệ thống SIEM gửi cảnh báo `ky-so/webhook.json` tới hệ thống ticket. Hai bên dùng chung khoá bí mật trong `ky-so/hmac-key.txt`. Tính **HMAC-SHA256** của `webhook.json` và ghi chuỗi hex (64 ký tự) vào `hmac.txt`.

<details><summary>💡 Gợi ý 1</summary>Mục 2 bài học: <code>openssl dgst -sha256 -hmac &lt;khoá&gt; &lt;file&gt;</code>. Khoá lấy từ file bằng <code>"$(cat ky-so/hmac-key.txt)"</code>.</details>
<details><summary>💡 Gợi ý 2</summary>Output có dạng <code>HMAC-SHA2-256(...)= &lt;hex&gt;</code>. Chỉ lấy phần hex: thêm <code>| awk '{print $NF}'</code>.</details>

## 🏆 Thử thách thêm (không chấm điểm)

1. Chạy lại bước 2 của nhiệm vụ 4 với `-verify_hostname evil.lab`, rồi với `-verify_hostname api.portal.lab`. Mã trả về là gì? Đó là điều kiện nào trong 6 điều kiện?
2. Ép `-tls1_2` rồi đọc cipher suite: phần nào là trao đổi khoá, xác thực, mã hoá, băm? Có PFS không? Thử `-tls1_1`: chuyện gì xảy ra và vì sao đó là điều tốt?
3. Chạy `openssl verify -CAfile pki/lab-root-ca.crt pki/portal.crt`, rồi thêm `-untrusted pki/lab-issuing-ca.crt`. Giải thích vì sao kết quả khác nhau.
4. Tạo chứng chỉ **tự ký** 30 ngày từ `work/my.key` (mục 5 bài học). So Subject và Issuer. Vì sao trình duyệt sẽ cảnh báo chứng chỉ này?
5. Viết một vòng `for` in ngày hết hạn của mọi file trong `pki/`, và dùng `-checkend` báo chứng chỉ nào hết hạn trong 100 ngày tới.
6. Chép `webhook.json` ra `/tmp`, đổi `"high"` thành `"low"`, tính lại HMAC. Kẻ tấn công không có khoá có làm ra được HMAC đúng không?

## Chấm điểm

```bash
bash lab.sh check
```

Mục nào ✗ thì đọc gợi ý, sửa file rồi chấm lại, bao nhiêu lần cũng được. Mục NV4 cần máy chủ HTTPS của lab đang chạy. Nếu lab báo `[!]` máy chủ không chạy (ví dụ bạn vừa khởi động lại Kali), chạy lại `bash lab.sh setup`. Lưu ý: setup lại sẽ xoá bài làm cũ.

## Dọn dẹp

```bash
bash lab.sh reset
```

Lệnh này dừng máy chủ HTTPS giả lập và xoá toàn bộ `~/lab/c7-b5`, kể cả khoá riêng bạn đã tạo. Lab không thay đổi gì ngoài thư mục đó.

## Sau khi xong

Trên máy Windows, mở `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx`, sheet **Bài học**, dòng `c7-b5`:

- Trạng thái: **✅ Xong**
- Điểm lab (%), Độ khó (1-5), Tự tin (1-5), Giờ thực tế
- **Chỗ vướng / ghi chú**: ghi thật lòng chỗ nào khó hiểu. AI dựa vào đây để đánh giá sau mỗi course.
