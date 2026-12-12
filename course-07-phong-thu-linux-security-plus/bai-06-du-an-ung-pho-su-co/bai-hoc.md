# Bài 6 · Dự án: ứng phó sự cố trên máy Linux

> **Course 7: Phòng thủ Linux theo Security+** · Mã bài: `c7-b6` · ⏱ ~3 giờ · Độ khó: ★★★★☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Nắm 7 giai đoạn ứng phó sự cố (IR) và biết mỗi lệnh Linux thuộc giai đoạn nào.
- Thu dữ liệu trên máy đang chạy theo **order of volatility**: mạng trước, tiến trình sau, đĩa sau cùng.
- Tìm tiến trình đáng ngờ qua `/proc`: chạy từ file đã bị xoá, đội tên tiến trình hệ thống, giữ cổng lạ. Giữ lại bằng chứng **trước khi** dừng chúng.
- Dựng dòng thời gian từ `auth.log` và access log của web server: dò quét → chiếm tài khoản → cài persistence.
- Tìm các vị trí persistence (tài khoản, khoá SSH, cron, webshell) bằng `find -newermt`.
- Bảo quản chứng cứ đúng quy trình: hash bản gốc → tạo bản làm việc → hash lại → ghi phiếu chain of custody.
- Viết báo cáo sự cố tách bạch **sự thật** và **suy luận**.

## 🛡️ Vì sao quan trọng với cybersecurity

Đây là bài tổng hợp. Bạn dùng lại gần hết những gì đã học: đọc log (c3-b5), tiến trình và `/proc` (c4-b1), cron (c4-b4), cổng và `ss` (c5-b2), hash (c6-b5, c7-b4). Điểm mới là **thứ tự** và **kỷ luật**. Trong một sự cố thật, sai thứ tự còn tệ hơn làm chậm: khởi động lại máy là mất sạch tiến trình và kết nối; `kill` mã độc trước khi chép nó ra là mất mẫu để phân tích; mở thẳng ổ đĩa gốc có thể làm hỏng giá trị pháp lý của chứng cứ. Một báo cáo viết suy đoán như thể sự thật có thể đẩy cả công ty đến quyết định sai.

Bài và lab này hoàn toàn ở phía phòng thủ. Mọi "dấu vết tấn công" trong lab là file văn bản trơ và hai tiến trình vô hại do chính lab tạo trên máy của bạn.

## 📘 Lý thuyết

### 1. Quy trình ứng phó sự cố

| Giai đoạn | Mục tiêu | Ví dụ trên Linux |
|---|---|---|
| **Preparation** (chuẩn bị) | Sẵn sàng **trước khi** có sự cố | Playbook, log gửi về máy khác, `auditd` (c7-b4), đồng bộ giờ NTP, bộ công cụ tin cậy |
| **Detection** (phát hiện) | Nhận ra dấu hiệu bất thường | Cảnh báo SIEM: hàng chục dòng `Failed password` từ một IP |
| **Analysis** (phân tích) | Xác nhận có sự cố, xác định phạm vi và mức độ | `ss`, `ps`, `/proc`, đọc `auth.log`, access log |
| **Containment** (ngăn chặn) | Chặn lan rộng, **vẫn giữ chứng cứ** | Chép file thực thi ra rồi mới `kill`; khoá tài khoản; chặn IP; cách ly mạng |
| **Eradication** (loại bỏ) | Xoá nguyên nhân và persistence | Xoá tài khoản lạ, khoá SSH lạ, cron lạ, webshell; vá lỗ hổng web |
| **Recovery** (phục hồi) | Đưa hệ thống về hoạt động an toàn | Khôi phục từ bản sao lưu sạch, đổi mật khẩu, theo dõi chặt vài tuần |
| **Lessons learned** (rút kinh nghiệm) | Làm tốt hơn lần sau, **không** để đổ lỗi | Họp sau sự cố, giao việc khắc phục có người chịu trách nhiệm và hạn chót |

> 💡 **Containment luôn trước Eradication.** Còn chưa chặn được kẻ tấn công mà đã dọn dẹp thì họ sẽ cài lại. Và **alert khác incident**: cảnh báo chỉ là tín hiệu cần đánh giá; sự cố là khi đã xác nhận có tổn hại.

