# Bài 1 · Tiến trình và tín hiệu

> **Course 4: Tiến trình, dịch vụ, lịch chạy & nhật ký** · Mã bài: `c4-b1` · ⏱ ~2 giờ · Độ khó: ★★☆☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Hiểu tiến trình (process), PID và PPID là gì.
- Liệt kê và lọc tiến trình bằng `ps`, `pgrep`, `pstree`, `top`/`htop`.
- Soi một tiến trình qua `/proc/<PID>/`: lệnh đầy đủ, thư mục làm việc, file chương trình thật.
- Dừng tiến trình đúng cách bằng tín hiệu, phân biệt `kill -15` và `kill -9`.
- Chạy lệnh nền với `&`, `jobs`, `bg`, `fg`, `nohup`.

## 🛡️ Vì sao quan trọng với cybersecurity

Mã độc trên Linux thường **giả tên** để trốn: đặt tên giống tiến trình kernel như `[kworker/0:1]`, hoặc chạy từ thư mục lạ như `/tmp/.x/` hay `/dev/shm/`. Người làm blue team khi điều tra một máy sẽ hỏi: *tiến trình này là gì, ai sinh ra nó (PPID), nó chạy file nào (`/proc/PID/exe`), từ thư mục nào (`/proc/PID/cwd`)?* Pentester cũng cần những kỹ năng này để quản lý công cụ chạy lâu (scan, listener) và biết công cụ nào đang treo. Bài này dạy bạn đọc "giấy tờ tuỳ thân" của bất kỳ tiến trình nào.

## 📘 Lý thuyết

### 1. Tiến trình, PID và PPID

- Mỗi chương trình đang chạy là một **tiến trình**, có một mã số riêng gọi là **PID**.
- Tiến trình nào cũng do một tiến trình khác sinh ra. Mã số của "cha" gọi là **PPID**.
- Tiến trình số 1 là `systemd`, gốc của cả cây. Khi cha chết trước, con mồ côi sẽ được "nhận nuôi" (thường bởi `systemd`).

```bash
echo $$          # PID của shell bạn đang dùng
ps -o pid,ppid,cmd -p $$
```

### 2. Liệt kê tiến trình với `ps`

```bash
ps                 # chỉ tiến trình trong terminal hiện tại
ps aux             # mọi tiến trình, kiểu BSD
ps -ef             # mọi tiến trình, kiểu System V (có cột PPID)
ps -ef --forest    # vẽ cây cha–con
ps -o pid,ppid,user,stat,cmd -p 1234   # chọn cột cho một PID
```

Output mẫu của `ps aux`:

```text
USER   PID %CPU %MEM    VSZ   RSS TTY   STAT START   TIME COMMAND
root     1  0.0  0.3 168980 12644 ?     Ss   08:01   0:02 /sbin/init splash
kali  2214  0.1  1.2 461320 49820 ?     Sl   08:03   0:05 /usr/bin/qterminal
kali  3051  0.0  0.1   9584  3956 pts/0 Ss   08:10   0:00 /usr/bin/zsh
```

| Cột | Ý nghĩa |
|---|---|
| `USER` | Tiến trình chạy dưới quyền ai |
| `PID` | Mã số tiến trình |
| `%CPU`, `%MEM` | Mức dùng CPU, RAM |
| `STAT` | Trạng thái: `R` đang chạy, `S` đang ngủ, `T` bị dừng, `Z` zombie |
| `COMMAND` | Lệnh đã chạy (có thể bị giả mạo, xem mục 4) |

### 3. Tìm nhanh với `pgrep`, `pstree`, `top`

```bash
pgrep sshd           # PID các tiến trình TÊN là sshd
pgrep -a python3     # kèm luôn dòng lệnh
pgrep -f "report"    # tìm trong CẢ dòng lệnh, không chỉ tên
pstree -p            # cây tiến trình kèm PID
top                  # theo dõi trực tiếp (q để thoát, P sắp theo CPU, M theo RAM)
htop                 # bản đẹp hơn của top (cài: sudo apt install htop)
```

> 💡 `pgrep tên` chỉ so với **tên tiến trình** (tối đa 15 ký tự, lấy từ file chương trình). Muốn tìm theo đường dẫn script hay tham số, dùng `pgrep -f`.

### 4. Soi tiến trình qua `/proc`

Mỗi tiến trình có một thư mục `/proc/<PID>/`. Đây là nơi lấy thông tin **khó giả mạo** nhất:

```bash
cat /proc/1234/cmdline | tr '\0' ' '; echo   # dòng lệnh đầy đủ
ls -l /proc/1234/cwd                         # thư mục làm việc hiện tại
ls -l /proc/1234/exe                         # file chương trình THẬT đang chạy
pwdx 1234                                    # cách nhanh để xem cwd
cat /proc/1234/status | head                 # tên, trạng thái, PPID, UID...
```

Ví dụ một tiến trình giả tên:

```text
$ ps -o pid,cmd -p 4242
  PID CMD
 4242 [kworker/0:2]
$ ls -l /proc/4242/exe
lrwxrwxrwx 1 kali kali 0 ... /proc/4242/exe -> /tmp/.x/miner
```

`ps` báo tên `[kworker/0:2]` vì tên hiển thị (`argv[0]`) do chính chương trình tự đặt. Còn `/proc/PID/exe` chỉ thẳng tới file thật là `/tmp/.x/miner`. Đó là dấu hiệu đáng ngờ.

### 5. Tín hiệu (signal) và `kill`

`kill` không chỉ để "giết": nó **gửi tín hiệu** tới tiến trình.

