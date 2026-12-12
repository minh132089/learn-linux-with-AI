# Bài 5 · Tìm kiếm file và nội dung

> **Course 1: Nền tảng Kali & Terminal** · Mã bài: `c1-b5` · ⏱ ~2 giờ · Độ khó: ★★★☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Dùng `find` để tìm file theo **tên, loại, dung lượng, thời gian sửa, quyền, chủ sở hữu**.
- Kết hợp `find` với `-exec` để xử lý luôn kết quả tìm được.
- Tìm nhanh bằng `locate`, tìm lệnh bằng `which` / `whereis` / `type`.
- Tìm **nội dung** bên trong file bằng `grep -r`, `-l`, `-i`, `-n`.

## 🛡️ Vì sao quan trọng với cybersecurity

Tìm kiếm là kỹ năng dùng nhiều nhất trong cả tấn công lẫn phòng thủ:

- **Pentester / CTF**: tìm file cấu hình chứa mật khẩu (`grep -ri "password="`), file `.bak` bị bỏ quên, file mà **ai cũng ghi được** (sửa được script chạy bằng root là leo thang đặc quyền), hay file SUID (học ở Course 2).
- **Blue team / điều tra sự cố**: tìm mọi file bị sửa **sau thời điểm xâm nhập**, tìm webshell lẩn trong thư mục `uploads/`, tìm file lớn bất thường (dữ liệu bị gom lại để đánh cắp).

`find` + `grep` biến hàng nghìn file thành một danh sách ngắn đáng ngờ chỉ trong vài giây.

## 📘 Lý thuyết

### 1. Cú pháp `find`

```text
find  NƠI-TÌM  ĐIỀU-KIỆN...  [HÀNH-ĐỘNG]
find  /etc     -name "*.conf"   -print
```

| Điều kiện | Ý nghĩa | Ví dụ |
|---|---|---|
| `-name "mẫu"` | Theo tên (phân biệt hoa/thường) | `-name "*.php"` |
| `-iname "mẫu"` | Theo tên, không phân biệt hoa/thường | `-iname "*.jpg"` |
| `-type f` / `-type d` | Chỉ file / chỉ thư mục | `-type f` |
| `-size +1M` | Lớn hơn 1 MiB (`k`, `M`, `G`) | `-size +100M` |
| `-mtime -7` | Sửa trong 7 ngày gần đây | `-mtime -1` |
| `-mmin -30` | Sửa trong 30 phút gần đây | `-mmin -30` |
| `-newer FILE` | Sửa **sau** FILE tham chiếu | `-newer /tmp/moc` |
| `-perm -o+w` | Người khác (other) có quyền ghi | `-perm -o+w` |
| `-user tên` | Thuộc về user | `-user www-data` |
| `-maxdepth N` | Chỉ tìm sâu N cấp | `-maxdepth 1` |

> 💡 Luôn để mẫu tên trong **ngoặc kép**: `-name "*.php"`. Không có ngoặc, shell có thể bung `*` trước khi `find` kịp thấy.

Các điều kiện viết liền nhau được hiểu là **VÀ**. Muốn **HOẶC** thì dùng `-o`:

```bash
find /var/www -type f -name "*.php" -size +10k           # file .php VÀ lớn hơn 10k
find . -name "*.bak" -o -name "*.old"                    # .bak HOẶC .old
```

### 2. Tìm theo thời gian một cách chính xác

`-mtime -7` tính theo "bây giờ", nên kết quả thay đổi theo ngày bạn chạy. Khi điều tra sự cố, người ta thường tạo một **file mốc** có đúng thời điểm xâm nhập rồi dùng `-newer`:

```bash
touch -d "2025-11-01 00:00" /tmp/moc-su-co
find /var/www -type f -newer /tmp/moc-su-co
```

### 3. Ẩn lỗi `Permission denied`

Tìm trên toàn hệ thống bằng user thường sẽ gặp rất nhiều lỗi quyền. Đẩy lỗi vào "hố đen":

```bash
find / -name "*.kdbx" 2>/dev/null
```

(`2>` là chuyển hướng lỗi, sẽ học kỹ ở Course 3.)

### 4. Hành động với kết quả

```bash
find . -type f -name "*.php" -printf '%f\n'      # chỉ in tên file, không kèm đường dẫn
find . -type f -size +1M -exec ls -lh {} \;      # chạy ls -lh cho từng file tìm được
find . -name "*.tmp" -delete                     # XOÁ: chạy thử không có -delete trước!
```

- `{}` được thay bằng đường dẫn file. `\;` kết thúc lệnh của `-exec`.
- `-printf '%f\n'` in tên file, `%p` in đường dẫn, `%s` in dung lượng.

### 5. `locate`: tìm siêu nhanh bằng cơ sở dữ liệu