Các lệnh ngăn chặn thường dùng (chỉ chạy trên **máy bị ảnh hưởng thật**, không chạy trên Kali của bạn trong lab này):

```bash
sudo usermod -L <user> && sudo chage -E 0 <user>     # khoá mật khẩu và cho tài khoản hết hạn ngay
sudo iptables -I INPUT -s <IP-tấn-công> -j DROP      # chặn IP (c6-b4)
kill -STOP <PID>                                     # "đóng băng" tiến trình, vẫn giữ nó trong RAM
kill <PID>                                           # dừng hẳn, sau khi đã thu chứng cứ
```

### 2. Thu thập theo order of volatility

Dữ liệu càng dễ mất thì càng phải thu trước:

```text
1. Thanh ghi CPU, cache
2. Kết nối mạng, bảng định tuyến     ← mất ngay khi kết nối đóng
3. RAM                                ← mất khi tắt máy
4. Tiến trình đang chạy               ← mất khi kill hoặc khởi động lại
5. Thư mục tạm → ổ đĩa → log ở máy khác → bản sao lưu
```

Thứ tự này linh hoạt theo tình huống. Ví dụ ransomware đang mã hoá: ghi kết nối mạng → thu RAM → ghi tiến trình → chặn tiến trình mã hoá → tạo ảnh đĩa.

Trên Linux, thu RAM cần công cụ riêng (LiME, rồi phân tích bằng Volatility) và quyền root. Ở mức user thường, bạn vẫn thu được phần quan trọng:

```bash
mkdir -p evidence
date -u '+%F %T UTC' > evidence/00-thoi-gian.txt     # thu lúc nào, ghi theo UTC
ss -tunap > evidence/01-ket-noi-mang.txt             # cổng đang nghe, kết nối đang mở, kèm PID
ps auxww > evidence/02-tien-trinh.txt                # mọi tiến trình với dòng lệnh đầy đủ
{ who; last -n 20; } > evidence/03-dang-nhap.txt     # ai đang đăng nhập, lịch sử đăng nhập
sha256sum evidence/0*.txt > evidence/SHA256SUMS      # hash ngay sau khi thu
```

- `ss` chỉ hiện cột tiến trình cho tiến trình của chính bạn. Trên máy thật, chạy `sudo ss -tunap` để thấy hết.
- Một số bản Debian mới không còn lệnh `last`. Khi đó dùng `wtmpdb last`.
- Mỗi lệnh bạn gõ cũng làm thay đổi máy. Ghi lại **lệnh nào, lúc nào, ai chạy**. Lưu kết quả ra ổ ngoài, không lưu lên chính ổ đĩa nghi vấn (trong lab, ta dùng `evidence/` cho đơn giản).

| Cách thu | Ưu điểm | Nhược điểm |
|---|---|---|
| **Live acquisition** (máy đang chạy) | Lấy được tiến trình, kết nối, ổ đã giải mã; hợp với server không được tắt | Làm thay đổi hệ thống; mã độc vẫn chạy; rootkit có thể nói dối |
| **Static acquisition** (máy đã tắt) | Ít thay đổi dữ liệu, dễ dùng write blocker, lặp lại được | Mất RAM, mất trạng thái mạng; ổ mã hoá có thể bị khoá |
| **Rút điện** (pulling the plug) | Dừng ngay mã độc đang phá dữ liệu | Mất RAM, phiên làm việc, khoá giải mã |

### 3. Săn tiến trình đáng ngờ qua /proc

Tên trong `ps` **có thể bị giả**. Chương trình đặt tên hiển thị (argv[0]) tuỳ ý, ví dụ giả làm luồng kernel `[kworker/0:2]`. Thứ khó giả hơn nằm trong `/proc/<PID>/`:

| Đường dẫn | Cho biết |
|---|---|
| `/proc/<PID>/exe` | File chương trình **thật** đang chạy. Có chữ `(deleted)` nghĩa là file đã bị xoá khỏi đĩa nhưng tiến trình vẫn chạy |
| `/proc/<PID>/cwd` | Thư mục làm việc |
| `/proc/<PID>/cmdline` | Dòng lệnh (có thể đã bị đổi tên) |
| `/proc/<PID>/comm` | Tên lấy từ file thực thi lúc chạy. Lệch với tên hiển thị trong `ps aux` là dấu hiệu giả tên |

