# Học mạng máy tính cho Cybersecurity & CCNA

Bộ giáo trình tự học (nhánh `networking`): **7 course · 39 bài + 7 bài kiểm tra tổng hợp**, lab làm trong **Cisco Packet Tracer** (kèm lệnh mạng trên **Kali**), AI chấm lab theo bảng tiêu chí, có file Excel theo dõi tiến độ và AI đánh giá sau mỗi course.

👉 Xem toàn bộ lộ trình: [GIAO-TRINH.md](GIAO-TRINH.md)

> 📝 Đã có **Course 1**. Các course sau đang soạn.

## Các nhánh của repo

| Nhánh | Nội dung |
|---|---|
| [`main`](https://github.com/minh132089/learn-linux-with-AI/tree/main) | Linux **kèm** cybersecurity trên Kali: 40 bài |
| [`linux-only`](https://github.com/minh132089/learn-linux-with-AI/tree/linux-only) | **Chỉ học Linux**: 28 bài |
| [`networking`](https://github.com/minh132089/learn-linux-with-AI/tree/networking) (đang xem) | **Học mạng** cho cybersecurity và CCNA, lab Packet Tracer: giáo trình độc lập, không cần học Linux trước |

```powershell
git clone -b networking https://github.com/minh132089/learn-linux-with-AI.git learn-networking
```

## Cần chuẩn bị

| Công cụ | Dùng cho | Ghi chú |
|---|---|---|
| **Cisco Packet Tracer** (Windows) | Hầu hết các lab | Miễn phí, cần tài khoản Cisco NetAcad. Cách cài ở [bài c1-b1](course-01-nen-tang-mang/bai-01-mang-va-packet-tracer/bai-hoc.md) |
| **Kali Linux** (máy ảo hoặc máy riêng) | Vài phần lab Course 1, cả Course 6 | Course 1 chỉ cần gõ vài lệnh `ip`, `ping` |
| **Antigravity** (hoặc Claude Code) | Chấm lab, kèm học | Xem [PROMPT-ANTIGRAVITY.md](PROMPT-ANTIGRAVITY.md) |
| Python 3 + `openpyxl` | Công cụ Excel tiến độ | `pip install openpyxl` |

## Cấu trúc thư mục

```text
learn-networking/
├── README.md                 ← bạn đang đọc
├── GIAO-TRINH.md             ← lộ trình 7 course
├── THAM-KHAO-LABEX.md        ← lab LabEx nên luyện thêm cho từng bài
├── PROMPT-ANTIGRAVITY.md     ← lời nhắc để AI chấm lab và cập nhật tiến độ
├── course-01-nen-tang-mang/
│   ├── README.md
│   ├── bai-01-.../bai-hoc.md   ← lý thuyết
│   ├── bai-01-.../lab.md       ← đề lab + tiêu chí chấm
│   └── kiem-tra-tong-hop/      ← ôn tập + bài kiểm tra cuối course
├── bai-lam/                  ← BÀI LÀM của bạn: file .pkt, ảnh chụp, output (không lên GitHub)
└── 00-QUAN-LY-TIEN-DO/       ← Excel tiến độ, đánh giá AI (chỉ có trên máy bạn)
```

> Trên GitHub không có thư mục `00-QUAN-LY-TIEN-DO` và bài làm trong `bai-lam/`. Đó là dữ liệu học cá nhân, chỉ nằm trên máy của người học.

## Mỗi bài học làm theo vòng này

1. Đọc `bai-hoc.md`, mở Packet Tracer làm theo các ví dụ.
2. Làm `lab.md`: dựng mạng theo sơ đồ, làm từng nhiệm vụ. Kẹt thì mở **💡 Gợi ý** từng nấc.
3. Lưu bằng chứng vào `bai-lam/<mã bài>/` theo mục **📤 Nộp bài** (ảnh chụp, output lệnh `show`, `cau-hoi.md`, file `.pkt`).
4. Mở Antigravity tại thư mục giáo trình, dán **Lời nhắc 1** trong [PROMPT-ANTIGRAVITY.md](PROMPT-ANTIGRAVITY.md). AI chấm theo bảng **✅ Tiêu chí chấm**, ghi điểm và tích bài vào Excel. Chưa đạt thì sửa và nhờ chấm lại.
5. Trả lời AI ba số tự đánh giá: độ khó, mức tự tin, giờ học, và chỗ vướng.

Xong mỗi course: làm bài 🧪 kiểm tra tổng hợp (đạt từ 80%), rồi mở Claude Code tại thư mục này, gõ `/danh-gia-course 1` để AI đánh giá và đề xuất chỉnh course sau cho hợp với bạn.

## Khi bị kẹt

Hỏi AI ngay trong thư mục này, ví dụ: *"mình kẹt nhiệm vụ 3 bài c1-b5, ping khác mạng không được, gợi ý thôi đừng cho đáp án"*, kèm output `show ip interface brief` hoặc ảnh chụp. AI đã được dặn (trong `CLAUDE.md`) là gợi ý trước khi đưa đáp án.

## ⚖️ Nguyên tắc

Lab chạy trong Packet Tracer (mạng giả lập) và trên máy của bạn. Quét, nghe lén hay giả mạo trên mạng không phải của mình, kể cả mạng công ty hay quán cà phê, là **vi phạm pháp luật**. Muốn luyện tấn công thật, hãy dùng nền tảng hợp pháp như LabEx, TryHackMe, Hack The Box.
