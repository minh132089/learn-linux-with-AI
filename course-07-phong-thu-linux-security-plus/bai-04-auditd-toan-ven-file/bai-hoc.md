# Bài 4 · Giám sát host: auditd và kiểm tra toàn vẹn file

> **Course 7: Phòng thủ Linux theo Security+** · Mã bài: `c7-b4` · ⏱ ~2 giờ · Độ khó: ★★★★☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Phân biệt **HIDS** và **NIDS**, biết auditd, AIDE, Wazuh thuộc loại nào.
- Tự làm **kiểm tra toàn vẹn file** (FIM): chụp baseline hash, so lại, tìm file bị sửa, bị xoá, **và file mới**.
- Cài và dùng **auditd**: đặt rule theo dõi file bằng `auditctl`, đọc sự kiện bằng `ausearch`, tóm tắt bằng `aureport`.
- Đọc một sự kiện audit: ai (`auid`, `uid`), chương trình nào (`comm`, `exe`), làm gì (`syscall`), với file nào.
- Biết nên ghi log những gì và tinh chỉnh rule để giảm cảnh báo nhiễu.

## 🛡️ Vì sao quan trọng với cybersecurity

Khi đã vào được máy, kẻ tấn công để lại dấu vết **trên host**: sửa file cấu hình, thả webshell vào thư mục upload, đọc file chứa mật khẩu. Tường lửa và IDS mạng không thấy những việc này, nhất là khi lưu lượng đã mã hoá. Giám sát host trả lời hai câu hỏi then chốt khi điều tra: **"file nào đã thay đổi?"** (kiểm tra toàn vẹn file) và **"ai đã làm gì, lúc nào, bằng chương trình nào?"** (auditd). Đây chính là phần lõi của các HIDS như Wazuh hay OSSEC. Với pentester, hiểu auditd giúp biết hành động nào của mình sẽ để lại dấu vết trong một cuộc kiểm thử có phép.

## 📘 Lý thuyết

### 1. HIDS và NIDS

| Tiêu chí | HIDS (trên host) | NIDS (trên mạng) |
|---|---|---|
| Đặt ở đâu | Cài trên từng máy | Cảm biến nghe lưu lượng mạng |
| Thấy file, tiến trình | Tốt | Hạn chế |
| Thấy lưu lượng của nhiều máy | Hạn chế | Tốt |
| Lưu lượng mã hoá | Thấy sau khi giải mã trên máy | Thường không thấy nội dung |
| Ví dụ | auditd, AIDE, Tripwire, **OSSEC, Wazuh** | **Snort, Suricata**, Zeek (đã gặp rule Snort ở c5-b5) |

Bài này làm hai việc của một HIDS bằng tay: **kiểm tra toàn vẹn file** và **ghi lại hành động trên file** bằng auditd.

### 2. Kiểm tra toàn vẹn file (FIM) bằng `sha256sum`

Ý tưởng giống snapshot ở c7-b1, nhưng so **nội dung** từng file bằng hash: lúc hệ thống còn sạch thì chụp **baseline**, sau này tính lại và so.

```bash
cd /srv
find web -type f -exec sha256sum {} + | sort -k 2 > baseline.sha256   # chụp baseline lúc còn sạch
sha256sum -c --quiet baseline.sha256                                 # sau này: kiểm tra, chỉ in dòng có vấn đề
```

- `find ... -type f` lấy **mọi** file, kể cả file ẩn và file trong thư mục con. `sha256sum web/*` thì bỏ sót cả hai.
- `-exec sha256sum {} +` gom nhiều file vào một lần gọi `sha256sum`, nhanh hơn `\;`.
- Đường dẫn trong baseline là **tương đối** (`web/...`), nên phải `cd` đúng thư mục trước khi `sha256sum -c`.

Output mẫu khi có chuyện:

```text
sha256sum: web/robots.txt: No such file or directory
web/robots.txt: FAILED open or read
web/index.php: FAILED
sha256sum: WARNING: 1 listed file could not be read
sha256sum: WARNING: 1 computed checksum did NOT match
```

| Dòng | Ý nghĩa |
|---|---|
| `FAILED` | File còn đó nhưng **nội dung đã đổi** |
| `FAILED open or read` | File **không còn** (bị xoá, đổi tên) hoặc không đọc được |
| Không in gì (với `--quiet`) | Mọi file trong baseline đều khớp |

**Điểm mù lớn nhất:** `sha256sum -c` chỉ kiểm tra những file **có trong baseline**. File **mới** do kẻ tấn công thả vào (ví dụ webshell) hoàn toàn im lặng. Phải so thêm **danh sách file**:

