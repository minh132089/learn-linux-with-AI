# Lab c7-b3 · Để máy làm thay việc dò cổng

> 📖 Lý thuyết của bài: [bai-hoc.md](bai-hoc.md) · Làm trên **Kali** (khuyên dùng) hoặc Python 3 trên Windows, không cần Packet Tracer · Nộp bài vào `bai-lam/c7-b3/`

> **Tình huống:** Mỗi sáng anh Tuấn (trưởng IT của *Sao Mai*) mở từng router, gõ `show ip interface brief`, dò bằng mắt xem cổng nào chết. Sắp có thêm chi nhánh, việc này không làm tay được nữa. Anh giao bạn: làm quen với REST API và JSON, viết một script Python đọc output `show ip interface brief` và báo cổng có vấn đề, rồi đọc thử playbook Ansible mà một đối tác gửi để xem có gì đáng lo.

## Sơ đồ

```text
Kali ──HTTPS GET──► api.github.com (REST API công khai, không cần khoá)
 └── ~/lab-mang/c7-b3: r-hq.json, mau-ip-int-br.txt (cho sẵn) · kiem-tra-cong.py (bạn viết)
```

| Tài nguyên | URL / file | Dùng để |
|---|---|---|
| Repo Ansible | `https://api.github.com/repos/ansible/ansible` | GET thành công, đọc JSON |
| Repo không tồn tại | `https://api.github.com/repos/ansible/khong-co-repo-nay` | Thấy mã 404 |
| Tài khoản của tôi | `https://api.github.com/user` | Thấy mã 401 (chưa xác thực) |

## Chuẩn bị

Trên Kali: `mkdir -p ~/lab-mang/c7-b3 && cd ~/lab-mang/c7-b3`. Trên Windows: dùng `curl.exe` thay cho `curl` (trong PowerShell, `curl` là lệnh khác), `python` thay cho `python3`, `NUL` thay cho `/dev/null`. GitHub cho khách chưa đăng nhập khoảng 60 yêu cầu mỗi giờ: đừng gọi lặp liên tục.

## Nhiệm vụ

### Nhiệm vụ 1: GET đầu tiên, mã trạng thái và header

1. Lấy thông tin repo Ansible, lưu nguyên body vào `repo.json`; in đẹp bằng `python3 -m json.tool`, lưu 40 dòng đầu vào `repo-dep.txt`.
2. Viết **một dòng** `python3 -c "..."` in ra: `full_name`, `language`, `license.spdx_id`, `stargazers_count`. Lưu lệnh và kết quả vào `repo-truong.txt`.
3. `ma-trang-thai.txt`: mã HTTP của ba URL trong bảng (mỗi dòng: URL và mã). `header.txt`: chỉ header trả về của repo Ansible.

<details><summary>💡 Gợi ý</summary><code>python3 -c "import json; d = json.load(open('repo.json')); print(d['full_name'], d['license']['spdx_id'])"</code> rồi thêm hai trường còn lại. <code>license</code> là một object lồng bên trong. Mã trạng thái: lệnh ở mục 3 bài học; chỉ lấy header: <code>curl -sI</code>.</details>

### Nhiệm vụ 2: Đọc JSON của router

Một controller trả về dữ liệu của R-HQ như dưới. Lưu thành `r-hq.json` (copy nguyên văn), kiểm tra bằng `python3 -m json.tool r-hq.json`.

```json
{
  "device": {
    "hostname": "R-HQ",
    "reachable": true,
    "software": {"version": "15.1(4)M4", "uptime_days": 41},
    "interfaces": [
      {"name": "GigabitEthernet0/0", "ipv4": "10.10.10.1", "prefix": 24, "enabled": true, "oper_status": "up"},
      {"name": "GigabitEthernet0/1", "ipv4": "203.0.113.2", "prefix": 30, "enabled": true, "oper_status": "up"},
      {"name": "GigabitEthernet0/2", "ipv4": null, "prefix": null, "enabled": false, "oper_status": "down"},
      {"name": "Tunnel0", "ipv4": "10.255.255.1", "prefix": 30, "enabled": true, "oper_status": "down"}
    ],
    "ntp_servers": ["10.10.40.10"]
  }
}
```

Trả lời vào `json-doc.txt`, mỗi câu kèm lệnh Python một dòng bạn dùng để kiểm chứng:

1. Kiểu dữ liệu JSON của: `reachable`, `software`, `interfaces`, `prefix` của G0/2, `ntp_servers`.
2. Biểu thức Python lấy **IP của Tunnel0** và **phiên bản phần mềm**.
3. Cổng nào **được bật** (`enabled` là `true`) mà vẫn `down`? Vì sao đó là cổng cần xử lý trước, còn G0/2 thì không?

### Nhiệm vụ 3: Script dò cổng

Lưu file mẫu `mau-ip-int-br.txt`:

```text
R-HQ#show ip interface brief
Interface              IP-Address      OK? Method Status                Protocol
GigabitEthernet0/0     unassigned      YES unset  up                    up
GigabitEthernet0/0.10  10.10.10.1      YES manual up                    up
GigabitEthernet0/0.20  10.10.20.1      YES manual up                    up
GigabitEthernet0/0.30  10.10.30.1      YES manual administratively down down
GigabitEthernet0/1     203.0.113.2     YES manual up                    up
GigabitEthernet0/2     10.255.255.1    YES manual down                  down
Loopback0              10.10.255.1     YES manual up                    up
Tunnel0                10.255.255.5    YES manual up                    down
```

Hoàn thành 4 chỗ `TODO` trong khung `kiem-tra-cong.py`:

```python
#!/usr/bin/env python3
"""kiem-tra-cong.py: doc output 'show ip interface brief', in cac cong khong up/up."""
import json
import sys

def doc_file(ten_file):
    """Tra ve list cac dict co khoa: name, ip, status, protocol."""
    ds = []
    with open(ten_file, encoding="utf-8") as f:
        for dong in f:
            cot = dong.split()
            # TODO 1: bo qua dong khong phai dong cong (dong lenh, dong tieu de, dong trong)
            # TODO 2: them vao ds mot dict {"name": ..., "ip": ..., "status": ..., "protocol": ...}
    return ds

def main():
    ds = doc_file(sys.argv[1])
    loi = []  # TODO 3: chi giu cac cong co status hoac protocol khac "up"
    for c in loi:
        print(f'{c["name"]:<24}{c["status"]}/{c["protocol"]}')
    print(f"Tong: {len(loi)} cong co van de / {len(ds)} cong")
    # TODO 4: ghi list loi ra file cong-loi.json (json.dump, indent=2)

main()
```

Chạy `python3 kiem-tra-cong.py mau-ip-int-br.txt > ket-qua-script.txt`. Sau đó chạy với một file `show ip interface brief` thật bạn đã nộp ở lab trước (ví dụ `bai-lam/c7-b2/tunnel-HQ.txt`), **nối** kết quả vào cuối `ket-qua-script.txt`, kèm một dòng ghi tên file đã dùng.

<details><summary>💡 Gợi ý 1</summary>Dòng cổng thật luôn có cột thứ 3 (<code>cot[2]</code>) là <code>YES</code> hoặc <code>NO</code> và có ít nhất 6 cột. Dòng tiêu đề có cột thứ 3 là <code>OK?</code>.</details>
<details><summary>💡 Gợi ý 2</summary>Status có thể là hai từ: lấy <code>cot[0]</code>, <code>cot[1]</code>, <code>cot[-1]</code>, và <code>" ".join(cot[4:-1])</code> (mục 8 bài học). TODO 3 viết được bằng list comprehension: <code>[c for c in ds if ...]</code>.</details>

### Nhiệm vụ 4: JSON hỏng

Đồng nghiệp gửi file `sw-hq.json` dưới đây, controller từ chối nhận. Lưu nguyên văn, chạy `python3 -m json.tool sw-hq.json`, lưu thông báo lỗi vào `json-loi.txt` (`2>&1`). Sửa **mọi** lỗi, chạy lại tới khi in đẹp được, nối kết quả vào cuối file.

```text
{
  'hostname': "SW-HQ",
  "vlans": [10, 20, 30,],
  "mgmt_ip": "10.10.99.2"
}
```

### Nhiệm vụ 5: Đọc playbook của đối tác

```yaml
- name: Chuan hoa bao mat router Sao Mai
  hosts: routers
  gather_facts: false
  vars:
    ansible_user: admin
    ansible_password: SaoMai@123
  tasks:
    - name: Tat dich vu khong can
      cisco.ios.ios_config:
        lines: [no ip http server, no cdp run]
    - name: Dat NTP va Syslog
      cisco.ios.ios_config:
        lines: [ntp server 10.10.40.10, logging host 10.10.40.10]
    - name: Kiem tra
      cisco.ios.ios_command:
        commands: show running-config | include ntp|logging
      register: kq
```

Trả lời vào `playbook.md`: (a) chạy trên những máy nào, lấy danh sách ở đâu; (b) có mấy task, task nào **thay đổi** cấu hình, `register: kq` để làm gì; (c) chạy playbook lần thứ hai thì hai task đầu báo gì, vì sao (idempotent); (d) chỉ ra **lỗi bảo mật** trong playbook và cách sửa; (e) `no cdp run` có lợi gì cho bảo mật (c5-b6), cần cân nhắc gì trước khi tắt?

### Nhiệm vụ 6: Trả lời câu hỏi

Tạo `bai-lam/c7-b3/cau-hoi.md`:

1. Script của bạn đọc **output chữ**. Nếu R-HQ có RESTCONF trả JSON như nhiệm vụ 2, script sẽ đơn giản hơn ở đâu, bền hơn ở đâu?
2. Gán đúng plane (data / control / management) cho: OSPF, chuyển khung theo bảng MAC, SNMP, STP, REST API của router.
3. Một ứng dụng gọi controller để tạo VLAN 40, sau đó đọc lại danh sách VLAN, cuối cùng xoá VLAN 40. Ghi ba phương thức HTTP và mã trạng thái thường thấy của mỗi bước. Đây là northbound hay southbound API?
4. Theo `ma-trang-thai.txt`, giải thích từng mã bạn nhận được. Ansible và Terraform: mỗi công cụ hợp nhất với việc gì ở Sao Mai (gợi ý: router tại chỗ, mạng trên cloud ở c7-b2)?

## 🏆 Thử thách thêm (không chấm điểm)

1. Cài `jq` (`sudo apt install jq`), làm lại nhiệm vụ 1.2 bằng `jq -r '.full_name, .license.spdx_id' repo.json`. Sửa script nhận **nhiều file** một lúc (`sys.argv[1:]`) và in tên router trước mỗi nhóm cổng lỗi (lấy từ dòng `R-HQ#show ...`).

## 📤 Nộp bài

Trong `bai-lam/c7-b3/`:

| File | Nội dung |
|---|---|
| `repo.json`, `repo-dep.txt`, `repo-truong.txt`, `ma-trang-thai.txt`, `header.txt` | GET repo Ansible, các trường rút ra, ba mã trạng thái, header |
| `r-hq.json`, `json-doc.txt` | JSON của R-HQ và câu trả lời |
| `kiem-tra-cong.py`, `ket-qua-script.txt`, `cong-loi.json` | Script và kết quả |
| `json-loi.txt`, `playbook.md` | JSON hỏng và đã sửa; đọc hiểu playbook |
| `cau-hoi.md` | Trả lời 4 câu hỏi |

## ✅ Tiêu chí chấm

| # | Tiêu chí | Bằng chứng | Điểm |
|---|---|---|---|
| 1 | JSON in đẹp; một dòng Python in ra `ansible/ansible`, `Python`, `GPL-3.0` và số sao | `repo-dep.txt`, `repo-truong.txt` | 10 |
| 2 | Đúng `200`, `404`, `401` cho ba URL; header có `content-type: application/json` và `x-ratelimit-limit` | `ma-trang-thai.txt`, `header.txt` | 10 |
| 3 | Kiểu: boolean, object, array, null, array; biểu thức đúng (ví dụ `d["device"]["interfaces"][3]["ipv4"]`, `d["device"]["software"]["version"]`) có kết quả; Tunnel0 bật mà down nên là sự cố, G0/2 tắt chủ động | `json-doc.txt` | 15 |
| 4 | Đủ 4 TODO: bỏ dòng tiêu đề/dòng lệnh bằng điều kiện có nghĩa, ghép status hai từ đúng, lọc cổng không `up/up`, ghi `cong-loi.json` | `kiem-tra-cong.py` | 15 |
| 5 | Với file mẫu in đúng 3 cổng `GigabitEthernet0/0.30` (administratively down/down), `GigabitEthernet0/2` (down/down), `Tunnel0` (up/down) và `Tong: 3 cong co van de / 8 cong`; có lần chạy với file thật, ghi tên file | `ket-qua-script.txt` | 10 |
| 6 | `cong-loi.json` là JSON hợp lệ, có 3 object với đủ 4 khoá | `cong-loi.json` | 5 |
| 7 | Có thông báo lỗi của `json.tool`; bản sửa dùng nháy kép cho `hostname`, bỏ dấu phẩy sau `30`, và in đẹp được | `json-loi.txt` | 10 |
| 8 | (a) nhóm `routers` trong inventory; (b) 3 task, 2 task đầu đổi cấu hình, `register` lưu output vào biến `kq`; (c) lần 2 báo `ok` không đổi vì cấu hình đã đúng; (d) mật khẩu chữ rõ trong playbook, dùng `ansible-vault` hoặc biến môi trường; (e) giảm lộ thông tin thiết bị, nhưng công cụ quản trị/điện thoại IP có thể cần CDP, nên tắt trên cổng hướng ra ngoài trước | `playbook.md` | 10 |
| 9 | Câu 1–4: JSON không phải tách cột, không vỡ khi định dạng output đổi; OSPF/STP control, chuyển khung data, SNMP/REST management; POST 201, GET 200, DELETE 204 (hoặc 200), northbound; giải thích đúng 200/404/401; Ansible cho cấu hình router/switch, Terraform cho hạ tầng cloud (VPC, security group) | `cau-hoi.md` | 15 |
| | **Tổng** | | **100** |

## Sau khi xong

Trả lời Antigravity độ khó, mức tự tin, giờ học và chỗ vướng. Nếu Python còn lạ, ghi rõ chỗ vướng (list, dict, vòng `for`...): đó là phần nên học thêm nếu bạn muốn đi hướng tự động hoá.
