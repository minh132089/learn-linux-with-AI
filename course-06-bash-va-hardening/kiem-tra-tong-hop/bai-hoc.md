# Course 6 · Ôn tập và kiểm tra tổng hợp

Trang này giúp bạn nhìn lại cả Course 6 trên một trang trước khi làm bài lab kiểm tra. Đọc lướt bản đồ kiến thức, tự trả lời các câu hỏi, chỗ nào chưa chắc thì mở lại đúng bài đó. Bài kiểm tra gộp mọi bài vào một việc thật: tự động hoá và khoá chặt máy chủ `app01`.

## 🗺️ Bản đồ kiến thức

### c6-b1 · Bash cơ bản: biến, điều kiện, tham số

| Lệnh | Dùng để làm gì |
|---|---|
| `#!/usr/bin/env bash` + `chmod +x` | Shebang ở dòng 1 và quyền thực thi |
| `$#`, `"$1"`, `"$@"` | Số đối số, đối số thứ nhất, mọi đối số |
| `[[ -f "$f" ]]`, `[[ -d "$d" ]]`, `-r`, `-z` | Kiểm tra file, thư mục, quyền đọc, chuỗi rỗng |
| `[[ "$dong" == "KHOA="* ]]` | So khớp đầu chuỗi |
| `"${dong#*=}"` / `"${dong%%:*}"` | Cắt chuỗi: bỏ phần trước `=` / bỏ phần sau `:` |
| `stat -c '%a' "$f"` | Quyền dạng số |
| `exit N`, `echo $?` | Trả mã thoát / xem mã thoát của lệnh vừa chạy |

⚠️ Lỗi hay gặp: viết `$1` trần, không có ngoặc kép. Tên file có dấu cách là script hỏng.

### c6-b2 · Vòng lặp, hàm và tự động hoá

| Lệnh | Dùng để làm gì |
|---|---|
| `while read -r dong; do ...; done < file` | Đọc file từng dòng |
| `[[ -z "$dong" \|\| "$dong" == \#* ]] && continue` | Bỏ dòng trống và chú thích |
| `ten_ham() { local x="$1"; ...; }` | Định nghĩa hàm, biến cục bộ |
| `return 0` / `return 1` | Hàm báo thành công / thất bại cho nơi gọi |
| `timeout 1 bash -c "exec 3<>/dev/tcp/H/P"` | Kiểm tra cổng TCP, không treo |
| `dem=$((dem + 1))` | Biến đếm trong vòng lặp |

⚠️ Lỗi hay gặp: `exit` ngay trong vòng lặp ở cổng đóng đầu tiên, nên các dòng sau không được kiểm tra.

### c6-b3 · SSH và xác thực bằng khoá

| Lệnh | Dùng để làm gì |
|---|---|
| `ssh-keygen -t ed25519 -C cmt -f file -N ''` | Tạo cặp khoá, đặt comment, không passphrase |
| `ssh-keygen -l -f file.pub` | Xem fingerprint SHA256 |
| `from="IP",no-port-forwarding ssh-ed25519 ...` | Dòng `authorized_keys` có hạn chế |
| `chmod 700 ~/.ssh`, `chmod 600 authorized_keys` | Quyền SSH đòi hỏi |
| `PermitRootLogin no`, `PasswordAuthentication no` | Hardening `sshd_config` |
| `sudo sshd -t` / `sudo sshd -T` | Kiểm tra cú pháp / xem giá trị có hiệu lực |

⚠️ Lỗi hay gặp: thêm dòng mới ở cuối `sshd_config` mà quên dòng cũ phía trên. Với sshd, **giá trị đầu tiên thắng**.

### c6-b4 · Tường lửa với iptables

| Lệnh | Dùng để làm gì |
|---|---|
| `iptables -L INPUT -n --line-numbers` | Xem rule có số thứ tự |
| `:INPUT DROP [0:0]` | Dòng policy trong file `iptables-save` |
| `-A INPUT -s 10.0.5.0/24 -p tcp --dport 22 -j ACCEPT` | Rule có nguồn, giao thức, cổng |
| `-m conntrack --ctstate RELATED,ESTABLISHED` | Cho gói thuộc kết nối đã có |
| `iptables-save > f` / `iptables-restore < f` | Lưu / nạp bộ rule |
| `iptables-restore --test < f` | Chỉ kiểm tra cú pháp, không áp dụng |

⚠️ Lỗi hay gặp: đặt rule chặn chung **trên** rule cho phép cụ thể. Rule khớp đầu tiên thắng.

<!-- PHAN-B:BAT-DAU -->
### c6-b5 · Mã hoá dữ liệu

| Lệnh | Dùng để làm gì |
|---|---|
| `base64 -d`, `xxd -r -p` | Giải base64, đổi hex về dữ liệu |
| `sha256sum file`, `sha256sum -c` | Tính / kiểm tra hash |
| `openssl enc -d -aes-256-cbc -pbkdf2 -iter N` | Giải mã file `openssl enc` |
| `-pass pass:...` / `-pass file:...` | Đưa mật khẩu cho openssl |
| `gpg -c` / `gpg -d` | Mã hoá / giải mã đối xứng |

