# Cheatsheet · Course 6: Bash scripting & hardening

> Tổng hợp nhanh 6 bài (`c6-b1` → `c6-b6`) — tra cứu khi làm lab.

---

## 1. Bash cơ bản: biến, điều kiện, tham số (`c6-b1`)

| Lệnh | Tác dụng | Ghi chú |
|---|---|---|
| `chmod +x script.sh` | Cấp quyền thực thi | Hoặc chạy `bash script.sh` |
| `NOW="$(date +%F)"` | Lưu output của lệnh vào biến | Không có dấu cách quanh `=` |
| `read -r -p "Nhập IP: " IP` | Đọc dữ liệu từ bàn phím | `-r` giữ nguyên dấu `\` |
| `echo $?` | Mã thoát của lệnh vừa chạy | 0 là thành công |
| `exit N` | Thoát script với mã N | Khác 0 là có lỗi |
| `ls file && echo OK \|\| echo lỗi` | Rẽ nhánh theo mã thoát | `&&` khi thành công, `\|\|` khi thất bại |
| `stat -c '%a' FILE` | Quyền file dạng số | |
| `shellcheck script.sh` | Tìm lỗi quoting/logic | `sudo apt install shellcheck` |

### 🧩 `if [[ ! -e "$1" ]]; then`

**Khuôn:** `if [[ <PHÉP THỬ> ]]; then ... elif [[ <PHÉP THỬ> ]]; then ... else ... fi`

Ví dụ mổ xẻ: `if [[ ! -e "$1" ]]; then`

| Mảnh | Nghĩa |
|---|---|
| `if` | Mở nhánh điều kiện |
| `[[` | Phép thử của Bash, bắt buộc có dấu cách |
| `!` | Phủ định điều kiện |
| `-e "$1"` | Đường dẫn của tham số thứ nhất tồn tại |
| `]];` | Đóng phép thử, `;` kết thúc phần đầu |
| `then` | Mở phần thân khi điều kiện đúng |

**Đọc thành câu:** "Nếu tham số thứ nhất không tồn tại thì chạy phần thân sau `then`."

**Ví dụ từ dễ tới khó:**

```bash
# Dễ: kiểm tra một file có tồn tại không
[[ -f /etc/passwd ]] && echo "Có file"
# Vừa: so sánh số, 443 lớn hơn 80
[[ 443 -gt 80 ]] && echo "443 lớn hơn 80"
# Khó: chuỗi chỉ chứa chữ số thì mới coi là hợp lệ
[[ "8080" =~ ^[0-9]+$ ]] && echo "Là số"
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| `if [[-f "$1"]]; then` | `if [[ -f "$1" ]]; then` | `[[` là một từ khoá riêng, phải có dấu cách hai bên; viết dính thì báo `command not found` |
| `rm $FILE` | `rm "$FILE"` | Ngoài `[[ ]]`, biến không có ngoặc kép sẽ bị tách ở dấu cách: file `hop dong.txt` bị hiểu thành hai file |
| `TEN = kali` | `TEN="kali"` | Gán biến không được có dấu cách quanh `=` |

---

## 2. Vòng lặp, hàm và tự động hoá recon (`c6-b2`)

| Lệnh | Tác dụng | Ghi chú |
|---|---|---|
| `for x in 22 80; do ...; done` | Lặp qua danh sách | `{1..5}` sinh dãy số |
| `while read -r dong; do ...; done < file` | Đọc từng dòng | `< file` đặt sau `done`, không dùng pipe |
| `continue` / `break` | Bỏ lượt / thoát vòng lặp | |
| `kiem_tra() { ...; }` | Định nghĩa hàm | Gọi hàm không có ngoặc |
| `local port="$1"` | Biến chỉ sống trong hàm | |
| `ARR=(22 80 443)` | Mảng | Lấy: `"${ARR[@]}"`, đếm: `${#ARR[@]}` |
| `timeout N lệnh` | Giới hạn thời gian chạy | Chống treo khi cổng bị DROP |
| `... \| tee out.txt` | Vừa in màn hình vừa ghi file | |

