# Bài 3 · Thao tác file và thư mục

> **Course 1: Nền tảng Kali & Terminal** · Mã bài: `c1-b3` · ⏱ ~1,5 giờ · Độ khó: ★★☆☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Tạo file và thư mục (`touch`, `mkdir -p`), kể cả cả cây thư mục trong một lệnh nhờ **brace expansion** `{a,b}`.
- Sao chép, di chuyển, đổi tên, xoá (`cp`, `mv`, `rm`) đúng cách và an toàn.
- Dùng **wildcard** (`*`, `?`, `[ ]`) để xử lý nhiều file cùng lúc.
- Tạo **symlink** (`ln -s`) và hiểu nó khác bản sao ở chỗ nào.

## 🛡️ Vì sao quan trọng với cybersecurity

Một đợt pentest sinh ra rất nhiều file: kết quả nmap, output gobuster, hash lấy được, ảnh chụp màn hình, ghi chú. Nếu để lẫn lộn, viết báo cáo sẽ rất cực và dễ sót bằng chứng. Pentester chuyên nghiệp luôn dựng sẵn **cấu trúc thư mục cho từng mục tiêu** và sắp file bằng wildcard trong vài giây. Ngược lại, một lệnh `rm -rf` gõ sai có thể xoá sạch bằng chứng (hoặc cả hệ thống). Bài này luyện cả **tốc độ** lẫn **thói quen an toàn**.

## 📘 Lý thuyết

### 1. Tạo file và thư mục

```bash
touch notes.txt                 # tạo file rỗng (hoặc cập nhật thời gian sửa nếu đã có)
mkdir scans                     # tạo một thư mục
mkdir -p target/scans/nmap      # -p: tạo luôn các thư mục cha còn thiếu, không báo lỗi nếu đã có
```

**Brace expansion** là tính năng của shell: `{a,b,c}` được bung thành nhiều từ **trước khi** lệnh chạy.

```bash
echo file{1,2,3}.txt
# file1.txt file2.txt file3.txt

mkdir -p target/{recon,scans/{nmap,web},loot,report}
# tạo: target/recon, target/scans/nmap, target/scans/web, target/loot, target/report
```

### 2. Sao chép: `cp`

```bash
cp a.txt b.txt              # sao chép file
cp a.txt backup/            # sao chép vào thư mục (giữ nguyên tên)
cp -r template/ new/        # -r: sao chép cả thư mục (đệ quy)
cp -p a.txt b.txt           # -p: giữ nguyên quyền và thời gian sửa
cp -i a.txt b.txt           # -i: hỏi trước khi ghi đè
```

> 💡 Khi thu thập bằng chứng, dùng `cp -p` (hoặc `cp -a`) để **giữ nguyên thời gian sửa** của file gốc. Mất thông tin này là mất một phần câu chuyện.

### 3. Di chuyển và đổi tên: `mv`

Trong Linux, đổi tên và di chuyển là **cùng một lệnh**:

```bash
mv old.txt new.txt              # đổi tên
mv report.md docs/              # di chuyển vào thư mục
mv notes.md docs/ghi-chu.md     # vừa di chuyển vừa đổi tên
mv -i a.txt b.txt               # hỏi trước khi ghi đè
```

### 4. Xoá: `rm` và `rmdir`

```bash
rm file.txt          # xoá file. KHÔNG có thùng rác!
rm -i *.log          # hỏi từng file một (nên dùng khi xoá theo wildcard)
rmdir empty-dir      # chỉ xoá thư mục rỗng
rm -r dir/           # xoá thư mục và mọi thứ bên trong
```

> ⚠️ `rm -rf` không hỏi, không cảnh báo, không lấy lại được. Quy tắc an toàn:
> 1. Chạy `ls` với **đúng mẫu đó** trước: `ls tmp-*.log` → thấy đúng rồi mới `rm tmp-*.log`.
> 2. Không bao giờ viết `rm -rf $DIR/` khi chưa chắc biến có giá trị. Nếu `$DIR` rỗng, lệnh thành `rm -rf /`.
> 3. Không chạy `rm` bằng `sudo` khi không cần.

### 5. Wildcard (globbing)

| Mẫu | Khớp với | Ví dụ |
|---|---|---|
| `*` | Mọi chuỗi ký tự (kể cả rỗng) | `*.txt`, `scan-*` |
| `?` | Đúng **một** ký tự | `tmp-?.log` khớp `tmp-1.log` |
| `[abc]` | Một ký tự trong nhóm | `file[12].txt` |
| `[0-9]` | Một ký tự trong khoảng | `log[0-9].txt` |

