# Cheatsheet · Course 4: Tiến trình, dịch vụ, lịch chạy & nhật ký

> Tổng hợp nhanh 6 bài (`c4-b1` → `c4-b6`) — tra cứu khi làm lab.

---

## 1. Tiến trình và tín hiệu (`c4-b1`)

| Lệnh | Tác dụng | Ghi chú |
|---|---|---|
| `ps aux` | Mọi tiến trình, kiểu BSD | STAT: R chạy, S ngủ, T dừng, Z zombie |
| `ps -ef --forest` | Mọi tiến trình, vẽ cây cha–con | Có cột PPID |
| `ps -o pid,ppid,cmd -p 1234` | Chọn cột cho một PID | |
| `pgrep -a python3` | Tìm PID theo tên, kèm dòng lệnh | |
| `pgrep -f "report"` | Tìm trong CẢ dòng lệnh | Tên dài quá 15 ký tự thì phải dùng |
| `pstree -p` | Cây tiến trình kèm PID | |
| `top` / `htop` | Theo dõi trực tiếp | q thoát, P sắp theo CPU |
| `cat /proc/1234/cmdline \| tr '\0' ' '` | Dòng lệnh đầy đủ của PID | |
| `ls -l /proc/1234/exe` | File chương trình THẬT đang chạy | Khó giả mạo |
| `kill -15 1234` | Gửi SIGTERM, dừng lịch sự | Mặc định của kill |
| `kill -9 1234` | SIGKILL, giết ngay lập tức | Chỉ khi -15 không ăn thua |
| `nohup ./scan.sh > scan.log 2>&1 &` | Chạy nền, sống khi đóng terminal | Hay dùng cho scan dài |

### 🧩 `pgrep -af python3`

**Khuôn:** `pgrep <TUỲ CHỌN> <TÊN HOẶC MẪU>`

Ví dụ mổ xẻ: `pgrep -af python3`

| Mảnh | Nghĩa |
|---|---|
| `pgrep` | Lệnh tìm PID của tiến trình |
| `-af` | Hai tuỳ chọn gộp: `-a` kèm dòng lệnh, `-f` tìm trong CẢ dòng lệnh chứ không chỉ tên |
| `python3` | Mẫu cần tìm |

**Đọc thành câu:** "In PID kèm dòng lệnh đầy đủ của mọi tiến trình liên quan tới python3."

**Ví dụ từ dễ tới khó:**

```bash
# Dễ: tìm PID theo tên tiến trình
pgrep sshd
# Vừa: kèm luôn dòng lệnh đầy đủ
pgrep -a python3
# Khó: tìm theo tham số trong dòng lệnh
pgrep -f "report"
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| `pgrep report` | `pgrep -f report` | Tên tiến trình tối đa 15 ký tự; muốn tìm theo đường dẫn script hay tham số thì phải dùng `-f` |

### 🧩 `ls -l /proc/1234/exe`

**Khuôn:** `ls -l /proc/<PID>/exe`

Ví dụ mổ xẻ: `ls -l /proc/1234/exe`

| Mảnh | Nghĩa |
|---|---|
| `ls` | Lệnh liệt kê |
| `-l` | Dạng dài, hiện thông tin symlink |
| `/proc/1234/exe` | Con trỏ tới file chương trình THẬT mà PID 1234 đang chạy |

**Đọc thành câu:** "Xem tiến trình 1234 đang chạy file chương trình thật ở đâu."

**Ví dụ từ dễ tới khó:**

```bash
# Dễ: PID của shell bạn đang dùng
echo $$
# Vừa: thư mục làm việc hiện tại của tiến trình
ls -l /proc/1234/cwd
# Khó: dòng lệnh đầy đủ, thay ký tự NUL bằng khoảng trắng
cat /proc/1234/cmdline | tr '\0' ' '
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| Tin hẳn vào cột COMMAND của `ps aux` | `ls -l /proc/<PID>/exe` | Tên hiển thị là `argv[0]` do chính chương trình tự đặt, mã độc hay giả tên như `[kworker/0:1]` |

---

## 2. systemd và dịch vụ (`c4-b2`)

