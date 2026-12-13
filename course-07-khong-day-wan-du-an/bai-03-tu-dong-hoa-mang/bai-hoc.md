# Bài 3 · Tự động hoá mạng

> **Course 7: Không dây, WAN, tự động hoá & dự án** · Mã bài: `c7-b3` · ⏱ ~2 giờ · Độ khó: ★★★☆☆

## 🎯 Mục tiêu

Sau bài này bạn sẽ:

- Giải thích vì sao cần **tự động hoá** mạng, và mạng truyền thống khác mạng có **controller** (SDN) ở đâu.
- Phân biệt **data plane**, **control plane**, **management plane**; **northbound API** và **southbound API**; overlay, underlay, fabric.
- Mô tả **REST API**: phương thức HTTP, CRUD, mã trạng thái, xác thực, dữ liệu JSON.
- Đọc hiểu dữ liệu **JSON** và **YAML**, viết script **Python** nhỏ đọc output của thiết bị.
- Nhận ra Ansible, Terraform, Puppet, Chef làm gì, đọc hiểu một **playbook Ansible**.

## 🛡️ Vì sao quan trọng với cybersecurity và CCNA

Một công ty có 300 switch thì không ai gõ tay `no ip http server` trên từng cái được. Tự động hoá giúp cấu hình **đồng nhất** (không có thiết bị "quên" bản vá bảo mật), kiểm tra **liên tục** (script so cấu hình thật với chuẩn mỗi đêm), và phản ứng **nhanh** (khoá một cổng ngay khi SOC báo). Nhưng API và script cũng là bề mặt tấn công mới: token API rò rỉ trên GitHub, mật khẩu thiết bị viết thẳng trong playbook là lỗi rất thường gặp. Người làm bảo mật phải đọc được những thứ này.

- CCNA mục 6.1–6.7 (bản 1.1): tác động của tự động hoá; mạng truyền thống và mạng dùng controller; kiến trúc SDN (overlay, underlay, fabric; tách control/data plane; northbound/southbound API); AI và học máy trong vận hành mạng; đặc điểm REST API (xác thực, CRUD, HTTP verbs, mã hoá dữ liệu); công cụ quản lý cấu hình như Ansible, Terraform; nhận diện thành phần dữ liệu JSON.

## 📘 Lý thuyết

### 1. Ba "mặt phẳng" của một thiết bị mạng

| Plane | Làm gì | Ví dụ |
|---|---|---|
| **Data plane** | Chuyển gói thật: tra bảng, gửi ra cổng | Switch chuyển khung theo bảng MAC, router chuyển gói theo bảng định tuyến |
| **Control plane** | **Quyết định** và xây các bảng | OSPF, STP, ARP |
| **Management plane** | Cho người/phần mềm **quản trị** thiết bị | SSH, SNMP, Syslog, NTP, API |

Mạng truyền thống: mỗi thiết bị tự chạy control plane, người quản trị SSH vào **từng máy**.

### 2. SDN và controller

**SDN** (Software-Defined Networking) gom phần "nghĩ" về một **controller** trung tâm: người quản trị (hoặc ứng dụng) nói với controller "mình muốn gì", controller tự đẩy cấu hình xuống mọi thiết bị.

```text
   Ứng dụng, script, giao diện web
              │   Northbound API (thường là REST + JSON)
        [ Controller ]  ví dụ Cisco Catalyst Center (DNA Center)
              │   Southbound API (NETCONF, RESTCONF, OpenFlow, SSH/CLI, SNMP)
   ┌──────────┼──────────┐
 Switch     Switch     Router
```

**Underlay** là mạng vật lý thật (dây, IP, định tuyến giữa thiết bị); **overlay** là mạng ảo dựng **bên trên** underlay bằng đường hầm (GRE ở c7-b2 là một overlay đơn giản; VXLAN trong data center); **fabric** là underlay + overlay + controller nhìn như một khối thống nhất (ví dụ SD-Access).

AI trong vận hành mạng: **AI dự đoán** (predictive) học hành vi bình thường để cảnh báo sớm (cổng sắp hỏng, lưu lượng bất thường); **AI tạo sinh** (generative) giúp viết cấu hình, tóm tắt sự cố. Kết quả của AI vẫn phải được người kiểm tra trước khi áp vào mạng thật.

### 3. REST API

API (Application Programming Interface) là "cửa" để **chương trình** nói chuyện với chương trình. **REST** dùng chính HTTP:

| Thao tác CRUD | Phương thức HTTP | Ví dụ với API thiết bị |
|---|---|---|
| Create (tạo) | **POST** | Tạo VLAN mới |
| Read (đọc) | **GET** | Lấy danh sách cổng |
| Update (sửa) | **PUT** (thay cả) / **PATCH** (sửa một phần) | Đổi mô tả cổng |
| Delete (xoá) | **DELETE** | Xoá VLAN |

| Mã trạng thái | Nghĩa |
|---|---|
| 200 OK | Thành công, có dữ liệu trả về |
| 201 Created | Đã tạo mới (sau POST) |
| 204 No Content | Thành công, không có gì trả về (thường sau DELETE) |
| 400 Bad Request | Yêu cầu sai cú pháp, dữ liệu sai |
| 401 Unauthorized | Chưa xác thực / token sai |
| 403 Forbidden | Đã xác thực nhưng không có quyền |
| 404 Not Found | Không có tài nguyên đó |

Một yêu cầu REST gồm: **URL** (tài nguyên, ví dụ `https://controller/api/v1/network-device`), **phương thức**, **header** (`Accept: application/json`, `Content-Type`, `Authorization`), và **body** (khi POST/PUT). REST là **không trạng thái**: mỗi yêu cầu tự mang đủ thông tin, kể cả xác thực.

Kiểu xác thực hay gặp: **Basic** (user:password mã base64, phải đi qua HTTPS, c6-b3), **API key**, **token / Bearer token** (đăng nhập một lần lấy token, gửi kèm mọi yêu cầu sau), OAuth.

```text
$ curl -s -o /dev/null -w "%{http_code}\n" https://api.github.com/repos/ansible/ansible
200
$ curl -s -o /dev/null -w "%{http_code}\n" https://api.github.com/user
401
```

### 4. JSON

**JSON** (JavaScript Object Notation) là cách viết dữ liệu có cấu trúc, máy và người đều đọc được:

```json
{
  "hostname": "R-HQ",
  "reachable": true,
  "uptime_days": 41,
  "interfaces": [
    {"name": "GigabitEthernet0/0", "ip": "10.10.10.1", "status": "up"},
    {"name": "GigabitEthernet0/2", "ip": null, "status": "administratively down"}
  ]
}
```

| Thành phần | Viết | Trong ví dụ |
|---|---|---|
| **Object** | `{ "khoá": giá trị, ... }` | Cả khối ngoài cùng; mỗi cổng |
| **Array** (mảng) | `[ giá trị, giá trị ]` | `"interfaces"` |
| Chuỗi | `"..."` (bắt buộc nháy **kép**) | `"R-HQ"` |
| Số | `41` (không nháy) | `"uptime_days"` |
| Boolean | `true` / `false` | `"reachable"` |
| Rỗng | `null` | IP của G0/2 |

Lỗi JSON hay gặp: dùng nháy đơn, dư dấu phẩy sau phần tử cuối, quên nháy ở khoá. Kiểm tra: `python3 -m json.tool file.json` (báo đúng dòng lỗi). Đọc JSON bằng Python:

```python
import json
with open("r-hq.json", encoding="utf-8") as f:
    d = json.load(f)
print(d["hostname"])                       # R-HQ
print(d["interfaces"][1]["status"])        # administratively down
for c in d["interfaces"]:
    if c["status"] != "up":
        print("Cong co van de:", c["name"])
```

`d["interfaces"]` là một **list**, phần tử đếm từ 0; mỗi phần tử là một **dict**.

### 5. YAML

YAML viết cùng loại dữ liệu nhưng gọn hơn, dùng **thụt lề** (dấu cách, không dùng Tab) thay cho ngoặc:

```yaml
hostname: R-HQ
reachable: true
interfaces:
  - name: GigabitEthernet0/0
    ip: 10.10.10.1
    status: up
```

Dấu `-` mở đầu một phần tử của danh sách. Ansible viết playbook bằng YAML.

### 6. Công cụ quản lý cấu hình

| Công cụ | Cách chạy | Ngôn ngữ | Ghi chú |
|---|---|---|---|
| **Ansible** | **Không cần agent**, đẩy (push) qua SSH | Playbook YAML | Phổ biến nhất cho thiết bị mạng |
| **Terraform** | Khai báo trạng thái mong muốn, `plan` rồi `apply` | HCL | Mạnh về hạ tầng cloud (VPC, security group) |
| **Puppet** | Có agent trên máy, kéo (pull) cấu hình | Manifest (DSL riêng) | Hay dùng cho máy chủ |
| **Chef** | Có agent, kéo cấu hình | Recipe/Cookbook (Ruby) | Hay dùng cho máy chủ |

