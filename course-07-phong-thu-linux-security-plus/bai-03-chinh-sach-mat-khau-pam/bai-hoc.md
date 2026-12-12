# Bài 3 · Chính sách mật khẩu và khoá tài khoản (PAM)

> **Course 7: Phòng thủ Linux theo Security+** · Mã bài: `c7-b3` · ⏱ ~2 giờ · Độ khó: ★★★☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Hiểu **PAM** trên Linux là gì, đọc được thư mục `/etc/pam.d` và các file `common-*`.
- Đọc và viết cấu hình chất lượng mật khẩu `pwquality.conf`, chấm điểm mật khẩu bằng `pwscore`.
- Đối chiếu cấu hình Linux với chính sách mật khẩu hiện đại **NIST SP 800-63B-4**.
- Hiểu cơ chế khoá sau nhiều lần đăng nhập sai (`pam_faillock`, lệnh `faillock`).
- Quản lý tuổi mật khẩu và hạn tài khoản bằng `login.defs`, `chage`, `passwd -S`, `usermod -L`.
- Tìm tài khoản dịch vụ bị cấu hình sai và tài khoản mồ côi (orphaned).

## 🛡️ Vì sao quan trọng với cybersecurity

Mật khẩu yếu và tài khoản bị bỏ quên là hai cửa vào phổ biến nhất. Kẻ tấn công không cần lỗ hổng phức tạp nếu đoán được mật khẩu `Summer2026!`, hoặc dùng lại tài khoản của một nhân viên đã nghỉ việc mà chưa ai khoá. Trên Linux, mọi việc kiểm tra mật khẩu, đếm lần sai, khoá tài khoản đều đi qua **PAM**. Blue team phải đọc được cấu hình này để audit. Pentester cũng đọc nó để biết máy có khoá sau N lần sai không, trước khi thử đoán mật khẩu (chỉ trong phạm vi được phép). Bài này biến phần chính sách mật khẩu, tấn công mật khẩu và các loại tài khoản của Security+ Lesson 4 thành thao tác thật trên Kali.

## 📘 Lý thuyết

### 1. PAM là gì, và cái bẫy tên gọi

**PAM (Pluggable Authentication Modules)** là lớp trung gian lo việc xác thực trên Linux. Các chương trình như `login`, `sshd`, `sudo`, `su`, `passwd` không tự kiểm tra mật khẩu. Chúng hỏi PAM. PAM đọc cấu hình rồi gọi lần lượt các **module**: `pam_unix.so` (so mật khẩu với `/etc/shadow`), `pam_pwquality.so` (chấm chất lượng mật khẩu mới), `pam_faillock.so` (đếm lần sai)... Nhờ vậy, đổi chính sách ở một chỗ là áp dụng cho mọi dịch vụ.

> 🪤 **Bẫy đề thi:** trong Security+, **PAM = Privileged Access Management**: quản lý truy cập đặc quyền, gồm két mật khẩu (vault), cấp quyền admin tạm thời (JIT), ghi lại phiên làm việc của admin. Trên Linux, **PAM = Pluggable Authentication Modules**. Cùng ba chữ cái, hai thứ khác hẳn nhau. Đọc kỹ ngữ cảnh câu hỏi.

### 2. Thư mục `/etc/pam.d`

```text
/etc/pam.d/
├── common-auth       # XÁC THỰC: kiểm tra mật khẩu (pam_unix), đếm lần sai (pam_faillock)
├── common-account    # TÀI KHOẢN còn được dùng không: hết hạn? bị khoá?
├── common-password   # ĐỔI MẬT KHẨU: chấm chất lượng (pam_pwquality), băm (pam_unix + yescrypt)
├── common-session    # mở và đóng phiên làm việc
└── sshd, login, sudo, su, passwd ...   # từng dịch vụ, gọi lại các file common-* bằng @include
```

Mỗi dòng có 4 phần:

```text
loại       điều-khiển                    module         tham-số
password   [success=1 default=ignore]    pam_unix.so    obscure yescrypt
```