Luồng kernel thật (tên trong ngoặc vuông) **không có** file `exe` và chạy bằng root. Một "`[kworker...]`" thuộc user thường, có `exe` trỏ vào thư mục ẩn, chắc chắn là giả.

```bash
ls -l /proc/*/exe 2>/dev/null | grep deleted          # tiến trình chạy từ file đã bị xoá
lsof +L1                                              # file đã xoá nhưng vẫn đang được mở (thêm sudo để thấy mọi user)
ps -o pid,user,lstart,comm,args -p <PID>              # so tên comm với dòng lệnh hiển thị
ls -l /proc/<PID>/cwd                                 # chạy từ thư mục nào
```

Output mẫu:

```text
lrwxrwxrwx 1 lan lan 0 Jul 31 03:20 /proc/2381/exe -> /dev/shm/.x/dbus-helper (deleted)

    PID USER     STARTED                  COMMAND         COMMAND
   2381 lan      Fri Jul 31 03:05:11 2026 dbus-helper     [kworker/0:2]
```

Tên hiển thị là `[kworker/0:2]`, nhưng `comm` là `dbus-helper`, file nằm trong thư mục ẩn ở `/dev/shm` và đã bị xoá. Ba dấu hiệu cùng lúc.

> 🧪 Mẹo quan trọng: file đã bị xoá nhưng tiến trình còn chạy thì nội dung file **vẫn còn** trong `/proc/<PID>/exe`. Chép nó ra **trước khi** `kill`, rồi hash: `cp /proc/<PID>/exe evidence/mau.bin && sha256sum evidence/mau.bin`. Kill trước là mất mẫu vĩnh viễn.

> ⚠️ `(deleted)` không phải lúc nào cũng là mã độc. Sau `apt upgrade`, dịch vụ chạy lâu ngày có thể trỏ tới file cũ đã bị thay. Hãy xem **đường dẫn**: `/usr/sbin/...` sau đợt cập nhật thì bình thường; `/tmp`, `/dev/shm`, thư mục ẩn thì rất đáng ngờ.

Cổng lạ và kết nối lạ:

```bash
ss -tlnp | grep <cổng>                                # tiến trình nào đang nghe cổng này
ss -tnp state established                             # kết nối đang mở: có đi ra IP lạ không?
tr '\0' ' ' < /proc/<PID>/cmdline; echo               # nó được chạy với tham số gì
```

```text
LISTEN 0  5  0.0.0.0:4444  0.0.0.0:*  users:(("python3",pid=2402,fd=3))
```

Chỉ dấu khác trên slide Lesson 13: **C2/beacon** là kết nối ra ngoài đều đặn theo chu kỳ (ví dụ mỗi 5 phút), tới địa chỉ IP trần hoặc tên miền lạ. **Cryptojacking** là CPU luôn cao, tiến trình đội tên tiến trình hệ thống, kết nối tới mining pool. **Web server sinh ra shell** (`apache2` hay `www-data` có tiến trình con `sh`, `bash`) là dấu hiệu command injection hoặc webshell; xem bằng `ps -ef --forest`.

### 4. Phân tích log: auth.log và web log

Dấu hiệu đáng chú ý trong log Linux (slide Lesson 12): nhiều lần SSH thất bại liên tiếp, root đăng nhập từ xa, sudo bất thường hoặc user mới, cron mới hoặc khoá SSH mới, chương trình chạy từ `/tmp`, tiến trình chạy từ file đã xoá, kết nối ra ngoài bất thường, log bị cắt cụt (truncate) hoặc bị xoá.

Ví dụ một chuỗi sự kiện (diễn giải lại từ bài thực hành của slide):

```text
Jul 31 03:01:20 server01 sshd[901]: Failed password for invalid user test from 192.0.2.45 port 40112 ssh2
Jul 31 03:01:22 server01 sshd[903]: Failed password for root from 192.0.2.45 port 40118 ssh2
Jul 31 03:02:10 server01 sshd[910]: Accepted password for ftpuser from 192.0.2.45 port 40160 ssh2
Jul 31 03:03:12 server01 sudo:  ftpuser : TTY=pts/0 ; PWD=/home/ftpuser ; USER=root ; COMMAND=/usr/sbin/useradd -m svc-backup
Jul 31 03:04:25 server01 sshd[955]: Accepted publickey for svc-backup from 192.0.2.45 port 40211 ssh2
```

