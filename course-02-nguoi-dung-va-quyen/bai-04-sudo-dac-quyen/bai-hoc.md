# Bài 4 · sudo và đặc quyền

> **Course 2: Người dùng, quyền & kiểm soát truy cập** · Mã bài: `c2-b4` · ⏱ ~2 giờ · Độ khó: ★★★☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Phân biệt `su` và `sudo` và biết khi nào dùng cái nào.
- Đọc `sudo -l` để biết mình được chạy lệnh gì với quyền cao.
- Hiểu cấu trúc một dòng trong `sudoers` và thư mục `/etc/sudoers.d/`.
- Nhận ra cấu hình `sudo` **quá rộng** (nguồn leo thang đặc quyền kinh điển).
- Viết một quy tắc `sudo` theo đúng *least privilege* và kiểm tra cú pháp an toàn.

## 🛡️ Vì sao quan trọng với cybersecurity

`sudo` là ranh giới giữa user thường và root. Khi audit một máy, `sudo -l` là **lệnh đầu tiên** pentester chạy: nó cho biết tài khoản hiện tại được phép làm gì với quyền root. Rất nhiều vụ leo thang đặc quyền không cần lỗ hổng phần mềm nào cả — chỉ vì admin cấu hình `sudoers` quá rộng: cho phép `NOPASSWD: ALL`, hoặc cho chạy một **trình soạn thảo / trình xem file** dưới quyền root (từ đó thoát ra shell root). Hiểu `sudoers` giúp bạn vừa phát hiện cấu hình nguy hiểm, vừa viết cấu hình an toàn.

## 📘 Lý thuyết

### 1. `su` so với `sudo`

| | `su` | `sudo` |
|---|------|--------|
| Làm gì | Chuyển sang **shell** của user khác | Chạy **một lệnh** với quyền user khác |
| Cần mật khẩu của ai | Mật khẩu của **user đích** (vd root) | Mật khẩu của **chính bạn** |
| Ghi log | Ít | Có log chi tiết từng lệnh |
| An toàn hơn | | ✅ (rõ ràng, có kiểm soát, có log) |

```bash
su -              # trở thành root (cần mật khẩu root; Kali thường khoá cái này)
sudo whoami       # chạy 1 lệnh với quyền root → in "root"
sudo -i           # mở shell root (cách khuyến nghị thay cho su -)
sudo -u bob id    # chạy lệnh với quyền user bob
```

### 2. `sudo -l` — xem mình được gì

```bash
sudo -l
# User kali may run the following commands on kali:
#     (ALL : ALL) ALL
```

`(ALL : ALL) ALL` nghĩa là chạy được **mọi lệnh** với **mọi user** — toàn quyền. Trên một máy chủ được siết chặt, bạn sẽ thấy danh sách hẹp hơn nhiều.

### 3. Cấu trúc một dòng sudoers

```text
alice   ALL=(root)   NOPASSWD: /usr/bin/systemctl restart nginx
  │      │    │          │              │
  │      │    │          │              └─ lệnh (nên ghi đường dẫn tuyệt đối)
  │      │    │          └──────────────── không hỏi mật khẩu
  │      │    └─────────────────────────── chạy dưới quyền user nào
  │      └──────────────────────────────── áp dụng trên host nào (ALL = mọi host)
  └─────────────────────────────────────── ai được áp quy tắc này
```

Thay vì sửa trực tiếp `/etc/sudoers`, chuẩn hiện nay là bỏ từng file nhỏ vào **`/etc/sudoers.d/`**:

```bash
# Ví dụ nội dung file /etc/sudoers.d/nginx-ops
alice ALL=(root) /usr/bin/systemctl restart nginx
```

### 4. Luôn kiểm tra cú pháp trước khi áp dụng

Một lỗi cú pháp trong sudoers có thể **khoá bạn ra khỏi quyền sudo** của cả máy. Luôn kiểm tra:

```bash
sudo visudo                      # mở sudoers với kiểm tra cú pháp khi lưu
sudo visudo -cf /duong/dan/file  # chỉ kiểm tra cú pháp một file, không mở editor
```

