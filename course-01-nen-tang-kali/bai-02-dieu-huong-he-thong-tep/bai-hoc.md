# Bài 2 · Điều hướng hệ thống tệp

> **Course 1: Nền tảng Kali & Terminal** · Mã bài: `c1-b2` · ⏱ ~1,5 giờ · Độ khó: ★☆☆☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Biết các thư mục quan trọng của Linux (FHS) và mỗi thư mục chứa gì.
- Phân biệt đường dẫn **tuyệt đối** và **tương đối**, dùng thành thạo `.`, `..`, `~`, `-`.
- Di chuyển bằng `cd`, biết mình đang ở đâu bằng `pwd`.
- Đọc output `ls -l`, dùng `ls` để tìm file ẩn, file lớn nhất, file mới sửa nhất.

## 🛡️ Vì sao quan trọng với cybersecurity

Vào được một máy, việc tiếp theo là **biết tìm ở đâu**. Cấu hình (kể cả mật khẩu để quên) nằm trong `/etc`. Dấu vết đăng nhập nằm trong `/var/log`. Khoá SSH và lịch sử lệnh nằm trong `/home/<user>`. Kẻ tấn công thích giấu công cụ trong `/tmp` hoặc `/dev/shm` dưới dạng **file ẩn** (tên bắt đầu bằng dấu chấm), vì `ls` thường không hiện chúng. Người làm blue team thì xem file nào **mới bị sửa** để lần ra dấu vết xâm nhập. Bài này dạy bạn đi lại trong cây thư mục nhanh và không bỏ sót.

## 📘 Lý thuyết

### 1. Cây thư mục Linux (FHS)

Linux chỉ có **một gốc** là `/`. Ổ đĩa, USB... đều được "gắn" vào đâu đó trong cây này, không có `C:` hay `D:` như Windows.

| Thư mục | Chứa gì | Góc nhìn bảo mật |
|---|---|---|
| `/etc` | File cấu hình hệ thống | `passwd`, `shadow`, `ssh/sshd_config`, `crontab` |
| `/var/log` | Nhật ký hệ thống, dịch vụ | Dấu vết đăng nhập, lỗi, tấn công |
| `/home/<user>` | Dữ liệu của từng user | `.ssh/`, `.bash_history`, `.zsh_history` |
| `/root` | Home của root | Chỉ root đọc được |
| `/tmp`, `/dev/shm` | Thư mục tạm, ai cũng ghi được | Nơi hay bị giấu công cụ, script lạ |
| `/opt` | Phần mềm cài thêm | Công cụ bên thứ ba |
| `/usr/bin`, `/usr/sbin` | Chương trình (lệnh) | `ls`, `nmap`, `sshd`... |
| `/usr/share/wordlists` | Wordlist có sẵn trên Kali | `rockyou.txt.gz`, dirb, ... |
| `/proc` | Thông tin tiến trình, kernel (ảo) | Sẽ học ở Course 4 |

### 2. Đường dẫn tuyệt đối và tương đối

- **Tuyệt đối**: bắt đầu từ gốc `/`. Đúng ở bất cứ đâu bạn đứng. Ví dụ: `/var/log/auth.log`.
- **Tương đối**: tính từ thư mục hiện tại. Ví dụ đang ở `/var`, gõ `log/auth.log`.

| Ký hiệu | Nghĩa |
|---|---|
| `.` | Thư mục hiện tại |
| `..` | Thư mục cha (lên một cấp) |
| `~` | Home của bạn, ví dụ `/home/kali` |
| `-` | Thư mục bạn vừa đứng trước đó (dùng với `cd -`) |

Ví dụ: đang ở `/home/kali/Desktop`, muốn tới `/home/kali/Documents`:

```bash
cd ../Documents          # tương đối: lên 1 cấp rồi vào Documents
cd ~/Documents           # dùng ~
cd /home/kali/Documents  # tuyệt đối
```

### 3. `pwd` và `cd`

```bash
pwd          # in thư mục hiện tại, ví dụ /home/kali
cd /etc      # tới /etc
cd ..        # lên một cấp → /
cd           # không đối số: về home
cd -         # quay lại thư mục trước đó
```

### 4. `ls` và các tuỳ chọn hay dùng

| Lệnh | Tác dụng |
|---|---|
| `ls -l` | Dạng chi tiết (quyền, chủ, dung lượng, ngày sửa) |
| `ls -a` | Hiện **cả file ẩn**, kể cả `.` và `..` |
| `ls -A` | Hiện file ẩn nhưng bỏ `.` và `..` (dễ đếm hơn) |
| `ls -h` | Dung lượng dễ đọc (K, M, G), dùng cùng `-l` |
| `ls -S` | Sắp theo dung lượng, lớn nhất trước |
| `ls -t` | Sắp theo thời gian sửa, mới nhất trước |
| `ls -r` | Đảo thứ tự sắp xếp |
| `ls -R` | Liệt kê đệ quy mọi thư mục con |

