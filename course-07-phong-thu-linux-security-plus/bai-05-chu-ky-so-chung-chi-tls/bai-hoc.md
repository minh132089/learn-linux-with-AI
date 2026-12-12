# Bài 5 · Chữ ký số, chứng chỉ và TLS với openssl

> **Course 7: Phòng thủ Linux theo Security+** · Mã bài: `c7-b5` · ⏱ ~2 giờ · Độ khó: ★★★☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Phân biệt mã hoá bất đối xứng, mã hoá lai (hybrid), HMAC và chữ ký số: mỗi thứ bảo vệ được gì, không bảo vệ được gì.
- Ký một file và xác minh chữ ký bằng `openssl dgst`, tính HMAC cho một thông điệp.
- Đọc chứng chỉ X.509: Subject, Issuer, SAN, thời hạn, Key Usage. Hiểu chuỗi tin cậy Root CA → Intermediate CA → chứng chỉ máy chủ.
- Tạo khoá riêng và CSR đúng chuẩn, và biết vì sao khoá riêng không bao giờ được gửi cho CA.
- Kiểm tra TLS của một dịch vụ bằng `openssl s_client`: phiên bản, cipher suite, bên phát hành, SAN, ngày hết hạn, kết quả xác minh.

## 🛡️ Vì sao quan trọng với cybersecurity

Gần như mọi kết nối quan trọng đều đi qua TLS: web, API, email, VPN, log gửi về SIEM. Khi TLS cấu hình sai, hậu quả rất thật: chứng chỉ hết hạn làm sập dịch vụ, người dùng quen bấm "bỏ qua cảnh báo" nên không nhận ra tấn công nghe lén ở giữa (on-path), máy chủ còn bật TLS 1.0 bị đánh dấu trong mọi báo cáo kiểm thử. Chữ ký số thì bảo vệ chuỗi cung ứng: `apt` chỉ cài gói có chữ ký hợp lệ (c4-b5), và bạn phải biết tự xác minh một bản cập nhật trước khi tin nó.

Blue team dùng `openssl` hằng ngày: kiểm kê chứng chỉ và ngày hết hạn, kiểm tra máy chủ chỉ cho TLS 1.2/1.3, giữ khoá riêng đúng quyền. Pentester cũng chạy đúng các lệnh đó, vì trường SAN thường để lộ thêm tên máy chủ nội bộ.

## 📘 Lý thuyết

### 1. Mã hoá bất đối xứng và mã hoá lai

Ở c6-b5 bạn đã dùng mã hoá **đối xứng**: một mật khẩu (khoá) vừa để khoá vừa để mở. Mã hoá **bất đối xứng** dùng một **cặp khoá** liên quan với nhau về toán học:

- **Khoá công khai** (public key): đưa cho ai cũng được.
- **Khoá riêng** (private key): chỉ chủ sở hữu giữ, tuyệt đối bí mật.

| Bạn muốn | Dùng khoá nào |
|---|---|
| Gửi dữ liệu bí mật cho An | Mã hoá bằng **khoá công khai của An**. Chỉ khoá riêng của An mở được |
| Chứng minh tài liệu do chính bạn tạo | Ký bằng **khoá riêng của bạn** |
| Kiểm tra chữ ký của Bình | Xác minh bằng **khoá công khai của Bình** |

Hai họ thuật toán phổ biến: **RSA** (tối thiểu 2048 bit, slide dùng 3072 bit) và **ECC** (ví dụ P-256, Ed25519), khoá ngắn hơn nhiều mà độ an toàn tương đương.

Mã hoá bất đối xứng **chậm**, nên không ai dùng nó để mã hoá cả tệp lớn. Hệ thống thực tế dùng **mã hoá lai (hybrid)**: dùng bất đối xứng để thoả thuận hoặc bảo vệ một **khoá phiên đối xứng**, rồi dùng khoá phiên đó (AES-GCM, ChaCha20) mã hoá dữ liệu. TLS, SSH, PGP đều làm như vậy.

Tạo và xem khoá:

```bash
openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:3072 -out my.key   # khoá riêng RSA 3072 bit
chmod 600 my.key                                                            # chỉ chủ file đọc/ghi được
openssl pkey -in my.key -pubout -out my.pub                                 # tách khoá công khai ra file riêng
openssl pkey -in my.key -noout -text | head -1                              # xem độ dài khoá
openssl genpkey -algorithm EC -pkeyopt ec_paramgen_curve:P-256 -out ec.key  # khoá ECC
```

```text
Private-Key: (3072 bit, 2 primes)
```

> ⚠️ Khoá riêng giống **con dấu** của bạn. Ai có nó là giả mạo được bạn. Luôn để quyền `600`, không đưa lên Git, không gửi qua email, không dán vào công cụ "kiểm tra chứng chỉ" trên mạng. Ngoài lab, nên đặt passphrase cho khoá (thêm `-aes256` khi tạo) hoặc cất trong HSM/TPM.

### 2. HMAC và chữ ký số

| | Hash (c6-b5) | HMAC | Chữ ký số |
|---|---|---|---|
| Khoá | Không có | Một **khoá bí mật chung** của hai bên | Cặp khoá: ký bằng khoá riêng, xác minh bằng khoá công khai |
| Toàn vẹn (integrity) | ✅ nếu hash đến từ nguồn tin cậy | ✅ | ✅ |
| Xác thực nguồn gốc | ❌ | ✅ | ✅ |
| Chống chối bỏ (non-repudiation) | ❌ | ❌ vì **cả hai bên** đều có khoá | ✅ chỉ người giữ khoá riêng ký được |
| Bí mật (confidentiality) | ❌ | ❌ | ❌ tài liệu đã ký vẫn đọc được |

**Quy trình chữ ký số:**

1. Người ký tính hash của tài liệu.
2. Người ký dùng **khoá riêng** ký lên giá trị hash đó.
3. Gửi tài liệu kèm chữ ký.
4. Người nhận tự tính hash tài liệu nhận được, dùng **khoá công khai** của người ký kiểm tra chữ ký. Khớp nghĩa là tài liệu không bị sửa **và** đúng do người đó ký.

`openssl dgst` làm cả hai việc: tự băm rồi ký.

```bash
openssl dgst -sha256 -sign my.key -out bao-cao.txt.sig bao-cao.txt                 # ký
openssl dgst -sha256 -verify my.pub -signature bao-cao.txt.sig bao-cao.txt         # xác minh
```

```text
Verified OK
```

Sửa tài liệu dù chỉ thêm một dòng, xác minh lại sẽ thất bại (mã thoát `1`, dùng được trong script):

```text
...:error:02000068:rsa routines:ossl_rsa_verify:bad signature:...
Verification failure
```

**HMAC** dùng khi hai bên đã chia sẻ trước một khoá bí mật, ví dụ webhook giữa hai hệ thống, token JWT kiểu HS256:

```bash
openssl dgst -sha256 -hmac "$(cat hmac-key.txt)" webhook.json
```

```text
HMAC-SHA2-256(webhook.json)= 4038bcdedf10b794c9eebaafe5fb11ba89eab6ea774c0b67274431ccc717fc47
```

Bên nhận tính lại HMAC bằng cùng khoá rồi so sánh. Khác một ký tự trong thông điệp hoặc sai khoá là ra giá trị khác hẳn.

> 💡 OpenSSL bản cũ (1.1) in `HMAC-SHA256(...)`, bản 3.x in `HMAC-SHA2-256(...)`. Giá trị hex giống nhau. Như ở c6-b5, khoá truyền trên dòng lệnh sẽ hiện trong `ps`. Trong lab thì chấp nhận được; hệ thống thật tính HMAC trong code, đọc khoá từ file quyền `600`.

### 3. PKI, CA và chứng chỉ X.509

Chữ ký số chỉ có ý nghĩa khi bạn chắc **khoá công khai này đúng là của người đó**. **PKI** (hạ tầng khoá công khai) trả lời câu hỏi ấy:

- **CA** (Certificate Authority) xác minh danh tính, rồi **ký** lên chứng chỉ. *Public CA* (Let's Encrypt, DigiCert) được hệ điều hành và trình duyệt tin sẵn. *Private CA* do tổ chức tự vận hành, chỉ được tin khi root của nó được cài vào trust store.
- **RA** (Registration Authority) giúp CA xác minh danh tính và nhận CSR, thường không tự ký.
- **Chứng chỉ X.509** = khoá công khai + danh tính + thời hạn + phần mở rộng + **chữ ký của CA**. Chứng chỉ **không bao giờ** chứa khoá riêng.

| Đuôi file | Nội dung |
|---|---|
| `.crt`, `.cer`, `.pem` | Chứng chỉ dạng chữ (base64), có dòng `-----BEGIN CERTIFICATE-----` |
| `.der` | Chứng chỉ dạng nhị phân |
| `.key` | Khoá riêng. Phải là quyền `600` |
| `.csr` | Yêu cầu cấp chứng chỉ (mục 5) |
| `.p12`, `.pfx` | Chứng chỉ **kèm khoá riêng**, khoá bằng mật khẩu. Bảo vệ như khoá riêng |

Đọc chứng chỉ:

```bash
openssl x509 -in portal.crt -noout -subject -issuer -dates      # ai, do ai cấp, hiệu lực
openssl x509 -in portal.crt -noout -ext subjectAltName          # các tên hợp lệ
openssl x509 -in portal.crt -noout -text | less                 # xem toàn bộ
openssl x509 -in portal.crt -noout -fingerprint -sha256         # dấu vân tay để đối chiếu
```

Output mẫu (chứng chỉ trong lab của bài này):

```text
subject=C=VN, O=ACME Lab, CN=portal.lab
issuer=C=VN, O=Lab Blue Team, CN=Lab Issuing CA 01
notBefore=Dec 12 12:34:35 2026 GMT
notAfter=Mar 12 12:34:35 2027 GMT
X509v3 Subject Alternative Name:
    DNS:portal.lab, DNS:www.portal.lab, DNS:api.portal.lab, IP Address:127.0.0.1
```

| Trường | Ý nghĩa |
|---|---|
| Subject | Chứng chỉ này cấp cho ai |
| Issuer | CA nào đã ký chứng chỉ |
| Validity (`notBefore`, `notAfter`) | Hiệu lực từ ngày nào đến ngày nào, tính theo giờ **GMT** |
| Subject Alternative Name (SAN) | Danh sách tên miền, địa chỉ IP mà chứng chỉ hợp lệ |
| Key Usage, Extended Key Usage | Khoá được dùng vào việc gì: ký, trao đổi khoá, xác thực máy chủ web... |
| Basic Constraints | `CA:TRUE` là chứng chỉ của CA, `CA:FALSE` là chứng chỉ cuối (leaf) |
| CRL Distribution Points, Authority Information Access | Nơi kiểm tra chứng chỉ đã bị thu hồi chưa (mục 6) |

### 4. Chuỗi tin cậy (chain of trust)

```text
Lab Root CA            tự ký, nằm trong trust store, thường cất offline
└── Lab Issuing CA 01  được Root ký; đây là CA trung gian, ký chứng chỉ cho máy chủ
    └── portal.lab     chứng chỉ cuối (leaf) của máy chủ
```

Root CA ít khi ký trực tiếp, để khoá riêng của root ít bị phơi ra. Client kiểm tra **từng mắt xích**: chữ ký, thời hạn, và cuối cùng root có nằm trong trust store không.

```bash
openssl verify -CAfile lab-root-ca.crt -untrusted lab-issuing-ca.crt portal.crt   # đủ chuỗi
openssl verify -CAfile lab-root-ca.crt portal.crt                                 # thiếu CA trung gian
```

```text
portal.crt: OK

C=VN, O=ACME Lab, CN=portal.lab
error 20 at 0 depth lookup: unable to get local issuer certificate
error portal.crt: verification failed
```

Vì vậy máy chủ phải gửi kèm chứng chỉ trung gian ("chuỗi đầy đủ"). Quên gửi là lỗi cấu hình rất hay gặp.

Trust store của Kali nằm ở `/etc/ssl/certs/` (bản gộp: `/etc/ssl/certs/ca-certificates.crt`). Muốn máy tin một private CA, quản trị viên chép file `.crt` vào `/usr/local/share/ca-certificates/` rồi chạy `sudo update-ca-certificates`. Trong lab, bạn **không** làm vậy mà truyền root qua `-CAfile` cho từng lệnh, để không đụng vào trust store của máy.

### 5. Tạo khoá và CSR; SAN, wildcard, tự ký

Quy trình xin chứng chỉ:

```text
Tạo cặp khoá → Tạo CSR → Gửi CSR cho CA → CA xác minh và ký → Cài chứng chỉ lên máy chủ
```

**CSR** (Certificate Signing Request) chứa: khoá công khai, thông tin Subject (CN, O, C), SAN, các phần mở rộng muốn xin, và một chữ ký bằng khoá riêng để chứng minh bạn đang giữ khoá đó. **Khoá riêng ở lại máy chủ, không bao giờ gửi cho CA.**

```bash
openssl req -new -key my.key -out my.csr \
  -subj "/C=VN/O=Blue Team Lab/CN=siem.blue.lab" \
  -addext "subjectAltName=DNS:siem.blue.lab,DNS:logs.blue.lab"
openssl req -in my.csr -noout -text      # đọc lại CSR
openssl req -in my.csr -noout -verify    # chữ ký trong CSR có hợp lệ không
```

```text
Certificate Request:
    Data:
        Version: 1 (0x0)
        Subject: C=VN, O=Blue Team Lab, CN=siem.blue.lab
        Subject Public Key Info:
            Public Key Algorithm: rsaEncryption
                Public-Key: (3072 bit)
        Attributes:
            Requested Extensions:
                X509v3 Subject Alternative Name:
                    DNS:siem.blue.lab, DNS:logs.blue.lab
    Signature Algorithm: sha256WithRSAEncryption
Certificate request self-signature verify OK
```

- **SAN mới là trường dùng để khớp tên.** Trình duyệt hiện đại bỏ qua CN khi so tên máy chủ. Thiếu SAN là chứng chỉ bị từ chối.
- **Wildcard** `*.portal.lab` khớp **một** nhãn: `www.portal.lab` khớp, nhưng `a.api.portal.lab` và `portal.lab` thì **không**. Một khoá riêng dùng cho rất nhiều dịch vụ, lộ một lần là ảnh hưởng tất cả.
- **Tự ký (self-signed)**: ký bằng chính khoá riêng của mình, Issuer trùng Subject. Vẫn mã hoá được, nhưng **không chứng minh danh tính** với client nào chưa được phân phối sẵn chứng chỉ đó. Chỉ hợp cho lab:

```bash
openssl req -x509 -new -key my.key -sha256 -days 30 \
  -subj "/CN=self.lab" -addext "subjectAltName=DNS:self.lab" -out self.crt
openssl x509 -in self.crt -noout -subject -issuer     # subject=CN=self.lab, issuer=CN=self.lab
```

### 6. Thu hồi chứng chỉ: CRL và OCSP

Chứng chỉ cần bị **thu hồi** (revoke) trước hạn khi: khoá riêng bị lộ, CA cấp sai, thiết bị bị mất, chủ thể không còn được phép dùng. Hết hạn tự nhiên thì gọi là **expiration**, không phải revocation.

| Cơ chế | Cách làm |
|---|---|
| **CRL** | CA công bố **danh sách** các chứng chỉ đã thu hồi. Client tải về, kiểm tra cục bộ. Không hoàn toàn tức thời |
| **OCSP** | Client hỏi trạng thái **một** chứng chỉ: good, revoked hay unknown. Gần thời gian thực hơn |
| **OCSP stapling** | Máy chủ gửi kèm câu trả lời OCSP trong lúc bắt tay TLS. Client đỡ phải hỏi CA, nhanh và riêng tư hơn |

```bash
openssl x509 -in cert.crt -noout -ocsp_uri                        # địa chỉ OCSP (trống nếu không có)
openssl x509 -in cert.crt -noout -text | grep -A3 'CRL Distribution'
openssl s_client -connect host:443 -servername host -status </dev/null | grep -i 'OCSP'
```

CA của lab là CA riêng, không có CRL hay OCSP, nên các lệnh trên trả về rỗng. Thử với một website thật nếu máy có Internet.

### 7. TLS và openssl s_client

TLS bảo vệ **kênh truyền**: bí mật, toàn vẹn, xác thực máy chủ. TLS **không** chống được SQL injection, XSS, lỗi phân quyền hay mã độc trên máy người dùng. Ổ khoá trên trình duyệt chỉ nói "kênh được mã hoá và chứng chỉ được chấp nhận", không nói "website này tử tế".

| Phiên bản | Tình trạng |
|---|---|
| SSL 2.0 / 3.0 | Đã loại bỏ, không dùng |
| TLS 1.0 / 1.1 | Lỗi thời. OpenSSL trên Kali từ chối luôn ở phía client |
| TLS 1.2 | Chỉ bật khi cần tương thích |
| TLS 1.3 | Ưu tiên. Luôn có PFS, bộ cipher gọn hơn |

Bắt tay TLS rút gọn: ClientHello (phiên bản, cipher, số ngẫu nhiên) → ServerHello (chọn phiên bản, cipher) → máy chủ gửi chứng chỉ, client xác minh chuỗi → hai bên thoả thuận khoá bằng **ECDHE** → Finished (kiểm tra toàn vẹn cả quá trình).

Kiểm tra một dịch vụ TLS:

```bash
openssl s_client -connect 127.0.0.1:18750 -servername portal.lab -CAfile lab-root-ca.crt </dev/null
```

- `-connect máy:cổng`: nơi cần kiểm tra.
- `-servername`: gửi tên miền (SNI), vì một IP có thể chứa nhiều website.
- `-CAfile`: tin thêm root này khi xác minh (thay cho trust store).
- `</dev/null`: không có nó, `s_client` sẽ ngồi chờ bạn gõ dữ liệu. Lỡ bị treo thì bấm `Ctrl+C`.

Output (rút gọn) và chỗ cần đọc:

```text
depth=2 C=VN, O=Lab Blue Team, CN=Lab Root CA
verify return:1
depth=1 C=VN, O=Lab Blue Team, CN=Lab Issuing CA 01
verify return:1
depth=0 C=VN, O=ACME Lab, CN=portal.lab
verify return:1
---
Certificate chain
 0 s:C=VN, O=ACME Lab, CN=portal.lab                       ← chứng chỉ máy chủ (s = subject)
   i:C=VN, O=Lab Blue Team, CN=Lab Issuing CA 01           ← bên phát hành (i = issuer)
   v:NotBefore: Dec 12 12:34:35 2026 GMT; NotAfter: Mar 12 12:34:35 2027 GMT
 1 s:C=VN, O=Lab Blue Team, CN=Lab Issuing CA 01           ← máy chủ gửi kèm CA trung gian
   i:C=VN, O=Lab Blue Team, CN=Lab Root CA
---
Peer Temp Key: X25519, 253 bits                             ← khoá tạm thời (ECDHE) → có PFS
Verification: OK
---
New, TLSv1.3, Cipher is TLS_AES_256_GCM_SHA384             ← phiên bản và cipher suite
Protocol: TLSv1.3
Verify return code: 0 (ok)                                  ← kết quả xác minh chuỗi
```

Trên Kali bản mới, dòng thoả thuận khoá có thể ghi tên nhóm lai hậu lượng tử, ví dụ `X25519MLKEM768`. Ý nghĩa vẫn vậy: khoá tạm thời cho từng phiên.

**Mã `Verify return code`** cho biết client đã kiểm tra hỏng ở đâu. Đối chiếu với 6 điều kiện kiểm tra chứng chỉ trong slide:

| Client kiểm tra | Lỗi khi hỏng | Mã |
|---|---|---|
| Còn hiệu lực | `certificate has expired` / `certificate is not yet valid` | 10 / 9 |
| Do CA tin cậy phát hành | `self-signed certificate` / `unable to get local issuer certificate` | 18 / 20 |
| Chuỗi đầy đủ | `unable to verify the first certificate` | 21 |
| SAN khớp tên | `hostname mismatch` | 62 |
| Không bị thu hồi | `certificate revoked` | 23 |
| Thuật toán đủ mạnh | `CA signature digest algorithm too weak` / `EE certificate key too weak` | 68 / 66 |

> ⚠️ `s_client` **mặc định không so tên** máy chủ với SAN và không kiểm tra thu hồi. Nó cũng vẫn kết nối dù xác minh hỏng, chỉ báo mã lỗi. Muốn kiểm tra tên, thêm `-verify_hostname portal.lab`. Muốn dừng ngay khi lỗi, thêm `-verify_return_error`.

Các biến thể hay dùng:

```bash
openssl s_client -connect host:443 -servername host -brief </dev/null       # tóm tắt vài dòng
openssl s_client -connect host:443 -servername host -tls1_2 </dev/null      # ép TLS 1.2
openssl s_client -connect host:443 -servername host -tls1_3 </dev/null      # ép TLS 1.3
openssl s_client -connect host:443 -servername host -showcerts </dev/null   # in cả chuỗi chứng chỉ
# Lấy chứng chỉ từ máy chủ rồi đọc ngay:
openssl s_client -connect host:443 -servername host </dev/null 2>/dev/null | openssl x509 -noout -issuer -dates -ext subjectAltName
```

**Cipher suite** cho biết thuật toán của phiên:

- TLS 1.2: `ECDHE-RSA-AES256-GCM-SHA384` = trao đổi khoá **ECDHE** (tạm thời, có PFS) + xác thực máy chủ bằng **RSA** + mã hoá **AES-256-GCM** + hàm băm **SHA-384**. (Tên chuẩn IANA: `TLS_ECDHE_RSA_WITH_AES_256_GCM_SHA384`.)
- TLS 1.3: `TLS_AES_256_GCM_SHA384` chỉ ghi phần mã hoá đối xứng và băm. Trao đổi khoá và chữ ký được thoả thuận riêng.

**PFS** (Perfect Forward Secrecy): mỗi phiên dùng khoá tạm thời riêng. Nếu sau này khoá riêng dài hạn của máy chủ bị lộ, kẻ tấn công vẫn **không** giải mã được các phiên cũ đã ghi lại. Dấu hiệu trong output: cipher có `ECDHE`/`DHE`, hoặc có dòng `Peer Temp Key`.

### 8. Quản lý khoá và chứng chỉ trên Linux

- Khoá riêng của dịch vụ thường ở `/etc/ssl/private/` (thư mục quyền `710`, nhóm `ssl-cert`). File khoá để `600` hoặc `640 root:ssl-cert`. Kiểm tra định kỳ bằng `ls -l`.
- **Kiểm kê** chứng chỉ và ngày hết hạn là gốc của mọi thứ (slide gọi là nền tảng của *crypto agility*):

```bash
for c in *.crt; do printf '%-22s ' "$c"; openssl x509 -in "$c" -noout -enddate; done
openssl x509 -in portal.crt -noout -checkend $((30 * 24 * 3600)) && echo "Còn hạn trên 30 ngày" || echo "SẮP HẾT HẠN"
```

- `-checkend N` trả mã thoát `1` nếu chứng chỉ hết hạn trong N giây tới. Đặt lệnh này vào cron (c4-b4) là có cảnh báo tự động.
- Mỗi khoá có **thời gian sử dụng tối đa** (cryptoperiod), hết hạn thì thay. Lộ khoá thì **thu hồi** chứng chỉ ngay, tạo khoá mới, không dùng lại khoá cũ.
- Root CA quan trọng nhất: cất offline hoặc trong HSM, cần nhiều người cùng duyệt (M-of-N) mới được dùng.

## 🎓 Góc Security+

| Khái niệm trên slide | Làm trên Linux |
|---|---|
| Mã hoá bất đối xứng, RSA, ECC (Lesson 3) | `openssl genpkey -algorithm RSA ...` hoặc `-algorithm EC` |
| Hybrid encryption (Lesson 3) | TLS: ECDHE thoả thuận khoá phiên, AES-GCM mã hoá dữ liệu (đọc dòng `Cipher`) |
| HMAC (Lesson 3) | `openssl dgst -sha256 -hmac <khoá> file` |
| Quy trình chữ ký số (Lesson 3) | `openssl dgst -sha256 -sign` rồi `-verify` |
| PKI, CA, chain of trust (Lesson 3) | `openssl verify -CAfile root -untrusted intermediate leaf`; trust store `/etc/ssl/certs` |
| Cấu trúc X.509 (Lesson 3) | `openssl x509 -noout -subject -issuer -dates -ext subjectAltName`, `-text` |
| CSR, private key không gửi cho CA (Lesson 3) | `openssl req -new -subj ... -addext subjectAltName=...`, `openssl req -noout -text -verify` |
| SAN, wildcard, self-signed (Lesson 3) | `-addext "subjectAltName=DNS:..."`; `openssl req -x509 -days 30` |
| CRL, OCSP, OCSP stapling (Lesson 3) | `openssl x509 -ocsp_uri`, `openssl s_client -status` |
| Key management (Lesson 3) | `chmod 600`, `/etc/ssl/private`, `openssl x509 -checkend` |
| Phiên bản TLS, 6 kiểm tra chứng thư (Lesson 11) | `openssl s_client -tls1_2/-tls1_3`, mã `Verify return code`, `-verify_hostname` |
| Cipher suite, PFS (Lesson 11) | Dòng `Cipher is ...`, `Peer Temp Key` |
| Lab 1: Kiểm tra TLS với OpenSSL (Lesson 11) | Nhiệm vụ 4 của lab bài này, chạy với máy chủ `portal.lab` trên 127.0.0.1 |

> 🎯 Mẹo thi: HMAC cho **toàn vẹn + xác thực**, không có **chống chối bỏ**. Chữ ký số có thêm chống chối bỏ nhưng **không** giữ bí mật. CSR chứa **khoá công khai**, không bao giờ chứa khoá riêng. Revocation khác expiration.

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Tác dụng | Ví dụ |
|---|---|---|
| `openssl genpkey` | Tạo khoá riêng | `openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:3072 -out my.key` |
| `openssl pkey -pubout` | Tách khoá công khai | `openssl pkey -in my.key -pubout -out my.pub` |
| `openssl dgst -sign` / `-verify` | Ký / xác minh chữ ký | `openssl dgst -sha256 -verify my.pub -signature f.sig f` |
| `openssl dgst -hmac` | Tính HMAC | `openssl dgst -sha256 -hmac "$(cat key.txt)" msg.json` |
| `openssl req -new` | Tạo CSR | `openssl req -new -key my.key -subj "/CN=x" -addext "subjectAltName=DNS:x" -out my.csr` |
| `openssl req -x509` | Tạo chứng chỉ tự ký | `openssl req -x509 -new -key my.key -days 30 -subj "/CN=x" -out x.crt` |
| `openssl x509 -noout` | Đọc chứng chỉ | `openssl x509 -in c.crt -noout -issuer -dates -ext subjectAltName` |
| `openssl x509 -checkend` | Sắp hết hạn chưa | `openssl x509 -in c.crt -noout -checkend 2592000` |
| `openssl verify` | Xác minh chuỗi tin cậy | `openssl verify -CAfile root.crt -untrusted inter.crt c.crt` |
| `openssl s_client` | Kiểm tra dịch vụ TLS | `openssl s_client -connect h:443 -servername h </dev/null` |

## ⚠️ Lỗi hay gặp

- **`s_client` đứng im không trả lại dấu nhắc**: nó đang chờ bạn gõ dữ liệu. Thêm `</dev/null` vào cuối lệnh, hoặc bấm `Ctrl+C`.
- **`Verify return code: 20 (unable to get local issuer certificate)`**: máy bạn chưa tin root CA, hoặc máy chủ quên gửi CA trung gian. Đây là lỗi **niềm tin**, không phải kết nối hỏng. Với private CA, thêm `-CAfile root.crt`.
- **Mã `0 (ok)` dù gõ sai tên máy chủ**: `s_client` không so tên nếu không có `-verify_hostname`.
- **`Verification failure` khi xác minh chữ ký**: file đã bị sửa (kể cả thêm một dấu xuống dòng), dùng sai khoá công khai, hoặc lúc ký và lúc xác minh dùng thuật toán băm khác nhau (`-sha256` phải giống nhau).
- **Ký bằng file `.pub`**: lệnh báo không đọc được khoá riêng. Ký luôn dùng **khoá riêng**, xác minh mới dùng khoá công khai.
- **Quên `chmod 600` khoá riêng**: ai trong nhóm cũng đọc được. Đây là một phát hiện thường gặp khi audit.
- **Chỉ đặt CN, quên SAN** (hoặc quên mục `IP:` khi truy cập bằng địa chỉ IP): trình duyệt và `-verify_hostname` sẽ báo không khớp tên.
- **Đọc ngày hết hạn theo giờ Việt Nam**: `notAfter` tính theo **GMT**, chênh 7 tiếng.

## ✅ Tự kiểm tra nhanh

1. HMAC và chữ ký số đều chứng minh dữ liệu không bị sửa. Cái nào cho **chống chối bỏ**, vì sao?
   <details><summary>Đáp án</summary>Chữ ký số. Chỉ người giữ khoá riêng mới ký được. Với HMAC, cả hai bên cùng biết khoá bí mật nên không chứng minh được bên nào đã tạo ra giá trị đó.</details>
2. Trong quy trình xin chứng chỉ, máy chủ gửi gì cho CA? Thứ gì tuyệt đối không gửi?
   <details><summary>Đáp án</summary>Gửi <b>CSR</b> (khoá công khai, Subject, SAN, chữ ký chứng minh có khoá riêng). Không bao giờ gửi <b>khoá riêng</b>.</details>
3. `s_client` báo `Verify return code: 20` khi kết nối tới một dịch vụ nội bộ dùng private CA. Nghĩa là gì, xử lý ra sao?
   <details><summary>Đáp án</summary>Client không tìm được CA cấp trên đáng tin để hoàn thành chuỗi. Thêm <code>-CAfile</code> trỏ tới root của private CA (hoặc cài root đó vào trust store bằng <code>update-ca-certificates</code>). Kiểm tra cả việc máy chủ có gửi kèm CA trung gian không.</details>
4. Chứng chỉ wildcard `*.portal.lab` có dùng được cho `portal.lab` và `a.api.portal.lab` không?
   <details><summary>Đáp án</summary>Không cho cả hai. Wildcard chỉ thay đúng một nhãn, nên chỉ khớp kiểu <code>www.portal.lab</code>, <code>api.portal.lab</code>.</details>
5. Output có `Peer Temp Key: X25519` và cipher TLS 1.2 bắt đầu bằng `ECDHE`. Điều đó nói gì về PFS?
   <details><summary>Đáp án</summary>Phiên dùng khoá trao đổi tạm thời (ECDHE), nên có PFS: lộ khoá riêng dài hạn của máy chủ sau này cũng không giải mã được phiên cũ.</details>
6. Viết lệnh trả mã thoát khác 0 nếu `web.crt` hết hạn trong 14 ngày tới.
   <details><summary>Đáp án</summary><code>openssl x509 -in web.crt -noout -checkend $((14 * 24 * 3600))</code></details>

## 🔗 Tham khảo thêm

- 🎓 Slide Security+ ở trung tâm: Lesson 3 – Mã hoá bất đối xứng & Hybrid Encryption, HMAC và Chữ ký số, PKI (CA, cấu trúc X.509, Chain of Trust, CSR, SAN/Wildcard/Self-signed, Certificate Revocation, Key Management, Demo tạo Private Key và CSR); Lesson 11 – TLS (phiên bản, kiểm tra chứng thư số, Cipher Suite, PFS), Lab 1 Kiểm tra TLS với OpenSSL
- LabEx: *Crypto › Generate X.509 Certificates*; *Cyber Labs › Introduction to Encryption with OpenSSL*
- `man openssl-req`, `man openssl-x509`, `man openssl-verify`, `man openssl-s_client`, `man openssl-dgst`
- testssl.sh, công cụ quét cấu hình TLS (có trong kho Kali: `sudo apt install testssl.sh`): <https://testssl.sh/>
- Mozilla SSL Configuration Generator: <https://ssl-config.mozilla.org/>

---

➡️ **Tiếp theo:** làm [KALI-LAB/c7-b5/lab.md](../../KALI-LAB/c7-b5/lab.md) (trên Kali: `cd ~/learn-linux/c7-b5`)
