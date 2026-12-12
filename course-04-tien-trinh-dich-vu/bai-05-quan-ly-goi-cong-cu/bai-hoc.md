# Bài 5 · Quản lý gói và công cụ Kali

> **Course 4: Tiến trình, dịch vụ, lịch chạy & nhật ký** · Mã bài: `c4-b5` · ⏱ ~1,5 giờ · Độ khó: ★★☆☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Hiểu gói (package), kho (repository) và vai trò của `apt` so với `dpkg`.
- Cập nhật, tìm, xem, cài và gỡ phần mềm bằng `apt`.
- Tra cứu gói đã cài bằng `dpkg`: file nào thuộc gói nào, gói cài những file gì, phiên bản bao nhiêu.
- Biết kho `kali-rolling` và các **metapackage** của Kali (`kali-linux-default`, `kali-tools-*`).

## 🛡️ Vì sao quan trọng với cybersecurity

Kali có hàng trăm công cụ, và bạn sẽ thường xuyên phải cài thêm hoặc cập nhật chúng. Biết `dpkg -S` giúp trả lời "file `/usr/bin/xyz` lạ này từ đâu ra, có thuộc gói chính thức nào không?". Một file nằm trong `/usr/bin` mà **không thuộc gói nào** là dấu hiệu đáng ngờ khi điều tra. Biết phiên bản chính xác của một gói giúp tra lỗ hổng (CVE) của nó. Và chỉ cài phần mềm từ kho chính thức, không chạy script lạ tải trên mạng, là một nguyên tắc an toàn cơ bản (rủi ro **supply chain**).

## 📘 Lý thuyết

### 1. Gói, kho và hai tầng công cụ

- **Gói** (file `.deb`) chứa chương trình, thông tin phiên bản và danh sách **phụ thuộc** (dependencies).
- **Kho** (repository) là máy chủ chứa hàng nghìn gói. Kali dùng kho `kali-rolling`, cập nhật liên tục.
- `dpkg` là tầng thấp: cài/gỡ **từng file .deb** đang có trên máy, không tự tải phụ thuộc.
- `apt` là tầng cao: tải gói từ kho, **tự giải quyết phụ thuộc**, rồi gọi `dpkg` để cài.

Danh sách kho nằm ở `/etc/apt/sources.list` (hoặc file trong `/etc/apt/sources.list.d/`):

```text
deb http://http.kali.org/kali kali-rolling main contrib non-free non-free-firmware
```

| Phần | Ý nghĩa |
|---|---|
| `deb` | Kho chứa gói đã biên dịch |
| `http://http.kali.org/kali` | Địa chỉ máy chủ |
| `kali-rolling` | Nhánh (suite) |
| `main contrib non-free ...` | Các nhóm gói theo giấy phép |

> ⚠️ Đừng thêm kho của Ubuntu hay Debian khác vào Kali. Trộn kho là cách nhanh nhất làm hỏng hệ thống.

### 2. `apt`: làm việc với kho

```bash
sudo apt update               # tải danh sách gói mới nhất (nên chạy trước khi cài)
sudo apt full-upgrade -y      # nâng cấp mọi gói (Kali khuyên dùng full-upgrade)
apt search wordlist           # tìm gói theo từ khoá
apt show nmap                 # thông tin chi tiết của gói
sudo apt install gobuster     # cài gói
sudo apt remove gobuster      # gỡ gói (giữ file cấu hình)
sudo apt purge gobuster       # gỡ sạch cả cấu hình
sudo apt autoremove           # gỡ phụ thuộc không còn ai dùng
apt list --installed | wc -l  # đếm gói đã cài
apt-cache policy nmap         # bản đang cài, bản có trong kho, lấy từ kho nào
```

Output mẫu của `apt-cache policy nmap`:

```text
nmap:
  Installed: 7.95+dfsg-3kali1
  Candidate: 7.95+dfsg-3kali1
  Version table:
 *** 7.95+dfsg-3kali1 500
        500 http://http.kali.org/kali kali-rolling/main amd64 Packages
        100 /var/lib/dpkg/status
```

### 3. `dpkg`: tra cứu gói đã cài

```bash
dpkg -l | grep nmap           # liệt kê gói đã cài (cột đầu "ii" là đã cài đầy đủ)
dpkg -s nmap                  # trạng thái và thông tin của gói
dpkg -L nmap                  # gói nmap đã cài những file nào
dpkg -S /usr/bin/nmap         # file này thuộc gói nào
dpkg-query -W -f '${Version}\n' nmap   # chỉ in phiên bản, hợp cho script
sudo dpkg -i goi.deb          # cài một file .deb đã tải về
```

Output mẫu:

```text
$ dpkg -S /usr/bin/nmap
nmap: /usr/bin/nmap
$ dpkg -S /usr/local/bin/backdoor
dpkg-query: no path found matching pattern /usr/local/bin/backdoor
```

Dòng thứ hai cho thấy file đó **không thuộc gói nào**: có thể do người dùng tự cài, cũng có thể do kẻ xâm nhập để lại.

> 💡 Phiên bản **gói** (`7.95+dfsg-3kali1`) khác phiên bản **chương trình** in bởi `nmap --version` (`7.95`). Phần đuôi cho biết bản đã được Debian/Kali đóng gói lại thế nào.

