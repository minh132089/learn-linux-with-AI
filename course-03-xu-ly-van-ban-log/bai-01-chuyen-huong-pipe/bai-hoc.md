# Bài 1 · Chuyển hướng và pipe

> **Course 3: Xử lý văn bản & phân tích log** · Mã bài: `c3-b1` · ⏱ ~1,5 giờ · Độ khó: ★★☆☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Hiểu ba luồng dữ liệu của mọi lệnh: **stdin**, **stdout**, **stderr**.
- Ghi output vào file (`>`, `>>`), tách riêng lỗi (`2>`), gộp cả hai (`&>`, `2>&1`).
- Vứt bỏ những dòng lỗi gây nhiễu bằng `/dev/null`.
- Nối nhiều lệnh bằng pipe `|`, vừa xem vừa lưu bằng `tee`, biến danh sách thành đối số bằng `xargs`.

## 🛡️ Vì sao quan trọng với cybersecurity

Công cụ bảo mật thường in **kết quả** ra stdout và **cảnh báo, tiến độ** ra stderr. Khi chạy `find / -perm -4000` để săn file SUID (một bước kinh điển khi leo thang đặc quyền), bạn sẽ thấy hàng trăm dòng `Permission denied`. Thêm `2>/dev/null` là màn hình chỉ còn kết quả. Kết quả quét còn phải **lưu lại** để làm báo cáo pentest (`> file`, `tee`). Và sức mạnh thật của Linux nằm ở chỗ **nối công cụ với nhau**: lấy danh sách tên miền, đưa qua `xargs` cho `host` phân giải từng cái, rồi lọc tiếp bằng `grep`. Mọi bài sau trong course đều dựa trên pipe.

## 📘 Lý thuyết

### 1. Ba luồng dữ liệu

Mỗi lệnh khi chạy đều có sẵn ba "đường ống":

| Số (file descriptor) | Tên | Mặc định đi đâu |
|---|---|---|
| `0` | **stdin**: dữ liệu vào | Bàn phím |
| `1` | **stdout**: kết quả | Màn hình |
| `2` | **stderr**: lỗi, cảnh báo | Màn hình |

Vì stdout và stderr cùng hiện lên màn hình nên trông như một, nhưng thực ra là hai luồng riêng. Thử:

```bash
ls /etc/hostname /khong-ton-tai
```

```text
ls: cannot access '/khong-ton-tai': No such file or directory   ← stderr
/etc/hostname                                                    ← stdout
```

### 2. Chuyển hướng output vào file

```bash
ls -la /etc > ds.txt          # stdout vào file (GHI ĐÈ nếu file đã có)
ls -la /var >> ds.txt         # stdout NỐI THÊM vào cuối file
ls /khong-ton-tai 2> loi.txt  # chỉ stderr vào file
cmd > out.txt 2> err.txt      # tách hai luồng ra hai file
cmd &> all.txt                # gộp cả stdout và stderr vào một file
cmd > all.txt 2>&1            # cách viết cũ, cùng tác dụng với &>
```

> 💡 `2>&1` nghĩa là "đưa luồng 2 tới **chỗ luồng 1 đang trỏ**". Thứ tự quan trọng: `cmd > f 2>&1` gộp cả hai vào `f`, còn `cmd 2>&1 > f` thì lỗi vẫn ra màn hình (vì lúc đó luồng 1 còn đang là màn hình).

### 3. `/dev/null`: thùng rác

`/dev/null` là một file đặc biệt: ghi gì vào cũng biến mất.

```bash
find / -name "*.conf" 2>/dev/null     # giấu toàn bộ "Permission denied"
ping -c1 10.10.10.5 > /dev/null && echo "máy sống"   # chỉ cần mã thoát
```

### 4. Chuyển hướng input

```bash
wc -l < targets.txt     # đưa file vào stdin của wc → in ra CHỈ con số
wc -l targets.txt       # wc tự mở file → in "12 targets.txt"
```

### 5. Pipe `|`: nối lệnh

Pipe đưa **stdout** của lệnh trái thành **stdin** của lệnh phải:

```bash
cat /etc/passwd | grep bash | wc -l    # có bao nhiêu user dùng bash?
ps aux | grep ssh                       # tiến trình nào liên quan ssh?
```

- Chỉ stdout đi qua pipe; stderr vẫn ra màn hình.
- Muốn cho cả stderr đi qua: `cmd 2>&1 | grep ...` (hoặc `cmd |& grep ...` trên bash/zsh).

### 6. `tee`: vừa xem vừa lưu

```text
lệnh ──stdout──► tee ──► màn hình
                  └────► file
```

