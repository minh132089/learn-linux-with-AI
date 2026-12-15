# Cheatsheet · Course 7: Phòng thủ Linux theo Security+

> Tổng hợp nhanh 6 bài (`c7-b1` → `c7-b6`) — tra cứu khi làm lab.

---

## 1. Hardening theo baseline với Lynis (`c7-b1`)

| Lệnh | Tác dụng | Ghi chú |
|---|---|---|
| `systemctl list-unit-files --type=service --state=enabled` | Dịch vụ tự bật khi khởi động | Thêm `--no-legend` khi đếm |
| `systemctl list-units --type=service --state=running` | Dịch vụ đang chạy lúc này | |
| `sudo ss -tlnp` | Cổng TCP đang nghe kèm tiến trình | |
| `sudo systemctl disable --now cups` | Tắt ngay và không tự bật lại | Đừng chỉ `stop` |
| `sudo lynis audit system` | Audit hardening toàn máy | Cần sudo, Lynis chỉ đọc |
| `sudo lynis show details SSH-7408` | Giải thích một mã kiểm tra | |
| `diff a.txt b.txt` | So hai file theo từng dòng | Tìm drift |
| `comm -13 a.txt b.txt` | Dòng chỉ có ở file thứ hai | Đầu vào phải đã `sort` |

### 🧩 `sudo lynis audit system`

**Khuôn:** `sudo lynis audit system [--quiet --report-file FILE]`

Ví dụ mổ xẻ: `sudo lynis audit system --quiet --report-file ~/lynis.dat`

| Mảnh | Nghĩa |
|---|---|
| `sudo` | Chạy quyền root để mọi kiểm tra đều đọc được file hệ thống |
| `lynis audit system` | Audit toàn máy, báo warning, suggestion và hardening index |
| `--quiet` | Chạy im lặng, hầu như không in gì ra màn hình |
| `--report-file` | Lưu báo cáo dạng máy đọc được vào file chỉ định |
| `~/lynis.dat` | File báo cáo chọn sẵn; do root tạo nên lấy lại quyền bằng `sudo chown "$USER": file` |

**Đọc thành câu:** "Audit hardening cả máy bằng quyền root, chạy im lặng và lưu báo cáo vào `~/lynis.dat`."

**Ví dụ từ dễ tới khó:**

```bash
# Cài nếu chưa có
sudo apt install -y lynis
# Audit đầy đủ, in kết quả ra màn hình
sudo lynis audit system
# Tra cứu một mã kiểm tra cụ thể
sudo lynis show details SSH-7408
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| `lynis audit system` (quên sudo) | `sudo lynis audit system` | Chế độ non-privileged bỏ qua nhiều kiểm tra, hardening index không đáng tin |
| `sudo systemctl stop cups` | `sudo systemctl disable --now cups` | `stop` chỉ tắt lần này, khởi động sau dịch vụ lại chạy |

### 🧩 `comm -13`

**Khuôn:** `comm -13 <FILE_BASELINE> <FILE_HIỆN_TẠI>`

Ví dụ mổ xẻ: `comm -13 baseline.txt now.txt`

| Mảnh | Nghĩa |
|---|---|
| `comm` | So hai file đã được `sort`, in theo ba cột |
| `-13` | Ẩn cột 1 (chỉ có ở file đầu) và cột 3 (có ở cả hai), chỉ giữ dòng riêng của file sau |
| `baseline.txt` | Bản chụp cũ: danh sách dịch vụ/cổng lúc đạt baseline |
| `now.txt` | Bản chụp mới, cũng đã sort |

**Đọc thành câu:** "Hiện những dòng mới xuất hiện trong `now.txt` so với `baseline.txt` — tức configuration drift."

**Ví dụ từ dễ tới khó:**

```bash
# Chụp baseline danh sách dịch vụ tự bật
systemctl list-unit-files --type=service --state=enabled --no-legend | sort > baseline.txt
# Chụp lại sau một thời gian
systemctl list-unit-files --type=service --state=enabled --no-legend | sort > now.txt
# Chỉ thấy dịch vụ mới so với baseline
comm -13 baseline.txt now.txt
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| Chép thẳng output `ss` hai lần ra file rồi `diff` | Chỉ lấy cột địa chỉ:cổng rồi sort rồi mới so | PID và thứ tự dòng thay đổi, dòng nào cũng "khác" |
| Đếm dịch vụ quên `--type=service --no-legend` | Đủ cả ba tuỳ chọn rồi mới `wc -l` | Quên thì đếm lẫn socket, timer và cả dòng tiêu đề |