| Lệnh | Tác dụng | Ghi chú |
|---|---|---|
| `systemctl status ssh` | Trạng thái chi tiết | Không cần sudo |
| `sudo systemctl start ssh` | Chạy dịch vụ ngay | |
| `sudo systemctl stop ssh` | Dừng dịch vụ ngay | |
| `sudo systemctl restart ssh` | Dừng rồi chạy lại | |
| `sudo systemctl reload ssh` | Đọc lại cấu hình, không ngắt kết nối | Nếu dịch vụ hỗ trợ |
| `systemctl is-active ssh` | In active / inactive / failed | Hợp cho script |
| `sudo systemctl enable --now ssh` | Hẹn tự chạy khi boot + chạy ngay | |
| `systemctl is-enabled ssh` | In enabled / disabled / static / masked | |
| `systemctl list-unit-files --state=enabled` | Liệt kê unit tự chạy khi boot | Soi persistence |
| `sudo systemctl daemon-reload` | Đọc lại unit file đã sửa | Bắt buộc sau khi sửa |
| `systemctl cat ssh` | Xem nội dung unit file | |
| `journalctl -u ssh -n 20` | Log của dịch vụ ssh | |

### 🧩 `sudo systemctl enable --now ssh`

**Khuôn:** `sudo systemctl <HÀNH ĐỘNG> <TÊN DỊCH VỤ>`

Ví dụ mổ xẻ: `sudo systemctl enable --now ssh`

| Mảnh | Nghĩa |
|---|---|
| `sudo` | Chạy với quyền quản trị |
| `systemctl` | Lệnh điều khiển systemd |
| `enable` | Tạo symlink để dịch vụ tự chạy khi khởi động |
| `--now` | Kết hợp luôn `start`: chạy ngay, không đợi lần boot sau |
| `ssh` | Tên dịch vụ (trên Kali là `ssh`, không phải `sshd`) |

**Đọc thành câu:** "Bật ssh tự chạy khi khởi động và chạy nó luôn ngay bây giờ."

**Ví dụ từ dễ tới khó:**

```bash
# Dễ: xem trạng thái chi tiết của dịch vụ
systemctl status ssh
# Vừa: bật dịch vụ chạy ngay bây giờ
sudo systemctl start ssh
# Khó: hẹn tự chạy khi boot và chạy luôn
sudo systemctl enable --now ssh
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| `systemctl start ssh` | `sudo systemctl start ssh` | Không có sudo sẽ bị Access denied hoặc bị hỏi mật khẩu qua cửa sổ |
| Tưởng `enable` là dịch vụ đã chạy | `sudo systemctl enable --now ssh` | `enable` chỉ hẹn cho lần khởi động sau; muốn chạy ngay phải `start` |

---

## 3. Nhật ký hệ thống (`c4-b3`)

| Lệnh | Tác dụng | Ghi chú |
|---|---|---|
| `journalctl` | Toàn bộ log, cũ nhất trước | Mở trong less, q để thoát |
| `journalctl -r` | Mới nhất trước | |
| `journalctl -n 20` | 20 dòng cuối | |
| `journalctl -f` | Theo dõi trực tiếp | Như tail -f |
| `journalctl -b` / `journalctl -b -1` | Lần khởi động hiện tại / trước đó | |
| `journalctl --list-boots` | Danh sách các lần khởi động còn lưu | |
| `journalctl -u ssh` | Log của một dịch vụ | |
| `journalctl -t sudo` | Log theo tag | |
| `journalctl -p err -b` | Mức err trở lên, lần boot hiện tại | -p err gồm cả crit, alert, emerg |
| `journalctl --since "1 hour ago"` | Lọc theo thời gian | Luôn đặt trong ngoặc kép |
| `journalctl -o verbose` | Hiện mọi trường của dòng log | `-o json-pretty`, `-o cat` cũng có |
| `journalctl _COMM=sudo` | Lọc theo tên chương trình | Có `_PID=`, `_UID=` tương tự |
| `logger -t app -p user.err "loi"` | Tự ghi một dòng log | Mức mặc định user.notice |
| `last -n 10` / `sudo lastb -n 10` | Đăng nhập thành công / thất bại | |

### 🧩 `journalctl -u ssh -p err -b`

**Khuôn:** `journalctl <TIÊU CHÍ LỌC>`

Ví dụ mổ xẻ: `journalctl -u ssh -p err -b`

| Mảnh | Nghĩa |
|---|---|
| `journalctl` | Lệnh đọc log của journald |
| `-u ssh` | Chỉ log của dịch vụ (unit) ssh |
| `-p err` | Chỉ các mức từ err trở lên nghiêm trọng (0–3) |
| `-b` | Chỉ lần khởi động hiện tại |

**Đọc thành câu:** "Xem log dịch vụ ssh, chỉ các dòng lỗi trở lên, trong lần khởi động này."

**Ví dụ từ dễ tới khó:**

```bash
# Dễ: 20 dòng log mới nhất
journalctl -n 20
# Vừa: theo dõi log trực tiếp khi thử nghiệm
journalctl -f
# Khó: log ssh trong một tiếng vừa rồi
journalctl -u ssh --since "1 hour ago"
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| `journalctl --since 1 hour ago` | `journalctl --since "1 hour ago"` | Không có ngoặc kép thì shell tách thành nhiều đối số |
| Tưởng `-p err` là đúng một mức | `journalctl -p err..err` | `-p err` gồm cả crit, alert, emerg; muốn đúng một mức thì viết khoảng |
| Đi tìm `/var/log/auth.log` trên Kali mới | `journalctl -u ssh` | Kali gần đây có thể không cài rsyslog, hai file văn bản không tồn tại |

