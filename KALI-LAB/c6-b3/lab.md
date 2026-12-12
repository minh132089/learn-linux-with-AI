# Lab c6-b3 · SSH và xác thực bằng khoá

> 📖 Lý thuyết của bài: [bai-hoc.md](../../course-06-bash-va-hardening/bai-03-ssh-xac-thuc-khoa/bai-hoc.md) · Chạy lab trên Kali tại `~/learn-linux/c6-b3`

> Tình huống: công ty yêu cầu mọi máy chủ chỉ cho đăng nhập SSH bằng khoá. Bạn cần tạo khoá cho mình, cấu hình client cho gọn, và chuẩn bị một bản `sshd_config` đã hardening, **kiểm tra kỹ trước khi áp dụng**. Trong lab, bạn làm trên **bản sao** của file cấu hình, không đụng vào file thật của máy.

## Chuẩn bị

Trên Kali, mở terminal rồi chạy:

```bash
cd ~/learn-linux/c6-b3
bash lab.sh setup
```

- Môi trường lab nằm ở `~/lab/c6-b3`:
  - `keys/`: thư mục trống để bạn tạo khoá.
  - `sshd_config.lab`: **bản sao** của `/etc/ssh/sshd_config`. Bạn chỉ sửa file này.
- Câu trả lời dạng chữ ghi vào `~/lab/c6-b3/answers/`, ví dụ:

```bash
echo "câu trả lời" > ~/lab/c6-b3/answers/q1.txt
```

> 🔐 **Cần sudo ở bước chấm điểm**: `lab.sh check` chạy `sudo sshd -t -f ~/lab/c6-b3/sshd_config.lab` vì `sshd` phải đọc host key của máy (chỉ root đọc được). Lab **không** sửa `/etc/ssh/sshd_config` và không bật dịch vụ SSH. Nếu máy chưa có thư mục tạm `/run/sshd` (cần cho `sshd -t`), lab sẽ tạo nó; thư mục này tự mất khi khởi động lại.

> ⚠️ Đừng mở `lab.sh` để xem đáp án, vì như vậy là tự lừa mình. Kẹt thì mở gợi ý từng bước.

## Nhiệm vụ

### Nhiệm vụ 1: Tạo cặp khoá ed25519

Tạo cặp khoá **ed25519** tại `~/lab/c6-b3/keys/id_ed25519`, với chú thích (comment) có chứa chữ `lab-c6b3`, ví dụ `kali@lab-c6b3`. Trong lab, bạn có thể để passphrase trống.

<details><summary>💡 Gợi ý 1</summary><code>ssh-keygen -t ed25519 -C "kali@lab-c6b3" -f ~/lab/c6-b3/keys/id_ed25519</code></details>
<details><summary>💡 Gợi ý 2</summary>Muốn bỏ qua câu hỏi passphrase thì thêm <code>-N ""</code>. Với khoá thật bạn dùng hằng ngày, hãy đặt passphrase.</details>

### Nhiệm vụ 2: Quyền file khoá

Đặt quyền **600** cho khoá private và **644** cho khoá public.

<details><summary>💡 Gợi ý</summary><code>chmod 600 ~/lab/c6-b3/keys/id_ed25519</code> và <code>chmod 644 ~/lab/c6-b3/keys/id_ed25519.pub</code>. Kiểm tra bằng <code>ls -l ~/lab/c6-b3/keys</code>.</details>

### Nhiệm vụ 3: Dấu vân tay

Ghi **fingerprint SHA256** của khoá (chuỗi bắt đầu bằng `SHA256:`, chỉ chuỗi đó) vào `q1.txt`.

<details><summary>💡 Gợi ý 1</summary><code>ssh-keygen -l -f ~/lab/c6-b3/keys/id_ed25519.pub</code>. Output có 4 phần: độ dài, fingerprint, comment, loại khoá.</details>
<details><summary>💡 Gợi ý 2</summary>Lấy cột thứ 2: <code>ssh-keygen -l -f ... | awk '{print $2}' &gt; ~/lab/c6-b3/answers/q1.txt</code></details>

### Nhiệm vụ 4: Cấu hình client

Tạo file `~/lab/c6-b3/ssh_config` với một mục `Host` tên **`lab-local`**:

- `HostName` là `127.0.0.1`
- `User` là user của bạn (`whoami`)
- `IdentityFile` trỏ tới khoá private vừa tạo