---

## 2. Vá lỗi và quản lý lỗ hổng (`c7-b2`)

| Lệnh | Tác dụng | Ghi chú |
|---|---|---|
| `sudo apt update` | Làm mới danh sách gói có bản mới | Không cài gì cả, chạy trước tiên |
| `apt list --upgradable` | Liệt kê gói chờ vá | Dòng "Listing..." không phải gói |
| `apt-cache policy openssl` | Bản đang cài so với bản trong kho | So `Installed` và `Candidate` |
| `sudo apt install --only-upgrade openssl` | Chỉ nâng cấp một gói | Remediation |
| `zgrep -n CVE- changelog.Debian.gz` | Tìm CVE trong changelog | Nhận diện false positive do backport |
| `dpkg --compare-versions A gt B` | So hai phiên bản Debian | Đừng so bằng mắt |
| `uname -r` | Kernel đang chạy | Vá kernel phải khởi động lại mới xong |

### 🧩 `zgrep` tìm CVE trong changelog

**Khuôn:** `zgrep -n <MẪU TÌM KIẾM> <FILE_GZ>`

Ví dụ mổ xẻ: `zgrep -n CVE- changelog.Debian.gz`

| Mảnh | Nghĩa |
|---|---|
| `zgrep` | grep cho file còn nén `.gz`, khỏi cần giải nén |
| `-n` | In số dòng |
| `CVE-` | Mẫu tìm: các chuỗi bắt đầu bằng `CVE-`, ví dụ CVE-2024-6387 |
| `changelog.Debian.gz` | Nhật ký thay đổi của gói, nằm trong `/usr/share/doc/TÊN_GÓI/` |

**Đọc thành câu:** "Tìm các dòng có nhắc CVE trong changelog của gói để xem Debian đã backport bản vá chưa."

**Ví dụ từ dễ tới khó:**

```bash
# Xem gói đã cài có tài liệu changelog ở đâu
ls /usr/share/doc/tar/
# Tìm các dòng nhắc CVE
zgrep -n CVE- /usr/share/doc/tar/changelog.Debian.gz
# Đếm số mã CVE khác nhau (không phải số dòng nhắc)
zgrep -oE 'CVE-[0-9]+-[0-9]+' /usr/share/doc/tar/changelog.Debian.gz | sort -u | wc -l
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| `apt list --upgradable \| wc -l` để đếm số gói | Trừ 1 vì có dòng "Listing... Done" | Dòng đó không phải gói, đếm thừa một |
| `zgrep -c CVE- ...` để đếm số CVE | `zgrep -oE ... \| sort -u \| wc -l` | `-c` đếm số dòng; một CVE được nhắc nhiều lần |

---

## 3. Chính sách mật khẩu và khoá tài khoản (PAM) (`c7-b3`)

| Lệnh | Tác dụng | Ghi chú |
|---|---|---|
| `grep -v '^#' /etc/pam.d/common-password` | Đọc cấu hình đổi mật khẩu | Chỉ đọc, không sửa tay khi làm lab |
| `echo 'MAT_KHAU' \| pwscore` | Chấm điểm mật khẩu 0–100 | Không đổi mật khẩu thật |
| `sudo faillock` | Xem các lần đăng nhập sai được ghi lại | Do `pam_faillock` |
| `sudo faillock --user kali --reset` | Xoá bộ đếm sai = mở khoá | |
| `sudo chage -l labuser7` | Xem tuổi mật khẩu, hạn tài khoản | Cần sudo |
| `sudo chage -M 90 labuser7` | Đặt mật khẩu tối đa 90 ngày | NIST: không ép đổi định kỳ |
| `sudo chage -d 0 labuser7` | Bắt đổi mật khẩu ở lần đăng nhập tới | Khi có bằng chứng bị lộ |
| `sudo chage -E 2027-06-30 labuser7` | Đặt ngày hết hạn tài khoản | `chage -E 0` là hết hạn ngay |
| `sudo usermod -L labuser7` | Khoá mật khẩu | SSH key vẫn vào được, thêm `chage -E 0` |

### 🧩 `pwscore`

**Khuôn:** `echo '<MAT_KHAU>' | pwscore`

Ví dụ mổ xẻ: `echo 'hoc-linux-moi-ngay-tren-kali' | pwscore`

| Mảnh | Nghĩa |
|---|---|
| `echo` | In ra chữ, ở đây để đưa vào lệnh sau |
| `'hoc-linux-moi-ngay-tren-kali'` | Mật khẩu đem chấm điểm; luôn đặt trong nháy đơn |
| `\|` | Pipe: chuyển kết quả sang lệnh kế tiếp |
| `pwscore` | Chấm mật khẩu 0–100 theo đúng `pwquality.conf`; trượt thì in lý do |

**Đọc thành câu:** "Chấm độ mạnh của mật khẩu 'hoc-linux-moi-ngay-tren-kali' mà không đổi mật khẩu thật."

**Ví dụ từ dễ tới khó:**

```bash
# Cài công cụ chấm điểm kèm từ điển cracklib (nếu thiếu)
sudo apt install -y libpwquality-tools cracklib-runtime
# Mật khẩu theo từ điển sẽ bị từ chối
echo 'password' | pwscore
# Mật khẩu dài, đa dạng thì được điểm cao
echo 'hoc-linux-moi-ngay-tren-kali' | pwscore
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| `echo "MatKhau!123" \| pwscore` | `echo 'MatKhau!123' \| pwscore` | Trong nháy kép, zsh hiểu `!` là gọi lại lịch sử và báo "event not found" |
| Gặp `pwscore: command not found` rồi bỏ cuộc | `sudo apt install -y libpwquality-tools` | Công cụ nằm ở gói riêng, chưa cài mặc định |