```bash
cut -c67- baseline.sha256 | sort > cu.txt    # 64 ký tự hash + 2 ký tự ngăn cách, đường dẫn bắt đầu ở cột 67
find web -type f | sort > moi.txt
comm -13 cu.txt moi.txt                      # chỉ có ở danh sách hiện tại: file MỚI xuất hiện
```

Ba điều cần nhớ:

- **Thời gian sửa file có thể bị giả.** `ls -l` và `find -newer` dựa vào mtime. Kẻ tấn công đặt lại bằng `touch -d` (kỹ thuật *timestomping*). Hash thì không giả được.
- **Cất baseline ở nơi kẻ tấn công không sửa được** (máy khác, USB chỉ đọc). Ai có root đều sửa được cả file lẫn baseline nằm cạnh nó.
- **Cập nhật baseline sau mỗi thay đổi được duyệt** (`apt upgrade`, sửa cấu hình có phê duyệt). Không thì FIM báo hàng trăm file "bị sửa", toàn cảnh báo sai.

### 3. Công cụ FIM thật

| Công cụ | Đặc điểm |
|---|---|
| **AIDE** | Mã nguồn mở, có sẵn trên Debian/Kali. Lưu CSDL hash và thuộc tính file (quyền, chủ, inode...). `sudo apt install aide`, `sudo aideinit` tạo CSDL, `sudo aide --check --config=/etc/aide/aide.conf` để so. Quét cả hệ thống, mất vài phút, **không cần cho lab** |
| **Tripwire** | Công cụ FIM kinh điển, CSDL baseline được ký để chống sửa |
| **Wazuh / OSSEC** | HIDS đầy đủ: FIM (module *syscheck*), đọc log, phát hiện rootkit, gửi cảnh báo về máy chủ trung tâm (SIEM) |

Lệnh `sha256sum` bạn dùng trong bài chính là nguyên lý của các công cụ này.

### 4. auditd: camera ghi hình trong kernel

**Linux Audit** là hệ thống ghi sự kiện nằm ngay trong kernel. Nó ghi được ai mở file nào, chạy lệnh gì, đổi quyền gì, kể cả khi người đó dùng `sudo`.

```text
 kernel (audit) ──sự kiện──► auditd ──ghi──► /var/log/audit/audit.log ──đọc──► ausearch, aureport
       ▲
  auditctl: thêm/xoá rule NGAY (mất khi khởi động lại)
  /etc/audit/rules.d/*.rules: rule VĨNH VIỄN, nạp bằng augenrules --load
```

Cài và kiểm tra (cần sudo vì auditd nói chuyện trực tiếp với kernel và log chỉ root đọc được):

```bash
sudo apt update && sudo apt install -y auditd
systemctl status auditd --no-pager    # phải thấy active (running)
sudo auditctl -s                      # dòng "enabled 1" = audit đang bật
sudo auditctl -l                      # liệt kê rule; mới cài thì là "No rules"
```

> 💡 Trong WSL hoặc container, audit thường không chạy được. Máy ảo Kali bình thường thì không sao.

### 5. Rule theo dõi file

```bash
sudo auditctl -w /etc/hosts -p wa -k hosts-change
```

| Phần | Ý nghĩa |
|---|---|
| `-w /etc/hosts` | Theo dõi (watch) đường dẫn này |
| `-p wa` | Quyền cần ghi lại: `r` đọc, `w` ghi, `x` chạy, `a` đổi thuộc tính (quyền, chủ) |
| `-k hosts-change` | **Key**: nhãn tự đặt để sau này lọc sự kiện. Mỗi mục đích một key |

Gỡ rule:

```bash
sudo auditctl -W /etc/hosts -p wa -k hosts-change   # gỡ đúng rule đó (viết lại y hệt, đổi -w thành -W)
sudo auditctl -D -k hosts-change                     # gỡ mọi rule có key này
```

> ⚠️ `sudo auditctl -D` **không kèm** `-k` sẽ xoá **mọi** rule của máy, kể cả rule của người khác.

Rule tạo bằng `auditctl` mất khi khởi động lại. Muốn giữ lâu dài thì viết vào file trong `/etc/audit/rules.d/` rồi chạy `sudo augenrules --load`. Ví dụ một file rule (chỉ để đọc, lab không ghi file này):

```text
# /etc/audit/rules.d/50-giam-sat.rules
-w /etc/passwd -p wa -k identity
-w /etc/shadow -p wa -k identity
-w /etc/sudoers -p wa -k sudoers
-w /etc/sudoers.d/ -p wa -k sudoers
-w /etc/ssh/sshd_config -p wa -k sshd-config
-a always,exit -F arch=b64 -S execve -F euid=0 -F auid>=1000 -F auid!=unset -k root-cmd
```

