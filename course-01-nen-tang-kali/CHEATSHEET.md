# Cheatsheet · Course 1: Nền tảng Kali & Terminal

> Tổng hợp nhanh 6 bài (`c1-b1` → `c1-b6`) — tra cứu khi làm lab hoặc kiểm tra.

---

## 1. Thông tin máy & Tra cứu (`c1-b1`)

| Lệnh | Tác dụng | Ghi chú |
|---|---|---|
| `whoami` / `id` | User hiện tại / UID, GID, nhóm | `$` là user thường, `#` là root |
| `uname -r` / `uname -a` | Phiên bản kernel / toàn bộ kernel | Soi lỗ hổng leo thang đặc quyền |
| `cat /etc/os-release` | Tên & phiên bản Kali (`VERSION_ID`) | |
| `echo $SHELL` | Shell mặc định | Kali dùng `zsh` |
| `man <lệnh>` | Sách hướng dẫn đầy đủ | `/từ` để tìm, `n` tiếp, `g` lên đầu, `q` thoát |
| `<lệnh> --help` | Xem nhanh tuỳ chọn | Có thể nối `\| grep -i từ` |
| `type -a <lệnh>` | Phân biệt **builtin**, **alias**, hay file | |
| `which -p <lệnh>` | Đường dẫn file chạy thật | `-p` để bỏ qua alias trên `zsh` |
| `Ctrl+R` / `Ctrl+C` | Tìm lệnh cũ / Dừng lệnh đang chạy | `Tab` tự điền tên lệnh/file |

### 🧩 `which -p`

**Khuôn:** `which -p <LỆNH>`

Ví dụ mổ xẻ: `which -p nmap`

| Mảnh | Nghĩa |
|---|---|
| `which` | Lệnh cho biết file chương trình của một lệnh nằm ở đâu |
| `-p` | Trên zsh, tìm file chương trình thật, bỏ qua alias |
| `nmap` | Lệnh cần tra cứu vị trí |

**Đọc thành câu:** "Cho tôi đường dẫn file chạy của nmap, đừng báo alias."

**Ví dụ từ dễ tới khó:**

```bash
# Dễ: tra vị trí lệnh ls
which -p ls
# Vừa: kiểm tra ls là alias hay file chương trình
type -a ls
# Khó: tìm lệnh liên quan tới một từ khoá
apropos password
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| `which ls` | `which -p ls` | zsh của Kali đặt sẵn alias cho `ls`, nên `which ls` báo alias chứ không phải đường dẫn thật |

---

## 2. Cây thư mục & Điều hướng (`c1-b2`)

```text
/
├── etc/          ← Cấu hình hệ thống (passwd, sshd_config, crontab...)
├── var/log/      ← Nhật ký hệ thống & dịch vụ
├── home/<user>/  ← Dữ liệu cá nhân (~)
├── tmp/, dev/shm ← Tạm, ai cũng ghi được (hay bị giấu tool/file ẩn)
├── opt/          ← Phần mềm cài thêm
└── usr/bin/      ← Lệnh thường dùng · /usr/share/wordlists/ (rockyou...)
```

| Lệnh | Tác dụng | Ghi chú |
|---|---|---|
| `pwd` | Đường dẫn tuyệt đối đang đứng | Bắt đầu bằng `/` |
| `cd ..` / `cd -` / `cd ~` | Lên 1 cấp / Quay lại chỗ cũ / Về home | `.` = hiện tại, `..` = cha |
| `ls -la` | Liệt kê chi tiết **cả file ẩn** (`.`) | Điều tra luôn dùng `-la` |
| `ls -A` | Hiện file ẩn nhưng bỏ `.` và `..` | Dễ đếm số mục |
| `ls -lhS` / `ls -lt` | Sắp theo dung lượng / thời gian sửa mới nhất | |
| `ls -laR` | Liệt kê đệ quy cả thư mục con & file ẩn | |

### 🧩 `ls -la`

**Khuôn:** `ls -la <THƯ_MỤC>`

Ví dụ mổ xẻ: `ls -la /tmp`

| Mảnh | Nghĩa |
|---|---|
| `ls` | Lệnh liệt kê nội dung thư mục |
| `-la` | Hai tuỳ chọn viết gộp: `-l` dạng chi tiết (quyền, chủ, dung lượng, ngày sửa), `-a` hiện cả file ẩn |
| `/tmp` | Nơi cần liệt kê — thư mục tạm, hay bị giấu công cụ lạ |

**Đọc thành câu:** "Liệt kê chi tiết mọi thứ trong /tmp, kể cả file ẩn."

**Ví dụ từ dễ tới khó:**

```bash
# Dễ: hiện file ẩn trong home, bỏ qua . và ..
ls -A ~
# Vừa: sắp theo dung lượng, lớn nhất trước, dễ đọc
ls -lhS /var/log
# Khó: file mới sửa nhất đứng đầu
ls -lt /etc | head
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| `ls /tmp` | `ls -la /tmp` | `ls` mặc định không hiện file ẩn (tên bắt đầu bằng dấu chấm) — điều tra là phải thấy hết |