| Loại | Chạy lúc nào |
|---|---|
| `auth` | Khi đăng nhập: bạn có đúng là bạn không |
| `account` | Tài khoản có được phép dùng lúc này không (hết hạn, bị khoá) |
| `password` | Khi đổi mật khẩu |
| `session` | Khi mở và đóng phiên |

| Điều khiển | Ý nghĩa |
|---|---|
| `required` | Phải đạt. Trượt thì vẫn chạy các dòng sau, cuối cùng mới báo thất bại |
| `requisite` | Phải đạt. Trượt là dừng ngay |
| `sufficient` | Đạt là đủ, không xét tiếp (nếu trước đó chưa có dòng `required` nào trượt) |
| `optional` | Không ảnh hưởng kết quả |
| `[success=1 default=ignore]` | Dạng chi tiết: đạt thì nhảy qua 1 dòng, trượt thì bỏ qua dòng này |

Xem cấu hình thật, **chỉ đọc**:

```bash
ls /etc/pam.d/
grep -v '^#' /etc/pam.d/common-password | grep -v '^$'
grep -rn 'pwquality\|faillock' /etc/pam.d/
```

Output mẫu trên Kali (máy bạn có thể có thêm vài dòng):

```text
password	[success=1 default=ignore]	pam_unix.so obscure yescrypt
password	requisite			pam_deny.so
password	required			pam_permit.so
```

Không thấy `pam_pwquality.so` nghĩa là gói `libpam-pwquality` chưa được cài, đây là trạng thái thường gặp trên Kali. Trên Debian và Kali, các file `common-*` do lệnh `pam-auth-update` sinh ra. Cài `libpam-pwquality` sẽ tự thêm dòng `pam_pwquality.so retry=3` vào `common-password`, bạn không cần sửa tay.

> ⚠️ **TUYỆT ĐỐI KHÔNG sửa file thật trong `/etc/pam.d/` hay `/etc/security/` khi làm bài này.** Sai một dòng trong `common-auth` có thể khiến **không ai đăng nhập được**, kể cả bạn, kể cả `sudo`. Lab chỉ cho bạn sửa **bản sao** trong `~/lab/c7-b3`. Khi làm thật trên máy chủ: sao lưu file trước, luôn giữ sẵn một phiên root đang mở, thử đăng nhập ở một phiên **mới**, đăng nhập được rồi mới đóng phiên cũ.

### 3. Chất lượng mật khẩu: `pam_pwquality` và `pwquality.conf`

Module `pam_pwquality` chấm mật khẩu **mới** mỗi khi người dùng đổi mật khẩu. Nó đọc file `/etc/security/pwquality.conf` (và các file trong `/etc/security/pwquality.conf.d/`). Mỗi dòng có dạng `tên = giá trị`. Dòng bắt đầu bằng `#` là chú thích.

| Thiết lập | Ý nghĩa | Mặc định |
|---|---|---|
| `minlen` | Số ký tự tối thiểu | 8 |
| `minclass` | Số loại ký tự bắt buộc (chữ thường, chữ HOA, chữ số, ký hiệu) | 0 (không ép) |
| `dcredit`, `ucredit`, `lcredit`, `ocredit` | Giá trị âm, ví dụ `-1`, nghĩa là bắt buộc có ít nhất 1 chữ số / chữ HOA / chữ thường / ký hiệu | 0 |
| `dictcheck` | `1` = chặn mật khẩu dựa trên từ trong từ điển (cracklib) | 1 |
| `usercheck` | `1` = chặn mật khẩu chứa tên user | 1 |
| `badwords` | Danh sách từ cấm riêng (tên công ty, tên sản phẩm...) | trống |
| `retry` | Số lần cho nhập lại khi đổi mật khẩu | 1 |
| `enforce_for_root` | Áp dụng cả khi root đặt mật khẩu. Đây là một **cờ**, đứng một mình trên một dòng, không có `=` | tắt |

