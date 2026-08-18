#!/usr/bin/env bash
# ==============================================================================
# ZenithHR Enterprise Platform - Automated Setup & Launch Script (macOS / Linux)
# Engine: Astral 'uv' (Python) + 'pnpm' (Node.js)
# Author: adithyagenie <adithyagenie@gmail.com>
# ==============================================================================

set -e

TARGET_DIR="${1:-$(pwd)}"
BACKEND_DIR="$TARGET_DIR/backend"
FRONTEND_DIR="$TARGET_DIR/frontend"

echo -e "\033[1;36m==========================================================================\033[0m"
echo -e "\033[1;37m         ZenithHR Enterprise Leave & PTO Orchestration Platform           \033[0m"
echo -e "\033[0;36m                 Automated Local Setup & Runner (uv + pnpm)               \033[0m"
echo -e "\033[1;36m==========================================================================\033[0m"
echo ""

# 1. Check prerequisites
echo -e "\033[1;33m[1/6] Checking system prerequisites (Git, uv, Node.js, pnpm)...\033[0m"
command -v git >/dev/null 2>&1 || { echo >&2 "Git is required. Please install Git."; exit 1; }

# Check uv
if ! command -v uv >/dev/null 2>&1; then
    echo -e "  \033[0;36m-> Installing 'uv' (Astral Python Package Manager)...\033[0m"
    curl -LsSf https://astral.sh/uv/install.sh | sh
    export PATH="$HOME/.local/bin:$PATH"
fi
command -v uv >/dev/null 2>&1 || { echo >&2 "'uv' is required. Please install uv: https://docs.astral.sh/uv/"; exit 1; }

# Check node
command -v node >/dev/null 2>&1 || { echo >&2 "Node.js (v18+) is required. Please install Node.js."; exit 1; }

# Check pnpm
if ! command -v pnpm >/dev/null 2>&1; then
    echo -e "  \033[0;36m-> Installing 'pnpm'...\033[0m"
    npm install -g pnpm --silent || corepack enable pnpm
fi
command -v pnpm >/dev/null 2>&1 || { echo >&2 "'pnpm' is required. Please install pnpm: https://pnpm.io/"; exit 1; }

echo -e "  \033[0;32m✓ Git detected\033[0m"
echo -e "  \033[0;32m✓ Astral 'uv' detected\033[0m"
echo -e "  \033[0;32m✓ Node.js detected\033[0m"
echo -e "  \033[0;32m✓ 'pnpm' detected\033[0m"
echo ""

# 2. Clone Repositories
echo -e "\033[1;33m[2/6] Checking repositories in: $TARGET_DIR\033[0m"
if [ ! -d "$BACKEND_DIR" ]; then
    echo -e "  \033[0;36m-> Cloning backend repository...\033[0m"
    git clone https://github.com/wd-prj/backend.git "$BACKEND_DIR"
else
    echo -e "  \033[0;90m✓ Backend directory already exists ($BACKEND_DIR)\033[0m"
fi

if [ ! -d "$FRONTEND_DIR" ]; then
    echo -e "  \033[0;36m-> Cloning frontend repository...\033[0m"
    git clone https://github.com/wd-prj/frontend.git "$FRONTEND_DIR"
else
    echo -e "  \033[0;90m✓ Frontend directory already exists ($FRONTEND_DIR)\033[0m"
fi
echo ""

# 3. Configure Environment Templates
echo -e "\033[1;33m[3/6] Setting up environment configuration files...\033[0m"
if [ ! -f "$BACKEND_DIR/.env" ]; then
    cat << 'EOF' > "$BACKEND_DIR/.env"
DATABASE_URL=postgresql+psycopg://postgres:your_password@your_db_host:5432/postgres
SECRET_KEY=zenith-enterprise-secure-jwt-production-token-2026
ALGORITHM=HS256
ACCESS_TOKEN_EXPIRE_MINUTES=1440
BOOTSTRAP_ADMIN_EMAIL=admin@zenithhr.com
BOOTSTRAP_ADMIN_PASSWORD=ZenithAdmin2026!
EMAIL_PROVIDER=resend
RESEND_API_KEY=your_resend_api_key_here
EMAIL_FROM=ZenithHR <onboarding@resend.dev>
APP_URL=http://localhost:3000
INVITATION_EXPIRE_HOURS=48
LLM_PROVIDER=mock
LLM_MODEL=mimo-v2.5-free
LLM_BASE_URL=https://opencode.ai/zen/v1
LLM_API_KEY=
LLM_TEMPERATURE=0.0
EOF
    echo -e "  \033[0;32m✓ Backend .env created at: $BACKEND_DIR/.env\033[0m"
else
    echo -e "  \033[0;90m✓ Backend .env already exists.\033[0m"
fi

if [ ! -f "$FRONTEND_DIR/.env.local" ]; then
    cat << 'EOF' > "$FRONTEND_DIR/.env.local"
NEXT_PUBLIC_API_URL=http://localhost:8000/api/v1
EOF
    echo -e "  \033[0;32m✓ Frontend .env.local created at: $FRONTEND_DIR/.env.local\033[0m"
else
    echo -e "  \033[0;90m✓ Frontend .env.local already exists.\033[0m"
fi
echo ""

# 4. Backend Dependencies via Astral 'uv'
echo -e "\033[1;33m[4/6] Synchronizing backend environment with 'uv sync'...\033[0m"
cd "$BACKEND_DIR"
uv sync
echo -e "  \033[0;32m✓ Backend packages installed via 'uv'.\033[0m"
echo ""

# 5. Frontend Dependencies via 'pnpm'
echo -e "\033[1;33m[5/6] Installing frontend dependencies with 'pnpm install'...\033[0m"
cd "$FRONTEND_DIR"
pnpm install --silent
echo -e "  \033[0;32m✓ Frontend dependencies installed via 'pnpm'.\033[0m"
echo ""

# 6. Launch Servers
echo -e "\033[1;36m==========================================================================\033[0m"
echo -e "\033[1;37m  Backend API:      http://localhost:8000  (Docs: http://localhost:8000/docs)\033[0m"
echo -e "\033[1;37m  Frontend Web App: http://localhost:3000\033[0m"
echo -e "\033[1;37m  Bootstrap Admin:  admin@zenithhr.com / ZenithAdmin2026!\033[0m"
echo -e "\033[1;36m==========================================================================\033[0m"
echo ""

# Start backend using 'uv run'
cd "$BACKEND_DIR"
uv run uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload &
BACKEND_PID=$!

# Start frontend using 'pnpm dev'
cd "$FRONTEND_DIR"
pnpm dev --port 3000 &
FRONTEND_PID=$!

trap "kill $BACKEND_PID $FRONTEND_PID" EXIT

wait
