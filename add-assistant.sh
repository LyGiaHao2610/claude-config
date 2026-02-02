#!/bin/bash

# ============================================================
# Add AiVan01 to Project
# Chỉ cần 1 lệnh: add-assistant [path]
# ============================================================

set -e

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Config
BOILERPLATE="$HOME/claude-config"

# Get project path
PROJECT_PATH="${1:-.}"
PROJECT_PATH=$(cd "$PROJECT_PATH" && pwd)

echo -e "\n${BLUE}🚀 Adding AiVan01 to: ${PROJECT_PATH}${NC}\n"

# Copy .claude folder
if [ -d "$PROJECT_PATH/.claude" ]; then
    echo -e "${YELLOW}⚠️  .claude already exists. Updating...${NC}"
    rm -rf "$PROJECT_PATH/.claude"
fi

cp -r "$BOILERPLATE/.claude" "$PROJECT_PATH/"
echo -e "${GREEN}✅ Copied .claude/${NC}"

# Copy CLAUDE.md
cp "$BOILERPLATE/CLAUDE.md" "$PROJECT_PATH/"
echo -e "${GREEN}✅ Copied CLAUDE.md${NC}"

# Copy .cursorrules
cp "$BOILERPLATE/.cursorrules" "$PROJECT_PATH/" 2>/dev/null || true
echo -e "${GREEN}✅ Copied .cursorrules${NC}"

echo -e "\n${GREEN}════════════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}  ✅ AiVan01 Added Successfully!${NC}"
echo -e "${GREEN}════════════════════════════════════════════════════════════${NC}"
echo -e "
${BLUE}Bước tiếp theo:${NC}

  1. Mở project trong Cursor:
     ${YELLOW}cursor $PROJECT_PATH${NC}

  2. Chat với AI và gõ:
     ${YELLOW}/init${NC}

  3. AI sẽ scan project và hỏi về sản phẩm.
     Sau đó bạn có thể hỏi bất cứ gì!

${BLUE}Ví dụ câu hỏi:${NC}
  • \"Thiết kế tính năng tạo bài post Audio\"
  • \"Để tăng user mới, tôi cần làm gì?\"
  • \"/prd tính năng thanh toán\"
"