---

## 4. Cron và dấu hiệu persistence (`c4-b4`)

| Lệnh | Tác dụng | Ghi chú |
|---|---|---|
| `crontab -l` | Xem crontab của bạn | |
| `crontab -e` | Sửa crontab | Lần đầu chọn nano |
| `crontab -r` | XOÁ TOÀN BỘ crontab | Nguy hiểm, tránh dùng |
| `sudo crontab -l -u www-data` | Xem crontab của user khác | Cần sudo |
| `cat /etc/crontab` | Cron toàn hệ thống | Có thêm trường user |
| `ls /etc/cron.d/` | Cron do gói phần mềm cài | Cùng định dạng có trường user |
| `( crontab -l 2>/dev/null; echo '...' ) \| crontab -` | Thêm dòng không mở soạn thảo | |
| `systemctl list-timers --all` | Mọi systemd timer | Lần chạy trước và kế tiếp |
| `echo "touch /tmp/hello" \| at now + 5 minutes` | Hẹn chạy một lần | Cần gói at, dịch vụ atd |
| `atq` / `atrm 3` | Xem hàng đợi / huỷ job at | |

### 🧩 Dòng cron trong `/etc/cron.d/`

**Khuôn:** `<PHÚT> <GIỜ> <NGÀY THÁNG> <THÁNG> <THỨ> <USER> <LỆNH>`

Ví dụ mổ xẻ: `*/5 * * * * root /usr/local/bin/cleanup.sh`

| Mảnh | Nghĩa |
|---|---|
| `*/5` | Mỗi 5 phút một lần (ô phút) |
| `*` | Mọi giá trị: giờ nào, ngày nào, tháng nào, thứ mấy cũng chạy |
| `root` | Trường user, chỉ có ở `/etc/crontab` và `/etc/cron.d/` |
| `/usr/local/bin/cleanup.sh` | Lệnh cần chạy, luôn dùng đường dẫn tuyệt đối |

**Đọc thành câu:** "Cứ mỗi 5 phút, với quyền root, chạy script cleanup."

**Ví dụ từ dễ tới khó:**

```bash
# Các dòng dưới chỉ ghi vào file nháp để tập viết, chưa hẹn chạy gì cả
# Dễ: 2 giờ 30 sáng mỗi ngày (phút đứng TRƯỚC giờ)
echo '30 2 * * * root /opt/sao-luu.sh' > lich-nhap.txt
# Vừa: 8 giờ sáng, thứ Hai tới thứ Sáu
echo '0 8 * * 1-5 root /opt/bao-cao.sh' >> lich-nhap.txt
# Khó: mỗi 15 phút, lưu cả kết quả lẫn lỗi vào log
echo '*/15 * * * * root /opt/kiem-tra.sh >> /var/log/kiem-tra.log 2>&1' >> lich-nhap.txt
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| `2 30 * * *` để chạy lúc 2 giờ 30 | `30 2 * * *` | Cột đầu là **phút**, cột sau mới là giờ; không có giờ thứ 30 nên dòng sai này không bao giờ chạy |
| Thêm `root` vào dòng trong `crontab -e` | Bỏ trường user đi | Chỉ `/etc/crontab` và `/etc/cron.d/` có trường user; trong crontab cá nhân, `root` sẽ bị hiểu là tên lệnh |
| `crontab -r` để "dọn lịch" | `crontab -e` rồi xoá đúng dòng | `-r` xoá sạch mọi job kể cả job hợp lệ |
| `date +%F` trong crontab | `date +\%F` | Trong crontab, `%` có nghĩa là xuống dòng nên phải escape |

### 🧩 Hẹn chạy một lần với `at`

**Khuôn:** `echo "<LỆNH>" | at <THỜI ĐIỂM>`

Ví dụ mổ xẻ: `echo "touch /tmp/hello" | at now + 5 minutes`

| Mảnh | Nghĩa |
|---|---|
| `echo "touch /tmp/hello"` | Lệnh muốn hẹn chạy, đưa vào qua stdin |
| `\|` | Đưa kết quả của echo vào at |
| `at` | Lệnh hẹn giờ chạy MỘT lần |
| `now + 5 minutes` | Thời điểm chạy: 5 phút kể từ bây giờ |

**Đọc thành câu:** "Đưa lệnh tạo file /tmp/hello vào hàng đợi, 5 phút nữa at sẽ chạy nó."

**Ví dụ từ dễ tới khó:**

```bash
# Hẹn chạy một lệnh sau 5 phút
echo "touch /tmp/hello" | at now + 5 minutes
# Xem hàng đợi job at
atq
# Huỷ job số 3 trong hàng đợi
atrm 3
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| Gõ `at now + 5 minutes`, nhập lệnh rồi bấm `Ctrl+C` | Nhập lệnh rồi bấm `Ctrl+D`, hoặc dùng `echo "..." \| at ...` | at đọc lệnh từ stdin; `Ctrl+D` là báo nhập xong, còn `Ctrl+C` là huỷ |

