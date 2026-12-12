# Bài 1 · Hardening theo baseline với Lynis

> **Course 7: Phòng thủ Linux theo Security+** · Mã bài: `c7-b1` · ⏱ ~2 giờ · Độ khó: ★★★☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Phân biệt **baseline**, **hardening** và **configuration drift**, ba khái niệm Security+ rất hay hỏi.
- Biết CIS Benchmarks Level 1, Level 2 và SCAP/OpenSCAP dùng để làm gì.
- Kiểm kê dịch vụ đang bật và cổng đang lắng nghe, rồi đặt 8 câu hỏi cho từng dịch vụ.
- Chạy Lynis, đọc **hardening index**, cảnh báo (warning), gợi ý (suggestion) và lưu báo cáo ra file.
- Phát hiện drift bằng cách so hai bản chụp (snapshot) với `diff` và `comm`.

## 🛡️ Vì sao quan trọng với cybersecurity

Máy chủ hiếm khi bị chiếm vì một lỗ hổng "thần thánh". Thường là vì một thứ **lẽ ra không được có**: dịch vụ in ấn bật trên server, cổng thử nghiệm quên đóng, tài khoản test chưa xoá, tường lửa bị tắt "tạm thời". Baseline mô tả máy *đúng ra phải như thế nào*. Hardening là đưa máy về đúng như thế. So sánh định kỳ với baseline giúp phát hiện sớm thay đổi cẩu thả, và cả dấu vết kẻ tấn công cài lại (persistence). Pentester đi tìm chính những điểm lệch này. Blue team phải tìm ra chúng trước.

## 📘 Lý thuyết

### 1. Baseline, hardening và drift

| Khái niệm | Nghĩa ngắn gọn | Ví dụ trên Linux |
|---|---|---|
| **Baseline** | Trạng thái cấu hình chuẩn đã được tổ chức **phê duyệt** | "web01 chỉ bật ssh, nginx, mariadb; chỉ mở cổng 22, 80, 443" |
| **Hardening** | **Quá trình** gỡ bỏ hoặc giảm điểm yếu | Tắt dịch vụ thừa, gỡ SUID không cần, bật tường lửa |
| **Compliance checking** | Kiểm tra máy có đúng baseline không | Chạy Lynis, so snapshot với baseline |
| **Remediation** | Sửa chỗ lệch cho đúng baseline | `sudo systemctl disable --now cups` |
| **Configuration drift** | Cấu hình thực tế **trôi dần** khỏi baseline | Ai đó bật thêm dịch vụ mà không ghi lại |
| **Exception** | Ngoại lệ được duyệt, có lý do, người chịu trách nhiệm và hạn | "Cổng 8443 được mở đến hết quý cho dự án X" |

> 💡 Dễ nhớ: baseline là **đích đến** đã duyệt, hardening là **việc làm** để tới đích, drift là **khoảng cách** giữa đích và thực tế.

Drift thường đến từ: sửa tay lúc khẩn cấp, cài thêm phần mềm, bản cập nhật đổi thiết lập, khôi phục từ bản sao lưu cũ, chép cấu hình từ máy khác. Và từ kẻ tấn công.

### 2. Lấy baseline từ đâu: CIS, STIG, SCAP

Không ai tự nghĩ ra baseline từ con số 0. Người ta dựa vào các nguồn chuẩn:

| Nguồn | Đặc điểm |
|---|---|
| **CIS Benchmarks** | Khuyến nghị đồng thuận của cộng đồng, có bản cho Debian, Ubuntu, RHEL... **Level 1**: cơ bản, ít ảnh hưởng vận hành, hợp với hầu hết tổ chức, nên áp dụng trước. **Level 2**: chặt hơn, có thể làm hỏng tính năng, dành cho hệ thống nhạy cảm và phải thử kỹ trước |
| **DISA STIG** | Hướng dẫn rất chi tiết của Bộ Quốc phòng Mỹ, phân mức độ sai lệch CAT I/II/III |
| **Hướng dẫn nhà sản xuất** | Tài liệu bảo mật của chính hệ điều hành hoặc phần mềm. Luôn đọc kèm |
| **SCAP** | Bộ chuẩn **máy đọc được**: XCCDF mô tả checklist, OVAL mô tả điều kiện kiểm tra, CVE/CVSS cho lỗ hổng, ARF cho kết quả. Công cụ **OpenSCAP** (`oscap`) chấm máy theo nội dung SCAP |