Đọc một dòng `ls -l`:

```text
-rw-r--r-- 1 kali kali 30000 Dec  9 03:14 syslog
│└──┬────┘   └┬─┘ └┬─┘ └─┬─┘ └────┬─────┘ └─┬──┘
│ quyền      chủ  nhóm  byte   ngày sửa    tên
└ loại: - là file, d là thư mục, l là symlink
```

> 💡 Cần nhìn cả cây? `tree -a` vẽ cây thư mục, kể cả file ẩn. Kali chưa có thì cài: `sudo apt install tree`.

### 5. File ẩn

Trong Linux, file hay thư mục có tên **bắt đầu bằng dấu chấm** (`.bashrc`, `.ssh/`) là file ẩn. Đây không phải cơ chế bảo mật, chỉ là quy ước để `ls` bớt rối. Ai có quyền vẫn đọc được bình thường. Vì vậy khi điều tra, **luôn dùng `ls -la`**.

```bash
ls -la ~           # xem cả file ẩn trong home
ls -la /tmp        # có gì "lạ" đang nấp trong /tmp không?
```

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Tác dụng | Ví dụ |
|---|---|---|
| `pwd` | Thư mục hiện tại | `pwd` |
| `cd` | Đổi thư mục | `cd /var/log`, `cd ..`, `cd -` |
| `ls -la` | Liệt kê chi tiết, cả file ẩn | `ls -la /tmp` |
| `ls -lhS` | Sắp theo dung lượng | `ls -lhS /var/log` |
| `ls -lt` | Sắp theo thời gian sửa | `ls -lt /etc \| head` |
| `ls -A` | File ẩn, bỏ `.` và `..` | `ls -A ~` |
| `tree -a` | Vẽ cây thư mục | `tree -a -L 2 ~` |

## ⚠️ Lỗi hay gặp

- **`No such file or directory`**: sai chính tả, sai hoa/thường, hoặc nhầm đường dẫn tương đối với tuyệt đối. Dùng `Tab` để khỏi gõ sai.
- **Tên có dấu cách**: `cd My Folder` sẽ lỗi. Dùng `cd "My Folder"` hoặc `cd My\ Folder`.
- **Quên file ẩn**: `ls` không hiện chúng. Điều tra thì luôn `ls -la`.
- **Nhầm `/` với `~`**: `/` là gốc của cả máy, `~` là home của bạn.
- **`ls -t` và thư mục con**: thời gian sửa của một thư mục thay đổi khi có file được thêm/xoá bên trong, nên thư mục có thể đứng đầu danh sách.

## ✅ Tự kiểm tra nhanh

1. Đang ở `/home/kali`, lệnh `cd ../../etc` đưa bạn tới đâu?
   <details><summary>Đáp án</summary><code>/etc</code>: lên 2 cấp tới <code>/</code>, rồi vào <code>etc</code>.</details>
2. Khác nhau giữa `ls -a` và `ls -A`?
   <details><summary>Đáp án</summary>Cả hai đều hiện file ẩn, nhưng <code>-A</code> bỏ hai mục <code>.</code> và <code>..</code>.</details>
3. Muốn xem file nào trong `/var/log` bị sửa gần nhất, dùng lệnh gì?
   <details><summary>Đáp án</summary><code>ls -lt /var/log</code>: mục đầu tiên là mới nhất.</details>
4. Vì sao kẻ tấn công thích đặt tên file bắt đầu bằng dấu chấm trong `/tmp`?
   <details><summary>Đáp án</summary>Vì <code>ls</code> mặc định không hiện file ẩn, người quản trị xem qua dễ bỏ sót. <code>/tmp</code> lại cho mọi user ghi vào.</details>

## 🔗 Tham khảo thêm

- 🎓 Slide Security+ ở trung tâm: Lesson 12 – Linux Logs & dấu hiệu đáng chú ý (log nằm ở /var/log)
- LabEx: *Navigating and Managing Files in Kali*
- `man hier` (mô tả cây thư mục Linux), `man ls`
- Filesystem Hierarchy Standard: <https://refspecs.linuxfoundation.org/fhs.shtml>

---

➡️ **Tiếp theo:** làm [KALI-LAB/c1-b2/lab.md](../../KALI-LAB/c1-b2/lab.md) (trên Kali: `cd ~/learn-linux/c1-b2`)