```bash
sudo updatedb          # cập nhật cơ sở dữ liệu (chạy lại khi có file mới)
locate rockyou         # tìm mọi đường dẫn chứa "rockyou"
```

`locate` nhanh hơn `find` rất nhiều nhưng **không thấy file mới** cho tới lần `updatedb` sau. Chưa có thì cài: `sudo apt install plocate`.

### 6. Tìm lệnh: `which`, `whereis`, `type`

```bash
which -p nmap      # /usr/bin/nmap  (trên zsh, -p để bỏ qua alias)
whereis nmap       # nmap: /usr/bin/nmap /usr/share/nmap /usr/share/man/man1/nmap.1.gz
type -a ls         # mọi dạng của ls: alias, file...
```

### 7. Tìm nội dung trong file: `grep`

```bash
grep "password" config.php           # tìm trong một file
grep -n "password" config.php        # kèm số dòng
grep -i "password" config.php        # không phân biệt hoa/thường
grep -r "password=" /var/www         # tìm đệ quy trong cả thư mục
grep -rl "password=" /var/www        # chỉ in TÊN file chứa từ khoá
grep -ril "password=" /etc/app       # kết hợp: đệ quy + không phân biệt hoa thường + chỉ tên file
grep -r --include="*.conf" "Port" /etc
```

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Tác dụng | Ví dụ |
|---|---|---|
| `find -name` | Tìm theo tên | `find / -name "id_rsa" 2>/dev/null` |
| `find -size` | Tìm theo dung lượng | `find /home -size +100M` |
| `find -newer` | Sửa sau file mốc | `find /var/www -newer moc` |
| `find -perm` | Tìm theo quyền | `find / -perm -o+w -type f 2>/dev/null` |
| `find -exec` | Xử lý từng kết quả | `find . -name "*.log" -exec wc -l {} \;` |
| `locate` | Tìm nhanh qua CSDL | `locate sshd_config` |
| `which -p` / `whereis` | Vị trí chương trình | `whereis john` |
| `grep -ril` | Tên file chứa từ khoá | `grep -ril "secret" .` |

## ⚠️ Lỗi hay gặp

- **Quên ngoặc kép quanh mẫu**: `find . -name *.php` có thể lỗi hoặc tìm sai. Viết `-name "*.php"`.
- **Hiểu sai `-size`**: `find` làm tròn **lên** theo đơn vị. `-size -1M` chỉ khớp file **rỗng**. Muốn "nhỏ hơn 1 MB" thì dùng `-size -1024k`.
- **Chạy `-delete` mà chưa thử**: luôn chạy lệnh không có `-delete` trước để xem danh sách.
- **Màn hình ngập `Permission denied`**: thêm `2>/dev/null`.
- **`grep` phân biệt hoa/thường**: `password=` không khớp `PASSWORD=`. Thêm `-i`.
- **`locate` không thấy file vừa tạo**: chạy `sudo updatedb`.

## ✅ Tự kiểm tra nhanh

1. Lệnh tìm mọi thư mục tên `backup` trong `/srv`?
   <details><summary>Đáp án</summary><code>find /srv -type d -name "backup"</code></details>
2. Vì sao khi điều tra sự cố nên dùng `-newer` thay vì `-mtime`?
   <details><summary>Đáp án</summary><code>-newer</code> so với một mốc thời gian cố định (thời điểm xâm nhập), còn <code>-mtime</code> tính từ lúc chạy lệnh nên kết quả thay đổi theo ngày.</details>
3. File thuộc root, chạy định kỳ, nhưng `-perm -o+w`. Nguy hiểm thế nào?
   <details><summary>Đáp án</summary>User bất kỳ có thể sửa nội dung, chèn lệnh của mình. Lần sau file chạy bằng quyền root, lệnh đó cũng chạy bằng root: leo thang đặc quyền.</details>
4. Khác nhau giữa `grep -r` và `grep -rl`?
   <details><summary>Đáp án</summary><code>-r</code> in từng dòng khớp kèm tên file; <code>-rl</code> chỉ in tên các file có chứa từ khoá.</details>

## 🔗 Tham khảo thêm

- 🎓 Slide Security+ ở trung tâm: Lesson 13 – Chỉ dấu mã độc trên hệ thống; Lesson 12 – dấu hiệu "binary chạy từ /tmp"
- LabEx: *Finding and Managing Kali Security Tools*
- `man find` (phần *EXPRESSION* và *-printf*), `man grep`, `man locate`
- GTFOBins (sẽ dùng ở Course 2): <https://gtfobins.github.io/>

---

➡️ **Tiếp theo:** làm [KALI-LAB/c1-b5/lab.md](../../KALI-LAB/c1-b5/lab.md) (trên Kali: `cd ~/learn-linux/c1-b5`)
