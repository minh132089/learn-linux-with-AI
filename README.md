# Học Linux trên Kali

Bộ giáo trình tự học Linux: **6 course · 28 bài · 40 lab tự chấm điểm**, mỗi course kết thúc bằng một **bài lab kiểm tra tổng hợp** (`cN-kt`), khoảng **62 giờ**.

> 🌿 Bạn đang ở nhánh **`linux-only`** (chỉ học Linux). Muốn học thêm cybersecurity (40 bài), xem nhánh [`main`](https://github.com/minh132089/learn-linux-with-AI/tree/main).

👉 Xem toàn bộ lộ trình: [GIAO-TRINH.md](GIAO-TRINH.md)

💡 **Khuyến khích:** học cùng [Gemini Antigravity](#-khuyến-khích-học-cùng-gemini-antigravity) để có người kèm ngay bên cạnh khi làm lab.

## Cấu trúc thư mục

```text
├── GIAO-TRINH.md             lộ trình 6 course, 28 bài + 6 bài kiểm tra
├── course-01-... → course-06-...   LÝ THUYẾT: mỗi bài một file bai-hoc.md
└── KALI-LAB/                 THỰC HÀNH
    ├── cai-dat.sh
    ├── lib/
    ├── c1-b1/ ... c6-b4/     mỗi bài: lab.md (đề) + lab.sh (chấm điểm)
    ├── c1-kt/ ... c6-kt/     bài kiểm tra tổng hợp cuối mỗi course (đạt từ 80% là qua)
    └── c1-th/ ... c6-th/     bài tình huống: 3 sự cố, tự tìm nguyên nhân
```

Mã bài giữ nguyên như nhánh `main`, nên có chỗ nhảy số (ví dụ không có `c2-b5`).

## Bắt đầu

Trên Kali:

```bash
git clone -b linux-only https://github.com/minh132089/learn-linux-with-AI.git ~/learn-linux-with-AI
bash ~/learn-linux-with-AI/KALI-LAB/cai-dat.sh
```

Mỗi bài học làm theo vòng này:

1. Đọc `course-0x-.../bai-0y-.../bai-hoc.md`, gõ thử các lệnh ví dụ.
2. `cd ~/learn-linux/c1-b1 && bash lab.sh setup`, rồi làm theo `lab.md`.
3. Chấm điểm: `bash lab.sh check`. Sai chỗ nào thì đọc gợi ý, sửa, chấm lại.
4. Dọn dẹp: `bash lab.sh reset`.

Học xong mọi bài của một course thì làm bài **🧪 kiểm tra tổng hợp** `cN-kt` (ôn trước ở `kiem-tra-tong-hop/bai-hoc.md` trong thư mục course).

Lab được viết và chấm cho **Kali**. Chưa thử trên bản Linux khác.

## 🤖 Khuyến khích: học cùng Gemini Antigravity

Bạn nên dùng [Gemini Antigravity](https://antigravity.google) làm người kèm khi học. Cài trên Kali, mở thư mục `~/learn-linux`, rồi dán lời nhắc có sẵn trong [KALI-LAB/PROMPT-ANTIGRAVITY.md](KALI-LAB/PROMPT-ANTIGRAVITY.md):

- **Kèm học (nên dùng):** bạn tự gõ lệnh, AI giải thích và gợi ý từng bước.
- **Làm mẫu:** chỉ dùng khi đã cố mà vẫn chưa hiểu, sau đó tự làm lại không nhìn lời giải.

AI là để giúp bạn hiểu, không phải để làm hộ. Đừng cho AI chạy lệnh `sudo` hay lệnh bạn chưa hiểu mà không đọc kỹ trước.