---

## 3. Thao tác file & Thư mục (`c1-b3`)

| Lệnh | Tác dụng | Ví dụ |
|---|---|---|
| `touch <file>` | Tạo file rỗng | `touch notes.txt` |
| `mkdir -p` | Tạo nhiều cấp & bung `{...}` | `mkdir -p a/{b,c/{d,e}}` *(viết liền, không dấu cách)* |
| `cp` / `cp -r` / `cp -p` | Sao chép file / thư mục / **giữ nguyên thời gian** | `cp -rp goc/ dich/` |
| `mv` / `mv -i` | Di chuyển hoặc **đổi tên** | `mv old.txt dir/new.txt` |
| `rm` / `rm -r` / `rm -i` | Xoá file / thư mục / hỏi trước | Luôn `ls <mẫu>` trước khi `rm`! |
| `ln -s <ĐÍCH> <LINK>` | Tạo symlink (lối tắt) | Đích trước, tên link sau (`readlink -f` xem đích thật) |

**Wildcard:** `*` (mọi chuỗi, *không* khớp file ẩn) · `?` (đúng **1** ký tự) · `[0-9]` (1 ký tự trong khoảng).

### 🧩 `mkdir -p` với `{a,b}`

**Khuôn:** `mkdir -p <THƯ_MỤC_CHA>/{<A>,<B>}`

Ví dụ mổ xẻ: `mkdir -p target/{recon,scans/{nmap,web},loot,report}`

| Mảnh | Nghĩa |
|---|---|
| `mkdir` | Lệnh tạo thư mục |
| `-p` | Tạo luôn thư mục cha còn thiếu, không báo lỗi nếu đã có |
| `target/{recon,scans/{nmap,web},loot,report}` | Shell bung `{a,b}` thành nhiều từ **trước khi** lệnh chạy: tạo ra target/recon, target/scans/nmap, target/scans/web, target/loot, target/report |

**Đọc thành câu:** "Tạo nguyên cây thư mục làm việc cho một mục tiêu pentest trong một lệnh."

**Ví dụ từ dễ tới khó:**