> 💡 Khi các `*credit` bằng 0 (mặc định), `minlen` chính là số ký tự tối thiểu. Không có `enforce_for_root` thì root đặt mật khẩu yếu chỉ bị cảnh báo, vẫn đặt được.

Muốn thử độ mạnh của một mật khẩu **mà không đổi mật khẩu thật**, dùng `pwscore`. Nó chấm theo đúng file `/etc/security/pwquality.conf` của máy:

```bash
sudo apt install -y libpwquality-tools cracklib-runtime   # pwscore + từ điển cracklib
echo 'password' | pwscore
echo 'hoc-linux-moi-ngay-tren-kali' | pwscore
```

Output mẫu:

```text
Password quality check failed:
 The password fails the dictionary check - it is based on a dictionary word
100
```

- **Bị từ chối:** in `Password quality check failed` kèm lý do (quá ngắn, dựa trên từ điển, chứa tên user...), mã thoát khác 0.
- **Được chấp nhận:** in một **điểm từ 0 đến 100**. Điểm tăng theo số ký tự vượt `minlen`, độ đa dạng ký tự và số loại ký tự. Mật khẩu dài thường chạm trần 100.

> 💡 Mật khẩu có `!` hay `$` thì luôn đặt trong **dấu nháy đơn** `'...'`. Trong nháy kép, zsh hiểu `!` là gọi lại lịch sử lệnh và báo `event not found`.

### 4. Đối chiếu với NIST SP 800-63B-4

Bản NIST SP 800-63B-4 (2025) bỏ nhiều thói quen cũ đã được chứng minh là phản tác dụng. Bảng dưới dịch từng ý của NIST sang cấu hình Linux. Lab dùng đúng bảng này.

| NIST SP 800-63B-4 nói | Trên Linux | Cấu hình cũ hay gặp (trái NIST) |
|---|---|---|
| Tối thiểu **15 ký tự** khi mật khẩu là yếu tố xác thực duy nhất | `minlen = 15` | `minlen = 8` |
| Hỗ trợ ít nhất **64 ký tự** | `pam_unix` với yescrypt hoặc SHA-512 không cắt ngắn mật khẩu | `ENCRYPT_METHOD DES` (chỉ dùng 8 ký tự đầu) |
| **Không** ép quy tắc thành phần (phải có HOA, số, ký hiệu) | `minclass = 0`, các `*credit = 0` | `minclass = 4`, `ucredit = -1`... |
| **Chặn** mật khẩu phổ biến, dễ đoán, đã lộ | `dictcheck = 1`, thêm `badwords` | `dictcheck = 0` |
| Chặn từ theo ngữ cảnh (tên user, tên dịch vụ) | `usercheck = 1` | `usercheck = 0` |
| **Không** ép đổi mật khẩu định kỳ | `PASS_MAX_DAYS 99999` trong `login.defs`, `chage -M 99999` | `PASS_MAX_DAYS 30` hoặc `90` |
| **Bắt đổi ngay khi có bằng chứng bị lộ** | `chage -d 0 <user>` (bắt đổi ở lần đăng nhập tới) | Không làm gì |
| Cho phép dán (paste) và trình quản lý mật khẩu | Terminal và SSH cho dán bình thường | Chặn paste trên form đăng nhập |
| Giới hạn số lần đoán sai | `pam_faillock` (mục 5) | Không giới hạn |

> 💡 Vì sao bỏ quy tắc "8 ký tự + đủ 4 loại"? Người dùng đối phó bằng mẫu dễ đoán: viết hoa chữ đầu, thêm năm, thêm `!`, ra `Summer2026!`. Kẻ tấn công biết rõ mẫu này. **Độ dài** mới là hàng rào quan trọng nhất. Ép đổi định kỳ còn tệ hơn: `Summer2026!` thành `Autumn2026!`.