### 4. Metapackage của Kali

Metapackage là gói "rỗng", chỉ dùng để kéo theo cả một nhóm công cụ:

| Metapackage | Nội dung |
|---|---|
| `kali-linux-core` | Hệ thống tối thiểu |
| `kali-linux-default` | Bộ công cụ mặc định khi cài Kali |
| `kali-linux-large` | Nhiều công cụ hơn |
| `kali-linux-everything` | Tất cả (rất nặng) |
| `kali-tools-web`, `kali-tools-passwords`, `kali-tools-wireless`... | Từng nhóm công cụ theo chủ đề |

```bash
apt-cache search kali-tools        # liệt kê mọi nhóm công cụ
apt show kali-tools-passwords      # xem nhóm này kéo theo gói nào (dòng Depends)
sudo apt install kali-tools-web    # cài cả nhóm công cụ web
```

Nhiều công cụ khác (wordlist, payload...) nằm sẵn ở `/usr/share/`, ví dụ `/usr/share/wordlists/`.

### 5. Lịch sử cài đặt

```bash
less /var/log/apt/history.log      # ai/lúc nào đã cài, gỡ gói gì
grep " install " /var/log/dpkg.log | tail
```

Khi điều tra, đây là nơi xem kẻ xâm nhập có cài thêm công cụ nào không.

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Tác dụng | Ví dụ |
|---|---|---|
| `apt update` | Cập nhật danh sách gói | `sudo apt update` |
| `apt full-upgrade` | Nâng cấp hệ thống | `sudo apt full-upgrade -y` |
| `apt search` / `apt show` | Tìm / xem gói | `apt show nmap` |
| `apt install` / `remove` / `purge` | Cài / gỡ / gỡ sạch | `sudo apt install sl` |
| `apt-cache policy` | Phiên bản và kho nguồn | `apt-cache policy nmap` |
| `dpkg -l` / `-s` | Gói đã cài / trạng thái | `dpkg -s nmap` |
| `dpkg -L` | File của gói | `dpkg -L nmap` |
| `dpkg -S` | File thuộc gói nào | `dpkg -S /usr/bin/nmap` |
| `dpkg-query -W -f` | In trường tuỳ chọn | `dpkg-query -W -f '${Version}' nmap` |

## ⚠️ Lỗi hay gặp

- **`E: Unable to locate package`**: chưa `sudo apt update`, hoặc gõ sai tên gói. Thử `apt search`.
- **`Could not get lock /var/lib/dpkg/lock-frontend`**: một tiến trình apt khác đang chạy (có thể là cập nhật tự động). Đợi nó xong, **đừng xoá file lock**.
- **Hết dung lượng khi `full-upgrade`**: dọn bớt bằng `sudo apt autoremove` và `sudo apt clean`.
- **Cài xong gõ lệnh vẫn báo `command not found`**: tên lệnh có thể khác tên gói, hoặc file nằm ngoài `PATH`. Xem `dpkg -L <gói> | grep bin`.
- **Dùng `apt upgrade` thay vì `full-upgrade` trên Kali**: có thể bị kẹt gói. Kali khuyên dùng `full-upgrade`.

## ✅ Tự kiểm tra nhanh

1. Khác nhau giữa `apt` và `dpkg`?
   <details><summary>Đáp án</summary><code>apt</code> tải gói từ kho và tự giải quyết phụ thuộc. <code>dpkg</code> chỉ làm việc với gói/file <code>.deb</code> trên máy, không tự tải phụ thuộc.</details>
2. Làm sao biết `/usr/bin/nc` thuộc gói nào?
   <details><summary>Đáp án</summary><code>dpkg -S /usr/bin/nc</code>. Nếu là symlink, dùng <code>readlink -f /usr/bin/nc</code> để lấy file thật rồi tra lại.</details>
3. `dpkg -S` báo `no path found` cho một file trong `/usr/bin`. Điều đó gợi ý gì?
   <details><summary>Đáp án</summary>File không do gói nào cài: có thể người dùng tự cài, cũng có thể là dấu vết xâm nhập. Cần điều tra thêm.</details>
4. Metapackage là gì? Kể một ví dụ.
   <details><summary>Đáp án</summary>Gói gần như rỗng, chỉ dùng để kéo theo nhiều gói khác. Ví dụ <code>kali-linux-default</code>, <code>kali-tools-passwords</code>.</details>

## 🔗 Tham khảo thêm

- 🎓 Slide Security+ ở trung tâm: Lesson 8 – Quy trình Patching chuẩn; Lesson 2 – Vulnerable Software
- LabEx: *Finding and Managing Kali Security Tools*, *Prepare a Kali Security Tool*
- Kali metapackages: <https://www.kali.org/docs/general-use/metapackages/>
- Kali repositories: <https://www.kali.org/docs/general-use/kali-linux-sources-list-repositories/>
- `man apt`, `man dpkg`, `man dpkg-query`

---

➡️ **Tiếp theo:** làm [KALI-LAB/c4-b5/lab.md](../../KALI-LAB/c4-b5/lab.md) (trên Kali: `cd ~/learn-linux/c4-b5`)