### 🧩 `faillock`

**Khuôn:** `sudo faillock [--user <TÊN_USER> [--reset]]`

Ví dụ mổ xẻ: `sudo faillock --user kali --reset`

| Mảnh | Nghĩa |
|---|---|
| `sudo` | Đọc và xoá bộ đếm của mọi user cần quyền root |
| `faillock` | Xem và mở khoá tài khoản bị `pam_faillock` khoá |
| `--user` | Chỉ định user cần xem |
| `kali` | Tên user đang xét |
| `--reset` | Xoá bộ đếm lần sai, user đăng nhập lại được |

**Đọc thành câu:** "Xoá bộ đếm lần đăng nhập sai của user kali để user đó đăng nhập lại được."

**Ví dụ từ dễ tới khó:**

```bash
# Xem mọi user có lần sai được ghi lại
sudo faillock
# Xem một user cụ thể
sudo faillock --user kali
# Mở khoá cho user đó
sudo faillock --user kali --reset
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| Tưởng `faillock` chặn được password spraying | Kết hợp giám sát log và MFA | Spraying thử một mật khẩu trên nhiều tài khoản, không user nào chạm ngưỡng `deny` |
| Đặt ngưỡng `deny` quá thấp | Chọn ngưỡng hợp lý kèm theo dõi log | Kẻ xấu gõ sai cố tình để khoá người khác (từ chối dịch vụ) |

---

## 4. Giám sát host: auditd và toàn vẹn file (`c7-b4`)

| Lệnh | Tác dụng | Ghi chú |
|---|---|---|
| `find web -type f -exec sha256sum {} + \| sort -k 2 > baseline.sha256` | Chụp baseline hash mọi file | Thấy cả file ẩn và file con |
| `sha256sum -c --quiet baseline.sha256` | Kiểm tra file bị sửa, bị mất | Không thấy file mới |
| `comm -13 cu.txt moi.txt` | Tìm file mới so với baseline | Bù vào điểm mù của `-c` |
| `sudo systemctl start auditd` | Khởi động dịch vụ audit | |
| `sudo auditctl -w ĐƯỜNG_DẪN -p wa -k KEY` | Thêm rule theo dõi tạm thời | Lệnh ở `/usr/sbin`, cần sudo |
| `sudo ausearch -k KEY -i` | Tìm sự kiện theo key | `-i` đổi ID ra tên dễ đọc |
| `sudo augenrules --load` | Nạp rule vĩnh viễn từ `/etc/audit/rules.d/` | Rule bằng `auditctl` mất khi khởi động lại |

### 🧩 `sha256sum -c`

**Khuôn:** `sha256sum -c [--quiet] <FILE_BASELINE>`

Ví dụ mổ xẻ: `sha256sum -c --quiet baseline.sha256`

| Mảnh | Nghĩa |
|---|---|
| `sha256sum` | Tính và kiểm tra hash SHA-256 |
| `-c` | Chế độ kiểm tra: đọc danh sách, tính lại rồi so sánh |
| `--quiet` | Chỉ in dòng có vấn đề |
| `baseline.sha256` | Danh sách hash chụp lúc hệ thống còn sạch; đường dẫn tương đối nên phải đứng đúng thư mục khi kiểm tra |

**Đọc thành câu:** "Kiểm tra lại các file trong `baseline.sha256`, chỉ hiện file bị đổi nội dung (`FAILED`) hoặc không còn."

**Ví dụ từ dễ tới khó:**

```bash
# Tạo thư mục thử để tập
mkdir -p lab-fim
echo "noi dung thu" > lab-fim/index.html
# Chụp baseline mọi file trong thư mục
find lab-fim -type f -exec sha256sum {} + | sort -k 2 > lab-fim.sha256
# Sửa file rồi kiểm tra lại
echo "bi sua" >> lab-fim/index.html
sha256sum -c --quiet lab-fim.sha256
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| `sha256sum lab-fim/*` để chụp baseline | `find lab-fim -type f -exec sha256sum {} +` | Dấu `*` bỏ sót file ẩn và file trong thư mục con |
| `-c` toàn OK nên tưởng an toàn | So thêm danh sách file bằng `comm -13` | `-c` chỉ kiểm tra file có trong baseline, file mới bị thả vào không được thấy |

