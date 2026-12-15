# KALI-LAB: phần thực hành, chép nguyên thư mục này vào Kali

Thư mục này chứa **mọi thứ cần chạy trên Kali**: 40 lab (đề `lab.md` + script chấm điểm `lab.sh`), 7 lab kiểm tra tổng hợp cuối course (`c1-kt` … `c7-kt`, đạt từ 80% là qua), 7 bài tình huống (`c1-th` … `c7-th`), thư viện dùng chung `lib/` và script cài đặt `cai-dat.sh`. Phần lý thuyết (`bai-hoc.md`) vẫn ở các thư mục `course-0x` bên ngoài, đọc trên máy nào cũng được.

```text
KALI-LAB/
├── cai-dat.sh        chạy một lần trên Kali
├── lib/              thư viện chấm điểm (không cần sửa)
├── c1-b1/            lab.md (đề) + lab.sh (setup / check / reset)
├── ...
└── c7-b6/
```

## Cách 0: Tải từ GitHub (nhanh nhất)

Trên Kali:

```bash
git clone https://github.com/minh132089/learn-linux-with-AI.git ~/learn-linux-with-AI
bash ~/learn-linux-with-AI/KALI-LAB/cai-dat.sh
```

Khi giáo trình có bản mới: `cd ~/learn-linux-with-AI && git pull`, rồi chạy lại `cai-dat.sh`. Bài làm của bạn nằm ở `~/lab` nên không bị mất.

## Cách 1: Nhờ AI chép giúp

Copy đoạn dưới gửi cho AI đang chạy trên máy Kali của bạn (ví dụ Claude Code cài trên Kali). Sửa dòng "Nguồn" cho đúng cách bạn đưa file vào máy.

```text
Hãy cài bộ lab học Linux cho tôi trên máy Kali này.
Nguồn: thư mục KALI-LAB nằm ở <ví dụ: /media/sf_learn_linux/KALI-LAB, hoặc file ~/Downloads/KALI-LAB.zip>.

1. Chép thư mục KALI-LAB (nếu là file zip thì giải nén trước) vào ~/learn-linux, giữ nguyên cấu trúc bên trong.
2. Chạy bằng user thường, không dùng sudo:  bash ~/learn-linux/cai-dat.sh
3. Nếu script báo thiếu gói, hỏi tôi trước rồi mới chạy lệnh sudo apt install mà nó gợi ý.
4. KHÔNG chạy "bash lab.sh setup" hay "bash lab.sh check" giúp tôi, tôi tự làm để học.
5. Báo lại: thư mục đã cài, gói còn thiếu (nếu có), và lệnh để bắt đầu bài c1-b1.
```

## Cách 2: Tự chép

Chọn cách hợp với máy của bạn, rồi chạy `bash ~/learn-linux/cai-dat.sh`.

| Kali chạy ở đâu | Cách chép |
|---|---|
| **VirtualBox** | Bật *Shared Folder* trỏ tới `D:\learn linux`, tick *Auto-mount*. Trong Kali: `sudo usermod -aG vboxsf $USER`, đăng xuất rồi vào lại, sau đó `cp -r /media/sf_learn_linux/KALI-LAB ~/learn-linux` (tên thư mục chia sẻ có thể khác, chạy `ls /media/` để xem) |
| **VMware** | Bật *Shared Folders* trỏ tới `D:\learn linux`. Trong Kali: `cp -r "/mnt/hgfs/learn linux/KALI-LAB" ~/learn-linux` |
| **Máy riêng / qua mạng** | Trên Kali bật SSH: `sudo systemctl start ssh`. Trên Windows (PowerShell): `scp -r "D:\learn linux\KALI-LAB" kali@<IP-Kali>:~/learn-linux` |
| **USB / tải file** | Chép file `KALI-LAB.zip` (nằm cạnh thư mục này) vào Kali, rồi `unzip KALI-LAB.zip -d ~ && mv ~/KALI-LAB ~/learn-linux` |

> Nếu `~/learn-linux` đã có từ trước (cập nhật bản mới), chép đè lên rồi chạy lại `cai-dat.sh`. Bài làm của bạn nằm ở `~/lab` nên không bị mất.

## Làm một lab

```bash
cd ~/learn-linux/c1-b1
less lab.md          # đọc đề, bấm q để thoát (hoặc mở lab.md bằng trình soạn thảo)
bash lab.sh setup    # tạo môi trường tại ~/lab/c1-b1
# ... làm nhiệm vụ, ghi câu trả lời vào ~/lab/c1-b1/answers/ ...
bash lab.sh check    # chấm điểm, chấm lại bao nhiêu lần cũng được
bash lab.sh reset    # dọn sạch khi xong
```

- Chạy `lab.sh` bằng **user thường**. Bước nào cần quyền root, script sẽ tự hỏi mật khẩu sudo và nói rõ lý do.
- Một số lab chạy dịch vụ giả lập trên `127.0.0.1` hoặc sửa tạm cấu hình hệ thống (user, crontab, tường lửa, `/etc/hosts`). `bash lab.sh reset` hoàn tác tất cả, nên **luôn reset khi học xong một bài**.

## Đưa kết quả về máy Windows (tuỳ chọn)

Mỗi lần `check`, điểm được ghi vào `~/lab/ket-qua-lab.csv`. Nếu muốn AI thấy bạn đã chấm bao nhiêu lần khi đánh giá course, chép file này về `D:\learn linux\00-QUAN-LY-TIEN-DO\`. Không chép cũng được, chỉ cần tự điền điểm vào Excel.