Đọc ra: dò mật khẩu → tài khoản `ftpuser` bị chiếm → dùng sudo tạo user mới → quay lại bằng **khoá SSH** của user mới (persistence). Lệnh lọc (đã học ở c3-b5):

```bash
grep 'Failed password' auth.log | awk '{ for (i = 1; i < NF; i++) if ($i == "from") print $(i + 1) }' | sort | uniq -c | sort -nr
grep 'Accepted' auth.log                              # ai vào được, bằng password hay publickey
grep -E 'sudo:|useradd|usermod|passwd' auth.log       # làm gì sau khi vào
```

**Access log** của Apache/Nginx (định dạng *combined*): `$1` là IP, `$4` là thời gian, `$7` là đường dẫn yêu cầu, `$9` là mã trạng thái, phần trong ngoặc kép cuối là User-Agent.

```text
192.0.2.45 - - [31/Jul/2026:02:10:05 +0700] "GET /view.php?page=..%2f..%2fetc%2fhosts HTTP/1.1" 200 412 "-" "curl/8.5.0"
```

| Mẫu trong log | Thường nghĩa là |
|---|---|
| Rất nhiều `404` từ một IP | Dò thư mục, file ẩn (enumeration) |
| Rất nhiều `401` | Dò mật khẩu đăng nhập web |
| `500` ngay sau một input lạ | Đang thử khai thác (injection) |
| `200` sau một payload bất thường | **Có thể đã khai thác thành công**: kiểm tra ngay |
| `../`, `%2e%2e%2f`, `..%2f`, `..%252f` (mã hoá hai lần) | Directory traversal, cố vượt bộ lọc |
| File `.php` trong thư mục upload nhận tham số kiểu `cmd=` | Webshell |
| User-Agent như `gobuster`, `sqlmap`, `curl` | Công cụ tự động (nhưng UA rất dễ giả) |

```bash
awk '{ print $9 }' access.log | sort | uniq -c | sort -nr          # đếm theo mã trạng thái
awk '$9 == 404 { print $1 }' access.log | sort | uniq -c | sort -nr # IP gây nhiều 404 nhất
awk -F'"' '{ print $6 }' access.log | sort | uniq -c | sort -nr     # đếm theo User-Agent
grep -iE '\.\./|%2e%2e' access.log                                  # thử bắt traversal, rồi tự mở rộng mẫu
```

> ⚠️ Không kết luận chỉ dựa trên mã trạng thái. Luôn đối chiếu đường dẫn, payload, kích thước phản hồi, thời gian và IP nguồn với các log khác.

### 5. Tìm persistence

Kẻ tấn công muốn quay lại mà không cần dò mật khẩu lần nữa. Các chỗ cần xem trên Linux:

| Kiểu persistence | Nơi cần xem | Lệnh |
|---|---|---|
| Tài khoản mới, UID 0, nhóm sudo | `/etc/passwd`, `/etc/group`, `/etc/sudoers.d/` | `awk -F: '$3 == 0 \|\| $3 >= 1000' /etc/passwd`, `getent group sudo` |
| Khoá SSH lạ | `~/.ssh/authorized_keys` của **mọi** user, cả `/root` | `sudo find / -name authorized_keys 2>/dev/null` |
| Cron | `/var/spool/cron/crontabs/`, `/etc/crontab`, `/etc/cron.d/` | `sudo ls -la /var/spool/cron/crontabs`, `sudo crontab -l -u <user>` |
| Dịch vụ systemd | `/etc/systemd/system/`, `~/.config/systemd/user/` | `systemctl list-unit-files --state=enabled` |
| File khởi động shell | `~/.bashrc`, `~/.profile`, `/etc/profile.d/` | `ls -la`, đọc từng file |
| Webshell | Thư mục web, nhất là thư mục upload | `find /var/www -name '*.php' -newer /var/www/html/index.php` |

Tìm theo **khung thời gian** của sự cố là cách nhanh nhất:

```bash
find / -xdev -type f -newermt "2026-07-31 03:00" ! -newermt "2026-07-31 06:00" 2>/dev/null
```

`-newermt` so với thời gian sửa đổi (mtime). Kẻ tấn công có thể đổi mtime bằng `touch`, nên luôn **đối chiếu với log**. `stat <file>` cho xem cả `Change` (ctime), thứ khó làm giả hơn.

### 6. Bảo quản chứng cứ: hash, bản làm việc, chain of custody

Quy trình chuẩn trên slide:

```text
hash nguồn → tạo ảnh (image) → hash ảnh → tạo bản làm việc → hash bản làm việc → so sánh
```

```bash
sha256sum evidence/disk.img                                         # hash bản gốc
dd if=evidence/disk.img of=work/disk-copy.img bs=1M status=progress # tạo bản làm việc
sha256sum work/disk-copy.img                                        # phải trùng khớp hash bản gốc
```

- **Không bao giờ phân tích bản gốc.** Đặt bản gốc chỉ đọc (`chmod 444`, hoặc `mount -o ro,loop,noexec` với ảnh đĩa). Với ổ đĩa thật, dùng **write blocker** phần cứng.
- Ưu tiên SHA-256 hoặc SHA-512. MD5 và SHA-1 chỉ dùng để tra IoC cũ.
- Hash chỉ chứng minh dữ liệu **không thay đổi**. Nó không chứng minh nội dung hợp pháp hay đúng sự thật.
- Ảnh đĩa giữ cả **file đã xoá** và vùng trống. `strings work/disk-copy.img | grep <từ khoá>` có thể lôi ra nội dung file kẻ tấn công đã xoá.
- **Chain of custody** ghi lại toàn bộ đời sống của chứng cứ: mã chứng cứ, người thu thập, địa điểm, ngày giờ, công cụ, hash, người nhận, mục đích chuyển giao, chữ ký. Thiếu một mắt xích, chứng cứ có thể bị bác bỏ.
- **Dòng thời gian**: syslog cổ điển không ghi năm và múi giờ. Ghi rõ múi giờ (ví dụ +07:00), quy đổi về UTC khi ghép log nhiều máy, giữ nguyên timestamp gốc.

### 7. Báo cáo sự cố: sự thật và suy luận

Báo cáo phải chính xác, khách quan, người khác làm lại được, và **không vượt quá bằng chứng**.

| | Ví dụ |
|---|---|
| **Sự thật** (có bằng chứng) | "`auth.log` ghi nhận lúc 03:02:10 (+07:00) tài khoản `ftpuser` đăng nhập bằng mật khẩu từ 192.0.2.45." |
| **Suy luận** (khả năng) | "Có khả năng mật khẩu của `ftpuser` bị dò ra, vì cùng IP này có 40 lần đăng nhập thất bại ngay trước đó." |

Dùng các cụm từ như "có khả năng", "phù hợp với", "chưa đủ bằng chứng để kết luận" cho suy luận. Đừng viết suy luận như một sự thật đã được chứng minh.

Báo cáo trong lab có 6 mục: **Tóm tắt**, **Dòng thời gian**, **IoC**, **Sự thật và suy luận**, **Ngăn chặn đã làm**, **Khuyến nghị** (loại bỏ, phục hồi, bài học). Báo cáo forensic đầy đủ còn có: thông tin vụ việc, phạm vi, căn cứ được phép điều tra, danh sách chứng cứ, chain of custody, công cụ, phương pháp, kết luận, giới hạn của cuộc điều tra, phụ lục.

**IoC và TTP:** IoC (IP, hash, tên miền) đổi rất nhanh; kẻ tấn công thuê IP khác là xong. TTP là **hành vi**: "dò SSH → vào được → sudo tạo user → cài khoá SSH". Luật phát hiện dựa trên hành vi bền hơn nhiều.

## 🎓 Góc Security+