---

## 5. Quản lý gói và công cụ Kali (`c4-b5`)

| Lệnh | Tác dụng | Ghi chú |
|---|---|---|
| `sudo apt update` | Tải danh sách gói mới nhất | Chạy trước khi cài |
| `sudo apt full-upgrade -y` | Nâng cấp mọi gói | Kali khuyên dùng full-upgrade |
| `apt search wordlist` | Tìm gói theo từ khoá | |
| `apt show nmap` | Thông tin chi tiết của gói | |
| `sudo apt install gobuster` | Cài gói | |
| `sudo apt remove gobuster` | Gỡ gói, giữ file cấu hình | |
| `sudo apt purge gobuster` | Gỡ sạch cả cấu hình | |
| `sudo apt autoremove` | Gỡ phụ thuộc không còn ai dùng | |
| `apt-cache policy nmap` | Bản đang cài, bản trong kho, lấy từ kho nào | |
| `dpkg -l \| grep nmap` | Liệt kê gói đã cài | Cột đầu "ii" là đã cài đủ |
| `dpkg -s nmap` | Trạng thái và thông tin gói | |
| `dpkg -L nmap` | Gói nmap đã cài những file nào | |
| `dpkg -S /usr/bin/nmap` | File này thuộc gói nào | Không ra gói nào là đáng ngờ |
| `sudo dpkg -i goi.deb` | Cài một file .deb tải về | Không tự xử lý phụ thuộc |

### 🧩 `dpkg -S /usr/bin/nmap`

**Khuôn:** `dpkg <TUỲ CHỌN> <ĐỐI TƯỢNG>`

Ví dụ mổ xẻ: `dpkg -S /usr/bin/nmap`

| Mảnh | Nghĩa |
|---|---|
| `dpkg` | Công cụ gói tầng thấp của Debian/Kali |
| `-S` | Tra ngược: file này thuộc gói nào |
| `/usr/bin/nmap` | Đường dẫn file cần tra |

**Đọc thành câu:** "File /usr/bin/nmap do gói phần mềm nào cài vào?"

**Ví dụ từ dễ tới khó:**

