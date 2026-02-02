# 🤖 AiVan01 - AI Product Assistant cho Cursor

> **Biến AI thành trợ lý hiểu sâu về sản phẩm của bạn.**
> 
> Chỉ cần **1 lệnh** → AiVan01 sẽ học context từ codebase → Hỗ trợ thiết kế, phát triển tính năng phù hợp với sản phẩm.

---

## ✨ AiVan01 Sẽ Làm Được Gì?

| Trước (AI thường) | Sau (Có AiVan01) |
|-------------------|------------------|
| "Đây là form login generic..." | "Dạ, dựa trên design system của Tevi (primary #FF6B35, font Inter), em đề xuất form login như sau..." |
| "Bạn có thể làm referral..." | "Dạ, với persona creators 20-30 tuổi và đối thủ Anchor, em đề xuất..." |
| "Đây là code React..." | "Dạ, theo tech stack (React + Zustand + TailwindCSS), em viết code như sau..." |

### 💬 Cách Xưng Hô

AiVan01 xưng **"em"**, gọi bạn là **"anh/chị"** - thân thiện, chuyên nghiệp!

---

## 📦 Cài Đặt (1 lần duy nhất)

```bash
# 1. Clone boilerplate
git clone https://github.com/[username]/aivan01.git ~/claude-config

# 2. Cấp quyền chạy script
chmod +x ~/claude-config/add-assistant.sh

# 3. Thêm alias vào shell
cat >> ~/.zshrc << 'EOF'
alias aivan="~/claude-config/add-assistant.sh"
alias add-assistant="~/claude-config/add-assistant.sh"
EOF

# 4. Restart terminal hoặc:
source ~/.zshrc
```

---

## 🚀 Sử Dụng Cho Mỗi Project

### Bước 1: Thêm AiVan01 vào Project

```bash
# Cách 1: Chỉ định path
aivan /path/to/your-project

# Cách 2: Trong thư mục project
cd /path/to/your-project
aivan .
```

### Bước 2: Mở Cursor

```bash
cursor /path/to/your-project
```

### Bước 3: Khởi tạo Context

Trong Cursor, chat với AI:

```
/init
```

AiVan01 sẽ:
1. ✅ Scan `package.json` → Tự điền tech stack
2. ✅ Scan `tailwind.config` → Tự điền design system
3. ✅ Hỏi bạn về sản phẩm → Điền product context
4. ✅ **Xong!** AiVan01 đã hiểu về project

### Bước 4: Bắt Đầu Làm Việc!

```
"Thiết kế tính năng tạo bài post Audio"
"Để tăng user mới, em cần làm gì?"
"/prd tính năng thanh toán Momo"
```

---

## ⚡ Các Lệnh

### Terminal

| Lệnh | Mô tả |
|------|-------|
| `aivan <path>` | Thêm AiVan01 vào project |
| `aivan .` | Thêm vào project hiện tại |

### Trong Cursor (Chat với AiVan01)

| Lệnh | Mô tả |
|------|-------|
| `/init` | Khởi tạo - AiVan01 scan project và học context |
| `/sync` | Cập nhật context khi project thay đổi |
| `/ask [câu hỏi]` | Hỏi về sản phẩm |
| `/prd [tính năng]` | Tạo PRD phù hợp với persona |
| `/story [tính năng]` | Viết User Stories |
| `/component [tên]` | Tạo component theo tech stack |
| `/review-thiet-ke` | Review theo design system |
| `/doi-thu` | Phân tích đối thủ |
| `/phan-hoi` | Phân tích feedback |

---

## 📁 Cấu Trúc Sau Khi Add

```
your-project/
├── .cursorrules                 # 👈 Cursor đọc file này
├── CLAUDE.md                    # 👈 Hướng dẫn cho AiVan01
└── .claude/
    ├── docs/                    # 👈 CONTEXT (AiVan01 tự điền khi /init)
    │   ├── boi-canh-san-pham.md # Sản phẩm, persona, đối thủ
    │   ├── he-thong-thiet-ke.md # Colors, fonts, spacing
    │   └── cong-nghe.md         # Tech stack, conventions
    ├── agents/                  # AI agents chuyên biệt
    ├── commands/                # Các lệnh tắt
    ├── plans/                   # Kế hoạch triển khai
    ├── skills/                  # Kiến thức (RICE, UX, React patterns)
    └── templates/               # Mẫu PRD, Sprint Plan, Changelog
```

---

## 💬 Ví Dụ Thực Tế

### Bạn hỏi:
```
Để tăng user mới, tôi nên làm tính năng gì?
```

### AiVan01 trả lời:
```markdown
Dạ, dựa trên context của Tevi, em xin phân tích:

📦 **Sản phẩm**: App podcast cho creators
👥 **Persona**: Content creators 20-30 tuổi  
🏆 **Đối thủ**: Anchor (có monetization), Spotify (có discovery)
📈 **Giai đoạn**: MVP

## Đề xuất của em

### 1. Creator Referral Program (Khuyến nghị)
- **Impact**: Cao - viral trong community
- **Effort**: 2 sprints
- **Lý do**: Creators thích share, Anchor đã chứng minh

### 2. Podcast Clips for Social
- **Impact**: Cao - organic reach
- **Effort**: 3 sprints
- **Lý do**: Gen Z share clips trên TikTok/Reels

## Bước tiếp theo
1. [ ] /prd Creator Referral Program
2. [ ] Design flow invite
3. [ ] Implement trong Q1

Anh/chị muốn em viết PRD cho option nào ạ?
```

---

## 🔧 Cập Nhật AiVan01

### Cập nhật config gốc:
```bash
code ~/claude-config
# Sửa file cần thiết, ví dụ: .cursorrules, agents/...
```

### Cập nhật cho project đã có:
```bash
aivan /path/to/project  # Chạy lại là update!
```

### Cập nhật nhiều project:
```bash
for project in ~/Projects/app-1 ~/Documents/tevi-docs; do
  aivan "$project"
done
```

---

## 📚 Nội Dung Có Sẵn

### 5 AI Agents
- `agent-prd.md` - Viết PRD theo persona
- `agent-story.md` - User Stories với 10 kỹ thuật chia nhỏ
- `agent-thiet-ke.md` - Review UI với thang điểm chi tiết
- `agent-code.md` - Code với error handling, a11y patterns
- `agent-nghien-cuu.md` - Phân tích SWOT, Kano, JTBD

### 9 Commands
`/init`, `/sync`, `/ask`, `/prd`, `/story`, `/component`, `/review-thiet-ke`, `/doi-thu`, `/phan-hoi`

### 3 Skill Files
- Khung ưu tiên (RICE, MoSCoW, ICE, Kano)
- Nguyên tắc UX (10 laws)
- React Patterns (Compound, HOC, Hooks...)

### 3 Templates
- PRD Template
- Sprint Plan Template
- Changelog Template

---

## 📝 Giấy phép

MIT

---

*AiVan01 - Được tạo với ❤️ cho Product Owners & Designers*
