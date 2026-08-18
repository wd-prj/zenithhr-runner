# 🚀 ZenithHR — Automated Setup & Multi-Service Runner

> **One-click local orchestration runner for the [ZenithHR Enterprise Platform](https://zenithhr-platform.netlify.app). Clones backend and frontend repositories, creates environment configurations, installs Python & Node.js dependencies, and starts both services concurrently.**

---

## ⚡ Quickstart

### 🪟 Windows (PowerShell)

Run the automated PowerShell runner in your target directory:

```powershell
# 1. Clone the runner repository
git clone https://github.com/wd-prj/zenithhr-runner.git
cd zenithhr-runner

# 2. Run the automated setup script
.\setup_and_run.ps1
```

*Or via PowerShell one-liner:*
```powershell
irm https://raw.githubusercontent.com/wd-prj/zenithhr-runner/main/setup_and_run.ps1 | iex
```

---

### 🍏 Linux / macOS / WSL (Bash)

```bash
# 1. Clone the runner repository
git clone https://github.com/wd-prj/zenithhr-runner.git
cd zenithhr-runner

# 2. Make executable and run
chmod +x setup_and_run.sh
./setup_and_run.sh
```

---

## 🛠️ What the Runner Automates

```text
[1/6] Check Prerequisites   (Git, Python 3.11+, Node.js v18+)
       ↓
[2/6] Clone Repositories    (wd-prj/backend & wd-prj/frontend)
       ↓
[3/6] Configure .env Files  (Generates backend .env & frontend .env.local templates)
       ↓
[4/6] Backend Setup         (Creates .venv and installs requirements.txt)
       ↓
[5/6] Frontend Setup        (Installs pnpm/npm dependencies)
       ↓
[6/6] Launch Services       (FastAPI on :8000 + Next.js on :3000 concurrently)
```

---

## 🌐 Default Local Endpoints & Credentials

| Service | Local URL | Description |
| :--- | :--- | :--- |
| **Frontend Web App** | [http://localhost:3000](http://localhost:3000) | Next.js 16 Web Application |
| **Backend API Gateway** | [http://localhost:8000](http://localhost:8000) | FastAPI REST Gateway |
| **Interactive API Docs** | [http://localhost:8000/docs](http://localhost:8000/docs) | Swagger / OpenAPI UI |
| **Bootstrap HR Admin** | `admin@zenithhr.com` / `ZenithAdmin2026!` | Primary HR Administrator Account |

---

## 📂 Repositories Cloned

- **Backend:** [https://github.com/wd-prj/backend](https://github.com/wd-prj/backend) (FastAPI, LangGraph, SQLAlchemy, PostgreSQL)
- **Frontend:** [https://github.com/wd-prj/frontend](https://github.com/wd-prj/frontend) (Next.js 16 App Router, TailwindCSS, Untitled UI)

---

## 🛡️ License

© 2026 ZenithHR Technologies, Inc. All rights reserved.