### 🧩 `auditctl -w`

**Khuôn:** `sudo auditctl -w <ĐƯỜNG_DẪN_THEO_DÕI> -p <SỰ_KIỆN> -k <KEY>`

Ví dụ mổ xẻ: `sudo auditctl -w /etc/hosts -p wa -k hosts-change`

| Mảnh | Nghĩa |
|---|---|
| `sudo` | `auditctl` nằm ở `/usr/sbin`, chỉ root chạy được |
| `auditctl` | Thêm rule audit; chỉ tạm thời, mất khi khởi động lại |
| `-w /etc/hosts` | Theo dõi file `/etc/hosts` |
| `-p wa` | Sự kiện cần ghi, hai cờ viết gộp: `w` là ghi, `a` là đổi thuộc tính |
| `-k hosts-change` | Gắn key tự chọn để tìm lại sự kiện bằng `ausearch -k` |

**Đọc thành câu:** "Audit mọi hành vi ghi hoặc đổi thuộc tính `/etc/hosts`, gắn nhãn sự kiện là `hosts-change`."

**Ví dụ từ dễ tới khó:**

```bash
# Chắc chắn dịch vụ auditd đang chạy
sudo systemctl start auditd
# Theo dõi một file thử, không đụng vào file hệ thống
sudo auditctl -w /tmp/thu.txt -p wa -k thu-thaydoi
# Tạo sự kiện rồi kiểm tra
echo "moi" >> /tmp/thu.txt
sudo ausearch -k thu-thaydoi -i | tail
# Gỡ đúng rule mang key đó
sudo auditctl -D -k thu-thaydoi
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| `sudo auditctl -D` | `sudo auditctl -D -k KEY` | `-D` không kèm `-k` xoá sạch mọi rule của máy |
| Tưởng rule còn nguyên sau khởi động lại | Ghi vào `/etc/audit/rules.d/` rồi `sudo augenrules --load` | Rule thêm bằng `auditctl` chỉ là tạm thời |

---

## 5. Chữ ký số, chứng chỉ và TLS với openssl (`c7-b5`)

| Lệnh | Tác dụng | Ghi chú |
|---|---|---|
| `openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:3072 -out my.key` | Tạo khoá riêng | Kèm `chmod 600 my.key` |
| `openssl pkey -in my.key -pubout -out my.pub` | Tách khoá công khai | |
| `openssl dgst -sha256 -sign my.key -out f.sig f` | Ký file | Ký bằng khoá riêng |
| `openssl dgst -sha256 -verify my.pub -signature f.sig f` | Xác minh chữ ký | Khớp thì in "Verified OK" |
| `openssl req -new -key my.key -subj "/CN=x" -addext "subjectAltName=DNS:x" -out my.csr` | Tạo CSR xin chứng chỉ | Khoá riêng không bao giờ gửi cho CA |
| `openssl x509 -in c.crt -noout -subject -issuer -dates` | Đọc chứng chỉ | Ngày giờ tính theo GMT; `-checkend 2592000` báo sắp hết hạn trong 30 ngày |
| `openssl s_client -connect HOST:443 -servername HOST </dev/null` | Kiểm tra dịch vụ TLS | Đọc dòng `Verify return code` |

### 🧩 Xác minh chữ ký bằng `openssl dgst`

**Khuôn:** `openssl dgst -sha256 -verify <KHOA_CONG_KHAI> -signature <FILE_CHU_KY> <FILE_GOC>`

Ví dụ mổ xẻ: `openssl dgst -sha256 -verify my.pub -signature bao-cao.txt.sig bao-cao.txt`

| Mảnh | Nghĩa |
|---|---|
| `openssl dgst` | Phân lệnh băm và ký/xác minh chữ ký |
| `-sha256` | Dùng SHA-256, phải giống thuật toán lúc ký |
| `-verify` | Chế độ xác minh (lúc ký dùng `-sign`) |
| `my.pub` | Khoá công khai của người ký |
| `-signature bao-cao.txt.sig` | File chữ ký tạo lúc ký |
| `bao-cao.txt` | Tài liệu gốc đem kiểm tra |

**Đọc thành câu:** "Dùng khoá công khai `my.pub` xác minh chữ ký `bao-cao.txt.sig` của tài liệu `bao-cao.txt` bằng SHA-256; ra Verified OK là file không bị sửa."

**Ví dụ từ dễ tới khó:**

```bash
# Tạo cặp khoá thử trong thư mục hiện tại
openssl genpkey -algorithm RSA -pkeyopt rsa_keygen_bits:3072 -out my.key
openssl pkey -in my.key -pubout -out my.pub
# Ký một file bất kỳ
echo "noi dung bao cao" > bao-cao.txt
openssl dgst -sha256 -sign my.key -out bao-cao.txt.sig bao-cao.txt
# Xác minh lại
openssl dgst -sha256 -verify my.pub -signature bao-cao.txt.sig bao-cao.txt
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| Xác minh bằng `my.key` | Xác minh bằng `my.pub` | Ký luôn dùng khoá riêng, chỉ xác minh mới dùng khoá công khai |
| Ký bằng `-md5` rồi xác minh bằng `-sha256` | Hai bên dùng cùng một thuật toán băm | Đổi thuật toán, hay sửa tài liệu dù một dấu xuống dòng, cũng làm hỏng chữ ký |

