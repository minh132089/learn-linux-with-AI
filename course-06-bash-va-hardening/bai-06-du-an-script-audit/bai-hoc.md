# Bài 6 · Dự án cuối: script audit bảo mật

> **Course 6: Bash scripting & hardening** · Mã bài: `c6-b6` · ⏱ ~3 giờ · Độ khó: ★★★★☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Gom kiến thức cả khoá (người dùng, quyền, SUID, cổng mạng, cron, Bash) vào **một công cụ của riêng bạn**.
- Thiết kế script có cấu trúc: tham số, hàm cho từng hạng mục kiểm tra, xử lý trường hợp "không có gì".
- Sinh báo cáo Markdown tự động, đọc được bằng mắt và dễ so sánh giữa các lần chạy.
- Biết các công cụ audit chuyên nghiệp làm những gì để sau này dùng chúng hiệu quả hơn.

## 🛡️ Vì sao quan trọng với cybersecurity

Sau khi xâm nhập một máy, pentester chạy các script **liệt kê** (enumeration) như LinPEAS để tìm đường leo thang đặc quyền: tài khoản UID 0 lạ, file SUID bất thường, file cấu hình ai cũng ghi được, dịch vụ chỉ nghe nội bộ, cron chạy bằng root. Blue team chạy các công cụ audit như Lynis để tìm **chính những thứ đó** trước kẻ tấn công. Tự viết một phiên bản nhỏ giúp bạn hiểu từng dòng các công cụ kia báo cáo, và có sẵn một script gọn nhẹ chạy được ở nơi không cài thêm được gì.

## 📘 Lý thuyết

### 1. Sáu hạng mục kiểm tra và ý nghĩa

| Hạng mục | Vì sao đáng ngờ | Lệnh nền tảng |
|---|---|---|
| Tài khoản **UID 0** | Mọi tài khoản UID 0 đều là root. Ngoài `root` ra mà còn tài khoản khác thì gần như chắc chắn là cửa sau | `awk -F: '$3 == 0' /etc/passwd` |
| User có **shell đăng nhập** | Tài khoản dịch vụ (www-data, postgres...) không nên có shell. Có shell là có thể đăng nhập | `awk -F: '{ print $1, $7 }'` |
| File **SUID/SGID** | Chạy với quyền của chủ file (thường là root). Một file SUID lạ có thể là đường leo thang | `find DIR -type f -perm -4000` |
| File **ai cũng ghi được** | Người khác sửa được cấu hình hay script chạy bằng root là chiếm được máy | `find DIR -type f -perm -0002` |
| **Cổng đang lắng nghe** | Mỗi cổng là một dịch vụ có thể bị tấn công; cổng lạ có thể là backdoor | `ss -tuln` |
| **Cron** của user | Nơi ưa thích để cài persistence | `crontab -l` |

> 💡 Nhớ lại Course 2: `-perm -4000` nghĩa là "có ít nhất bit SUID", `-perm -2000` là SGID, `-perm -0002` là "others có quyền ghi". Kernel bỏ qua SUID trên **script**, nhưng một script SUID vẫn là dấu hiệu cấu hình sai đáng báo cáo.

### 2. Cấu trúc một script audit tốt

```bash
#!/usr/bin/env bash
# audit.sh <file-passwd> <thư-mục-cần-quét>
PASSWD_FILE="${1:-/etc/passwd}"
SCAN_DIR="${2:-/}"
OUT="bao-cao-audit.md"

# 1. Kiểm tra đầu vào: sai thì báo cách dùng và thoát mã khác 0
if [[ ! -r "$PASSWD_FILE" || ! -d "$SCAN_DIR" ]]; then
  echo "Cách dùng: $0 <file-passwd> <thư-mục-cần-quét>" >&2
  exit 1
fi

# 2. Mỗi hạng mục là một hàm, chỉ in kết quả thô
kiem_tra_uid0() {
  awk -F: '$3 == 0 { print $1 }' "$PASSWD_FILE"
}

# 3. Hàm phụ: nếu không có kết quả thì in "(không có)"
hoac_khong_co() {
  local data
  data="$(cat)"
  if [[ -n "$data" ]]; then echo "$data"; else echo "(không có)"; fi
}

# 4. Ghép báo cáo: cả khối { ... } ghi vào một file
{
  echo "# Báo cáo audit: $(hostname), $(date '+%Y-%m-%d %H:%M')"
  echo
  echo "## Tài khoản UID 0"
  kiem_tra_uid0 | hoac_khong_co
} > "$OUT"
```

Những kỹ thuật đáng chú ý:

- **`{ ...; } > file`**: chuyển hướng output của cả khối lệnh một lần, gọn hơn `>> file` ở mỗi dòng.
- **Hàm nhận dữ liệu qua pipe**: `kiem_tra_uid0 | hoac_khong_co`, mỗi hàm làm một việc nhỏ.
- **Tham số có giá trị mặc định** `${1:-/etc/passwd}`: chạy thật trên máy thì không cần truyền gì, chạy thử thì truyền file giả.
- **`2>/dev/null`** cho `find`: quét thư mục hệ thống sẽ gặp rất nhiều `Permission denied` khi chạy bằng user thường.

### 3. Lọc tài khoản có shell đăng nhập

