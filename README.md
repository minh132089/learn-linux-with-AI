# Học Linux cho Cybersecurity trên Kali

Bộ giáo trình tự học: **7 course · 40 bài · 54 lab tự chấm điểm**, mỗi course kết thúc bằng một **bài lab kiểm tra tổng hợp** (`cN-kt`), có file Excel theo dõi tiến độ và AI đánh giá sau mỗi course.

👉 Xem toàn bộ lộ trình: [GIAO-TRINH.md](GIAO-TRINH.md)

🌐 **Muốn học mạng máy tính (CCNA, Packet Tracer)?** Xem nhánh [`networking`](#-học-mạng-máy-tính-nhánh-networking).

💡 **Khuyến khích:** học cùng [Gemini Antigravity](#-khuyến-khích-học-cùng-gemini-antigravity) để có người kèm ngay bên cạnh khi làm lab.

## 🐧 Chỉ muốn học Linux, không học cybersecurity?

Repo có ba nhánh:

| Nhánh | Nội dung |
|---|---|
| [`main`](https://github.com/minh132089/learn-linux-with-AI/tree/main) (đang xem) | Linux **kèm** cybersecurity: 40 bài |
| [`linux-only`](https://github.com/minh132089/learn-linux-with-AI/tree/linux-only) | **Chỉ học Linux**: 28 bài |
| [`networking`](https://github.com/minh132089/learn-linux-with-AI/tree/networking) | **Học mạng** cho cybersecurity và CCNA, lab Cisco Packet Tracer: giáo trình riêng, xem mục dưới |

```bash
git clone -b linux-only https://github.com/minh132089/learn-linux-with-AI.git ~/learn-linux-with-AI
```

Nhánh `linux-only` đã bỏ sẵn các bài không cần. Danh sách 28 bài đó (khoảng 50 giờ):

| Course | Nên học | Bỏ qua |
|---|---|---|
| 1. Nền tảng & Terminal | `c1-b1` → `c1-b6` (cả 6 bài) | — |
| 2. Người dùng & quyền | `c2-b1`, `c2-b2`, `c2-b3`, `c2-b4`, `c2-b6` | `c2-b5` (hash, dò mật khẩu) |
| 3. Xử lý văn bản | `c3-b1` → `c3-b4` | `c3-b5` (điều tra tấn công) |
| 4. Tiến trình & dịch vụ | `c4-b1` → `c4-b6` (cả 6 bài) | — |
| 5. Mạng | `c5-b1`, `c5-b2`, `c5-b3` | `c5-b4`, `c5-b5` (netcat, nmap, tcpdump) |
| 6. Bash | `c6-b1` → `c6-b4` | `c6-b5`, `c6-b6` (mã hoá, audit bảo mật) |
| 7. Phòng thủ theo Security+ | — | Cả course |

Lưu ý khi đi theo lộ trình này:

- Trong bài học, bạn có thể lướt qua mục *Vì sao quan trọng với cybersecurity* và dòng *Slide Security+*.
- Một số lab vẫn dùng ví dụ mang màu bảo mật, nhưng kỹ năng được chấm là kỹ năng Linux.
- Lab được viết và chấm cho **Kali**. Chưa thử trên bản Linux khác.

## 🌐 Học mạng máy tính (nhánh `networking`)

Nhánh [`networking`](https://github.com/minh132089/learn-linux-with-AI/tree/networking) là một giáo trình **độc lập**, không cần học Linux trước: 7 course, 39 bài + 7 bài kiểm tra, bám đề thi **CCNA 200-301** và thêm một course dùng Kali cho bảo mật mạng (tcpdump, Wireshark, nmap, nftables). Lab làm trong **Cisco Packet Tracer** trên Windows; bạn lưu ảnh chụp và output lệnh, rồi nhờ AI (Antigravity) chấm theo bảng tiêu chí trong mỗi lab.

```powershell
git clone -b networking https://github.com/minh132089/learn-linux-with-AI.git learn-networking
```

## Cấu trúc thư mục

```text
learn linux/
├── README.md                 ← bạn đang đọc
├── GIAO-TRINH.md             ← lộ trình 7 course, 40 bài + 7 bài kiểm tra
├── DOI-CHIEU-SECURITY-PLUS.md ← đối chiếu với slide Security+ ở trung tâm
├── THAM-KHAO-LABEX.md        ← đối chiếu với LabEx, lab nào nên luyện thêm
├── 00-QUAN-LY-TIEN-DO/       ← QUẢN LÝ TIẾN ĐỘ
│   ├── Tien-do-hoc-Linux.xlsx    tick bài đã xong, điểm lab, chỗ vướng
│   ├── danh-gia-ai/              AI đánh giá sau mỗi course
│   └── cong-cu/                  script đọc/ghi Excel (AI dùng)
├── course-01-nen-tang-kali/  ← LÝ THUYẾT: mỗi bài một file bai-hoc.md,
│                                kiem-tra-tong-hop/ là trang ôn tập cuối course
├── course-02-...  →  course-07-...
└── KALI-LAB/                 ← THỰC HÀNH: chép nguyên thư mục này vào Kali
    ├── cai-dat.sh
    ├── lib/
    ├── c1-b1/ ... c7-b6/         mỗi bài: lab.md (đề) + lab.sh (chấm điểm)
    ├── c1-kt/ ... c7-kt/         bài kiểm tra tổng hợp cuối mỗi course
    └── c1-th/ ... c7-th/         bài tình huống: 3 sự cố, tự tìm nguyên nhân
```

Lý thuyết đọc ở đâu cũng được. Lab thì **chạy trên Kali**.

> Trên GitHub không có thư mục `00-QUAN-LY-TIEN-DO`. Đó là tiến độ học cá nhân (file Excel, đánh giá của AI), chỉ nằm trên máy của người học.

## Bắt đầu

**1. Đưa phần thực hành vào Kali** (làm một lần)

Cách nhanh nhất là tải thẳng từ GitHub trên Kali:

```bash
git clone https://github.com/minh132089/learn-linux-with-AI.git ~/learn-linux-with-AI
bash ~/learn-linux-with-AI/KALI-LAB/cai-dat.sh
```

Các cách khác (thư mục chia sẻ, USB, nhờ AI chép giúp) có trong [KALI-LAB/README.md](KALI-LAB/README.md). Lab được cài vào `~/learn-linux`.

**2. Mỗi bài học làm theo vòng này**

1. Đọc `course-0x-.../bai-0y-.../bai-hoc.md`, gõ thử các lệnh ví dụ trên Kali.
2. Trên Kali: `cd ~/learn-linux/c1-b1 && bash lab.sh setup`, rồi làm theo `lab.md`.
3. Chấm điểm: `bash lab.sh check`. Sai chỗ nào thì đọc gợi ý, sửa, chấm lại.
4. Mở `00-QUAN-LY-TIEN-DO/Tien-do-hoc-Linux.xlsx`, chọn **✅ Xong** và điền điểm, độ khó, mức tự tin, chỗ vướng.

**3. Xong mỗi course: nhờ AI đánh giá**

Mở Claude Code tại thư mục này và gõ `/danh-gia-course 1`. AI đọc file Excel, viết nhận xét chỗ mạnh, chỗ yếu, kế hoạch ôn 7 ngày, rồi đề xuất chỉnh course tiếp theo cho hợp với bạn. Chi tiết (trên máy có thư mục tiến độ): `00-QUAN-LY-TIEN-DO/danh-gia-ai/README.md`

## 🤖 Khuyến khích: học cùng Gemini Antigravity

Bạn nên dùng [Gemini Antigravity](https://antigravity.google) làm người kèm khi học. Cài trên Kali, mở thư mục `~/learn-linux`, rồi dán lời nhắc có sẵn trong [KALI-LAB/PROMPT-ANTIGRAVITY.md](KALI-LAB/PROMPT-ANTIGRAVITY.md):

- **Kèm học (nên dùng):** bạn tự gõ lệnh, AI giải thích và gợi ý từng bước.
- **Làm mẫu:** chỉ dùng khi đã cố mà vẫn chưa hiểu, sau đó tự làm lại không nhìn lời giải.

AI là để giúp bạn hiểu, không phải để làm hộ. Đừng cho AI chạy lệnh `sudo` hay lệnh bạn chưa hiểu mà không đọc kỹ trước.

## Khi bị kẹt

Hỏi Claude Code ngay trong thư mục này, ví dụ: *"mình kẹt nhiệm vụ 3 bài c2-b3, gợi ý thôi đừng cho đáp án"*. AI đã được dặn (trong `CLAUDE.md`) là gợi ý từng bước trước khi đưa đáp án.

## ⚖️ Nguyên tắc

Mọi lab chỉ chạy trên máy Kali của bạn và địa chỉ `127.0.0.1`. Quét, dò mật khẩu hay tấn công hệ thống bạn không sở hữu hoặc không được phép bằng văn bản là **vi phạm pháp luật**. Muốn luyện trên mục tiêu thật, hãy dùng các nền tảng hợp pháp như LabEx, TryHackMe, Hack The Box.