**Idempotent**: chạy một playbook nhiều lần cho cùng kết quả; lần sau thấy cấu hình đã đúng thì không đổi gì (báo `ok` thay vì `changed`).

### 7. Đọc một playbook Ansible

```yaml
- name: Cau hinh nen cho switch Sao Mai
  hosts: switches                    # nhóm máy trong file inventory
  gather_facts: false
  tasks:
    - name: Tao VLAN 30 cho phong IT
      cisco.ios.ios_vlans:
        config:
          - vlan_id: 30
            name: IT
        state: merged
    - name: Lay bang cong
      cisco.ios.ios_command:
        commands: show ip interface brief
      register: ketqua               # luu output vao bien
    - name: In ket qua
      ansible.builtin.debug:
        var: ketqua.stdout_lines
```

Đọc: chạy trên mọi máy trong nhóm `switches`; ba **task** nối tiếp, mỗi task gọi một **module** (`ios_vlans`, `ios_command`, `debug`). Mật khẩu thiết bị **không** viết vào playbook: để trong biến được mã hoá bằng `ansible-vault`.

### 8. Python đọc output CLI

Output `show` là chữ cho người đọc, script phải tự tách cột:
```python
dong = "GigabitEthernet0/2     unassigned      YES unset  administratively down down"
cot = dong.split()           # tách theo khoảng trắng
# ['GigabitEthernet0/2', 'unassigned', 'YES', 'unset', 'administratively', 'down', 'down']
ten, protocol = cot[0], cot[-1]
status = " ".join(cot[4:-1])  # 'administratively down' (có thể là 1 hoặc 2 từ)
```

Vì vậy thiết bị đời mới có API trả **JSON có cấu trúc** (RESTCONF, NETCONF): không phải đoán cột.

## 🧾 Bảng lệnh tóm tắt

| Lệnh | Ở đâu | Tác dụng |
|---|---|---|
| `curl -s <url>` | Kali / Windows | Gửi GET, in body |
| `curl -s -o /dev/null -w "%{http_code}\n" <url>` | Kali | Chỉ in mã trạng thái |
| `curl -sI <url>` | Kali | Chỉ xem header trả về |
| `python3 -m json.tool f.json` | Kali / Windows | Kiểm tra và in đẹp JSON |
| `python3 script.py <file>` | Kali / Windows | Chạy script |

## ⚠️ Lỗi hay gặp

- **JSON dùng nháy đơn hoặc dư dấu phẩy**: `json.tool` báo `Expecting property name enclosed in double quotes` hoặc `Expecting value`. Sửa đúng dòng được báo.
- **YAML thụt lề bằng Tab hoặc lệch một dấu cách**: playbook lỗi cú pháp hoặc hiểu sai cấu trúc.
- **Nhầm `401` với `403`**: 401 là chưa đăng nhập/token sai; 403 là đăng nhập rồi nhưng không có quyền.
- **Viết mật khẩu, token thẳng vào script rồi đẩy lên GitHub**: kẻ xấu quét GitHub liên tục để nhặt. Dùng biến môi trường, `ansible-vault`, trình quản lý bí mật.
- **Tách cột output bằng vị trí cố định**: `administratively down` là hai từ, làm lệch cột. Lấy cột đầu và cột cuối, phần giữa ghép lại.

## ✅ Tự kiểm tra nhanh

1. OSPF thuộc plane nào? SSH thuộc plane nào?
2. Ứng dụng gọi controller để lấy danh sách thiết bị: đó là northbound hay southbound API, phương thức gì?
3. Sau khi `POST` tạo VLAN thành công, API thường trả mã nào?
4. Trong ví dụ JSON mục 4, viết biểu thức Python lấy IP của cổng đầu tiên.
5. Ansible khác Puppet ở hai điểm nào?

<details><summary>Đáp án</summary>

1. OSPF: control plane. SSH: management plane.
2. Northbound, `GET`.
3. `201 Created` (một số API trả `200`).
4. `d["interfaces"][0]["ip"]`.
5. Ansible không cần agent và đẩy cấu hình qua SSH (push); Puppet cần agent trên máy và kéo cấu hình (pull). Ansible viết YAML, Puppet dùng ngôn ngữ manifest riêng.

</details>

## 🔗 Tham khảo thêm

- CCNA 200-301: mục 6.1–6.7.
- Cisco DevNet (*developer.cisco.com*): Learning Labs miễn phí về REST API, Python, Ansible; DevNet Sandbox có thiết bị thật để gọi API.
- Python: tài liệu module `json` trên *docs.python.org*.

---

➡️ **Tiếp theo:** làm [lab.md](lab.md)