Cột 7 của `/etc/passwd` là shell. Shell không đăng nhập được thường kết thúc bằng `nologin`, `false` hoặc là `/bin/sync`:

```bash
awk -F: '$7 !~ /(nologin|false|sync)$/ { print $1 " -> " $7 }' /etc/passwd
```

```text
root -> /usr/bin/zsh
kali -> /usr/bin/zsh
```

Cách khác: so với danh sách shell hợp lệ trong `/etc/shells`.

### 4. Cổng và cron không cần sudo

```bash
ss -tuln                      # -t TCP, -u UDP, -l đang nghe, -n hiện số cổng
crontab -l 2>/dev/null || echo "(không có crontab)"
```

Không có `sudo` thì `ss` không hiện tên tiến trình (`-p`), nhưng vẫn đủ để biết cổng nào đang mở.

### 5. Công cụ chuyên nghiệp trên Kali

| Công cụ | Vai trò | Cài |
|---|---|---|
| **Lynis** | Audit hardening cho blue team, chấm điểm và gợi ý sửa | `sudo apt install lynis`, chạy `sudo lynis audit system` |
| **LinPEAS** | Liệt kê đường leo thang đặc quyền cho pentester | Gói `peass`, file ở `/usr/share/peass/linpeas/` |
| **GTFOBins** | Tra xem một binary SUID/sudo có thể bị lạm dụng thế nào | <https://gtfobins.github.io/> |

> ⚖️ Chỉ chạy công cụ liệt kê trên máy của bạn hoặc máy bạn được phép kiểm thử.

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Tác dụng | Ví dụ |
|---|---|---|
| `awk -F:` | Tách cột theo dấu `:` | `awk -F: '$3 == 0 { print $1 }' /etc/passwd` |
| `find -perm -4000` | Tìm file SUID | `find / -type f -perm -4000 2>/dev/null` |
| `find -perm -0002` | Tìm file others ghi được | `find /etc -type f -perm -0002` |
| `ss -tuln` | Cổng đang nghe | `ss -tuln` |
| `crontab -l` | Cron của user hiện tại | `crontab -l` |
| `{ ...; } > file` | Ghi output của cả khối | `{ echo a; echo b; } > out.md` |
| `lynis audit system` | Audit hardening toàn máy | `sudo lynis audit system` |

## ⚠️ Lỗi hay gặp

- **Báo cáo thiếu mục vì hàm không in gì**: luôn có đường dự phòng như `hoac_khong_co` để mục nào cũng có ít nhất một dòng.
- **`find` in hàng trăm dòng `Permission denied`**: thêm `2>/dev/null`.
- **Tìm file ghi được nhưng ra cả symlink**: symlink luôn hiện quyền `lrwxrwxrwx`. Thêm `-type f` để chỉ lấy file thường.
- **Ghi cứng `/etc/passwd` trong hàm**: khi đó script không kiểm tra được file khác. Dùng biến lấy từ tham số.
- **Script chết giữa chừng vì `crontab -l` trả lỗi khi chưa có crontab**: bắt lỗi bằng `2>/dev/null` và xử lý trường hợp rỗng.
- **Tiêu đề mục gõ sai chính tả**: copy tiêu đề từ `lab.md` để khỏi lệch dấu tiếng Việt.

## ✅ Tự kiểm tra nhanh

1. Vì sao tài khoản `sysupdate` có UID 0 là nghiêm trọng?
   <details><summary>Đáp án</summary>UID 0 là root. Ai đăng nhập được <code>sysupdate</code> là có toàn quyền trên máy, dù tên tài khoản trông vô hại.</details>
2. `find /usr -perm -4000` và `find /usr -perm 4000` khác nhau thế nào?
   <details><summary>Đáp án</summary><code>-4000</code>: có <b>ít nhất</b> bit SUID (các bit khác tuỳ ý). <code>4000</code> không dấu: quyền phải <b>đúng bằng</b> 4000, gần như không file nào khớp.</details>
3. Vì sao script audit nên nhận file passwd và thư mục quét qua tham số?
   <details><summary>Đáp án</summary>Để thử được trên dữ liệu giả, quét từng phần của hệ thống, và tái sử dụng trên máy khác mà không phải sửa code.</details>
4. Lynis và LinPEAS khác nhau ở mục đích nào?
   <details><summary>Đáp án</summary>Lynis dành cho phòng thủ: đánh giá hardening và gợi ý sửa. LinPEAS dành cho tấn công: tìm đường leo thang đặc quyền. Hai công cụ nhìn cùng một hệ thống từ hai phía.</details>

## 🔗 Tham khảo thêm

- 🎓 Slide Security+ ở trung tâm: Lesson 9 – Secure Baseline; Lesson 10 – Endpoint Hardening; Lesson 8 – Vulnerability Scanning
- LabEx: *Linux Security for DevSecOps*
- Lynis: <https://cisofy.com/lynis/>
- PEASS-ng (LinPEAS): <https://github.com/peass-ng/PEASS-ng>
- GTFOBins: <https://gtfobins.github.io/>

---

➡️ **Tiếp theo:** làm [KALI-LAB/c6-b6/lab.md](../../KALI-LAB/c6-b6/lab.md) (trên Kali: `cd ~/learn-linux/c6-b6`)