```bash
# Dễ: tạo thư mục kèm cả thư mục cha
mkdir -p scans/nmap
# Vừa: brace bung thành ba tên file cùng lúc
touch file{1,2,3}.txt
# Khó: cây thư mục gọn cho một đợt điều tra
mkdir -p target/{recon,loot,report}
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| `mkdir -p x/{a, b}` | `mkdir -p x/{a,b}` | Có dấu cách sau dấu phẩy thì shell không bung brace |

---

## 4. Đọc, So sánh & Xác minh file (`c1-b4`)

| Lệnh | Tác dụng | Ví dụ |
|---|---|---|
| `cat -n` / `less` | In toàn bộ kèm số dòng / Xem từng trang | `less log.txt` (`q` thoát) |
| `head -n X` / `tail -n X` | X dòng đầu / X dòng cuối | `tail -f app.log` (theo dõi trực tiếp) |
| `wc -l < <file>` | Đếm số dòng (chỉ in con số) | `wc -l < access.log` |
| `file <file>` | Xem **loại file thật** (đọc magic bytes) | `file tai-lieu/*` |
| `xxd <file> \| head` | Xem byte thô dạng hex | PDF: `%PDF`, PNG: `.PNG`, ZIP: `PK`, ELF: `.ELF` |
| `strings <file>` | Moi chữ đọc được từ file nhị phân | `strings app.bin \| grep -i http` |
| `diff` / `diff -u` / `diff -i` | So sánh 2 file (`-i` bỏ qua hoa/thường) | `<` là file 1, `>` là file 2 |
| `sha256sum <file>` | Tính hash SHA-256 | `sha256sum *.tar.gz \| grep "$(cat hash.txt)"` |

### 🧩 `diff`

**Khuôn:** `diff <FILE_1> <FILE_2>`

Ví dụ mổ xẻ: `diff sshd_config.bak sshd_config`

| Mảnh | Nghĩa |
|---|---|
| `diff` | Lệnh so sánh nội dung hai file |
| `sshd_config.bak` | File thứ nhất (bản sao lưu gốc) — dòng chỉ có ở file này hiện dấu `<` |
| `sshd_config` | File thứ hai (bản đã sửa) — dòng chỉ có ở file này hiện dấu `>` |

**Đọc thành câu:** "So bản sao lưu với bản hiện tại xem ai sửa gì trong file cấu hình."

**Ví dụ từ dễ tới khó:**

```bash
# Dễ: so hai file, hiện chỗ khác nhau
diff a.txt b.txt
# Vừa: kiểu -/+ giống git, dễ đọc hơn
diff -u old.conf new.conf
# Khó: chỉ kiểm tra có khác nhau hay không (tiện cho script)
diff -q config.bak config
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| Đọc dấu `>` là của file đầu | `>` là của file **sau** trong lệnh | `<` thuộc file thứ nhất, `>` thuộc file thứ hai |

---

## 5. Tìm kiếm file & Nội dung (`c1-b5`)

| Lệnh | Tác dụng | Ghi chú |
|---|---|---|
| `find NƠI -name "*.php"` | Tìm theo tên *(bọc ngoặc kép, thấy cả file ẩn)* | `-iname` không phân biệt hoa/thường |
| `find ... -type f` / `-type d` | Chỉ lấy file / chỉ thư mục | |
| `find ... -size +1M` | Lớn hơn 1 MB (`k`, `M`, `G`) | Nhỏ hơn 1 MB dùng `-size -1024k` |
| `find ... -newer <file>` | Sửa **sau** thời điểm của file mốc | |
| `find ... -perm -o+w` | File mà người khác (other) ghi được | Thêm `2>/dev/null` để ẩn lỗi quyền |
| `find ... -printf '%f\n'` | Chỉ in **tên file** (bỏ đường dẫn) | `-exec lệnh {} \;` xử lý từng file |
| `find ... -delete` | Xoá kết quả tìm được | Luôn chạy không có `-delete` trước! |
| `grep -ril "từ" THƯ_MỤC` | Tìm chữ đệ quy (`-r`), không phân biệt hoa/thường (`-i`), chỉ tên file (`-l`) | Kết hợp `\| xargs -n1 basename` để bỏ đường dẫn |

### 🧩 `find`

**Khuôn:** `find <NƠI TÌM> <ĐIỀU KIỆN> <LÀM GÌ>`

Ví dụ mổ xẻ: `find /var/www -type f -name "*.php" 2>/dev/null`

| Mảnh | Nghĩa |
|---|---|
| `find` | Lệnh tìm file |
| `/var/www` | Nơi bắt đầu tìm, đi vào cả thư mục con |
| `-type f` | Điều kiện 1: chỉ lấy file, bỏ thư mục |
| `-name "*.php"` | Điều kiện 2: tên kết thúc bằng `.php` |
| `2>/dev/null` | Giấu các dòng báo lỗi |

**Đọc thành câu:** "Trong `/var/www`, tìm các file có đuôi `.php`, đừng hiện lỗi."

**Ví dụ từ dễ tới khó:**

```bash
# Dễ: tìm mọi file .txt ở thư mục đang đứng
find . -name "*.txt"
# Vừa: file lớn hơn 10 MB trong home
find ~ -type f -size +10M
# Khó: tìm rồi đếm số dòng của từng file .log
find . -type f -name "*.log" -exec wc -l {} \;
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| `find . -name *.txt` | `find . -name "*.txt"` | Không có ngoặc kép thì shell tự thay `*` trước khi `find` chạy |

### 🧩 `grep`

**Khuôn:** `grep <TUỲ CHỌN> "<MẪU>" <FILE HOẶC THƯ MỤC>`

Ví dụ mổ xẻ: `grep -rin "password" /etc/app`

| Mảnh | Nghĩa |
|---|---|
| `grep` | Lệnh lọc dòng theo mẫu |
| `-rin` | Ba tuỳ chọn viết gộp: `-r` đi vào thư mục con, `-i` bỏ qua hoa/thường, `-n` in số dòng |
| `"password"` | Chữ cần tìm |
| `/etc/app` | Nơi tìm |

**Đọc thành câu:** "Trong mọi file dưới `/etc/app`, in các dòng có chữ password, kèm số dòng."

**Ví dụ từ dễ tới khó:**

```bash
# Dễ: tìm trong một file
grep "root" /etc/passwd
# Vừa: chỉ in tên file có chứa từ khoá
grep -ril "password" .
# Khó: đếm số dòng KHÔNG phải chú thích
grep -vc "^#" app.conf
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| `grep -r /etc "root"` | `grep -r "root" /etc` | Mẫu đứng trước, nơi tìm đứng sau |

---

## 6. Trình soạn thảo `nano` & `vim` (`c1-b6`)

| Thao tác | `nano` | `vim` *(bấm `Esc` về Normal trước)* |
|---|---|---|
| Mở file | `nano file` (`-l` hiện số dòng) | `vim file` |
| Chế độ gõ chữ | Gõ luôn | Bấm `i` (xong bấm `Esc` thoát Insert) |
| Lưu | `Ctrl+O` → `Enter` | `:w` → `Enter` |
| Thoát / Lưu & thoát | `Ctrl+X` | `:q` / `:wq` |
| Thoát **không lưu** | `Ctrl+X` → `N` | `Esc` → `:q!` → `Enter` |
| Hiện số dòng | `nano -l file` | `:set number` |
| Tìm chữ | `Ctrl+W` (`Alt+W` tìm tiếp) | `/từ` → `Enter` (`n` tới tiếp) |
| Thay thế tất cả | `Ctrl+\` → `A` | `:%s/cũ/mới/g` *(hoặc `#` thay `/`)* |
| Xoá dòng | `Ctrl+K` | `dd` · `:g/từ/d` (xoá mọi dòng có `từ`) |
| Hoàn tác | `Alt+U` | `u` |
| Về đầu / cuối file | `Alt+\` / `Alt+/` | `gg` / `G` (`o` chèn dòng mới bên dưới) |

**Đặt trình soạn thảo mặc định:** `echo 'export EDITOR=nano' >> ~/.zshrc && source ~/.zshrc`

### 🧩 Đặt trình soạn thảo mặc định (`EDITOR`)

**Khuôn:** `echo 'export <BIẾN>=<GIÁ TRỊ>' >> ~/.zshrc`

Ví dụ mổ xẻ: `echo 'export EDITOR=nano' >> ~/.zshrc`

| Mảnh | Nghĩa |
|---|---|
| `echo` | In một dòng chữ ra màn hình |
| `'export EDITOR=nano'` | Dòng chữ cần in — bao trọn trong ngoặc đơn để shell không hiểu sai |
| `>>` | Nối thêm vào **cuối** file, không ghi đè nội dung cũ |
| `~/.zshrc` | File cấu hình zsh, được đọc lại mỗi lần mở terminal |

**Đọc thành câu:** "Nối dòng đặt editor mặc định là nano vào cuối file ~/.zshrc."

**Ví dụ từ dễ tới khó:**

```bash
# Dễ: xem editor hiện tại là gì
echo $EDITOR
# Vừa: áp dụng cho đúng một lệnh
EDITOR=nano crontab -e
# Khó: đặt lâu dài rồi nạp lại cấu hình ngay
echo 'export EDITOR=nano' >> ~/.zshrc && source ~/.zshrc
```

**Hay sai:**

| ❌ Sai | ✅ Đúng | Vì sao |
|---|---|---|
| Bấm `Ctrl+S` để lưu trong nano | `Ctrl+O` rồi `Enter` | `Ctrl+S` làm terminal đứng (tạm dừng hiển thị), phải bấm `Ctrl+Q` để chạy tiếp |