Năm dòng đầu theo dõi **thay đổi cấu hình** quan trọng. Dòng cuối là rule theo **syscall**: ghi mọi lệnh chạy với quyền root bởi một người đã đăng nhập. Rất hữu ích để điều tra, nhưng sinh rất nhiều log.

### 6. Đọc sự kiện bằng `ausearch`

```bash
sudo ausearch -k hosts-change -i                 # theo key; -i dịch số sang chữ (uid 1000 → kali)
sudo ausearch -k hosts-change -i -ts today       # chỉ từ đầu ngày hôm nay
sudo ausearch -f /etc/hosts -i                   # theo file
sudo ausearch -m USER_LOGIN -i                   # sự kiện đăng nhập (ví dụ trên slide Security+)
sudo ausearch -m USER_AUTH --success no -i       # xác thực thất bại, ví dụ gõ sai mật khẩu sudo
```

Ví dụ: sau khi `kali` chạy `sudo nano /etc/hosts` và lưu file, `ausearch` in ra (rút gọn):

```text
----
type=PROCTITLE msg=audit(12/12/2026 20:15:42.118:812) : proctitle=nano /etc/hosts
type=PATH msg=audit(12/12/2026 20:15:42.118:812) : item=1 name=/etc/hosts inode=393228 mode=file,644 ouid=root nametype=NORMAL
type=CWD msg=audit(12/12/2026 20:15:42.118:812) : cwd=/home/kali
type=SYSCALL msg=audit(12/12/2026 20:15:42.118:812) : arch=x86_64 syscall=openat success=yes exit=3 a2=O_WRONLY|O_CREAT|O_TRUNC items=2 ppid=2210 pid=2391 auid=kali uid=root euid=root tty=pts0 ses=2 comm=nano exe=/usr/bin/nano key=hosts-change
```

Mỗi **sự kiện** bắt đầu bằng `----` và gồm nhiều **bản ghi** (record) cùng mã `msg=audit(thời gian:số thứ tự)`.

| Trường | Ý nghĩa |
|---|---|
| `type=SYSCALL` | Bản ghi chính: lời gọi hệ thống (`syscall=openat` là mở file) |
| `success` | `yes` / `no`: hành động thành công hay bị từ chối |
| `auid` | **Audit UID**: người đã **đăng nhập** ban đầu. Giữ nguyên dù họ `sudo` hay `su` |
| `uid`, `euid` | User đang thực sự chạy lệnh (sau `sudo` là `root`) |
| `comm` | Tên tiến trình, tối đa 15 ký tự. **Có thể bị đặt giả** |
| `exe` | Đường dẫn chương trình thật đang chạy. Khó giả hơn nhiều |
| `key` | Key của rule đã bắt được sự kiện |
| `type=PATH` `name=` | File bị tác động |
| `type=PROCTITLE` | Dòng lệnh đầy đủ |

> 💡 `auid=kali uid=root` nghĩa là: người đăng nhập là `kali`, đã dùng `sudo` để thành root. Nhờ `auid`, đổi sang root cũng không xoá được dấu vết "ai đứng sau". Đây là **trách nhiệm giải trình** (accountability).

> 💡 `comm` lấy từ **tên file** của chương trình hoặc script. Một script tên `kworker-sync` sẽ hiện `comm=kworker-sync`, giả làm tiến trình của kernel. Nhưng `exe` vẫn lộ ra chương trình thật đang chạy nó, ví dụ `/usr/bin/bash`.

### 7. Báo cáo tổng hợp bằng `aureport`

```bash
sudo aureport --summary     # tổng quan
sudo aureport -au           # báo cáo xác thực (đăng nhập, sudo)
sudo aureport -k            # theo key
sudo aureport -f -i         # theo file
sudo aureport --failed      # các sự kiện thất bại
```

Output mẫu của `aureport --summary` (rút gọn):

```text
Summary Report
======================
Range of time in logs: 12/12/2026 19:02:11.120 - 12/12/2026 20:31:05.004
Number of changes in configuration: 3
Number of logins: 1
Number of failed logins: 0
Number of authentications: 4
Number of failed authentications: 1
Number of keys: 1
Number of events: 210
```

### 8. Nên ghi log những gì, và tinh chỉnh cảnh báo

