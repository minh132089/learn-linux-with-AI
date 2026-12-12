# Bài 3 · SSH và xác thực bằng khoá

> **Course 6: Bash scripting & hardening** · Mã bài: `c6-b3` · ⏱ ~2 giờ · Độ khó: ★★★☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Hiểu SSH hoạt động thế nào: host key, user key, `known_hosts`, `authorized_keys`.
- Tạo cặp khoá `ed25519`, đặt đúng quyền cho `~/.ssh` và từng file khoá.
- Viết `~/.ssh/config` để đặt tên ngắn (alias) cho máy chủ.
- Hardening máy chủ SSH: tắt đăng nhập root, tắt mật khẩu, giới hạn user, và **kiểm tra cấu hình trước khi áp dụng** bằng `sshd -t`.

## 🛡️ Vì sao quan trọng với cybersecurity

SSH là cửa chính để quản trị gần như mọi máy chủ Linux, nên cũng là mục tiêu số một của kẻ tấn công:

- **Brute-force mật khẩu**: công cụ như `hydra` thử hàng nghìn mật khẩu mỗi phút. Tắt đăng nhập bằng mật khẩu, chỉ cho dùng khoá, sẽ vô hiệu hoá kiểu tấn công này.
- **Trộm khoá**: khi vào được một máy, pentester luôn tìm `~/.ssh/id_*` và `authorized_keys`, vì một khoá private không có passphrase có thể mở đường sang máy khác (*lateral movement*).
- **Persistence**: kẻ tấn công hay thêm khoá của chúng vào `authorized_keys` để quay lại sau. Blue team phải biết kiểm tra file này.

## 📘 Lý thuyết

### 1. SSH xác thực ra sao

SSH dùng **mật mã khoá công khai**: mỗi cặp khoá gồm

- **Khoá private** (`id_ed25519`): giữ bí mật tuyệt đối, chỉ nằm trên máy của bạn.
- **Khoá public** (`id_ed25519.pub`): đưa cho máy chủ, đặt trong `~/.ssh/authorized_keys` của user trên máy chủ.

Khi bạn đăng nhập, máy chủ đưa ra một "câu đố" mà chỉ người giữ khoá private mới giải được. Mật khẩu không bao giờ đi qua mạng.

Có hai loại khoá dễ nhầm:

| Loại | Nằm ở đâu | Dùng để |
|---|---|---|
| **Host key** | `/etc/ssh/ssh_host_*` trên máy chủ | Chứng minh *máy chủ* là thật. Client lưu dấu vân tay vào `~/.ssh/known_hosts` |
| **User key** | `~/.ssh/id_*` trên máy bạn | Chứng minh *bạn* là ai |

> 💡 Cảnh báo `WARNING: REMOTE HOST IDENTIFICATION HAS CHANGED!` nghĩa là host key khác lần trước. Có thể máy chủ được cài lại, cũng có thể có kẻ đứng giữa (MITM). Đừng bỏ qua khi chưa rõ lý do.

### 2. Tạo cặp khoá

```bash
ssh-keygen -t ed25519 -C "kali@lab" -f ~/.ssh/id_ed25519
```

- `-t ed25519`: thuật toán hiện đại, khoá ngắn, nhanh và an toàn. Dùng `rsa -b 4096` chỉ khi máy chủ quá cũ.
- `-C`: chú thích, thường là `user@máy` để sau này biết khoá của ai.
- `-f`: nơi lưu file. `-N ""` để không đặt passphrase (chỉ nên dùng cho lab hoặc tự động hoá).
- **Passphrase** mã hoá khoá private. Bị trộm file mà không có passphrase thì khoá vô dụng. Dùng `ssh-agent` để khỏi gõ lại nhiều lần.

Xem dấu vân tay (fingerprint) của khoá:

```bash
ssh-keygen -l -f ~/.ssh/id_ed25519.pub
```

```text
256 SHA256:Yb0n3x...Qm8 kali@lab (ED25519)
```