⚠️ Lỗi hay gặp: giải mã với tham số khác lúc mã hoá (thiếu `-pbkdf2`, sai `-iter`) và nhận `bad decrypt`.

### c6-b6 · Dự án script audit

| Lệnh | Dùng để làm gì |
|---|---|
| `find DIR -type f -perm -4000` | File SUID |
| `find DIR -type f -perm -0002` | File ai cũng ghi được |
| `grep -rli 'mẫu' DIR` | File chứa mẫu, chỉ in tên, không phân biệt hoa thường |
| `ket_qua="$( ... )"` | Gom output để quyết định mã thoát |
| `awk -F: '$3 == 0' passwd` | Tài khoản UID 0 |

⚠️ Lỗi hay gặp: ghi cứng đường dẫn đang thử vào script, nên chạy trên thư mục khác là sai.
<!-- PHAN-B:KET-THUC -->

## ✅ Tự hỏi mình trước khi làm

1. Script cần đúng 2 đối số. Kiểm tra thế nào và thoát mã bao nhiêu khi thiếu?
   <details><summary>Đáp án</summary><code>if [[ $# -ne 2 ]]; then echo "Cách dùng: ..." >&2; exit 2; fi</code>. Mã cụ thể do đề quy định, miễn khác 0.</details>
2. Dòng `DB_URL=postgres://a@h:5432/db?x=1`. Lấy phần giá trị thế nào cho đúng?
   <details><summary>Đáp án</summary><code>"${dong#*=}"</code> (bỏ tới dấu <code>=</code> đầu tiên) hoặc <code>cut -d= -f2-</code>. Đừng dùng <code>-f2</code>, sẽ mất phần sau dấu <code>=</code> thứ hai.</details>
3. Vì sao `grep "HOST="` không đủ để tìm khoá `HOST`?
   <details><summary>Đáp án</summary>Nó khớp cả <code>DB_HOST=</code>. Phải neo đầu dòng: <code>grep "^HOST="</code>.</details>
4. Hàm báo "cổng đóng" cho vòng lặp bằng cách nào?
   <details><summary>Đáp án</summary><code>return 1</code>. Nơi gọi dùng <code>ham ... || dem=$((dem + 1))</code>.</details>
5. Vì sao bọc `/dev/tcp` trong `timeout`?
   <details><summary>Đáp án</summary>Cổng bị DROP sẽ không trả lời, kết nối treo rất lâu. <code>timeout</code> cắt nó sau vài giây.</details>
6. Tạo khoá ED25519 không passphrase, comment `ci@web`, ra file `keys/ci` thế nào?
   <details><summary>Đáp án</summary><code>ssh-keygen -t ed25519 -N '' -C ci@web -f keys/ci</code></details>
7. Dòng `authorized_keys` cho phép khoá chỉ dùng từ `10.0.0.9` viết ra sao?
   <details><summary>Đáp án</summary><code>from="10.0.0.9" ssh-ed25519 AAAA... comment</code>. Nhiều tuỳ chọn thì nối bằng dấu phẩy, không có dấu cách.</details>
8. `sshd_config` có `Port 22` ở trên và bạn thêm `Port 2222` ở cuối. SSH nghe ở đâu?
   <details><summary>Đáp án</summary>Cả hai cổng. <code>Port</code> là khoá được lặp; muốn chỉ 2222 thì sửa hoặc xoá dòng <code>Port 22</code>.</details>
9. Policy `INPUT DROP`, rule đầu `-s 10.0.5.0/24 --dport 5432 -j ACCEPT`, rule sau `-s 10.0.5.77 --dport 5432 -j REJECT`. Gói từ `10.0.5.77` tới 5432 ra sao?
   <details><summary>Đáp án</summary>ACCEPT. Rule đầu đã khớp (10.0.5.77 nằm trong /24), rule REJECT không bao giờ được xét.</details>
10. Một file `iptables-save` tối thiểu cần những dòng nào?
    <details><summary>Đáp án</summary><code>*filter</code>, các dòng policy <code>:CHUỖI POLICY [0:0]</code>, các dòng <code>-A ...</code>, và <code>COMMIT</code> ở cuối.</details>
<!-- PHAN-B:BAT-DAU -->
11. Mật khẩu cất trong file hex. Giải mã file `openssl enc` bằng nó trong một lệnh?
    <details><summary>Đáp án</summary><code>openssl enc -d -aes-256-cbc -pbkdf2 -iter N -in f.enc -out f -pass "pass:$(xxd -r -p mk.hex)"</code></details>
12. Tìm mọi file (kể cả file ẩn) chứa `password=` không phân biệt hoa thường, chỉ in tên?
    <details><summary>Đáp án</summary><code>grep -rli 'password=' DIR</code>. <code>grep -r</code> tự đi vào cả file ẩn.</details>
<!-- PHAN-B:KET-THUC -->

## 🧪 Bài lab kiểm tra

👉 [Lab c6-kt · Kiểm tra tổng hợp Course 6](../../KALI-LAB/c6-kt/lab.md)

- Gợi ý 60–90 phút, làm trên Kali. Chỉ một câu cần sudo, và chỉ để kiểm tra cú pháp bộ rule.
- Đạt từ **80%** là qua Course 6. Dưới mức đó, ôn lại các bài có nhãn ở mục ✗ rồi làm lại.