### 🧩 `openssl s_client`

**Khuôn:** `openssl s_client -connect <DIA_CHI:CONG> -servername <TEN> -CAfile <ROOT> </dev/null`

Ví dụ mổ xẻ: `openssl s_client -connect 127.0.0.1:18750 -servername portal.lab -CAfile lab-root-ca.crt </dev/null`

| Mảnh | Nghĩa |
|---|---|
| `openssl s_client` | Giả lập client TLS, bắt tay và kiểm tra dịch vụ |
| `-connect 127.0.0.1:18750` | Địa chỉ:cổng cần kiểm tra (máy chủ lab của bài này) |
| `-servername portal.lab` | Gửi SNI: báo tên muốn nói chuyện, vì một IP có thể chứa nhiều web |
| `-CAfile lab-root-ca.crt` | Tin thêm file root CA này khi xác minh (private CA không nằm sẵn trong trust store) |
| `</dev/null` | Không nạp gì vào, tránh `s_client` ngồi chờ gõ tay |

**Đọc thành câu:** "Kết nối dịch vụ TLS ở `127.0.0.1:18750`, báo tên `portal.lab`, tin root CA của lab, rồi xem chuỗi chứng chỉ, phiên bản TLS và mã xác minh."

**Ví dụ từ dễ tới khó:**