> ⚠️ `dictcheck` chỉ so với từ điển cracklib trên máy. Nó **không** biết mật khẩu nào đã bị rò rỉ. Ví dụ `correct horse battery staple` dài, được điểm cao, nhưng nổi tiếng tới mức nằm trong mọi wordlist. Tổ chức thật kết hợp thêm danh sách mật khẩu đã lộ (breached-password blocklist) từ bên ngoài.

### 5. Khoá sau nhiều lần sai: `pam_faillock`

`pam_faillock` đếm số lần đăng nhập sai liên tiếp của từng user. Vượt ngưỡng thì khoá tạm. Cấu hình ở `/etc/security/faillock.conf`:

| Thiết lập | Ý nghĩa | Mặc định |
|---|---|---|
| `deny` | Sai bao nhiêu lần thì khoá | 3 |
| `fail_interval` | Chỉ đếm các lần sai trong bấy nhiêu giây | 900 |
| `unlock_time` | Khoá bao nhiêu giây (`0` = khoá tới khi admin mở) | 600 |
| `even_deny_root` | Khoá cả root | tắt |

Trên Kali, module này có sẵn nhưng **chưa được bật**. Muốn bật phải thêm dòng vào `common-auth` và `common-account`. Đoạn dưới đây chỉ để **đọc hiểu**, không làm trong lab:

```text
auth     requisite                    pam_faillock.so preauth
auth     [success=1 default=ignore]   pam_unix.so nullok
auth     [default=die]                pam_faillock.so authfail
auth     sufficient                   pam_faillock.so authsucc
auth     requisite                    pam_deny.so
auth     required                     pam_permit.so
# và trong common-account:
account  required                     pam_faillock.so
```

Đọc từ trên xuống: `preauth` chặn ngay nếu user đang bị khoá. `pam_unix` đúng mật khẩu thì nhảy qua dòng `authfail`, tới `authsucc` (xoá bộ đếm). Sai thì rơi vào `authfail`: ghi thêm một lần sai và dừng (`die`).

Lệnh `faillock` để xem và mở khoá:

```bash
sudo faillock                       # mọi user có lần sai được ghi lại
sudo faillock --user kali           # một user
sudo faillock --user kali --reset   # xoá bộ đếm, tức là mở khoá
```

Output mẫu:

```text
kali:
When                Type  Source                                           Valid
2026-12-12 20:01:15 RHOST 10.0.2.15                                            V
```

> 💡 Khoá tài khoản là con dao hai lưỡi. Ngưỡng quá thấp thì kẻ xấu cố tình gõ sai để khoá người khác (từ chối dịch vụ). Nó cũng **không** chặn được **password spraying**: kẻ tấn công thử *một* mật khẩu trên *nhiều* tài khoản, mỗi tài khoản chỉ sai một lần nên không bao giờ chạm ngưỡng. Phải kết hợp giám sát log (bài c3-b5) và MFA.

### 6. Tuổi mật khẩu và hạn tài khoản

`/etc/login.defs` chứa giá trị **mặc định cho user tạo mới**:

```text
PASS_MAX_DAYS   99999     # số ngày tối đa giữ một mật khẩu (99999 = không bao giờ hết hạn)
PASS_MIN_DAYS   0
PASS_WARN_AGE   7
ENCRYPT_METHOD  YESCRYPT  # thuật toán băm (c2-b5)
UID_MIN         1000      # user người thật bắt đầu từ UID này
```

> ⚠️ Sửa `login.defs` **không** ảnh hưởng user đã có. Với user đã có, dùng `chage`.

`chage` đọc và sửa các trường thời gian trong `/etc/shadow` mà bạn đã gặp ở c2-b5:

```bash
chage -l kali                          # xem của chính mình
sudo chage -l labuser7                 # xem của user khác (cần sudo)
sudo chage -M 99999 labuser7           # bỏ ép đổi định kỳ (trường 5)
sudo chage -E 2027-06-30 labuser7      # TÀI KHOẢN hết hạn ngày này (trường 8)
sudo chage -E -1 labuser7              # bỏ ngày hết hạn
sudo chage -d 0 labuser7               # bắt đổi mật khẩu ở lần đăng nhập tới (trường 3)
```