```bash
# Dễ: thông tin chi tiết của gói trên kho
apt show nmap
# Vừa: gói nmap đã cài những file nào
dpkg -L nmap
# Khó: tra một file lạ xem thuộc gói nào
dpkg -S /usr/bin/nmap
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| Dùng `dpkg -S` khi muốn xem file của gói | `dpkg -L nmap` | `-L` là chiều xuôi (gói có file gì), `-S` là chiều ngược (file thuộc gói nào) |
| Cài ngay khi mới nhận máy | `sudo apt update` rồi mới cài | Chưa update thì báo "Unable to locate package" |

---

## 6. Nén, sao lưu và dung lượng đĩa (`c4-b6`)

| Lệnh | Tác dụng | Ghi chú |
|---|---|---|
| `tar -czvf web.tar.gz web/` | Tạo bản nén gzip | c=create, z=gzip, v=chi tiết, f=file cuối |
| `tar -cJf web.tar.xz web/` | Nén xz: chậm hơn, nhỏ hơn | |
| `tar -tzvf web.tar.gz` | Liệt kê nội dung, KHÔNG giải nén | Luôn xem trước khi giải nén file lạ |
| `tar -xzf web.tar.gz -C /tmp/khoi-phuc` | Giải nén vào thư mục khác | Thư mục phải có sẵn |
| `tar -xzf web.tar.gz web/config/app.conf` | Chỉ giải nén đúng một file | Đường dẫn ghi như tar -t in ra |
| `gzip -k access.log` | Nén một file, giữ file gốc | `gzip` trần sẽ xoá file gốc |
| `gunzip access.log.gz` | Giải nén file .gz | |
| `zcat auth.log.2.gz \| grep Failed` | Đọc thẳng file nén | Log cũ đã logrotate nén |
| `zip -r site.zip web/` | Nén thư mục thành zip | |
| `unzip -l site.zip` / `unzip -p site.zip FILE` | Liệt kê / in một file | |
| `df -h` | Dung lượng từng phân vùng | Use% trên 90% cần xử lý |
| `du -sh ~/Downloads` | Tổng dung lượng một thư mục | |
| `du -h --max-depth=1 /var \| sort -h` | Thư mục con nào lớn nhất | Sắp tăng dần |
| `gzip -t file.tar.gz` | Kiểm tra bản nén không hỏng | Kiểm tra sao lưu |
| `sha256sum web-*.tar.gz > SHA256SUMS` | Lưu hash bản sao lưu | Phát hiện bị sửa về sau |

### 🧩 `tar -czvf web.tar.gz web/`

**Khuôn:** `tar <-c HOẶC -t HOẶC -x> <TUỲ CHỌN> <TEN FILE NEN> <THU MUC>`

Ví dụ mổ xẻ: `tar -czvf web.tar.gz web/`

| Mảnh | Nghĩa |
|---|---|
| `tar` | Lệnh đóng gói và nén |
| `-czvf` | Bốn tuỳ chọn gộp: `c` tạo mới, `z` nén bằng gzip, `v` in chi tiết, `f` tên file đứng cuối |
| `web.tar.gz` | Tên file nén sẽ tạo ra |
| `web/` | Thư mục cần đóng gói, thiếu là tar báo lỗi archive rỗng |

**Đọc thành câu:** "Gom thư mục web/ thành file web.tar.gz nén gzip, kèm danh sách file hiện ra."

**Ví dụ từ dễ tới khó:**

```bash
# Dễ: xem bên trong bản nén có gì, không giải nén
tar -tzvf web.tar.gz
# Vừa: giải nén vào thư mục khác (phải có sẵn)
tar -xzf web.tar.gz -C /tmp/khoi-phuc
# Khó: khôi phục đúng một file
tar -xzf web.tar.gz web/config/app.conf
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| `tar -cfz web.tgz web/` | `tar -czf web.tgz web/` | `f` phải đứng cuối; đặt sai thì tar hiểu `z` là tên file |
| Giải nén file tar lạ khi chưa xem | `tar -tzvf file.tar.gz` trước | File độc có thể chứa đường dẫn `../` để ghi đè ra ngoài thư mục (path traversal) |

### 🧩 `du -h --max-depth=1 /var | sort -h`

**Khuôn:** `du <TUỲ CHỌN> <THƯ MỤC> | sort -h`

Ví dụ mổ xẻ: `du -h --max-depth=1 /var | sort -h`

| Mảnh | Nghĩa |
|---|---|
| `du` | Cộng dung lượng các file trong thư mục |
| `-h` | In dạng dễ đọc: G, M |
| `--max-depth=1` | Chỉ tính tới thư mục con trực tiếp, không đi sâu hơn |
| `/var` | Thư mục cần đo |
| `\|` | Đưa kết quả sang lệnh sau |
| `sort` | Sắp xếp các dòng |
| `-h` | Sắp theo kích thước dạng người đọc, tăng dần |

**Đọc thành câu:** "Tính dung lượng từng thư mục con của /var rồi sắp xếp từ nhỏ đến lớn để thấy chỗ nào đang ăn đĩa."

**Ví dụ từ dễ tới khó:**

```bash
# Dễ: dung lượng từng phân vùng
df -h
# Vừa: tổng dung lượng một thư mục
du -sh ~/Downloads
# Khó: các thư mục con lớn nhất trong home, sắp tăng dần
du -h --max-depth=1 ~ | sort -h
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| `gzip app.log` rồi tưởng còn file gốc | `gzip -k app.log` | gzip mặc định xoá file gốc sau khi nén |
| Xoá file log lớn mà `df` không giảm | `: > app.log` | Tiến trình vẫn giữ file mở; làm rỗng file rồi khởi động lại dịch vụ |