| Khái niệm trên slide | Làm trên Linux |
|---|---|
| 7 giai đoạn IR (Lesson 12) | Lab đi đúng thứ tự: thu chứng cứ → phân tích → ngăn chặn → bảo quản → báo cáo và khuyến nghị |
| Order of volatility (Lesson 12) | `ss` → `ps` → `who`/`last` → ảnh đĩa |
| Live vs static acquisition (Lesson 12) | Đọc `/proc` khi máy đang chạy; `dd` trên ảnh đĩa |
| Hash nguồn → image → working copy (Lesson 12) | `sha256sum`, `dd`, `sha256sum` rồi so |
| Chain of custody (Lesson 12) | Phiếu `chain-of-custody.txt` ghi đủ hash và người giữ |
| Fact vs inference (Lesson 12) | Mục "Sự thật và suy luận" trong báo cáo |
| Linux logs & dấu hiệu đáng chú ý (Lesson 12) | `grep` trên `auth.log`; `find -newermt`; `ls -l /proc/*/exe \| grep deleted` |
| Bài thực hành 2: brute force → chiếm tài khoản → useradd → SSH key (Lesson 12) | Lab dựng lại đúng chuỗi này trên máy giả lập |
| Persistence, C2 beacon, cryptojacking (Lesson 13) | `authorized_keys`, crontab, kết nối định kỳ ra IP lạ, tiến trình đội tên |
| Directory traversal, webshell, command injection (Lesson 13) | `grep` mẫu `../`, `%2e%2e`, `..%252f`, tham số `cmd=` trong access log; `ps -ef --forest` |
| Phân tích web server log (Lesson 13) | Đếm theo mã trạng thái, IP, User-Agent bằng `awk`, `sort`, `uniq -c` |

> 🎯 Mẹo thi: **Containment trước Eradication.** Thu theo order of volatility: mạng và RAM trước, đĩa sau. Hash chứng minh **toàn vẹn**, không chứng minh nội dung đúng. Không phân tích bản gốc. Xoá persistence và vá lỗ hổng là **Eradication**, không phải Containment.

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Tác dụng | Ví dụ |
|---|---|---|
| `ss -tunap` | Cổng đang nghe và kết nối, kèm tiến trình | `ss -tunap > evidence/01-ket-noi-mang.txt` |
| `ps auxww` | Mọi tiến trình, dòng lệnh đầy đủ | `ps auxww > evidence/02-tien-trinh.txt` |
| `who`, `last` | Ai đang đăng nhập, lịch sử đăng nhập | `last -n 20` |
| `ls -l /proc/*/exe` | File thật của tiến trình, phát hiện `(deleted)` | `ls -l /proc/*/exe 2>/dev/null \| grep deleted` |
| `lsof +L1` | File đã xoá nhưng còn được mở | `sudo lsof +L1` |
| `cp /proc/<PID>/exe` | Giữ lại file thực thi đã bị xoá | `cp /proc/2381/exe evidence/mau.bin` |
| `find -newermt` | File bị sửa trong khung thời gian | `find /etc -newermt "2026-07-31 03:00"` |
| `dd` | Tạo bản sao từng byte | `dd if=goc.img of=ban-sao.img bs=1M status=progress` |
| `sha256sum` | Hash chứng cứ | `sha256sum evidence/disk.img` |
| `strings` | Tìm chữ đọc được trong file nhị phân, ảnh đĩa | `strings ban-sao.img \| grep -i curl` |

## ⚠️ Lỗi hay gặp

- **Khởi động lại máy hoặc `kill` ngay khi thấy mã độc**: mất kết nối, tiến trình, mẫu mã độc. Thu chứng cứ trước, chép `/proc/<PID>/exe` ra, rồi mới dừng.
- **Tin tên tiến trình trong `ps aux`**: tên có thể giả. Kiểm tra `/proc/<PID>/exe` và cột `comm`.
- **Coi mọi `(deleted)` là mã độc**: sau `apt upgrade` cũng có. Xem đường dẫn và đối chiếu với lịch sử cập nhật.
- **Phân tích thẳng trên bản gốc**: chỉ cần một lệnh ghi nhầm là chứng cứ mất giá trị. Luôn làm trên bản làm việc đã hash khớp.
- **Hash bản làm việc khác bản gốc**: chép chưa xong, chép nhầm file, hoặc bản gốc đã bị sửa. Đừng phân tích tiếp khi chưa rõ lý do.
- **Chỉ tìm `../`** khi đếm directory traversal: bỏ sót các dạng mã hoá `%2e%2e%2f`, `..%2f`, `..%252f`, cả chữ hoa `%2E`.
- **`ss -tlnp` không hiện cột Process**: tiến trình thuộc user khác. Trên máy thật dùng `sudo`.
- **Báo cáo thiếu múi giờ** hoặc viết suy luận như sự thật.
- **Chạy lệnh loại bỏ (`userdel`, `crontab -r`) trên Kali của bạn** trong lab: các file trong `may-nghi-van/` chỉ là bản sao. Lệnh loại bỏ chỉ ghi vào phần Khuyến nghị.