Output mẫu của `chage -l`:

```text
Last password change					: Dec 12, 2026
Password expires					: never
Password inactive					: never
Account expires						: Jun 30, 2027
Minimum number of days between password change		: 0
Maximum number of days between password change		: 99999
Number of days of warning before password expires	: 7
```

Phân biệt hai dòng dễ nhầm: **Password expires** là *mật khẩu* hết hạn, phải đổi mới. **Account expires** là *cả tài khoản* hết hạn, không vào được nữa. Tài khoản nhà thầu, thực tập sinh nên luôn có **Account expires**.

Khoá và xem trạng thái:

```bash
sudo usermod -L labuser7      # khoá mật khẩu: thêm dấu ! trước hash trong /etc/shadow
sudo usermod -U labuser7      # mở khoá
sudo passwd -S labuser7       # trạng thái một user
sudo passwd -S -a             # trạng thái mọi user
```

Output mẫu của `passwd -S` (định dạng ngày có thể khác):

```text
labuser7 L 2026-12-12 0 99999 7 -1
```

Cột 2: `P` = có mật khẩu dùng được, `L` = bị khoá, `NP` = không có mật khẩu.

> ⚠️ `usermod -L` chỉ khoá **mật khẩu**. Ai có SSH key của tài khoản đó vẫn đăng nhập được. Muốn chặn hẳn, thêm `sudo chage -E 0 <user>` (tài khoản hết hạn ngay) hoặc đổi shell sang `/usr/sbin/nologin`.

### 7. Tìm tài khoản dịch vụ và tài khoản mồ côi

**Tài khoản dịch vụ** (service account) dùng để chạy phần mềm, không phải để người đăng nhập. Trên Kali và Debian, chúng có UID dưới 1000 và shell `nologin` hoặc `false`. Tài khoản dịch vụ có shell thật là dấu hiệu cấu hình sai, hoặc đã bị kẻ tấn công sửa để làm cửa hậu:

```bash
awk -F: '$3 < 1000 && $1 != "root" && $7 !~ /(nologin|false|sync)$/ {print $1, $7}' /etc/passwd
```

**Tài khoản mồ côi** (orphaned account) là tài khoản không còn chủ hợp lệ, thường của người đã nghỉ việc mà không bị thu hồi. Cách tìm: so danh sách tài khoản người thật (UID từ 1000, shell thật) với danh sách nhân sự đang làm việc và danh sách tài khoản đặc biệt đã được duyệt.

```bash
awk -F: '$3 >= 1000 && $7 !~ /(nologin|false)$/ {print $1}' /etc/passwd | sort > tai-khoan.txt
cut -d, -f3 nhan-su.csv | tail -n +2 | sort > nhan-su.txt    # cột 3 là username, bỏ dòng tiêu đề
comm -23 tai-khoan.txt nhan-su.txt                           # có tài khoản nhưng không có trong nhân sự
```

`comm` bạn đã học ở c7-b1: `-23` giữ những dòng **chỉ có ở file thứ nhất**. Nhớ `sort` cả hai file trước.

Thêm bằng chứng: lần đăng nhập cuối. Tuỳ phiên bản Kali, dùng `lastlog` (bản cũ), `lastlog2`, hoặc `last` (lịch sử đăng nhập). Tài khoản không đăng nhập hàng trăm ngày là ứng viên mồ côi.

Xử lý theo quy trình **Leaver** (người rời tổ chức): khoá ngay (`usermod -L` + `chage -E 0`), chuyển giao dữ liệu, giữ theo thời hạn lưu trữ, rồi mới xoá (`userdel -r`).

## 🎓 Góc Security+