### 3. Quyền file: SSH rất khó tính

| Đường dẫn | Quyền | Lý do |
|---|---|---|
| `~/.ssh/` | `700` | Chỉ bạn được vào |
| `~/.ssh/id_ed25519` (private) | `600` | Chỉ bạn được đọc |
| `~/.ssh/id_ed25519.pub` | `644` | Công khai, ai đọc cũng được |
| `~/.ssh/authorized_keys` | `600` | Người khác ghi được file này là chiếm được tài khoản |

Nếu khoá private để quyền quá rộng, `ssh` từ chối dùng:

```text
WARNING: UNPROTECTED PRIVATE KEY FILE!
Permissions 0644 for 'id_ed25519' are too open.
```

### 4. Đưa khoá lên máy chủ

```bash
ssh-copy-id -i ~/.ssh/id_ed25519.pub kali@10.0.0.5     # cách nhanh
# hoặc thủ công: nối nội dung .pub vào ~/.ssh/authorized_keys trên máy chủ
cat id_ed25519.pub >> ~/.ssh/authorized_keys
```

Mỗi dòng trong `authorized_keys` là một khoá được phép đăng nhập. Kiểm tra file này định kỳ: dòng nào bạn không nhận ra là dấu hiệu bị cài cửa sau.

### 5. File cấu hình phía client `~/.ssh/config`

```text
Host web01
    HostName 10.0.0.5
    User kali
    Port 2222
    IdentityFile ~/.ssh/id_ed25519
```

Sau đó chỉ cần `ssh web01` thay vì `ssh -i ~/.ssh/id_ed25519 -p 2222 kali@10.0.0.5`. Lệnh `ssh -G web01` in ra cấu hình cuối cùng mà ssh sẽ dùng, **không** kết nối thật. Rất tiện để kiểm tra.

Chép file qua SSH:

```bash
scp bao-cao.md web01:/tmp/            # chép lên
scp web01:/var/log/auth.log .         # chép về
rsync -av thu-muc/ web01:~/thu-muc/   # đồng bộ thư mục
```

### 6. Hardening máy chủ: `/etc/ssh/sshd_config`

Các dòng quan trọng:

```text
PermitRootLogin no              # cấm đăng nhập thẳng bằng root
PasswordAuthentication no       # chỉ cho dùng khoá
PubkeyAuthentication yes
MaxAuthTries 3                  # tối đa 3 lần thử mỗi kết nối
AllowUsers kali                 # chỉ những user này được đăng nhập
```

Hai quy tắc cần nhớ:

1. **Giá trị xuất hiện đầu tiên thắng.** Nếu một tuỳ chọn bị đặt hai lần, `sshd` dùng lần đầu. Dòng `Include /etc/ssh/sshd_config.d/*.conf` ở đầu file nên các file trong `sshd_config.d/` được đọc **trước** và thắng.
2. **Luôn kiểm tra trước khi khởi động lại**, nếu không có thể tự khoá mình ngoài máy chủ:

```bash
sudo sshd -t                     # kiểm tra cú pháp, im lặng = hợp lệ
sudo sshd -t -f /đường/dẫn/file  # kiểm tra một file khác
sudo sshd -T | grep -i permitrootlogin   # xem giá trị THỰC SỰ được dùng
sudo systemctl reload ssh        # chỉ reload sau khi -t không báo lỗi
```

> ⚠️ Khi hardening máy chủ từ xa: giữ **một phiên SSH đang mở**, mở phiên thứ hai để thử đăng nhập. Chỉ đóng phiên cũ khi phiên mới vào được.

### 7. SSH trên Kali

Kali cài sẵn máy chủ SSH nhưng **tắt mặc định** để giảm bề mặt tấn công:

```bash
sudo systemctl start ssh        # bật tạm
sudo systemctl status ssh
sudo systemctl stop ssh         # tắt khi xong
journalctl -u ssh --since today # xem log đăng nhập
```

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Tác dụng | Ví dụ |
|---|---|---|
| `ssh-keygen -t ed25519` | Tạo cặp khoá | `ssh-keygen -t ed25519 -C kali@lab` |
| `ssh-keygen -l -f` | Xem fingerprint | `ssh-keygen -l -f id_ed25519.pub` |
| `ssh-copy-id` | Đưa khoá public lên máy chủ | `ssh-copy-id kali@10.0.0.5` |
| `ssh -i` | Đăng nhập bằng khoá chỉ định | `ssh -i key kali@host` |
| `ssh -G` | Xem cấu hình client cuối cùng | `ssh -G web01` |
| `scp` / `rsync` | Chép file qua SSH | `scp f web01:/tmp/` |
| `sshd -t` | Kiểm tra cấu hình máy chủ | `sudo sshd -t -f file` |
| `sshd -T` | In cấu hình máy chủ thực tế | `sudo sshd -T` |
| `ssh-agent` / `ssh-add` | Giữ khoá đã mở passphrase | `eval "$(ssh-agent)"; ssh-add` |

## ⚠️ Lỗi hay gặp

- **`UNPROTECTED PRIVATE KEY FILE`**: khoá private quyền quá rộng. Sửa bằng `chmod 600 khoá`.
- **Đã thêm khoá mà vẫn bị hỏi mật khẩu**: `~/.ssh` hoặc `authorized_keys` trên máy chủ sai quyền (phải 700/600), hoặc sai user.
- **Sửa `PasswordAuthentication no` mà không có tác dụng**: một file trong `/etc/ssh/sshd_config.d/` đặt giá trị khác và được đọc trước. Kiểm tra bằng `sudo sshd -T`.
- **`Missing privilege separation directory: /run/sshd`** khi chạy `sshd -t`: dịch vụ chưa từng chạy. Tạo thư mục bằng `sudo install -d -m 0755 /run/sshd` (thư mục tạm, tự mất khi khởi động lại).
- **Tự khoá mình ngoài máy chủ**: reload sshd khi chưa kiểm tra bằng `sshd -t`, hoặc không giữ phiên dự phòng.

## ✅ Tự kiểm tra nhanh

1. Khoá nào được phép đưa cho người khác: `id_ed25519` hay `id_ed25519.pub`?
   <details><summary>Đáp án</summary><code>id_ed25519.pub</code>, tức khoá <b>public</b>. Khoá private không bao giờ rời máy của bạn.</details>
2. Quyền đúng cho khoá private là bao nhiêu?
   <details><summary>Đáp án</summary><code>600</code>: chỉ chủ sở hữu được đọc và ghi.</details>
3. Tại sao `PasswordAuthentication no` giúp chống brute-force?
   <details><summary>Đáp án</summary>Máy chủ không nhận mật khẩu nữa, nên đoán mật khẩu bao nhiêu lần cũng vô ích. Chỉ ai có khoá private mới vào được.</details>
4. Lệnh nào kiểm tra `sshd_config` trước khi khởi động lại dịch vụ?
   <details><summary>Đáp án</summary><code>sudo sshd -t</code> (hoặc <code>-t -f file</code> cho một file cụ thể). <code>sshd -T</code> in ra cấu hình thực tế.</details>

## 🔗 Tham khảo thêm

- 🎓 Slide Security+ ở trung tâm: Lesson 5 – Secure Shell (SSH), Jump Server; Lesson 11 – FTP vs FTPS vs SFTP
- LabEx: *Moving a Working Folder without Losing Local Notes*
- `man ssh`, `man ssh_config`, `man sshd_config`, `man ssh-keygen`
- Mozilla OpenSSH guidelines: <https://infosec.mozilla.org/guidelines/openssh>

---

➡️ **Tiếp theo:** làm [KALI-LAB/c6-b3/lab.md](../../KALI-LAB/c6-b3/lab.md) (trên Kali: `cd ~/learn-linux/c6-b3`)