Quy trình đúng: chọn nguồn, điều chỉnh cho hệ thống của mình, thử ở lab, phê duyệt và đánh số phiên bản, triển khai dần (lab → pilot → production), rồi đo và xử lý drift định kỳ. **Không chép nguyên một benchmark vào production.**

### 3. Kiểm kê bề mặt tấn công: dịch vụ và cổng

Hardening bắt đầu bằng câu hỏi "máy này đang chạy gì?".

```bash
systemctl list-unit-files --type=service --state=enabled   # dịch vụ TỰ BẬT khi khởi động
systemctl list-units --type=service --state=running        # dịch vụ ĐANG CHẠY lúc này
systemctl is-enabled ssh                                   # một dịch vụ cụ thể có tự bật không
sudo ss -tlnp                                              # cổng TCP đang nghe + tiến trình (cần sudo để thấy cột Process)
```

Output mẫu:

```text
$ systemctl list-unit-files --type=service --state=enabled
UNIT FILE                    STATE   PRESET
cron.service                 enabled enabled
lightdm.service              enabled enabled
NetworkManager.service       enabled enabled
...
21 unit files listed.

$ sudo ss -tlnp
State  Recv-Q Send-Q Local Address:Port Peer Address:Port Process
LISTEN 0      128          0.0.0.0:22        0.0.0.0:*     users:(("sshd",pid=1312,fd=3))
LISTEN 0      4096       127.0.0.1:631       0.0.0.0:*     users:(("cupsd",pid=702,fd=7))
```

> 💡 Kali có chính sách **tắt sẵn dịch vụ mạng**: ssh, apache... được cài nhưng không tự bật. Đó chính là hardening theo kiểu "mặc định an toàn".

Với **mỗi** dịch vụ hoặc cổng, slide Security+ đề xuất 8 câu hỏi. Trên Linux, bạn trả lời bằng:

| # | Câu hỏi | Lệnh giúp trả lời |
|---|---|---|
| 1 | Dịch vụ có thực sự cần không? | `systemctl status <tên>`, hỏi người phụ trách hệ thống |
| 2 | Chạy bằng tài khoản nào? | `ps -o user=,cmd= -p <PID>`, `systemctl show -p User <tên>` (rỗng là root) |
| 3 | Có lắng nghe trên mạng không? | `sudo ss -tlnp` (TCP), `sudo ss -ulnp` (UDP) |
| 4 | Giới hạn theo interface được không? | `0.0.0.0` hay `[::]` là mọi interface, `127.0.0.1` là chỉ máy mình |
| 5 | Có mã hoá không? | SSH, HTTPS có; telnet, FTP, HTTP thì không |
| 6 | Có được cập nhật không? | `apt-cache policy <gói>` (học kỹ ở bài c7-b2) |
| 7 | Log lưu ở đâu? | `journalctl -u <tên>` |
| 8 | Có thể chuyển sang bật tay không? | `sudo systemctl disable --now <tên>`, chỉ bật khi cần |

Tắt dịch vụ không cần:

```bash
sudo systemctl disable --now cups    # dừng ngay VÀ không tự bật lại khi khởi động
sudo systemctl mask cups             # chặn hẳn, kể cả khi dịch vụ khác gọi tới (gỡ bằng unmask)
```

Các nguyên tắc hardening khác trên slide, bạn đã có công cụ từ các course trước:

| Nguyên tắc | Làm trên Linux | Đã học ở |
|---|---|---|
| Tài khoản: xoá tài khoản test, tài khoản dịch vụ không có shell | `awk -F: '$7 !~ /(nologin\|false)$/' /etc/passwd`, `sudo usermod -s /usr/sbin/nologin <user>` | c2-b1, c6-b6 |
| Least privilege | sudo tối thiểu, gỡ SUID thừa bằng `sudo chmod u-s <file>` | c2-b3, c2-b4 |
| Host-based firewall | Chặn inbound mặc định, chỉ mở cổng cần thiết (ufw/iptables) | c6-b4 |
| Logging | journald, rsyslog phải chạy; đọc `auth.log` | c3-b5, c4-b3 |
| Đổi mặc định | Ảnh máy ảo Kali dùng mật khẩu mặc định `kali/kali`: đổi ngay bằng `passwd` | c2-b5 |