### 🧩 `for p in 22 80 443; do`

**Khuôn:** `for <BIẾN> in <DANH SÁCH>; do <THÂN VÒNG LẶP>; done`

Ví dụ mổ xẻ: `for p in 22 80 443; do`

| Mảnh | Nghĩa |
|---|---|
| `for` | Mở vòng lặp |
| `p` | Biến nhận giá trị mỗi lượt lặp |
| `in` | Lấy giá trị từ danh sách phía sau |
| `22` | Phần tử thứ nhất |
| `80` | Phần tử thứ hai |
| `443;` | Phần tử cuối, `;` kết thúc phần đầu vòng lặp |
| `do` | Mở thân vòng lặp |

**Đọc thành câu:** "Lặp qua từng cổng 22, 80, 443; mỗi lượt gán cổng đó vào biến `p` rồi chạy phần thân."

**Ví dụ từ dễ tới khó:**

```bash
# Dễ: in số lượt từ 1 đến 3
for i in 1 2 3; do echo "Lượt $i"; done
# Vừa: dãy số bằng brace expansion
for i in {1..5}; do echo "10.0.0.$i"; done
# Khó: lặp qua từng file log
for f in /var/log/*.log; do echo "Log: $f"; done
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| `for i in 1 2 3 do` | `for i in 1 2 3; do` | Trước `do` phải có `;` hoặc xuống dòng |

### 🧩 `timeout 1 bash -c "</dev/tcp/127.0.0.1/22" 2>/dev/null`

**Khuôn:** `timeout <GIÂY> bash -c "</dev/tcp/<MÁY>/<CỔNG>" 2>/dev/null`

Ví dụ mổ xẻ: `timeout 1 bash -c "</dev/tcp/127.0.0.1/22" 2>/dev/null`

| Mảnh | Nghĩa |
|---|---|
| `timeout 1` | Hết 1 giây thì giết lệnh, tránh treo khi bị DROP |
| `bash -c` | Chạy phần chuỗi bên trong bằng Bash |
| `"</dev/tcp/127.0.0.1/22"` | Tính năng của Bash: mở kết nối TCP tới máy/cổng này, thành công là cổng mở |
| `2>/dev/null` | Giấu thông báo lỗi "Connection refused" |

**Đọc thành câu:** "Cố mở kết nối TCP tới 127.0.0.1 cổng 22 trong 1 giây, giấu lỗi; kết nối được nghĩa là cổng mở."

**Ví dụ từ dễ tới khó:**

```bash
# Dễ: kiểm tra cổng 80 trên máy mình
timeout 1 bash -c "</dev/tcp/127.0.0.1/80" && echo "80 open" || echo "80 closed"
# Vừa: lặp qua nhiều cổng
for p in 22 80 443; do timeout 1 bash -c "</dev/tcp/127.0.0.1/$p" 2>/dev/null && echo "$p open" || echo "$p closed"; done
# Khó: vừa hiện ra màn hình vừa ghi kết quả vào file
for p in 22 80; do echo "$p"; done | tee ket-qua.txt
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| `bash -c "</dev/tcp/máy/22"` | `timeout 1 bash -c "</dev/tcp/máy/22"` | Cổng bị DROP không trả lời, thiếu timeout là treo rất lâu |

---

## 3. SSH và xác thực bằng khoá (`c6-b3`)