`-c` = check, `-f` = file. Nếu in `parsed OK` là hợp lệ.

### 5. Dấu hiệu cấu hình quá rộng (least privilege bị phá vỡ)

| Cấu hình | Vì sao nguy hiểm |
|----------|------------------|
| `user ALL=(ALL) NOPASSWD: ALL` | Toàn quyền root không cần mật khẩu — mất tài khoản là mất máy |
| Cho chạy **trình soạn thảo** dưới root (`vim`, `nano`...) | Từ editor có thể mở shell root |
| Cho chạy **trình xem file** dưới root (`less`, `more`, `man`) | Từ pager có thể thoát ra shell root |
| Cho chạy lệnh có thể **gọi lệnh khác** (`find`, `awk`, `tar --checkpoint`...) | Lạm dụng để chạy lệnh tuỳ ý dưới root |
| Dùng **ký tự đại diện** lỏng lẻo (`/bin/systemctl *`) | Mở rộng ngoài ý muốn |

Nguyên tắc *least privilege*: chỉ cấp **đúng lệnh cụ thể, đường dẫn tuyệt đối, tham số rõ ràng**, và tránh các binary có thể "thoát" ra shell. Tra **GTFOBins** để biết binary nào nguy hiểm khi chạy qua sudo.

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Tác dụng |
|---|---|
| `sudo <lệnh>` | Chạy lệnh với quyền root |
| `sudo -l` | Liệt kê quyền sudo của bạn |
| `sudo -i` / `sudo -s` | Mở shell root |
| `sudo -u bob <lệnh>` | Chạy với quyền user bob |
| `sudo visudo` | Sửa sudoers an toàn (kiểm cú pháp) |
| `sudo visudo -cf f` | Kiểm cú pháp một file sudoers |
| `getent group sudo` | Xem ai thuộc nhóm sudo |

## ⚠️ Lỗi hay gặp

- **Sửa `/etc/sudoers` bằng editor thường**: lỡ sai cú pháp là mất sudo toàn máy. Luôn dùng `visudo`.
- **Ghi lệnh không có đường dẫn tuyệt đối** trong sudoers: dễ bị qua mặt bằng lệnh trùng tên trong `$PATH`.
- **Dùng `NOPASSWD: ALL` cho tiện**: phá sạch mọi lớp bảo vệ.
- **Tưởng cho mỗi `less`/`vi` là vô hại**: đây chính là đường leo thang kinh điển.

## ✅ Tự kiểm tra nhanh

1. `sudo` hỏi mật khẩu của ai?
   <details><summary>Đáp án</summary>Của <b>chính bạn</b>, không phải của root. (Khác với <code>su</code>.)</details>
2. Lệnh nào cho biết bạn được chạy gì với quyền root?
   <details><summary>Đáp án</summary><code>sudo -l</code></details>
3. Vì sao cho phép chạy `less` dưới quyền root lại nguy hiểm?
   <details><summary>Đáp án</summary>Từ trong <code>less</code> có thể thoát ra một shell — và shell đó mang quyền root.</details>
4. Nên dùng gì để sửa file sudoers?
   <details><summary>Đáp án</summary><code>visudo</code> (hoặc <code>visudo -cf</code> để chỉ kiểm cú pháp), vì nó chặn lưu khi cú pháp sai.</details>

## 🔗 Tham khảo thêm

- 🎓 Slide Security+ ở trung tâm: Lesson 4 – Least Privilege & Separation of Duties, Privileged Access Management; Lesson 13 – Privilege Escalation
- LabEx: *User Account Management*
- GTFOBins: <https://gtfobins.github.io> (mục "Sudo")
- `man sudo`, `man sudoers`, `man visudo`

---

➡️ **Tiếp theo:** làm [KALI-LAB/c2-b4/lab.md](../../KALI-LAB/c2-b4/lab.md) (trên Kali: `cd ~/learn-linux/c2-b4`)