Kiểm tra bằng `ssh -G` (lệnh này chỉ in cấu hình, không kết nối):

```bash
ssh -G -F ~/lab/c6-b3/ssh_config lab-local | grep -E '^(hostname|user|identityfile) '
```

<details><summary>💡 Gợi ý</summary>Mẫu:
<pre>
Host lab-local
    HostName 127.0.0.1
    User kali
    IdentityFile ~/lab/c6-b3/keys/id_ed25519
</pre>
Thay <code>kali</code> bằng user của bạn nếu khác.</details>

### Nhiệm vụ 5: Hardening `sshd_config.lab`

Sửa `~/lab/c6-b3/sshd_config.lab` để máy chủ:

- Cấm đăng nhập bằng root: `PermitRootLogin no`
- Tắt đăng nhập bằng mật khẩu: `PasswordAuthentication no`
- Tối đa 3 lần thử: `MaxAuthTries 3`
- Chỉ cho user của bạn đăng nhập: `AllowUsers <user-của-bạn>`

Sau đó kiểm tra cú pháp và xem giá trị thực tế:

```bash
sudo sshd -t -f ~/lab/c6-b3/sshd_config.lab && echo "Cấu hình hợp lệ"
sudo sshd -T -f ~/lab/c6-b3/sshd_config.lab | grep -iE '^(permitrootlogin|passwordauthentication|maxauthtries|allowusers) '
```

<details><summary>💡 Gợi ý 1</summary>Trong file có sẵn dòng <code>#PermitRootLogin prohibit-password</code>. Dấu <code>#</code> nghĩa là đang bị chú thích. Bỏ <code>#</code> và đổi giá trị, hoặc thêm dòng mới. Nhớ: giá trị xuất hiện <b>đầu tiên</b> thắng.</details>
<details><summary>💡 Gợi ý 2</summary>Nếu <code>sshd -T</code> vẫn báo giá trị cũ dù bạn đã sửa, hãy xem trong <code>/etc/ssh/sshd_config.d/</code> có file nào đặt giá trị đó không, vì file đó được <code>Include</code> và đọc trước. Nếu báo <code>Missing privilege separation directory: /run/sshd</code>, chạy <code>sudo install -d -m 0755 /run/sshd</code>.</details>

## 🏆 Thử thách thêm (không chấm điểm)

Thử đăng nhập thật bằng khoá vào chính máy mình, **xong thì tắt dịch vụ**:

```bash
mkdir -p ~/.ssh && chmod 700 ~/.ssh
cat ~/lab/c6-b3/keys/id_ed25519.pub >> ~/.ssh/authorized_keys
chmod 600 ~/.ssh/authorized_keys
sudo systemctl start ssh
ssh -F ~/lab/c6-b3/ssh_config lab-local 'echo "Đăng nhập bằng khoá thành công: $(whoami)@$(hostname)"'
sudo systemctl stop ssh
```

- Lần đầu kết nối, ssh hỏi xác nhận host key: gõ `yes`. Đó là lúc `known_hosts` được ghi.
- Xem log phiên đăng nhập: `journalctl -u ssh --since "10 min ago"`.
- `bash lab.sh reset` sẽ tự gỡ khoá `lab-c6b3` khỏi `~/.ssh/authorized_keys`.

## Chấm điểm

```bash
bash lab.sh check
```

Lab có 8 mục chấm. Lệnh sẽ hỏi mật khẩu sudo một lần (để chạy `sshd -t`). Mục nào ✗ thì đọc gợi ý, sửa rồi chấm lại, bao nhiêu lần cũng được.

## Dọn dẹp

```bash
bash lab.sh reset
```

Lệnh này xoá `~/lab/c6-b3` và gỡ khoá `lab-c6b3` khỏi `~/.ssh/authorized_keys` (nếu bạn đã thêm ở thử thách). Nếu bạn đã bật SSH, nhớ tắt: `sudo systemctl stop ssh`.

## Sau khi xong

Trên máy Windows, mở `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx`, sheet **Bài học**, dòng `c6-b3`:

- Trạng thái: **✅ Xong**
- Điểm lab (%), Độ khó (1-5), Tự tin (1-5), Giờ thực tế
- **Chỗ vướng / ghi chú**: ghi thật lòng chỗ nào khó hiểu. AI dựa vào đây để đánh giá sau mỗi course.