### 4. Lynis: audit hardening tự động

Lynis là công cụ audit mã nguồn mở. Nó chạy vài trăm kiểm tra (tài khoản, SSH, kernel, tường lửa, gói phần mềm, quyền file...) rồi báo cáo. Lynis **chỉ đọc**, không tự sửa gì.

```bash
sudo apt install -y lynis                     # nếu chưa có
sudo lynis audit system                       # audit toàn máy, in kết quả ra màn hình
sudo lynis audit system --quiet --report-file ~/lynis.dat   # chạy im lặng, lưu báo cáo vào file chọn sẵn
sudo lynis show details SSH-7408              # giải thích chi tiết một mã kiểm tra
```

**Vì sao cần sudo?** Nhiều kiểm tra phải đọc file chỉ root xem được (`/etc/shadow`, `/etc/sudoers`, cấu hình kernel). Chạy bằng user thường, Lynis vào chế độ *non-privileged* và bỏ qua những kiểm tra đó, kết quả sẽ thiếu.

Cuối output có phần tổng kết (rút gọn):

```text
  Warnings (1):
  ----------------------------
  ! iptables module(s) loaded, but no rules active [FIRE-4512]
      https://cisofy.com/lynis/controls/FIRE-4512/

  Suggestions (42):
  ----------------------------
  * Consider hardening SSH configuration [SSH-7408]
    - Details  : MaxAuthTries (set 6 to 3)
      https://cisofy.com/lynis/controls/SSH-7408/
  ...
  Lynis security scan details:

  Hardening index : 64 [############        ]
  Tests performed : 271
```

| Phần | Nghĩa | Bạn làm gì |
|---|---|---|
| Warning (`!`) | Vấn đề đáng lo, nên xem ngay | Đọc chi tiết, sửa hoặc ghi thành ngoại lệ có duyệt |
| Suggestion (`*`) | Gợi ý hardening thêm | Chọn lọc theo baseline của bạn, không làm theo mù quáng |
| Mã test, ví dụ `[SSH-7408]` | Mã duy nhất của mỗi kiểm tra | `lynis show details <MÃ>` |
| Hardening index (0–100) | Lynis phát hiện được bao nhiêu biện pháp hardening | So **cùng một máy qua thời gian**, đừng so hai máy khác vai trò |

Báo cáo dạng máy đọc được (mặc định ở `/var/log/lynis-report.dat`) có dạng `khoá=giá trị`, rất hợp để xử lý bằng `grep`, `cut`:

```text
hardening_index=64
warning[]=FIRE-4512|iptables module(s) loaded, but no rules active|-|-|
suggestion[]=SSH-7408|Consider hardening SSH configuration|MaxAuthTries (set 6 to 3)|-|
```

> ⚠️ Kali là máy tấn công, không phải server. Index trên Kali thấp là bình thường, và làm theo mọi gợi ý có thể làm hỏng công cụ. Dùng Kali để **học đọc** báo cáo. Trên server thật, bạn đối chiếu báo cáo với baseline đã duyệt.

Lynis kiểm tra theo kinh nghiệm thực tế, không chấm "đạt CIS bao nhiêu phần trăm". Muốn chấm đúng theo một benchmark thì dùng công cụ SCAP như OpenSCAP với nội dung tương ứng, hoặc CIS-CAT.

### 5. Phát hiện drift bằng snapshot

Ý tưởng: lúc phê duyệt baseline, chụp lại trạng thái máy thành file. Sau này chụp lại **bằng đúng các lệnh đó** rồi so.

```bash
mkdir -p ~/snap && d=$(date +%F)
systemctl list-unit-files --type=service --state=enabled --no-legend | awk '{print $1}' | sort > ~/snap/services-$d.txt
ss -tlnH | awk '{print $4}' | sort > ~/snap/ports-$d.txt
find / -xdev -type f -perm -4000 2>/dev/null | sort > ~/snap/suid-$d.txt
cut -d: -f1 /etc/passwd | sort > ~/snap/users-$d.txt
```