| Lệnh | Tác dụng | Ghi chú |
|---|---|---|
| `ssh-keygen -t ed25519 -C "kali@lab" -f ~/.ssh/id_ed25519` | Tạo cặp khoá | Passphrase bảo vệ khoá private |
| `ssh-keygen -l -f KHOA.pub` | Xem fingerprint | |
| `ssh-copy-id -i KHOA.pub user@MÁY` | Đưa khoá public lên máy chủ | |
| `chmod 600 KHOA` | Quyền đúng cho khoá private | `~/.ssh` phải 700, `authorized_keys` 600 |
| `ssh -G ALIAS` | In cấu hình client cuối cùng | Không kết nối thật |
| `scp FILE web01:/tmp/` | Chép file qua SSH | `rsync -av` để đồng bộ thư mục |
| `sudo sshd -t` | Kiểm tra cú pháp `sshd_config` | Im lặng = hợp lệ |
| `sudo sshd -T` | In cấu hình máy chủ thực tế | Giá trị xuất hiện đầu tiên thắng |

### 🧩 `ssh-keygen -t ed25519 -C "kali@lab" -f ~/.ssh/id_ed25519`

**Khuôn:** `ssh-keygen -t <LOẠI KHOÁ> -C <CHÚ THÍCH> -f <NƠI LƯU>`

Ví dụ mổ xẻ: `ssh-keygen -t ed25519 -C "kali@lab" -f ~/.ssh/id_ed25519`

| Mảnh | Nghĩa |
|---|---|
| `ssh-keygen` | Công cụ tạo và xử lý cặp khoá SSH |
| `-t ed25519` | Thuật toán hiện đại, khoá ngắn, nhanh và an toàn |
| `-C "kali@lab"` | Chú thích `user@máy` để biết khoá của ai |
| `-f ~/.ssh/id_ed25519` | Nơi lưu file; thêm `.pub` là khoá public |

**Đọc thành câu:** "Tạo cặp khoá ed25519, gắn chú thích kali@lab, lưu tại `~/.ssh/id_ed25519`."

**Ví dụ từ dễ tới khó:**

```bash
# Dễ: xem fingerprint của khoá public đã có
ssh-keygen -l -f ~/.ssh/id_ed25519.pub
# Vừa: cấp lại quyền đúng cho thư mục và file khoá
chmod 700 ~/.ssh && chmod 600 ~/.ssh/id_ed25519
# Khó: kiểm tra alias trong ~/.ssh/config trước khi kết nối
ssh -G web01
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| Đưa `id_ed25519` cho người khác | Chỉ đưa `id_ed25519.pub` | Khoá private không bao giờ rời máy của bạn |

### 🧩 `sudo sshd -T | grep -i permitrootlogin`

**Khuôn:** `sudo sshd -T | grep -i <TUỲ CHỌN>`

Ví dụ mổ xẻ: `sudo sshd -T | grep -i permitrootlogin`

| Mảnh | Nghĩa |
|---|---|
| `sudo` | Đọc cấu hình hệ thống cần quyền root |
| `sshd -T` | In cấu hình máy chủ SSH **thực tế** đang được dùng |
| `\|` | Chuyển output sang lệnh lọc |
| `grep -i` | Tìm dòng chứa mẫu, bỏ qua hoa/thường |
| `permitrootlogin` | Tuỳ chọn cho phép đăng nhập thẳng bằng root |

**Đọc thành câu:** "In cấu hình sshd thực tế rồi lọc ra dòng nói về PermitRootLogin."

**Ví dụ từ dễ tới khó:**

```bash
# Dễ: kiểm tra cú pháp file cấu hình chính
sudo sshd -t
# Vừa: xem giá trị thực tế của hai tuỳ chọn hardening
sudo sshd -T | grep -i permitrootlogin
sudo sshd -T | grep -i passwordauthentication
# Khó: kiểm tra cú pháp một file cấu hình riêng trước khi reload
sudo sshd -t -f /etc/ssh/sshd_config
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| `sudo systemctl reload ssh` ngay sau khi sửa | Chạy `sudo sshd -t` trước, không báo lỗi mới reload | Cấu hình sai có thể tự khoá mình ngoài máy chủ |

---

## 4. Tường lửa với iptables (`c6-b4`)

