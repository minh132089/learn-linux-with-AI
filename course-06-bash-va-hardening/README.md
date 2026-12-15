# Course 6 · Bash scripting & hardening

> Course thứ 6/7 của giáo trình **Linux cho Cybersecurity trên Kali**. ⏱ Tổng ~15,5 giờ · 6 bài + 1 bài kiểm tra tổng hợp · mỗi bài có lab tự chấm điểm.

## 🎯 Mục tiêu của course

Sau course này bạn sẽ:

- Viết được script Bash có tham số, điều kiện, vòng lặp, hàm và mã thoát rõ ràng.
- Tự động hoá việc kiểm tra cổng và gom kết quả thành báo cáo.
- Cấu hình SSH chỉ dùng khoá và hardening máy chủ SSH đúng cách, có kiểm tra trước khi áp dụng.
- Viết rule tường lửa iptables theo đúng thứ tự, lưu lại được, và đọc được kết quả quét khi có tường lửa.
- Phân biệt encoding, hash và mã hoá; mã hoá/giải mã file bằng `openssl enc` và `gpg`.
- Có trong tay **công cụ audit bảo mật của riêng bạn**, tổng hợp kiến thức cả 6 course.

## 📚 Danh sách bài

| # | Bài | Mã | Thời lượng | Độ khó | Cần sudo? |
|---|---|---|---|---|---|
| 1 | [Bash cơ bản: biến, điều kiện, tham số](bai-01-bash-co-ban/bai-hoc.md) | `c6-b1` | ~2 giờ | ★★☆☆☆ | Không |
| 2 | [Vòng lặp, hàm và tự động hoá recon](bai-02-vong-lap-ham-recon/bai-hoc.md) | `c6-b2` | ~2,5 giờ | ★★★☆☆ | Không |
| 3 | [SSH và xác thực bằng khoá](bai-03-ssh-xac-thuc-khoa/bai-hoc.md) | `c6-b3` | ~2 giờ | ★★★☆☆ | Có, khi chấm (`sshd -t`) |
| 4 | [Tường lửa với iptables](bai-04-tuong-lua/bai-hoc.md) | `c6-b4` | ~2 giờ | ★★★☆☆ | Có (mọi lệnh iptables) |
| 5 | [Mã hoá dữ liệu: encoding, openssl, gpg](bai-05-ma-hoa-du-lieu/bai-hoc.md) | `c6-b5` | ~2 giờ | ★★★☆☆ | Không |
| 6 | [Dự án cuối: script audit bảo mật](bai-06-du-an-script-audit/bai-hoc.md) | `c6-b6` | ~3 giờ | ★★★★☆ | Không |

Mỗi bài có 3 file:

- `bai-hoc.md` (trong thư mục bài này): lý thuyết, ví dụ, bảng lệnh, câu hỏi tự kiểm tra.
- `KALI-LAB/c6-bX/lab.md`: tình huống và nhiệm vụ thực hành, gợi ý mở dần.
- `KALI-LAB/c6-bX/lab.sh`: script dựng môi trường lab và chấm điểm. **Không cần mở file này.**

## ▶️ Cách bắt đầu

1. Học xong Course 1–5 trước, vì course này dùng lại kiến thức về quyền file, SUID, cổng mạng, cron và xử lý văn bản.
2. Với mỗi bài: đọc `bai-hoc.md` → mở `lab.md` → trong terminal Kali, vào thư mục lab của bài (ví dụ `cd ~/learn-linux/c6-b1`) và chạy:

```bash
bash lab.sh setup     # dựng môi trường tại ~/lab/c6-bX
bash lab.sh check     # chấm điểm, chạy lại bao nhiêu lần cũng được
bash lab.sh reset     # dọn dẹp khi xong
```

3. Ở course này bạn sẽ **viết script** nhiều. Hãy giữ lại các script hay vào một thư mục riêng (ví dụ `~/scripts/`) trước khi `reset`.
4. Lab 3 và 4 cần `sudo`. Lab luôn nói rõ vì sao cần, chỉ thay đổi những gì có nhãn của lab, và `reset` sẽ hoàn tác.

> ⚖️ Mọi lab chỉ chạy trên `127.0.0.1`, tức là chính máy của bạn. Chỉ quét, kiểm thử hay audit hệ thống của bạn hoặc hệ thống bạn được phép bằng văn bản.

📄 **Tra nhanh khi làm lab:** [CHEATSHEET.md](CHEATSHEET.md), bảng lệnh và cách ghép từng câu lệnh, kèm lỗi hay gặp.

## 🧪 Kiểm tra tổng hợp (`c6-kt`, ~2 giờ)

Học xong các bài trên thì làm bài kiểm tra tổng hợp trước khi đánh giá course:

1. Ôn nhanh: [kiem-tra-tong-hop/bai-hoc.md](kiem-tra-tong-hop/bai-hoc.md), bản đồ lệnh của cả course và câu hỏi tự kiểm tra.
2. Làm lab: [KALI-LAB/c6-kt/lab.md](../KALI-LAB/c6-kt/lab.md) (trên Kali: `cd ~/learn-linux/c6-kt && bash lab.sh setup`). Lần đầu đừng mở lại bài học.
3. Đạt từ **80%** là qua course. Mỗi câu ghi mã bài, câu nào ✗ thì ôn lại đúng bài đó rồi làm lại.

## 🎭 Tình huống (`c6-th`, ~1 giờ)

Qua bài kiểm tra rồi thì thử sức với 3 sự cố: [KALI-LAB/c6-th/lab.md](../KALI-LAB/c6-th/lab.md) (trên Kali: `cd ~/learn-linux/c6-th && bash lab.sh setup`). Đề chỉ kể triệu chứng, bạn tự tìm nguyên nhân và tự chọn lệnh. Đạt từ **80%**.

## ✅ Khi xong course

1. Mở `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx` và chắc chắn cả 6 dòng `c6-b1` … `c6-b6` đã điền đủ: trạng thái, điểm lab, độ khó, mức tự tin, giờ thực tế, chỗ vướng.
2. Mở Claude Code tại `D:\learn linux` và gõ:

```text
/danh-gia-course 6
```

AI sẽ đọc tiến độ, điểm lab và ghi chú của bạn, rồi đưa ra đánh giá: điểm mạnh, chỗ cần ôn lại, và cách học tiếp hiệu quả hơn.

## 🚀 Sau khoá này học gì tiếp

Bạn đã có nền Linux vững cho bảo mật. Bước tiếp theo nên đi sâu vào công cụ và tình huống thực tế. Gợi ý trên LabEx:

- **Nmap for Beginners**: quét mạng bài bản, nhận diện dịch vụ và phiên bản.
- **Wireshark for Beginners**: phân tích lưu lượng mạng, lọc và điều tra gói tin.
- **CTF for Beginners**: giải thử thách Capture The Flag, áp dụng tổng hợp mọi kỹ năng.
- **Linux Security for DevSecOps**: hardening dịch vụ thật, sudo, secrets, log, quyền truy cập.
- Thêm: *Kali Linux for Beginners*, *Hydra for Beginners*, *Metasploit for Beginners*, *Penetration Testing for Beginners*.

Gợi ý lộ trình: **Nmap → Wireshark → CTF for Beginners**, song song dùng `audit.sh` của bạn và `lynis` để tự hardening máy Kali.

---

⬅️ Quay lại [giáo trình tổng](../GIAO-TRINH.md)