Hai nguyên tắc **chuẩn hoá** trước khi so:

- **Chỉ giữ cột ổn định.** PID, thời gian, thứ tự dòng của `ss` thay đổi sau mỗi lần khởi động. Giữ lại chúng thì dòng nào cũng "khác". `awk '{print $4}'` chỉ lấy cột địa chỉ:cổng.
- **Sắp xếp cùng một cách.** `find` in theo thứ tự trên đĩa, không theo bảng chữ cái. `comm` bắt buộc đầu vào đã `sort`.

Ví dụ: baseline có `apparmor cron rsyslog ssh`, bây giờ có `apparmor cron smbd ssh`.

```text
$ diff baseline-services.txt now-services.txt
3c3
< rsyslog.service
---
> smbd.service

$ comm -13 baseline-services.txt now-services.txt    # chỉ có ở bây giờ: MỚI XUẤT HIỆN
smbd.service
$ comm -23 baseline-services.txt now-services.txt    # chỉ có ở baseline: ĐÃ BIẾN MẤT
rsyslog.service
```

| Lệnh | In ra |
|---|---|
| `comm A B` | 3 cột: chỉ trong A, chỉ trong B, trong cả hai |
| `comm -13 A B` | Chỉ những dòng có trong B (mới thêm) |
| `comm -23 A B` | Chỉ những dòng có trong A (đã mất) |
| `comm -12 A B` | Những dòng có ở cả hai |

Không muốn tạo file tạm thì dùng **process substitution** `<(lệnh)`: shell coi output của lệnh như một file. Chạy được cả trên zsh và bash:

```bash
comm -13 <(sort baseline/suid.txt) <(sort current/suid.txt)
```

Trong thực tế, việc này được tự động hoá: cron chụp snapshot mỗi đêm (c4-b4), công cụ quản lý cấu hình như Ansible kéo máy về đúng baseline, OpenSCAP hoặc Lynis chấm định kỳ, còn AIDE theo dõi file bị sửa (bài c7-b4). Làm tay một lần giúp bạn hiểu các công cụ đó đang làm gì.

## 🎓 Góc Security+

| Khái niệm trên slide | Làm trên Linux |
|---|---|
| Secure baseline (Lesson 9) | Bộ file snapshot đã duyệt: dịch vụ, cổng, SUID, tài khoản, kèm ghi chú phê duyệt |
| CIS Benchmarks Level 1 / Level 2 (Lesson 9) | L1 cho mọi server; L2 chỉ sau khi thử ở lab |
| SCAP, OpenSCAP (Lesson 9) | `oscap` chấm theo XCCDF/OVAL; Lynis là kiểu auditor khác, theo kinh nghiệm |
| Configuration drift (Lesson 9, 10) | `diff`, `comm -13` và `comm -23` giữa hai snapshot |
| Tắt dịch vụ không cần (Lesson 9, 10) | `systemctl disable --now`, `systemctl mask` |
| 8 câu hỏi cho dịch vụ và cổng (Lesson 10) | `ss -tlnp`, `systemctl show`, `journalctl -u` |
| Host-based firewall và logging (Lesson 9, 10) | ufw/iptables bật, journald và rsyslog chạy |
| Changing defaults (Lesson 10) | Đổi mật khẩu mặc định, xoá tài khoản mẫu và tài khoản test |

> 🎯 Mẹo thi: "Hardening là **quá trình**; baseline là **trạng thái chuẩn đã duyệt**." OpenSCAP và CIS-CAT **đánh giá**; Ansible, Puppet, Chef **áp cấu hình**.

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Tác dụng | Ví dụ |
|---|---|---|
| `systemctl list-unit-files` | Dịch vụ tự bật khi khởi động | `systemctl list-unit-files --type=service --state=enabled` |
| `systemctl disable --now` | Tắt ngay và không tự bật lại | `sudo systemctl disable --now cups` |
| `ss -tlnp` | Cổng TCP đang nghe kèm tiến trình | `sudo ss -tlnp` |
| `lynis audit system` | Audit hardening toàn máy | `sudo lynis audit system` |
| `lynis show details` | Giải thích một mã kiểm tra | `sudo lynis show details SSH-7408` |
| `diff` | So hai file theo từng dòng | `diff a.txt b.txt` |
| `comm` | So hai file **đã sort**: dòng chung, dòng riêng | `comm -13 a.txt b.txt` |
| `<(lệnh)` | Dùng output của lệnh như một file | `comm -13 <(sort a) <(sort b)` |