```bash
# Kiểm tra đầy đủ, xem cả chuỗi chứng chỉ
openssl s_client -connect 127.0.0.1:18750 -servername portal.lab -CAfile lab-root-ca.crt </dev/null
# Tóm tắt vài dòng
openssl s_client -connect 127.0.0.1:18750 -servername portal.lab -brief </dev/null
# Ép TLS 1.2 để thử tương thích
openssl s_client -connect 127.0.0.1:18750 -servername portal.lab -tls1_2 </dev/null
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| Quên `</dev/null` ở cuối lệnh | Thêm `</dev/null` | Không có nó, `s_client` đứng im chờ bạn gõ dữ liệu |
| Tưởng mã `0 (ok)` là tên đã khớp | Thêm `-verify_hostname portal.lab` | Mặc định `s_client` không so tên máy chủ với SAN |

---

## 6. Dự án: ứng phó sự cố trên máy Linux (`c7-b6`)

| Lệnh | Tác dụng | Ghi chú |
|---|---|---|
| `mkdir -p evidence` | Tạo thư mục chứa chứng cứ | Lưu ra ổ ngoài trên máy thật |
| `date -u '+%F %T UTC' > evidence/00-thoi-gian.txt` | Ghi thời điểm thu, theo UTC | |
| `ss -tunap > evidence/01-ket-noi-mang.txt` | Chụp kết nối mạng trước tiên | Dễ mất nhất; máy thật dùng `sudo` |
| `ps auxww > evidence/02-tien-trinh.txt` | Chụp tiến trình, dòng lệnh đầy đủ | |
| `sha256sum evidence/0*.txt > evidence/SHA256SUMS` | Hash ngay sau khi thu | Bảo quản chứng cứ |
| `ls -l /proc/*/exe 2>/dev/null \| grep deleted` | Tiến trình chạy từ file đã bị xoá | Dấu hiệu mã độc kinh điển |
| `lsof +L1` | File đã xoá nhưng vẫn đang mở | Thêm `sudo` để thấy mọi user |
| `ps -o pid,user,lstart,comm,args -p PID` | So tên thật (`comm`) với tên hiển thị | Tên trong `ps` có thể bị giả |
| `cp /proc/PID/exe ./ban-than-tien-trinh` | Chép file thực thi ra trước khi `kill` | Xoá rồi thì mất mẫu vĩnh viễn |
| `kill -STOP PID` | Đóng băng tiến trình, vẫn giữ trong RAM | Containment không mất chứng cứ |
| `grep 'Failed password' /var/log/auth.log` | Dò brute-force login trong log | Dựng dòng thời gian tấn công |

### 🧩 Thu chứng cứ theo order of volatility

**Khuôn:** `<LỆNH THU> > <FILE_CHUNG_TO> && sha256sum <THƯ_MỤC>/*.txt > <FILE_HASH>`

Ví dụ mổ xẻ: `ss -tunap > evidence/01-ket-noi-mang.txt`

| Mảnh | Nghĩa |
|---|---|
| `ss` | Hiện socket: cổng đang nghe, kết nối đang mở |
| `-tunap` | Năm cờ viết gộp: `t` TCP, `u` UDP, `n` hiện số chứ không phân giải tên, `a` hiện tất cả, `p` kèm tiến trình sở hữu |
| `>` | Ghi kết quả ra file, đè file cũ |
| `evidence/01-ket-noi-mang.txt` | File chứng cứ, đánh số theo thứ tự thu; dữ liệu dễ mất thì thu trước |

**Đọc thành câu:** "Chụp toàn bộ kết nối mạng kèm tiến trình sở hữu, lưu vào file chứng cứ số 01 — thu mạng trước vì kết nối mất nhanh nhất."

**Ví dụ từ dễ tới khó:**

```bash
# Tạo thư mục chứng cứ và ghi thời điểm thu (UTC)
mkdir -p evidence
date -u '+%F %T UTC' > evidence/00-thoi-gian.txt
# Thu từ dễ mất nhất: mạng, rồi tiến trình, rồi đăng nhập
ss -tunap > evidence/01-ket-noi-mang.txt
ps auxww > evidence/02-tien-trinh.txt
# Hash ngay sau khi thu để chứng minh không bị sửa về sau
sha256sum evidence/0*.txt > evidence/SHA256SUMS
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| Khởi động lại máy hoặc `kill` ngay khi thấy điều lạ | Thu mạng → tiến trình → đĩa theo đúng thứ tự | Mất kết nối hay mất tiến trình là mất chứng cứ vĩnh viễn |
| Lưu kết quả lên chính ổ đĩa đang nghi vấn | Lưu ra ổ ngoài (lab dùng `evidence/` cho đơn giản) | Ghi vào ổ nghi vấn làm thay đổi chứng cứ |