| Số | Tên | Ý nghĩa | Tiến trình bắt được không? |
|---|---|---|---|
| 1 | `SIGHUP` | Mất terminal / yêu cầu đọc lại cấu hình | Có |
| 2 | `SIGINT` | Ngắt, giống bấm `Ctrl+C` | Có |
| 9 | `SIGKILL` | Giết ngay lập tức | **Không** |
| 15 | `SIGTERM` | Yêu cầu dừng lịch sự (mặc định của `kill`) | Có |
| 19 | `SIGSTOP` | Tạm dừng (giống `Ctrl+Z`) | Không |
| 18 | `SIGCONT` | Chạy tiếp sau khi tạm dừng | Có |

```bash
kill 1234           # gửi SIGTERM (15)
kill -15 1234       # giống trên, ghi rõ số
kill -TERM 1234     # giống trên, ghi tên
kill -9 1234        # SIGKILL, chỉ dùng khi -15 không ăn thua
pkill -f "report"   # gửi SIGTERM tới mọi tiến trình khớp dòng lệnh
kill -l             # liệt kê mọi tín hiệu
```

> ⚠️ Luôn thử `kill -15` trước. Với `SIGTERM`, chương trình còn kịp lưu dữ liệu, đóng file, xoá file tạm. `kill -9` cắt ngang tức thì, dễ làm hỏng dữ liệu.

### 6. Chạy nền: `&`, `jobs`, `bg`, `fg`, `nohup`

```bash
sleep 300 &        # chạy nền, terminal được trả lại ngay
jobs               # các job của terminal này
fg %1              # đưa job 1 lên chạy trước mặt
# Ctrl+Z           # tạm dừng job đang chạy trước mặt
bg %1              # cho job 1 chạy tiếp ở nền
nohup ./scan.sh > scan.log 2>&1 &   # vẫn chạy khi đóng terminal
```

Trong pentest, scan dài thường được chạy với `nohup` (hoặc trong `tmux`) để mất kết nối SSH cũng không mất kết quả.

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Tác dụng | Ví dụ |
|---|---|---|
| `ps aux` / `ps -ef` | Liệt kê mọi tiến trình | `ps -ef --forest` |
| `ps -o ... -p` | Xem cột chọn lọc của một PID | `ps -o pid,ppid,cmd -p 1234` |
| `pgrep` | Tìm PID theo tên/dòng lệnh | `pgrep -af python3` |
| `pstree` | Cây tiến trình | `pstree -p` |
| `top` / `htop` | Theo dõi trực tiếp | `htop` |
| `/proc/PID/` | Thông tin chi tiết tiến trình | `ls -l /proc/1234/exe` |
| `pwdx` | Thư mục làm việc | `pwdx 1234` |
| `kill` / `pkill` | Gửi tín hiệu | `kill -15 1234` |
| `jobs` / `fg` / `bg` | Quản lý job nền | `fg %1` |
| `nohup` | Chạy tiếp khi đóng terminal | `nohup cmd &` |

## ⚠️ Lỗi hay gặp

- **`pgrep ten` không ra gì** dù `ps` thấy: tên dài hơn 15 ký tự hoặc tên nằm trong tham số. Dùng `pgrep -f`.
- **`ps aux | grep python` ra cả dòng `grep python`**: chính lệnh `grep` cũng là một tiến trình. Dùng `pgrep -a python` cho gọn.
- **`kill: Operation not permitted`**: bạn không được gửi tín hiệu tới tiến trình của user khác. Cần `sudo`, nhưng hãy chắc chắn mình đang dừng đúng tiến trình.
- **Dùng `kill -9` theo phản xạ**: chương trình không kịp dọn dẹp. Thử `-15` trước, đợi vài giây.
- **Đọc `/proc/PID/cmdline` bị dính chữ**: các tham số ngăn cách bằng ký tự NUL. Dùng `tr '\0' ' '`.

## ✅ Tự kiểm tra nhanh

1. PPID là gì?
   <details><summary>Đáp án</summary>PID của tiến trình cha, tức tiến trình đã sinh ra tiến trình này.</details>
2. Tín hiệu nào tiến trình không thể bắt hay bỏ qua?
   <details><summary>Đáp án</summary><code>SIGKILL</code> (9) và <code>SIGSTOP</code> (19).</details>
3. Làm sao biết file chương trình thật của PID 4242, kể cả khi nó giả tên?
   <details><summary>Đáp án</summary><code>ls -l /proc/4242/exe</code>, symlink này chỉ tới file thật đang chạy.</details>
4. Khác nhau giữa `pgrep sshd` và `pgrep -f sshd`?
   <details><summary>Đáp án</summary>Bản thường chỉ so tên tiến trình. Bản <code>-f</code> so với toàn bộ dòng lệnh, kể cả đường dẫn và tham số.</details>
5. Vì sao nên thử `kill -15` trước `kill -9`?
   <details><summary>Đáp án</summary><code>SIGTERM</code> cho chương trình cơ hội lưu dữ liệu và dọn dẹp. <code>SIGKILL</code> cắt ngang ngay, có thể làm hỏng file.</details>

## 🔗 Tham khảo thêm

- 🎓 Slide Security+ ở trung tâm: Lesson 13 – Tình huống 1: Cryptojacking (CPU cao, tiến trình lạ)
- LabEx: *Managing Processes and Logs in Kali*, *Stop a Stalled Tool Process*
- `man ps`, `man pgrep`, `man 7 signal`, `man 5 proc`

---

➡️ **Tiếp theo:** làm [KALI-LAB/c4-b1/lab.md](../../KALI-LAB/c4-b1/lab.md) (trên Kali: `cd ~/learn-linux/c4-b1`)