## ⚠️ Lỗi hay gặp

- **`comm` báo `file 1 is not in sorted order`** và in kết quả sai: bạn quên `sort` đầu vào.
- **`diff` hai output `ss` thấy dòng nào cũng khác**: do PID và thứ tự dòng thay đổi. Chỉ lấy cột địa chỉ:cổng rồi `sort`.
- **Đếm dịch vụ bị lệch**: quên `--type=service` nên đếm lẫn socket, timer. Quên `--no-legend` nên `wc -l` đếm cả dòng tiêu đề và dòng tổng kết.
- **Chạy Lynis không có sudo**: Lynis vào chế độ non-privileged, bỏ qua nhiều kiểm tra, hardening index không đáng tin.
- **Không đọc được file báo cáo**: `sudo lynis ... --report-file` tạo file thuộc root. Trả lại bằng `sudo chown "$USER": <file>`.
- **Chỉ `systemctl stop`**: dịch vụ sẽ tự chạy lại ở lần khởi động sau. Muốn tắt hẳn dùng `disable --now`.
- **Coi hardening index là điểm "an toàn"**: nó chỉ đếm biện pháp hardening Lynis thấy được. Một lỗ hổng chưa vá vẫn có thể nằm trên máy index cao.

## ✅ Tự kiểm tra nhanh

1. Baseline khác hardening thế nào?
   <details><summary>Đáp án</summary>Baseline là trạng thái cấu hình chuẩn đã được phê duyệt. Hardening là quá trình đưa hệ thống về trạng thái đó (gỡ bỏ, giảm điểm yếu).</details>
2. Khi nào nên dùng CIS Level 2 thay vì Level 1?
   <details><summary>Đáp án</summary>Khi hệ thống nhạy cảm cần bảo mật chặt hơn, và chỉ sau khi đã thử ở lab, vì Level 2 có thể làm hỏng tính năng. Level 1 là điểm khởi đầu cho hầu hết tổ chức.</details>
3. `comm -13 baseline.txt now.txt` in ra gì?
   <details><summary>Đáp án</summary>Những dòng chỉ có trong <code>now.txt</code>, tức là thứ mới xuất hiện so với baseline. Cả hai file phải được <code>sort</code> trước.</details>
4. Máy A có hardening index 85, máy B có 60. Có kết luận máy A an toàn hơn không?
   <details><summary>Đáp án</summary>Không. Index chỉ đếm biện pháp hardening Lynis thấy, phụ thuộc vai trò máy và các kiểm tra được chạy. Nên so index của <b>cùng một máy</b> theo thời gian.</details>
5. Một server có cổng `0.0.0.0:3306` (MariaDB) đang mở, trong khi ứng dụng chạy cùng máy. Theo câu hỏi số 4 trong 8 câu hỏi, nên làm gì?
   <details><summary>Đáp án</summary>Giới hạn theo interface: cho MariaDB chỉ nghe trên <code>127.0.0.1</code>, và chặn cổng 3306 từ bên ngoài bằng tường lửa của máy.</details>

## 🔗 Tham khảo thêm

- 🎓 Slide Security+ ở trung tâm: Lesson 9 – Baseline & Chuẩn Cấu Hình (Secure Baseline, CIS Benchmarks, SCAP, Hardening Server & Hệ Điều Hành); Lesson 10 – Kỹ thuật hardening (Services & Ports: 8 câu hỏi, Host-Based Firewall & Changing Defaults)
- LabEx: *Linux Security for DevSecOps › Audit Listening Services*
- Lynis: <https://cisofy.com/lynis/>
- CIS Benchmarks: <https://www.cisecurity.org/cis-benchmarks>
- OpenSCAP: <https://www.open-scap.org/>
- `man comm`, `man diff`, `man systemctl`, `man ss`

---

➡️ **Tiếp theo:** làm [KALI-LAB/c7-b1/lab.md](../../KALI-LAB/c7-b1/lab.md) (trên Kali: `cd ~/learn-linux/c7-b1`)