| Khái niệm trên slide | Làm trên Linux |
|---|---|
| Chính sách mật khẩu hiện đại NIST SP 800-63B-4 (Lesson 4) | `pwquality.conf`: `minlen = 15`, `minclass = 0`, `dictcheck = 1`, `usercheck = 1`; `login.defs`: `PASS_MAX_DAYS 99999` |
| "Chỉ đổi khi có bằng chứng compromise" (Lesson 4) | `sudo chage -d 0 <user>` |
| Brute force & dictionary (Lesson 4) | Độ dài (`minlen`), `dictcheck`, giới hạn lần thử bằng `pam_faillock` |
| Password spraying (Lesson 4) | Né được lockout từng tài khoản; phát hiện bằng log nhiều tài khoản cùng sai (c3-b5) |
| Credential stuffing, password manager (Lesson 4) | Mật khẩu riêng cho từng dịch vụ; Linux tự nó không biết mật khẩu nào đã lộ |
| Standard / privileged account (Lesson 4) | UID từ 1000 / root và nhóm `sudo` (c2-b4) |
| Service account (Lesson 4) | UID dưới 1000, shell `nologin`, có owner rõ ràng |
| Shared account (Lesson 4) | Nhiều người chung một tài khoản thì mất trách nhiệm giải trình; dùng tài khoản riêng + `sudo` |
| Break-glass account (Lesson 4) | Tài khoản khẩn cấp: niêm phong mật khẩu, cảnh báo mỗi khi đăng nhập |
| Orphaned account, Joiner–Mover–Leaver (Lesson 4) | So `/etc/passwd` với danh sách nhân sự; Leaver: `usermod -L` + `chage -E 0` rồi `userdel -r` |
| Least privilege (Lesson 4) | Tài khoản dịch vụ không cần shell; nhà thầu có ngày hết hạn tài khoản |

> 🎯 Mẹo thi: thấy "PAM" kèm *vault, JIT, session recording, credential brokering* là **Privileged Access Management**. Thấy "PAM" kèm `/etc/pam.d`, module, `pam_unix` là **Pluggable Authentication Modules** của Linux. Và theo NIST mới: **dài hơn, không ép thành phần, không ép đổi định kỳ, chặn mật khẩu phổ biến**.

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Tác dụng | Ví dụ |
|---|---|---|
| `grep -rn ... /etc/pam.d/` | Xem module PAM nào đang được dùng | `grep -rn pwquality /etc/pam.d/` |
| `pwscore` | Chấm điểm mật khẩu theo `pwquality.conf` | `echo 'abc' \| pwscore` |
| `faillock` | Xem và xoá bộ đếm lần sai | `sudo faillock --user kali --reset` |
| `chage -l` | Xem tuổi mật khẩu, hạn tài khoản | `sudo chage -l labuser7` |
| `chage -M` / `-E` / `-d 0` | Số ngày tối đa / hạn tài khoản / bắt đổi mật khẩu | `sudo chage -E 2027-06-30 labuser7` |
| `passwd -S` | Trạng thái `P` / `L` / `NP` | `sudo passwd -S -a` |
| `usermod -L` / `-U` | Khoá / mở khoá mật khẩu | `sudo usermod -L labuser7` |
| `useradd` / `userdel -r` | Tạo / xoá user (kèm thư mục home) | `sudo userdel -r labuser7` |
| `awk -F: ... /etc/passwd` | Lọc tài khoản theo UID và shell | `awk -F: '$3 < 1000' /etc/passwd` |

## ⚠️ Lỗi hay gặp