| Nhóm (theo slide Security+) | Trên Linux với auditd |
|---|---|
| Xác thực (đăng nhập thành công/thất bại, đổi quyền) | `ausearch -m USER_LOGIN,USER_AUTH`, `aureport -au` |
| Tiến trình, câu lệnh | Rule syscall `execve` (như dòng `root-cmd` ở mục 5) |
| Thay đổi cấu hình | Watch `/etc/ssh/sshd_config`, `/etc/sudoers*`, `/etc/passwd`, `/etc/cron.d/` với `-p wa` |
| File bí mật bị đọc | Watch file đó với `-p r` (hoặc `rwa`) |

Tinh chỉnh để giảm nhiễu (alert tuning):

- Chỉ cần biết "ai **sửa**"? Dùng `-p wa`, bỏ `r` và `x`. File cấu hình bị đọc liên tục, giữ `r` là ngập log.
- Thu hẹp đường dẫn: watch đúng file cần thiết, đừng watch cả `/var` hay `/home`.
- Mỗi mục đích một key, để lọc và báo cáo riêng.
- Rule báo quá nhiều thì **tìm nguyên nhân trước**: có thể đó chính là tấn công thật, hoặc một chương trình cấu hình sai. Đừng tắt rule cho yên.

## 🎓 Góc Security+

| Khái niệm trên slide | Làm trên Linux |
|---|---|
| HIDS vs NIDS (Lesson 9) | auditd, AIDE, Wazuh, OSSEC chạy trên host; Snort, Suricata, Zeek nghe trên mạng |
| "Monitor file changes but do not block" (Lesson 10) | HIDS / File Integrity Monitoring: `sha256sum -c`, AIDE, Wazuh syscheck |
| Configuration drift (Lesson 10) | So hash với baseline; watch file cấu hình bằng `auditctl -w ... -p wa` |
| Monitoring: authentication, process, configuration (Lesson 10) | `ausearch -m USER_LOGIN,USER_AUTH`; rule `execve`; watch `/etc/ssh/sshd_config`, `/etc/sudoers` |
| Linux log sources (Lesson 12) | `/var/log/auth.log` (c3-b5), journal (c4-b3), `/var/log/audit/audit.log` (bài này) |
| `ausearch -m USER_LOGIN` (Lesson 12) | Lọc sự kiện đăng nhập trong audit log |
| Detection rule (Lesson 12) | Một rule `-w ... -k ...` là luật tĩnh: điều kiện cố định, khớp là ghi lại |
| False positive (Lesson 9, 12) | `apt upgrade` làm FIM báo hàng trăm file → cập nhật baseline sau thay đổi được duyệt |
| False negative (Lesson 9, 12) | File **mới** không có trong baseline → `sha256sum -c` im lặng. Nguy hiểm hơn false positive |
| Alert tuning (Lesson 12) | Thu hẹp quyền (`-p wa`), thu hẹp đường dẫn, mỗi mục đích một key, tìm nguyên nhân trước khi tắt rule |
| Accountability | `auid` giữ nguyên người đăng nhập ban đầu dù đã `sudo` |

> 🎯 Mẹo thi: **OSSEC, Wazuh là HIDS; Snort, Suricata là NIDS.** Câu hỏi nói "phát hiện thay đổi file nhưng không chặn" thì chọn **HIDS / FIM**. False negative (có tấn công mà không báo) nguy hiểm hơn false positive.

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Tác dụng | Ví dụ |
|---|---|---|
| `find ... -exec sha256sum {} +` | Chụp baseline hash cho cả cây thư mục | `find web -type f -exec sha256sum {} + > baseline.sha256` |
| `sha256sum -c --quiet` | So với baseline, chỉ in dòng lỗi | `sha256sum -c --quiet baseline.sha256` |
| `comm -13` | Tìm file mới (so hai danh sách đã sort) | `comm -13 cu.txt moi.txt` |
| `auditctl -s` / `-l` | Trạng thái audit / liệt kê rule | `sudo auditctl -l` |
| `auditctl -w ... -p ... -k ...` | Theo dõi một file | `sudo auditctl -w /etc/hosts -p wa -k hosts-change` |
| `auditctl -W` / `-D -k` | Gỡ một rule / gỡ mọi rule có key | `sudo auditctl -D -k hosts-change` |
| `ausearch -k ... -i` | Tìm sự kiện theo key | `sudo ausearch -k hosts-change -i` |
| `ausearch -m ...` | Tìm theo loại sự kiện | `sudo ausearch -m USER_LOGIN -i` |
| `aureport` | Báo cáo tổng hợp | `sudo aureport --summary` |
| `augenrules --load` | Nạp rule vĩnh viễn từ `/etc/audit/rules.d/` | `sudo augenrules --load` |