## ✅ Tự kiểm tra nhanh

1. Ba việc: tạo ảnh đĩa, lưu output `ss`, lưu output `ps`. Làm theo thứ tự nào? Vì sao?
   <details><summary>Đáp án</summary><code>ss</code> → <code>ps</code> → ảnh đĩa. Kết nối mạng mất nhanh nhất, tiến trình mất khi bị dừng hoặc khởi động lại, đĩa bền nhất.</details>
2. Vì sao phải chép `/proc/<PID>/exe` trước khi `kill` một tiến trình chạy từ file đã bị xoá?
   <details><summary>Đáp án</summary>File đã bị xoá khỏi đĩa, chỉ còn tồn tại nhờ tiến trình đang chạy. Kill rồi thì không còn cách lấy lại mẫu để hash và phân tích.</details>
3. "Xoá dòng cron lạ của tài khoản `svc-backup`" thuộc giai đoạn nào? "Chặn IP tấn công trên tường lửa" thì sao?
   <details><summary>Đáp án</summary>Xoá cron là <b>Eradication</b> (loại bỏ persistence). Chặn IP là <b>Containment</b> (ngăn chặn lan rộng).</details>
4. Trong access log có `GET /dl.php?f=..%252f..%252fetc%252fpasswd` trả `200`. Đây là gì, và vì sao đáng lo hơn dòng tương tự trả `403`?
   <details><summary>Đáp án</summary>Directory traversal dùng mã hoá hai lần (<code>%25</code> là dấu <code>%</code>) để vượt bộ lọc. Mã <code>200</code> nghĩa là máy chủ có thể đã trả về nội dung file, tức khai thác thành công.</details>
5. "Kẻ tấn công là nhân viên cũ vì họ biết tên tài khoản `ftpuser`." Đây là sự thật hay suy luận?
   <details><summary>Đáp án</summary>Suy luận, và yếu: tên tài khoản có thể lộ qua nhiều đường (ví dụ đọc được <code>/etc/passwd</code> qua lỗi traversal). Phải ghi rõ là khả năng và nêu bằng chứng còn thiếu.</details>
6. Hash bản làm việc khớp hash bản gốc chứng minh điều gì, và không chứng minh điều gì?
   <details><summary>Đáp án</summary>Chứng minh bản làm việc giống hệt bản gốc từng byte (toàn vẹn). Không chứng minh nội dung đó hợp pháp, đầy đủ hay đúng sự thật.</details>

## 🔗 Tham khảo thêm

- 🎓 Slide Security+ ở trung tâm: Lesson 12 – Quy trình ứng phó sự cố (Preparation → Lessons Learned), Order of Volatility, Disk Image Acquisition, Preservation (Hash, Chain of Custody), Reporting (Fact vs Inference), Linux Logs & dấu hiệu đáng chú ý, Bài thực hành 2: Syslog & SSH Analysis; Lesson 13 – Chỉ dấu C2/Botnet, Cryptojacking, Directory Traversal, Command Injection, Phân tích Web Server Log
- LabEx: *CTF › Log File Secret*; *Project › Removing a Process That Keeps Coming Back*
- `man 5 proc` (mục `/proc/pid/exe`), `man ss`, `man lsof`, `man find` (mục `-newerXY`), `man dd`
- NIST SP 800-61 (hướng dẫn ứng phó sự cố): <https://csrc.nist.gov/pubs/sp/800/61/r3/final>

---

➡️ **Tiếp theo:** làm [KALI-LAB/c7-b6/lab.md](../../KALI-LAB/c7-b6/lab.md) (trên Kali: `cd ~/learn-linux/c7-b6`)