- **Sửa thẳng `/etc/pam.d` rồi tự khoá mình ở ngoài**: không ai đăng nhập được, `sudo` cũng hỏng. Phòng tránh: sao lưu, giữ một phiên root mở, thử ở phiên mới. Nếu đã lỡ: khởi động vào chế độ recovery hoặc dùng USB live để sửa lại.
- **`pwscore: command not found`**: chưa cài. `sudo apt install -y libpwquality-tools`.
- **`pwscore` từ chối mọi mật khẩu, kể cả rất dài**, lý do nhắc tới dictionary: máy thiếu từ điển cracklib. `sudo apt install -y cracklib-runtime`.
- **`zsh: event not found`** khi gõ mật khẩu có `!`: bạn đang dùng nháy kép. Đổi sang nháy đơn.
- **Sửa `login.defs` rồi tưởng user cũ cũng đổi theo**: chỉ user tạo mới nhận giá trị mới. User cũ dùng `chage`.
- **Tưởng `usermod -L` là khoá hẳn**: SSH key vẫn vào được. Thêm `chage -E 0`.
- **Khoá trước rồi mới đặt mật khẩu**: `passwd` ghi hash mới, xoá luôn dấu `!`, tài khoản hết bị khoá. Đặt mật khẩu trước, khoá sau.
- **`chage -l` user khác báo `Permission denied`**: cần `sudo`.

## ✅ Tự kiểm tra nhanh

1. Trong đề Security+, "PAM" thường là gì? Còn trên Linux?
   <details><summary>Đáp án</summary>Security+: <b>Privileged Access Management</b> (quản lý truy cập đặc quyền: vault, JIT, ghi phiên). Linux: <b>Pluggable Authentication Modules</b>, lớp xác thực cấu hình trong <code>/etc/pam.d</code>.</details>
2. Theo NIST SP 800-63B-4, mật khẩu dùng làm yếu tố duy nhất phải dài tối thiểu bao nhiêu? Đặt ở đâu trên Linux?
   <details><summary>Đáp án</summary>15 ký tự. Đặt <code>minlen = 15</code> trong <code>/etc/security/pwquality.conf</code>.</details>
3. Vì sao `minclass = 4` bị coi là trái NIST?
   <details><summary>Đáp án</summary>NIST yêu cầu <b>không</b> ép quy tắc thành phần. Quy tắc này khiến người dùng tạo mẫu dễ đoán kiểu <code>Summer2026!</code> mà không làm mật khẩu mạnh hơn bao nhiêu.</details>
4. Vì sao `pam_faillock` không chặn được password spraying?
   <details><summary>Đáp án</summary>Spraying thử một mật khẩu trên nhiều tài khoản. Mỗi tài khoản chỉ sai một lần nên không chạm ngưỡng <code>deny</code>. Phải giám sát log và dùng MFA.</details>
5. `usermod -L` có chặn đăng nhập bằng SSH key không? Làm gì thêm?
   <details><summary>Đáp án</summary>Không, nó chỉ khoá mật khẩu. Thêm <code>chage -E 0 user</code> để tài khoản hết hạn, hoặc đổi shell sang <code>/usr/sbin/nologin</code>.</details>
6. Khi nào nên bắt người dùng đổi mật khẩu, bằng lệnh gì?
   <details><summary>Đáp án</summary>Khi có bằng chứng mật khẩu bị lộ (không phải định kỳ). Lệnh <code>sudo chage -d 0 user</code> bắt đổi ở lần đăng nhập tới.</details>

## 🔗 Tham khảo thêm

- 🎓 Slide Security+ ở trung tâm: Lesson 4 – Chính sách mật khẩu hiện đại (NIST SP 800-63B-4), Các kiểu tấn công mật khẩu, Password Manager; Các loại tài khoản cần quản lý, Joiner–Mover–Leaver, Privileged Access Management (PAM)
- LabEx: *Linux+ › Configure Password Policies and Sudo*; *Kali Beginners › Managing Users and Permissions in Kali*
- `man pam.d`, `man pam_pwquality`, `man pwquality.conf`, `man pwscore`, `man pam_faillock`, `man faillock.conf`, `man chage`, `man login.defs`
- NIST SP 800-63B-4: <https://csrc.nist.gov/pubs/sp/800/63/b/4/final>

---

➡️ **Tiếp theo:** làm [KALI-LAB/c7-b3/lab.md](../../KALI-LAB/c7-b3/lab.md) (trên Kali: `cd ~/learn-linux/c7-b3`)