## ⚠️ Lỗi hay gặp

- **`sha256sum -c` báo toàn `No such file or directory`**: bạn đứng sai thư mục. Đường dẫn trong baseline là tương đối, phải `cd` đúng chỗ đã tạo baseline.
- **`sha256sum -c` toàn OK nên tưởng an toàn**: nó không thấy file **mới**. Luôn so thêm danh sách file.
- **Lập baseline bằng `sha256sum thu-muc/*`**: bỏ sót file ẩn và file trong thư mục con. Dùng `find -type f`.
- **`auditctl: command not found`**: chưa cài `auditd`, hoặc bạn quên `sudo` (lệnh nằm trong `/usr/sbin`).
- **`ausearch` báo `<no matches>`**: rule được thêm **sau** khi file bị đọc, sai key, hoặc dịch vụ `auditd` không chạy (`sudo systemctl start auditd`).
- **Rule biến mất sau khi khởi động lại**: rule từ `auditctl` chỉ là tạm thời. Muốn giữ thì dùng `/etc/audit/rules.d/` và `augenrules --load`.
- **Chạy `auditctl -D` không kèm `-k`**: xoá sạch mọi rule của máy.
- **Watch cả thư mục lớn với `-p rwxa`**: log ngập, ổ đầy, người trực bỏ qua cảnh báo (alert fatigue).
- **Tin tuyệt đối vào `comm`**: tên tiến trình có thể giả. Đối chiếu thêm `exe` và `ps -ef`.

## ✅ Tự kiểm tra nhanh

1. auditd, AIDE, Wazuh là HIDS hay NIDS? Còn Suricata?
   <details><summary>Đáp án</summary>auditd, AIDE, Wazuh là <b>HIDS</b> (chạy trên host). Suricata là <b>NIDS/IPS</b> (nghe trên mạng).</details>
2. Vì sao `sha256sum -c baseline.sha256` không phát hiện webshell mới thả vào? Bù lại thế nào?
   <details><summary>Đáp án</summary>Nó chỉ kiểm tra file có trong baseline. Phải so danh sách file trong baseline với <code>find ... -type f</code> hiện tại, ví dụ bằng <code>comm -13</code>.</details>
3. `-p wa` khác `-p rwxa` thế nào? Khi nào chọn cái nào?
   <details><summary>Đáp án</summary><code>wa</code> chỉ ghi khi file bị sửa hoặc đổi thuộc tính, ít log, hợp với file cấu hình. <code>rwxa</code> ghi cả khi bị đọc và chạy, hợp với file bí mật cần biết ai đọc, nhưng sinh nhiều log hơn.</details>
4. Trong một sự kiện audit có `auid=kali uid=root`. Nghĩa là gì?
   <details><summary>Đáp án</summary>Người đăng nhập ban đầu là <code>kali</code>, và lệnh đang chạy với quyền root (thường do <code>sudo</code>). <code>auid</code> không đổi khi leo quyền.</details>
5. Sau `apt upgrade`, FIM báo 300 file thay đổi. Đây là loại cảnh báo gì, xử lý ra sao?
   <details><summary>Đáp án</summary>Phần lớn là <b>false positive</b> do thay đổi hợp lệ. Xác nhận thay đổi đến từ bản cập nhật được duyệt, rồi chụp lại baseline. Đừng tắt FIM.</details>
6. Lệnh nào tìm sự kiện đăng nhập trong audit log (như trên slide)?
   <details><summary>Đáp án</summary><code>sudo ausearch -m USER_LOGIN -i</code>.</details>

## 🔗 Tham khảo thêm

- 🎓 Slide Security+ ở trung tâm: Lesson 9 – HIDS vs. NIDS, Phương pháp phát hiện xâm nhập, Ma trận False Positive & False Negative; Lesson 10 – Configuration Drift, Monitoring (ghi log tập trung); Lesson 12 – Linux Logs & dấu hiệu đáng chú ý, Detection Rules, Alert Tuning
- LabEx: *Cyber Labs › Monitor Files in Tripwire*; *Crypto › Hash Data with SHA-256*
- `man auditctl`, `man ausearch`, `man aureport`, `man audit.rules`, `man sha256sum`, `man aide`
- Wazuh, phần File Integrity Monitoring: <https://documentation.wazuh.com/>

---

➡️ **Tiếp theo:** làm [KALI-LAB/c7-b4/lab.md](../../KALI-LAB/c7-b4/lab.md) (trên Kali: `cd ~/learn-linux/c7-b4`)