| Lệnh | Tác dụng | Ghi chú |
|---|---|---|
| `sudo iptables -L INPUT -n -v --line-numbers` | Liệt kê rule có số thứ tự | `-n` không tra DNS, `-v` hiện packet đã khớp |
| `sudo iptables -S INPUT` | Liệt kê dạng lệnh | Dễ copy |
| `sudo iptables -A CHUỖI ...` | Thêm rule vào cuối chuỗi | `INPUT` là gói đi vào máy |
| `sudo iptables -I CHUỖI ...` | Chèn rule lên đầu | Rule cụ thể phải đứng trên rule chung |
| `sudo iptables -C ...` | Kiểm tra rule tồn tại | Mã thoát 0 = có |
| `sudo iptables -D INPUT N` | Xoá rule theo số thứ tự | Liệt kê lại ngay trước khi xoá |
| `sudo iptables-save > rules.v4` | Lưu rule ra file | Mất khi khởi động lại nếu chưa lưu |

### 🧩 `sudo iptables -A INPUT -p tcp --dport 8080 -j DROP`

**Khuôn:** `sudo iptables -A <CHUỖI> -p <GIAO THỨC> --dport <CỔNG> -j <TARGET>`

Ví dụ mổ xẻ: `sudo iptables -A INPUT -p tcp --dport 8080 -j DROP`

| Mảnh | Nghĩa |
|---|---|
| `sudo` | iptables bắt buộc cần quyền root |
| `iptables` | Công cụ viết rule cho netfilter |
| `-A INPUT` | Thêm rule vào cuối chuỗi INPUT (gói đi vào máy) |
| `-p tcp` | Chỉ áp dụng cho giao thức TCP |
| `--dport 8080` | Cổng đích 8080 (bắt buộc có `-p tcp` phía trước) |
| `-j DROP` | Hành động: lặng lẽ vứt bỏ, nmap thấy `filtered` |

**Đọc thành câu:** "Thêm vào cuối chuỗi INPUT một rule: gói TCP tới cổng 8080 thì chặn lặng lẽ."

**Ví dụ từ dễ tới khó:**

```bash
# Dễ: xem rule hiện có kèm số thứ tự
sudo iptables -L INPUT -n -v --line-numbers
# Vừa: chặn cổng thử nghiệm 18640 (chỉ trên máy lab của bạn)
sudo iptables -A INPUT -p tcp --dport 18640 -j DROP
# Khó: chèn rule cho phép lên ĐẦU, rồi kiểm tra xem rule chặn còn không
sudo iptables -I INPUT -s 127.0.0.1 -p tcp --dport 18640 -j ACCEPT
sudo iptables -C INPUT -p tcp --dport 18640 -j DROP && echo "còn rule"
# Thử xong nhớ gỡ: thay -A hoặc -I bằng -D, phần còn lại giữ nguyên
sudo iptables -D INPUT -s 127.0.0.1 -p tcp --dport 18640 -j ACCEPT
sudo iptables -D INPUT -p tcp --dport 18640 -j DROP
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| `sudo iptables -A INPUT --dport 80 -j DROP` | `sudo iptables -A INPUT -p tcp --dport 80 -j DROP` | Thiếu `-p tcp` thì `--dport` báo unknown option |
| `-P INPUT DROP` khi quản trị từ xa | Cho phép SSH trước rồi mới đổi policy | Chưa có rule ACCEPT cho cổng 22 là tự khoá mình ở ngoài |

---

## 5. Mã hoá dữ liệu: encoding, openssl, gpg (`c6-b5`)

| Lệnh | Tác dụng | Ghi chú |
|---|---|---|
| `echo -n 'chuỗi' \| base64` | Mã hoá base64 | `-n` để khỏi thêm xuống dòng |
| `base64 -d` | Giải mã base64 | Encoding KHÔNG phải bảo mật |
| `xxd -p` / `xxd -r -p` | Xem hex / đổi hex về dữ liệu | Xem magic bytes ở đầu file |
| `sha256sum FILE` | Tính hash kiểm tra toàn vẹn | |
| `sha256sum -c SHA256SUMS` | Kiểm tra file có bị sửa | OK hoặc FAILED |
| `openssl enc -aes-256-cbc -pbkdf2` | Mã hoá file bằng mật khẩu | Luôn kèm `-pbkdf2` |
| `gpg -c FILE` / `gpg -d FILE.gpg` | Mã hoá / giải mã đối xứng | Có kiểm tra toàn vẹn |
| `shred -u FILE` | Ghi đè rồi xoá bản rõ | |

### 🧩 `echo -n 'admin:Passw0rd' | base64`

**Khuôn:** `echo -n '<CHUỖI>' | base64`

Ví dụ mổ xẻ: `echo -n 'admin:Passw0rd' | base64`

| Mảnh | Nghĩa |
|---|---|
| `echo` | In chuỗi ra stdout |
| `-n` | Không thêm ký tự xuống dòng, thiếu nó kết quả khác |
| `'admin:Passw0rd'` | Dữ liệu cần mã hoá, dạng `user:mật-khẩu` |
| `\|` | Chuyển dữ liệu sang lệnh base64 |
| `base64` | Đổi dữ liệu sang bảng chữ cái base64, chỉ là encoding |

**Đọc thành câu:** "In chuỗi 'admin:Passw0rd' không xuống dòng rồi chuyển thành base64."

**Ví dụ từ dễ tới khó:**

```bash
# Dễ: mã hoá một chuỗi ngắn
echo -n 'Kali' | base64
# Vừa: giải mã chuỗi base64 ngược lại
echo 'S2FsaQ==' | base64 -d
# Khó: mã hoá một file rồi giải mã kiểm tra lại
base64 /etc/hostname > hostname.b64
base64 -d hostname.b64
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| `echo 'Kali' \| base64` | `echo -n 'Kali' \| base64` | Thiếu `-n` thì thêm ký tự xuống dòng, kết quả khác |