```bash
mv *.nmap *.xml scans/nmap/       # chuyển mọi kết quả nmap
ls *-web.txt                      # chỉ các file kết thúc bằng -web.txt
```

> 💡 Wildcard **không** khớp file ẩn (bắt đầu bằng dấu chấm). Muốn khớp file ẩn phải ghi rõ, ví dụ `.*`.

### 6. Symlink: `ln -s`

Symlink (liên kết mềm) là một "lối tắt" trỏ tới file/thư mục khác.

```bash
ln -s /home/kali/projects/acme/engagement current
ls -l current
# lrwxrwxrwx 1 kali kali 38 ... current -> /home/kali/projects/acme/engagement
readlink -f current        # in đường dẫn thật mà symlink trỏ tới
```

- Xoá symlink **không** xoá file gốc. Xoá file gốc thì symlink thành "link gãy".
- Thứ tự tham số: `ln -s ĐÍCH TÊN-LINK` (giống `cp NGUỒN ĐÍCH`).
- Góc bảo mật: symlink trong `/tmp` từng là nguồn gốc nhiều lỗ hổng leo thang đặc quyền (*symlink attack*).

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Tác dụng | Ví dụ |
|---|---|---|
| `touch` | Tạo file rỗng | `touch notes.txt` |
| `mkdir -p` | Tạo thư mục (kể cả thư mục cha) | `mkdir -p a/{b,c}` |
| `cp -r` | Sao chép thư mục | `cp -r tpl/ new/` |
| `mv` | Di chuyển / đổi tên | `mv *.png report/` |
| `rm -i` | Xoá, hỏi trước | `rm -i tmp-*.log` |
| `rmdir` | Xoá thư mục rỗng | `rmdir old/` |
| `ln -s` | Tạo symlink | `ln -s target link` |
| `readlink -f` | Đường dẫn thật của link | `readlink -f link` |

## ⚠️ Lỗi hay gặp

- **`cp: -r not specified; omitting directory`**: sao chép thư mục mà quên `-r`.
- **`mv` ghi đè im lặng**: nếu file đích đã tồn tại, `mv` ghi đè luôn. Dùng `mv -i` khi không chắc.
- **Dấu cách trong tên**: `mkdir my dir` tạo **hai** thư mục `my` và `dir`. Dùng ngoặc kép: `mkdir "my dir"`.
- **Brace có dấu cách**: `{a, b}` không bung được. Viết liền: `{a,b}`.
- **`ln -s` ngược tham số**: đích trước, tên link sau.
- **Wildcard không khớp gì**: zsh báo `no matches found`, bash thì truyền nguyên chữ `*.txt` cho lệnh. Kiểm tra bằng `ls` trước.

## ✅ Tự kiểm tra nhanh

1. `mkdir -p x/{a,b}/{1,2}` tạo ra bao nhiêu thư mục lá?
   <details><summary>Đáp án</summary>4 thư mục: <code>x/a/1</code>, <code>x/a/2</code>, <code>x/b/1</code>, <code>x/b/2</code>.</details>
2. Làm sao đổi tên `report.md` thành `bao-cao.md`?
   <details><summary>Đáp án</summary><code>mv report.md bao-cao.md</code></details>
3. Vì sao `rm -rf $DIR/` nguy hiểm?
   <details><summary>Đáp án</summary>Nếu <code>$DIR</code> rỗng hoặc chưa đặt, lệnh thành <code>rm -rf /</code>, tức xoá từ gốc.</details>
4. `tmp-?.log` có khớp `tmp-10.log` không?
   <details><summary>Đáp án</summary>Không. <code>?</code> chỉ khớp đúng một ký tự, còn <code>10</code> có hai ký tự.</details>

## 🔗 Tham khảo thêm

- 🎓 Slide Security+ ở trung tâm: Lesson 7 – Configuration Management (tổ chức tài sản, thư mục làm việc)
- LabEx: *Build Tool Directory Structure*, *Basic Files Operations*
- `man cp`, `man mv`, `man ln`, `man 7 glob`

---

➡️ **Tiếp theo:** làm [KALI-LAB/c1-b3/lab.md](../../KALI-LAB/c1-b3/lab.md) (trên Kali: `cd ~/learn-linux/c1-b3`)