```bash
nmap -sV 127.0.0.1 | tee scan.txt      # thấy kết quả ngay VÀ có file để làm báo cáo
echo "ghi chú" | tee -a notes.txt      # -a: nối thêm thay vì ghi đè
```

### 7. `xargs`: biến từng dòng thành đối số

Nhiều lệnh (như `rm`, `host`, `wc`) **không đọc stdin** mà cần đối số. `xargs` đọc stdin rồi gọi lệnh với các dòng đó làm đối số:

```bash
cat files.txt | xargs rm              # xoá mọi file có tên trong files.txt
xargs rm < files.txt                  # cách viết gọn hơn, cùng tác dụng
cat domains.txt | xargs -n 1 host     # -n 1: mỗi lần chỉ một đối số
cat ips.txt | xargs -I {} ping -c1 {} # -I {}: đặt đối số vào đúng chỗ {}
find . -name "*.tmp" -print0 | xargs -0 rm   # an toàn với tên file có dấu cách
```

## 🧾 Bảng lệnh tóm tắt

| Cú pháp | Tác dụng | Ví dụ |
|---|---|---|
| `>` | Ghi đè stdout vào file | `ls > ds.txt` |
| `>>` | Nối thêm stdout | `date >> log.txt` |
| `2>` | Ghi stderr vào file | `find / 2> loi.txt` |
| `&>` | Gộp stdout + stderr | `cmd &> all.txt` |
| `2>&1` | Đưa stderr theo stdout | `cmd > f 2>&1` |
| `2>/dev/null` | Vứt bỏ lỗi | `find / -perm -4000 2>/dev/null` |
| `<` | Lấy stdin từ file | `wc -l < f` |
| `\|` | Nối stdout sang lệnh sau | `cat f \| grep x` |
| `tee` | Vừa hiện vừa lưu | `cmd \| tee out.txt` |
| `xargs` | Dòng → đối số | `xargs rm < list.txt` |

## ⚠️ Lỗi hay gặp

- **Dùng `>` thay vì `>>` và mất dữ liệu cũ**: `>` ghi đè không hỏi. Với file quan trọng hãy dùng `>>`, hoặc bật `set -o noclobber` để shell chặn ghi đè.
- **`sort file > file` làm file thành rỗng**: shell xoá trắng file đích *trước khi* lệnh đọc nó. Ghi ra file khác rồi `mv` lại.
- **Viết `2>&1` sai thứ tự**: `cmd 2>&1 > f` không gộp lỗi vào `f`. Viết `cmd > f 2>&1` hoặc `cmd &> f`.
- **Nghĩ pipe chuyển cả lỗi**: lỗi vẫn hiện trên màn hình, `grep` phía sau không thấy chúng.
- **`xargs` với tên file có dấu cách**: `my file.txt` bị tách thành `my` và `file.txt`. Dùng `find -print0 | xargs -0`.

## ✅ Tự kiểm tra nhanh

1. `cmd > out.txt` thì lỗi của `cmd` đi đâu?
   <details><summary>Đáp án</summary>Vẫn hiện trên màn hình, vì <code>&gt;</code> chỉ chuyển stdout (luồng 1).</details>
2. Khác nhau giữa `wc -l file` và `wc -l < file`?
   <details><summary>Đáp án</summary>Cách đầu in cả tên file (<code>12 file</code>). Cách sau đưa dữ liệu qua stdin nên <code>wc</code> không biết tên file và chỉ in con số. Rất tiện khi viết script.</details>
3. Vì sao khi săn file SUID người ta hay thêm `2>/dev/null`?
   <details><summary>Đáp án</summary>User thường không đọc được nhiều thư mục, nên <code>find /</code> in hàng trăm dòng <code>Permission denied</code> ra stderr. Vứt stderr đi thì chỉ còn kết quả.</details>
4. Muốn xem kết quả quét ngay trên màn hình mà vẫn có file để làm báo cáo thì dùng gì?
   <details><summary>Đáp án</summary><code>tee</code>, ví dụ <code>nmap 127.0.0.1 | tee scan.txt</code>.</details>

## 🔗 Tham khảo thêm

- 🎓 Slide Security+ ở trung tâm: Lesson 12 – SIEM Pipeline (thu thập và lọc log)
- LabEx: *Reading and Filtering Tool Output in Kali*
- `man bash` (mục REDIRECTION), `man tee`, `man xargs`

---

➡️ **Tiếp theo:** làm [KALI-LAB/c3-b1/lab.md](../../KALI-LAB/c3-b1/lab.md) (trên Kali: `cd ~/learn-linux/c3-b1`)