### 🧩 `openssl enc -aes-256-cbc -pbkdf2 -salt -in bao-cao.txt -out bao-cao.txt.enc`

**Khuôn:** `openssl enc [-d] -aes-256-cbc -pbkdf2 -in <FILE VÀO> -out <FILE RA>`

Ví dụ mổ xẻ: `openssl enc -aes-256-cbc -pbkdf2 -salt -in bao-cao.txt -out bao-cao.txt.enc`

| Mảnh | Nghĩa |
|---|---|
| `openssl enc` | Mã hoá/giải mã đối xứng bằng openssl |
| `-aes-256-cbc` | Thuật toán AES, khoá 256 bit, chế độ CBC |
| `-pbkdf2` | Sinh khoá từ mật khẩu bằng PBKDF2, luôn dùng |
| `-salt` | Thêm muối ngẫu nhiên, file ra bắt đầu bằng `Salted__` |
| `-in bao-cao.txt` | File cần mã hoá |
| `-out bao-cao.txt.enc` | File kết quả |

**Đọc thành câu:** "Mã hoá `bao-cao.txt` bằng AES-256-CBC, khoá sinh từ mật khẩu qua PBKDF2 có salt, ra file `.enc`."

**Ví dụ từ dễ tới khó:**

```bash
# Dễ: tạo file thử rồi mã hoá
echo "noi dung test" > test.txt
openssl enc -aes-256-cbc -pbkdf2 -in test.txt -out test.txt.enc
# Vừa: giải mã lại, phải đúng y thuật toán và -pbkdf2 như lúc mã hoá
openssl enc -d -aes-256-cbc -pbkdf2 -in test.txt.enc -out test-goc.txt
# Khó: bản chữ (base64) dán được vào email/chat
openssl enc -aes-256-cbc -pbkdf2 -a -in test.txt
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| `-pass pass:MatKhau` trên dòng lệnh | Để openssl tự hỏi, hoặc `-pass file:` quyền 600 | Mật khẩu nằm trong history và hiện trong `ps` |

---

## 6. Dự án cuối: script audit bảo mật (`c6-b6`)

| Lệnh | Tác dụng | Ghi chú |
|---|---|---|
| `awk -F: '...' /etc/passwd` | Tách cột theo dấu `:` | Cột 3 là UID, cột 7 là shell |
| `awk -F: '$3 == 0 { print $1 }' /etc/passwd` | Tìm tài khoản UID 0 | Ngoài root là dấu hiệu cửa sau |
| `find DIR -type f -perm -4000` | Tìm file SUID | Có dấu `-` = có ít nhất bit đó |
| `find DIR -type f -perm -0002` | Tìm file others ghi được | |
| `ss -tuln` | Cổng đang nghe | Không cần sudo |
| `crontab -l` | Cron của user hiện tại | Thêm xử lý khi chưa có crontab |
| `{ ...; } > file` | Ghi output của cả khối lệnh | Gộp báo cáo Markdown |
| `sudo lynis audit system` | Audit hardening toàn máy | Blue team; pentester dùng LinPEAS |

### 🧩 `awk -F: '$3 == 0 { print $1 }' /etc/passwd`

**Khuôn:** `awk -F: '<ĐIỀU KIỆN> { print <CỘT> }' <FILE>`

Ví dụ mổ xẻ: `awk -F: '$3 == 0 { print $1 }' /etc/passwd`

| Mảnh | Nghĩa |
|---|---|
| `awk` | Lệnh xử lý theo cột/dòng |
| `-F:` | Trường tách bằng dấu hai chấm |
| `'$3 == 0 { print $1 }'` | Dòng nào cột 3 (UID) bằng 0 thì in cột 1 (tên tài khoản) |
| `/etc/passwd` | File danh sách tài khoản |

**Đọc thành câu:** "Trong `/etc/passwd`, với mọi dòng có UID bằng 0, in tên tài khoản đó."

**Ví dụ từ dễ tới khó:**

```bash
# Dễ: in tên user kèm shell của họ
awk -F: '{ print $1, $7 }' /etc/passwd
# Vừa: chỉ in tài khoản có shell đăng nhập được
awk -F: '$7 !~ /(nologin|false|sync)$/ { print $1 " -> " $7 }' /etc/passwd
# Khó: tìm tài khoản UID 0, ngoài root là dấu hiệu cửa sau
awk -F: '$3 == 0 { print $1 }' /etc/passwd
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| Ghi cứng `/etc/passwd` trong hàm | Dùng biến từ tham số `"${1:-/etc/passwd}"` | Không thì script không kiểm tra được file khác, không thử trên dữ liệu giả được |

### 🧩 `find / -type f -perm -4000 2>/dev/null`

**Khuôn:** `find <NƠI TÌM> -type f -perm -<BIT QUYỀN> 2>/dev/null`

Ví dụ mổ xẻ: `find / -type f -perm -4000 2>/dev/null`

| Mảnh | Nghĩa |
|---|---|
| `find` | Lệnh tìm file |
| `/` | Quét từ gốc hệ thống, nặng, chỉ cần khi audit máy thật |
| `-type f` | Chỉ lấy file thường, bỏ symlink |
| `-perm -4000` | Có ít nhất bit SUID; không có `-` là quyền đúng bằng 4000 |
| `2>/dev/null` | Giấu hàng loạt dòng "Permission denied" |

**Đọc thành câu:** "Tìm mọi file có bit SUID từ thư mục gốc, đừng hiện lỗi."

**Ví dụ từ dễ tới khó:**

```bash
# Dễ: tìm file SUID trong /usr cho nhẹ
find /usr -type f -perm -4000 2>/dev/null
# Vừa: file trong /etc mà mọi người đều ghi được
find /etc -type f -perm -0002 2>/dev/null
# Khó: cổng đang nghe + cron của user hiện tại
ss -tuln
crontab -l 2>/dev/null || echo "(không có crontab)"
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| `find /usr -perm 4000` | `find /usr -perm -4000` | Không có `-` thì quyền phải đúng bằng 4000, gần như không file nào khớp |
